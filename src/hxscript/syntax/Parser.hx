/*
 * Copyright (C)2008-2017 Haxe Foundation
 *
 * Permission is hereby granted, free of charge, to any person obtaining a
 * copy of this software and associated documentation files (the "Software"),
 * to deal in the Software without restriction, including without limitation
 * the rights to use, copy, modify, merge, publish, distribute, sublicense,
 * and/or sell copies of the Software, and to permit persons to whom the
 * Software is furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in
 * all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
 * FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER
 * DEALINGS IN THE SOFTWARE.
 */

package hxscript.syntax;

import hxscript.syntax.Expr;
import hxscript.syntax.Token;
import hxscript.error.ErrorKind;
import hxscript.error.ParserException;

using hxscript.syntax.ExprTools;
using hxscript.types.TypeTools;

/**
 * Recursive-descent parser turning script source into `Expr` and `ModuleDecl` trees.
 *
 * Token scanning, the preprocessor and source positions live in `Lexer`, which this extends so the
 * grammar can read tokens without threading a scanner through every call.
 */
class Parser extends Lexer {
	/** Whether the parser is currently at a declaration position. */
	var decl:Bool;

	/** The package being parsed into. */
	var pack:Array<String>;

	/** Counter for anonymous-function ids. */
	var fid:Int = 0;

	/** Counter for unique ids. */
	var uid:Int = 0;

	/** Whether the declaration being parsed has a function with a `static var`, see `StaticLocals`. */
	var hasStaticLocals:Bool = false;

	/**
	 * Whether the parser is at the outside of the condition of a loop. What stands behind its brackets begins the body:
	 * `while (a) ++b`.
	 */
	var atCondition:Bool = false;

	/** How many casts that name no type have been read. */
	var casts:Int = 0;

	/**
	 * Parses a full script into a single expression (a block if it has several statements).
	 *
	 * @param s The source text.
	 * @param origin The source origin for error positions.
	 * @param position The starting byte offset.
	 * @return The parsed program expression.
	 */
	public function parseScript(s:String, ?origin:String = "hscript", ?position:Int = 0) {
		input = s;
		initParser(origin, position);
		var a = new Array();
		while (true) {
			var tk = token();
			if (tk == TEof)
				break;
			push(tk);
			parseFullExpr(a);
		}
		return if (a.length == 1) a[0] else mk(EBlock(a), 0);
	}

	/**
	 * Whether an expression ends in a brace block (so no trailing `;` is required after it).
	 *
	 * @param e The expression to test.
	 * @return True if it is block-like.
	 */
	function isBlock(e) {
		if (e == null)
			return false;
		return switch (expr(e)) {
			case EBlock(_), EObject(_), ESwitch(_): true;
			case EFunction(_, e, _, _): isBlock(e);
			case EVar(_, t, e): e != null ? isBlock(e) : endsInBrace(t);
			case EIf(_, e1, e2): if (e2 != null) isBlock(e2) else isBlock(e1);
			case EBinop(_, _, e): isBlock(e);
			case EUnop(_, _, e), EThrow(e), ECast(e, null), ETernary(_, _, e): isBlock(e);
			case EWhile(_, e): isBlock(e);
			case EDoWhile(_, e): isBlock(e);
			case EFor(_, _, e), EForGen(_, e): isBlock(e);
			case EReturn(e): e != null && isBlock(e);
			case ETry(_, _, _, e): isBlock(e);
			case EMeta(":markup", _, _): true;
			case EMeta(_, _, e): isBlock(e);
			default: false;
		}
	}

	/** @return Whether an expression is over with its last brace, so that a bracket behind it begins another one. */
	function isClosed(e:Expr):Bool {
		return switch (expr(e)) {
			case ESwitch(_, _, _) | ETry(_, _, _, _, _) | EIf(_, _, _) | EWhile(_, _) | EFor(_, _, _) | EForGen(_, _) | EObject([]): true;
			case _: false;
		}
	}

	/** @return Whether a type is written with a brace at its end, so that no `;` is required after it. */
	static function endsInBrace(t:Null<CType>):Bool {
		return switch (t) {
			case CTAnon(_): true;
			case CTIntersect(types): endsInBrace(types[types.length - 1]);
			case CTFun(_, ret): endsInBrace(ret);
			case CTNamed(_, inner), CTOpt(inner): endsInBrace(inner);
			case _: false;
		}
	}

	/**
	 * Reads the end of a declaration.
	 *
	 * @param t The type it ends with, if it does.
	 */
	function endField(t:Null<CType>):Void {
		if (endsInBrace(t))
			maybe(TSemicolon);
		else
			ensure(TSemicolon);
	}

	/**
	 * Parses one full statement into `exprs`, expanding a comma-separated `var a, b, c;` into several.
	 *
	 * @param exprs The list to append the parsed expression(s) to.
	 */
	function parseFullExpr(exprs:Array<Expr>) {
		var e = parseExpr();
		exprs.push(e);

		var tk = token();
		while (tk == TComma && e != null) {
			switch (expr(e)) {
				case EVar(_, _, _, _, _, isFinal, isStatic):
					e = parseVar(isFinal, isStatic, tokenMin);
				case _:
					break;
			}

			exprs.push(e);
			tk = token();
		}

		if (tk != TSemicolon && tk != TEof) {
			if (isBlock(e))
				push(tk);
			else
				unexpected(tk);
		}
	}

	/**
	 * Parses an anonymous object literal (its opening brace already consumed).
	 *
	 * @param p1 The start offset of the literal.
	 * @return The object expression (with any following postfix access parsed).
	 */
	function parseObject(p1) {
		var fl = new Array();
		while (true) {
			var tk = token(false);
			var id = null;
			switch (tk) {
				case TId(i):
					id = i;
				case TConst(CString(s)):
					id = s;
				case TBrClose:
					break;
				default:
					unexpected(tk);
					break;
			}
			ensure(TDoubleDot);
			fl.push({name: id, e: parseExpr()});
			tk = token();
			switch (tk) {
				case TBrClose:
					break;
				case TComma:
				default:
					unexpected(tk);
			}
		}
		return parseExprNext(mk(EObject(fl), p1));
	}

	/**
	 * Turns a single-quoted string's `$ident` / `${expr}` interpolations into a chain of string
	 * concatenations.
	 *
	 * @param s The literal text preceding the interpolation cursor.
	 * @return An expression evaluating to the interpolated string.
	 */
	function interpolateString(s:String) {
		var se = mk(EConst(CString(s)));

		while (true) {
			var e:Expr = null;

			var c = StringTools.fastCodeAt(input, readPos);
			if (idents[c]) {
				var ident:String = '';
				while (true) {
					var c = readChar();
					if (!idents[c] || StringTools.isEof(c)) {
						readPos--;
						break;
					} else {
						ident += String.fromCharCode(c);
					}
				}
				e = mk(EIdent(meet(ident.toString())));
			} else {
				ensure(TBrOpen);
				e = parseExpr();
				ensure(TBrClose);
			}

			var r = parseString("'".code, true);

			switch (r) {
				case TConst(CString(s, i)):
					se = mk(EBinop('+', mk(EBinop('+', se, e)), mk(EConst(CString(s)))));

					if (i == null || !i)
						break;
				default:
			}
		}

		return mk(EParent(se));
	}

	/** Takes note of a name a script reads something by, see `Members.meet`, which may be a type parameter. */
	inline function meet(name:String):String {
		#if !macro
		hxscript.types.Members.meet(name);
		#end
		if (openTypeParams.length > 0)
			ask(name);
		return name;
	}

	/** Takes note that a running script is asked what a type parameter stands for, if a name is one. */
	function ask(name:String):Void {
		var at:Int = openTypeParams.lastIndexOf(name);
		if (at < 0 || openAsked[at])
			return;

		openAsked[at] = true;
		switch (openBounds[at]) {
			case CTPath(['Dynamic'], [CTNamed(by, _)]): ask(by);
			case _:
		}
	}

	/**
	 * Parses a single (possibly compound) expression, dispatching on the leading token.
	 *
	 * @param type An optional expected type, threaded through for typed forms.
	 * @return The parsed expression.
	 */
	function parseExpr(?type) {
		var tk = token();
		var p1 = tokenMin;

		switch (tk) {
			case TId(id):
				var e = parseStructure(id, type);
				if (e == null)
					e = mk(EIdent(meet(id)));
				return parseExprNext(e);
			case TConst(CString(s, true)):
				return parseExprNext(interpolateString(s));
			case TConst(c):
				return parseExprNext(mk(EConst(c)));
			case TPOpen:
				var wasAtCondition:Bool = atCondition;
				atCondition = false;
				tk = token();
				push(tk);

				if (tk.match(TPClose | TQuestion | TOp("...")))
					return parseLambda([], p1);

				var e = parseExpr();
				tk = token();

				switch (tk) {
					case TPClose:
						atCondition = wasAtCondition;
						return parseExprNext(mk(EParent(e), p1, tokenMax));
					case TDoubleDot:
						var t = parseType();
						tk = token();

						if (tk == TPClose) {
							atCondition = wasAtCondition;
							return parseExprNext(mk(ECheckType(e, t), p1, tokenMax));
						}

						switch [tk, expr(e)] {
							case [TComma, EIdent(v)]:
								return parseLambda([{name: v, t: t}], pmin(e));
							case [TOp("="), EIdent(v)]:
								var args:Array<Argument> = [leftOut({name: v, t: t, opt: true}, parseExpr())];

								tk = token();
								if (tk != TComma)
									push(tk);

								return parseLambda(args, pmin(e));
							default:
						}
					case TComma:
						var arg:Null<Argument> = argumentOf(e);
						if (arg != null)
							return parseLambda([arg], pmin(e));
					case TEof if (resumeErrors):
						return e;
					default:
				}
				return unexpected(tk);
			case TBrOpen:
				tk = token();
				switch (tk) {
					case TBrClose:
						return parseExprNext(mk(EObject([]), p1));
					case TId(_):
						var tk2 = token();
						push(tk2);
						push(tk);
						switch (tk2) {
							case TDoubleDot:
								return parseExprNext(parseObject(p1));
							default:
						}
					case TConst(CString(s, true)):
						push(tk);
					case TConst(CString(_)):
						var tk2 = token();
						push(tk2);
						push(tk);
						if (tk2 == TDoubleDot)
							return parseExprNext(parseObject(p1));
					default:
						push(tk);
				}
				var a = new Array();
				while (true) {
					parseFullExpr(a);
					tk = token();
					if (tk == TBrClose || (resumeErrors && tk == TEof))
						break;
					push(tk);
				}
				return mk(EBlock(a), p1);
			case TOp(op):
				if (opPriority.get(op) < 0 || op == "-")
					return makeUnop(op, parseExpr(), p1);
				if (op == "<") {
					var start = readPos - 1;
					var ident = getIdent();
					if (tokens.length != 0)
						throw "assert";
					if (readPos == start + ident.length + 1) {
						var endTag = "</" + ident + ">";
						var end = input.indexOf(endTag, readPos);
						if (end < 0) {
							endTag = '/>';
							end = input.indexOf(endTag, readPos);
						}
						if (end >= 0) {
							readPos = end + endTag.length;
							char = -1;
							start--;
							var end = readPos - 1;
							tokenMin = (start + offset);
							tokenMax = (end + offset);
							var str = input.substr(start, end - start + 1);
							return mk(EMeta(":markup", [], mk(EConst(CString(str)))));
						}
					}
				}
				return unexpected(tk);
			case TBkOpen:
				var a = new Array();
				tk = token();
				var first = true;
				while (tk != TBkClose && (!resumeErrors || tk != TEof)) {
					if (!first) {
						if (tk != TComma)
							unexpected(tk);
						else {
							tk = token();
							if (tk == TBkClose)
								break;
						}
					}
					first = false;
					push(tk);
					a.push(parseExpr());
					tk = token();
				}
				return parseExprNext(mk(EArrayDecl(a), p1));
			case TMeta(id, called) if (allowMetadata):
				var args = called ? parseMetaArgs() : null;
				return makeMeta(id, args, parseExpr(), p1);
			default:
				return unexpected(tk);
		}
	}

	/**
	 * Parses the rest of an arrow function, `b, ?c:Int, d = 1) -> expr`.
	 *
	 * @param args The already-parsed leading arguments.
	 * @param pmin The function's start offset.
	 * @return The function expression.
	 */
	function parseLambda(args:Array<Argument>, pmin:Int):Expr {
		args = args.concat(parseFunctionArgs());
		ensureToken(TOp("->"));
		return mkLambda(args, parseExpr(), pmin);
	}

	/**
	 * Reads an expression as the first argument of an arrow function that it turned out to be. Haxe takes one with a default value for one that
	 * has a question mark in front of it as well.
	 *
	 * @param e The expression.
	 * @return The argument, or null where it cannot be one.
	 */
	function argumentOf(e:Expr):Null<Argument> {
		return switch (expr(e)) {
			case EIdent(v): {name: v};
			case EParent(inner): argumentOf(inner);
			case ECheckType(expr(_) => EIdent(v), t): {name: v, t: t};
			case EBinop("=", expr(_) => EIdent(v), value): leftOut({name: v, opt: true}, value);
			case _: null;
		}
	}

	/**
	 * @param arg An argument.
	 * @param value What it is when it is left out, as it is written.
	 * @return The argument with that. The word null says no more than that it may be left out.
	 */
	static function leftOut(arg:Argument, value:Expr):Argument {
		if (!value.e.match(EIdent('null'))) {
			arg.value = value;
			if (arg.opt == true)
				arg.isNulled = true;
		}
		arg.opt = true;
		return arg;
	}

	/**
	 * Builds a lambda whose body returns `eret`.
	 *
	 * @param args The arguments.
	 * @param eret The body expression, wrapped in a `return`.
	 * @param p The start offset.
	 * @return The function expression.
	 */
	function mkLambda(args, eret, p) {
		return mk(EFunction(args, mk(EReturn(eret), pmin(eret)), ++fid), p);
	}

	/**
	 * Parses a metadata entry's `(args)`, if present.
	 *
	 * @return The argument expressions, or null when there are no parentheses.
	 */
	function parseMetaArgs() {
		var tk = token();
		if (tk != TPOpen) {
			push(tk);
			return null;
		}
		var args = [];
		tk = token();
		if (tk != TPClose) {
			push(tk);
			while (true) {
				args.push(parseExpr());
				switch (token()) {
					case TComma:
					case TPClose:
						break;
					case tk:
						unexpected(tk);
				}
			}
		}
		return args;
	}

	/**
	 * Builds a prefix unary operation, pushing it inside a binary/ternary operand to respect precedence.
	 *
	 * @param op The unary operator.
	 * @param e The operand expression.
	 * @param start Where the operator stands.
	 * @return The resulting expression.
	 */
	function makeUnop(op:String, e:Expr, start:Int):Expr {
		if (e == null && resumeErrors)
			return null;
		return switch (expr(e)) {
			case EBinop(bop, e1, e2): mk(EBinop(bop, makeUnop(op, e1, start), e2), start, pmax(e2));
			case ETernary(e1, e2, e3): mk(ETernary(makeUnop(op, e1, start), e2, e3), start, pmax(e3));
			case EConst(CInt(i)) if (op == "-"): mk(EConst(CInt(-i)), start, pmax(e));
			/**
			 * The one whole number whose negation is an `Int` and whose own value is not. `2147483648` is a
			 * `Float` coming out of the lexer because that is the only thing it can be, so without this the
			 * lowest `Int` there is was the one value a script could not write.
			 */
			case EConst(CFloat(f)) if (op == "-" && -f == -2147483648.0):
				mk(EConst(CInt(-2147483648)), start, pmax(e));
			case EConst(CFloat(f)) if (op == "-"): mk(EConst(CFloat(-f)), start, pmax(e));
			default: mk(EUnop(op, true, e), start, pmax(e));
		}
	}

	/**
	 * Attaches a metadata entry to what it stands before: the first operand of an operation, as in Haxe, but
	 * an assignment as a whole.
	 *
	 * @param name The entry's name.
	 * @param args Its arguments, or null.
	 * @param e What was read behind it.
	 * @param start Where it stands.
	 * @return The resulting expression.
	 */
	function makeMeta(name:String, args:Null<Array<Expr>>, e:Expr, start:Int):Expr {
		if (e == null && resumeErrors)
			return null;
		return switch (expr(e)) {
			case EBinop(op, e1, e2) if (op != "is" && (op == "=>" || !opRightAssoc.exists(op))):
				mk(EBinop(op, makeMeta(name, args, e1, start), e2), start, pmax(e2));
			case ETernary(e1, e2, e3): mk(ETernary(makeMeta(name, args, e1, start), e2, e3), start, pmax(e3));
			default: mk(EMeta(name, args, e), start, pmax(e));
		}
	}

	/**
	 * Builds a binary operation, rebalancing against the right operand so operator precedence and
	 * associativity come out correct.
	 *
	 * @param op The operator.
	 * @param e1 The left operand.
	 * @param e The right operand (already parsed).
	 * @return The resulting expression.
	 */
	function makeBinop(op, e1, e) {
		if (e == null && resumeErrors)
			return mk(EBinop(op, e1, e), pmin(e1), pmax(e1));
		return switch (expr(e)) {
			case EBinop(op2, e2, e3) if (op2 != "is"):
				var delta = opPriority.get(op) - opPriority.get(op2);
				if (delta < 0
					|| (delta == 0 && !opRightAssoc.exists(op))) mk(EBinop(op2, makeBinop(op, e1, e2), e3), pmin(e1),
						pmax(e3)); else mk(EBinop(op, e1, e), pmin(e1), pmax(e));
			case ETernary(e2, e3, e4):
				if (opRightAssoc.exists(op)) mk(EBinop(op, e1, e), pmin(e1),
					pmax(e)); else mk(ETernary(makeBinop(op, e1, e2), e3, e4), pmin(e1), pmax(e));
			default:
				mk(EBinop(op, e1, e), pmin(e1), pmax(e));
		}
	}

	/**
	 * Parses a keyword-led construct (`if`, `while`, `for`, `switch`, `try`, `var`, `function`,
	 * `return`, `import`, `using`, `cast`, `new`, and so on), dispatched by the leading keyword.
	 *
	 * @param id The leading keyword.
	 * @param type An optional expected type for typed forms.
	 * @return The parsed expression.
	 */
	function parseStructure(id, ?type) {
		var p1 = tokenMin;

		if (id != 'import' && id != 'using')
			decl = true;

		return switch (id) {
			case "using":
				if (decl)
					error(ECustom('import and using may not appear after a declaration'), p1, tokenMax);

				var path:Array<String> = [getIdent()];

				while (true) {
					var t = token();
					if (t != TDot) {
						push(t);
						break;
					}

					t = token();
					switch (t) {
						case TId(id):
							path.push(id);
						default:
							unexpected(t);
					}
				}

				mk(EUsing(path));
			case "import":
				if (decl)
					error(ECustom('import and using may not appear after a declaration'), p1, tokenMax);

				var path:Array<String> = [getIdent()];
				var mode:ImportMode = INormal;
				var tid:String = null;

				if (path[0].isTypeIdentifier())
					tid = path[0];

				while (true) {
					var t = token();
					if (t != TDot) {
						push(t);
						break;
					}

					t = token();
					switch (t) {
						case TId(id):
							if (mode == IAll)
								unexpected(t);

							if (tid != null || id.isTypeIdentifier())
								tid = id;

							path.push(id);
						case TOp("*"):
							mode = IAll;
						default:
							unexpected(t);
					}
				}

				if (mode != IAll && (maybe(TId('as')) || maybe(TId('in')))) {
					if (tid == null)
						error(ECustom('Module name must start with an uppercase letter'), p1, tokenMax);

					var t = token();
					switch (t) {
						case TId(id):
							if (!id.isTypeIdentifier() && tid.isTypeIdentifier())
								error(ECustom('Type aliases must start with an uppercase letter'), p1, tokenMax);

							mode = IAsName(id);
						default:
							unexpected(t);
					}
				}

				mk(EImport(path, mode));
			case "abstract" if (!isDeclaration()):
				null;
			case "class", "interface", "enum", "typedef", "abstract":
				push(TId(id));
				var decl = parseModuleDecl();
				if (!maybe(TSemicolon))
					push(TSemicolon);

				mk(EDecl(decl));
			case "final" if (peekIdent("class")):
				push(TId(id));
				var decl = parseModuleDecl();
				if (!maybe(TSemicolon))
					push(TSemicolon);

				mk(EDecl(decl));
			case "if":
				ensure(TPOpen);
				var cond = parseExpr();
				ensure(TPClose);
				var e1 = parseExpr();
				var e2 = null;
				var semic = false;
				var tk = token();
				if (tk == TSemicolon) {
					semic = true;
					tk = token();
				}
				if (Type.enumEq(tk, TId("else")))
					e2 = parseExpr();
				else {
					push(tk);
					if (semic)
						push(TSemicolon);
				}
				mk(EIf(cond, e1, e2), p1, (e2 == null) ? tokenMax : pmax(e2));
			case "var", "final":
				parseVar(id == 'final', false, p1);
			case "static":
				while (maybe(TId("inline"))) {}
				parseVar(getIdent() == 'final', true, p1);
			case "while":
				var econd = parseCondition();
				var e = parseExpr();
				mk(EWhile(econd, e), p1, pmax(e));
			case "do":
				var e = parseExpr();
				maybe(TSemicolon);
				var tk = token();
				switch (tk) {
					case TId("while"):
					default: unexpected(tk);
				}
				var econd = parseCondition();
				mk(EDoWhile(econd, e), p1, pmax(econd));
			case "for":
				ensure(TPOpen);
				var eit = parseExpr();
				ensure(TPClose);
				var e = parseExpr();
				switch (expr(eit)) {
					case EBinop("in", ev, eit):
						switch (expr(ev)) {
							case EIdent(v):
								return mk(EFor(v, eit, e), p1, pmax(e));
							default:
						}
					default:
				}
				mk(EForGen(eit, e), p1, pmax(e));
			case "break": mk(EBreak);
			case "continue": mk(EContinue);
			case "else": unexpected(TId(id));
			case "inline":
				if (maybe(TId("function")))
					return parseStructure("function");
				return parseExpr();
			case "function":
				var tk = token();
				var name = null;
				switch (tk) {
					case TId(id): name = id;
					default: push(tk);
				}
				var inf = parseFunctionDecl();
				mk(EFunction(inf.args, inf.body, name, inf.ret, (name == null ? ++fid : null)), p1, pmax(inf.body));
			case "return":
				var tk = token();
				push(tk);
				var e = tk.match(TSemicolon | TPClose | TBrClose | TBkClose | TComma | TDoubleDot) ? null : parseExpr();
				mk(EReturn(e), p1, if (e == null) tokenMax else pmax(e));
			case "new":
				var a = new Array();
				a.push(getIdent());
				var targs:Array<CType> = null;
				while (true) {
					var tk = token();
					switch (tk) {
						case TDot:
							a.push(getIdent());
						case TPOpen:
							break;
						case TOp(op) if (op == "<" && targs == null):
							push(tk);
							targs = parseTypeArgs();
						default:
							unexpected(tk);
							break;
					}
				}
				var args = parseExprList(TPClose);
				var made = mk(ENew(mapClassFor(a.join("."), targs), args), p1);
				var of:Null<CType> = targs != null ? CTPath(a, targs) : a.length == 1 ? typeParam(a[0]) : null;
				if (of != null && targs == null)
					ask(a[0]);
				of == null ? made : mk(ECheckType(made, of), p1);
			case "throw":
				var e = parseExpr();
				mk(EThrow(e), p1, pmax(e));
			case "try":
				var e = parseExpr();
				if (!maybe(TId("catch")))
					return e;
				/**
				 * Parses one `catch (v:T) expr` clause.
				 *
				 * The first clause fills `v`/`t`/`ecatch` and the rest go into `extra`, matched in declaration
				 * order at runtime (typed multi-catch).
				 *
				 * @return The clause's variable, declared type and body.
				 */
				function parseCatch():{v:String, t:Null<CType>, expr:Expr} {
					ensure(TPOpen);
					var cv = getIdent();
					var ct:Null<CType> = null;
					if (maybe(TDoubleDot)) {
						if (allowTypes)
							ct = parseType();
						else
							ensureToken(TId("Dynamic"));
					}
					ensure(TPClose);
					return {v: cv, t: ct, expr: parseExpr()};
				}
				var head = parseCatch();
				var extra:Array<{v:String, t:Null<CType>, expr:Expr}> = null;
				while (true) {
					var tk = token();
					switch (tk) {
						case TId("catch"):
							if (extra == null)
								extra = [];
							extra.push(parseCatch());
						default:
							push(tk);
							break;
					}
				}
				mk(ETry(e, head.v, head.t, head.expr, extra), p1, tokenMax);
			case "switch":
				var e = parseExpr();
				var def = null, cases = [];
				ensure(TBrOpen);
				while (true) {
					var tk = token();
					switch (tk) {
						case TId("case"):
							var c = {values: [], expr: null, guard: null};
							cases.push(c);
							while (true) {
								var e:Expr;
								var before:Int = casts;

								if (maybe(TId('var'))) {
									e = mk(EVar(getIdent()), p1);
								} else {
									e = parseExpr();
								}
								if (casts != before)
									e = uncast(e);

								c.values.push(e);
								tk = token();

								switch (tk) {
									case TId('if'):
										ensure(TPOpen);
										c.guard = parseExpr();
										ensure(TPClose);

										switch (tk = token()) {
											case TDoubleDot:
												break;
											default:
												unexpected(tk);
												break;
										}
									case TComma:
									case TDoubleDot:
										break;
									default:
										unexpected(tk);
										break;
								}
							}
							var exprs = [];
							while (true) {
								tk = token();
								push(tk);
								switch (tk) {
									case TId("case"), TId("default"), TBrClose:
										break;
									case TEof if (resumeErrors):
										break;
									default:
										parseFullExpr(exprs);
								}
							}
							c.expr = if (exprs.length == 1) exprs[0]; else if (exprs.length == 0) mk(EBlock([]),
								tokenMin,
								tokenMin); else mk(EBlock(exprs), pmin(exprs[0]), pmax(exprs[exprs.length - 1]));
						case TId("default"):
							if (def != null)
								unexpected(tk);
							ensure(TDoubleDot);
							var exprs = [];
							while (true) {
								tk = token();
								push(tk);
								switch (tk) {
									case TId("case"), TId("default"), TBrClose:
										break;
									case TEof if (resumeErrors):
										break;
									default:
										parseFullExpr(exprs);
								}
							}
							def = if (exprs.length == 1) exprs[0]; else if (exprs.length == 0) mk(EBlock([]),
								tokenMin,
								tokenMin); else mk(EBlock(exprs), pmin(exprs[0]), pmax(exprs[exprs.length - 1]));
						case TBrClose:
							break;
						default:
							unexpected(tk);
							break;
					}
				}
				mk(ESwitch(e, cases, def), p1, tokenMax);
			case "cast":
				var tk = token();
				if (tk == TPOpen) {
					var pp = tokenMin;
					var e = parseExpr();
					if (maybe(TDoubleDot)) {
						var t = parseType();
						ensure(TPClose);
						var checked = parseExprNext(mk(ECheckType(e, t), pp, tokenMax));
						bareCast(checked, type, p1, pmax(checked));
					} else if (maybe(TPClose)) {
						// No type: an unsafe cast of the parenthesized expression and what follows it, as
						// Haxe reads it, so `cast(a) + 1` is `cast ((a) + 1)`.
						var ep = parseExprNext(mk(EParent(e), pp, tokenMax));
						bareCast(ep, type, p1, pmax(ep));
					} else {
						ensure(TComma);
						var t = parseType();
						ensure(TPClose);
						mk(ECast(e, t), p1, tokenMax);
					}
				} else {
					push(tk);
					var e = parseExpr();
					bareCast(e, type, p1, tokenMax);
				}
			case "untyped":
				parseExpr();
			default:
				null;
		}
	}

	/** @return Whether a name comes next, as behind an `abstract` that declares one and not behind the value of that name. */
	function isDeclaration():Bool {
		var tk = token();
		push(tk);
		return tk.match(TId(_)) && !tk.match(TId("is" | "in"));
	}

	/** @return The condition of a loop, which ends where its brackets do. */
	function parseCondition():Expr {
		var was:Bool = atCondition;
		atCondition = true;
		var e:Expr = parseExpr();
		atCondition = was;
		return e;
	}

	/** @return Whether it is the condition of a loop as far as its brackets go, so that the body may begin behind it. */
	function isCondition(e:Expr):Bool {
		return atCondition && expr(e).match(EParent(_) | ECheckType(_, _));
	}

	/**
	 * Parses a variable of a function, behind its `var` or `final`.
	 *
	 * @param isFinal Whether it is a `final`.
	 * @param isStatic Whether it keeps its value from one call to the next.
	 * @param p1 The start offset of the declaration.
	 * @return The declaration.
	 */
	function parseVar(isFinal:Bool, isStatic:Bool, p1:Int):Expr {
		if (isStatic)
			hasStaticLocals = true;

		var ident = getIdent();
		var get = null, set = null;
		if (!isFinal && maybe(TPOpen)) {
			get = getIdent();
			ensure(TComma);
			set = getIdent();
			ensure(TPClose);
		}
		var tk = token();
		var t = null;
		if (tk == TDoubleDot && allowTypes) {
			t = parseType();
			tk = token();
		}
		var e = null;

		switch (tk) {
			case TOp("="): e = parseExpr(t);
			case TOp(_): unexpected(tk);
			case TComma | TSemicolon: push(tk);
			case _ if (t != null): push(tk);
			default: unexpected(tk);
		}

		return mk(EVar(ident, t, e, get, set, isFinal, isStatic), p1, (e == null) ? tokenMax : pmax(e));
	}

	/**
	 * Parses what stands behind `is`: a type, or anything that gives one, up to the next operator.
	 *
	 * @return The operand.
	 */
	function parseIsOperand():Expr {
		var e:Expr;

		if (maybe(TPOpen)) {
			e = parseExpr();
			ensure(TPClose);
		} else
			e = mk(EIdent(meet(getIdent())));

		while (true) {
			var tk = token();

			switch (tk) {
				case TDot:
					e = mkAt(EField(e, meet(getIdent()), false), pmin(e), tokenMin);
				case TPOpen:
					e = mkAfter(ECall(e, parseExprList(TPClose)), e);
				case TBkOpen:
					var index:Expr = parseExpr();
					ensure(TBkClose);
					e = mkAfter(EArray(e, index), e);
				default:
					push(tk);
					return e;
			}
		}
	}

	/**
	 * Makes a `cast` that names no type, whose value is taken for one of the type expected there, whatever it is.
	 *
	 * @param e What is cast.
	 * @param expected The type expected, if one is.
	 * @param from Where it starts.
	 * @param to Where it ends.
	 * @return The expression.
	 */
	function bareCast(e:Expr, expected:Null<CType>, from:Int, to:Int):Expr {
		var bare:Expr = mk(ECast(e, null), from, to);
		casts++;
		return expected == null ? bare : mk(ECheckType(bare, expected), from, to);
	}

	/** @return A pattern without the casts in it: they say nothing there, `case cast Array:` is `case Array:`. */
	static function uncast(e:Expr):Expr {
		return switch (e.e) {
			case ECast(inner, null): uncast(inner);
			case EBinop('=>', extractor, inner): {e: EBinop('=>', extractor, uncast(inner)), pos: e.pos};
			case _: ExprTools.map(e, uncast);
		}
	}

	/**
	 * @param e What `.code` is read from.
	 * @return The code of the character, when it is a text of one, else null.
	 */
	static function characterCode(e:Expr):Null<Int> {
		switch (ExprTools.expr(e)) {
			case EConst(CString(text, _)):
				var characters:haxe.iterators.StringIteratorUnicode = new haxe.iterators.StringIteratorUnicode(text);
				if (!characters.hasNext())
					return null;

				var code:Int = characters.next();
				return characters.hasNext() ? null : code;

			case _:
				return null;
		}
	}

	/**
	 * Parses whatever can follow an expression (field access, calls, indexing, binary operators,
	 * ternary, etc.), extending `e1` until the expression ends.
	 *
	 * @param e1 The expression parsed so far.
	 * @return The (possibly extended) expression.
	 */
	function parseExprNext(e1:Expr) {
		var tk = token();
		switch (tk) {
			case TPOpen | TBkOpen if (isClosed(e1) || isCondition(e1)):
				push(tk);
				return e1;
			case TOp("-" | "~" | "!" | "++" | "--") if (isCondition(e1)):
				push(tk);
				return e1;
			case TOp(op):
				if (op == "->") {
					var arg:Null<Argument> = argumentOf(e1);
					if (arg == null)
						unexpected(tk);

					return mkLambda([arg], parseExpr(), pmin(e1));
				}

				if (opPriority.get(op) == -1 || op == "!") {
					if (isBlock(e1)) {
						push(tk);
						return e1;
					}
					return parseExprNext(mk(EUnop(op, false, e1), pmin(e1)));
				}
				return makeBinop(op, e1, parseExpr());
			case TId("is"):
				var type = parseIsOperand();
				return parseExprNext(mk(EBinop("is", e1, type), pmin(e1), pmax(type)));
			case TId(op) if (opPriority.exists(op)):
				return parseExprNext(makeBinop(op, e1, parseExpr()));
			case TDot | TQuestionDot:
				var field = meet(getIdent());
				var code:Null<Int> = (field == 'code') ? characterCode(e1) : null;
				return parseExprNext(mkAt(code == null ? EField(e1, field, tk == TQuestionDot) : EConst(CInt(code)), pmin(e1), tokenMin));
			case TPOpen:
				return parseExprNext(mkAfter(ECall(e1, parseExprList(TPClose)), e1));
			case TBkOpen:
				var e2 = parseExpr();
				ensure(TBkClose);
				return parseExprNext(mkAfter(EArray(e1, e2), e1));
			case TQuestion:
				var e2 = parseExpr();
				ensure(TDoubleDot);
				var e3 = parseExpr();
				return mk(ETernary(e1, e2, e3), pmin(e1), pmax(e3));
			default:
				push(tk);
				return e1;
		}
	}

	/**
	 * Parses a function's parenthesized argument list (optionals, defaults, and rest).
	 *
	 * @param restAllowed Whether a trailing rest (`...`) argument is permitted.
	 * @return The parsed arguments.
	 */
	function parseFunctionArgs(restAllowed:Bool = true) {
		var args = new Array();
		var hasRest = false;
		var tk = token();
		if (tk != TPClose) {
			var done = false;
			while (!done) {
				var name = null, opt = false, rest = false;
				if (tk.match(TMeta(_, _))) {
					push(tk);
					parseMetadata();
					tk = token();
				}
				switch (tk) {
					case TQuestion:
						opt = true;
						tk = token();
					case TOp('...'):
						if (!restAllowed)
							unexpected(tk);
						rest = true;
						tk = token();
					default:
				}

				switch (tk) {
					case TId(id):
						if (hasRest)
							error(ECustom('Rest should only be used for the last function argument'), tokenMin,
								tokenMax);
						hasRest = rest;
						name = id;
					default:
						unexpected(tk);
						break;
				}

				var arg:Argument = {name: name, rest: rest, opt: opt};
				if (allowTypes) {
					if (maybe(TDoubleDot))
						arg.t = parseType();
					if (maybe(TOp("="))) {
						if (rest)
							error(ECustom('Rest argument cannot have default value'), tokenMin, tokenMax);
						leftOut(arg, parseExpr());
					}
				}

				args.push(arg);
				tk = token();

				switch (tk) {
					case TComma:
						tk = token();
					case TPClose:
						done = true;
					default:
						unexpected(tk);
				}
			}
		}
		return args;
	}

	/**
	 * Parses a function's arguments, optional return type, and body.
	 *
	 * @param allowNoBody Whether a bodyless signature (interface/extern) is permitted.
	 * @param meta The metadata in front of it, or null.
	 * @return The parsed arguments, return type, and body expression.
	 */
	function parseFunctionDecl(allowNoBody:Bool = false, ?meta:Metadata) {
		var params = parseParams();
		var outer = openParams(params);

		ensure(TPOpen);
		var args = parseFunctionArgs();
		var ret = null;
		if (allowTypes) {
			var tk = token();
			if (tk != TDoubleDot)
				push(tk);
			else
				ret = parseType();
		}

		if (allowNoBody && maybe(TSemicolon)) {
			closeParams(outer);
			return {
				args: args,
				ret: ret,
				params: params,
				asks: null,
				body: null
			};
		}

		var body = parseExpr();
		var asks:Null<Asks> = closeParams(outer, meta);
		return {
			args: args,
			ret: ret,
			params: params,
			asks: asks,
			body: body
		};
	}

	/**
	 * Type-parameter names in scope, innermost last.
	 *
	 * An annotation naming one of these is erased where it is written, which is what makes a type
	 * parameter accept anything. Doing it here rather than at runtime is what gets the scoping right
	 * for free: a method's `<T>` shadows a class called `T` exactly as far as the method's own text,
	 * which is Haxe's rule, and a check made later would have to be told where the text began and
	 * ended.
	 *
	 * The list also has to be a list rather than a set, because two nested declarations may name the
	 * same parameter and leaving the inner one's scope must not end the outer one's.
	 */
	var openTypeParams:Array<String> = [];

	/** What each of them is constrained to, or null, see `bounds`. */
	var openBounds:Array<Null<CType>> = [];

	/** Whether each of them is named where only a running script can answer, see `FunctionDecl.asks`. */
	var openAsked:Array<Bool> = [];

	/** What each of the type parameters read last is constrained to, or null. */
	var bounds:Array<Null<CType>> = [];

	/**
	 * Brings a declaration's type parameters into scope.
	 *
	 * @param params The names it declared.
	 * @return How deep the scope was before, to be handed back to `closeParams`.
	 */
	function openParams(params:Array<String>):Int {
		var was:Int = openTypeParams.length;

		for (i => p in params) {
			openTypeParams.push(p);
			openBounds.push(bounds[i]);
			openAsked.push(false);
		}
		bounds = [];

		return was;
	}

	/**
	 * Takes them out again.
	 *
	 * @param was What `openParams` answered.
	 * @param meta The metadata of what declares them, or null.
	 * @return What that has to know of them while it runs.
	 */
	function closeParams(was:Int, ?meta:Metadata):Null<Asks> {
		var bounds:Array<Null<CType>> = openBounds.slice(was);
		var isNamed:Bool = openAsked.indexOf(true, was) >= 0;
		openTypeParams.resize(was);
		openBounds.resize(was);
		openAsked.resize(was);
		return isNamed || bounds.length > 0 && meta != null && Lambda.exists(meta, entry -> entry.name == ':generic') ? {isNamed: isNamed, bounds: bounds} : null;
	}

	/**
	 * @param name A bare type name.
	 * @param params What is written behind it, or null.
	 * @return The type a type parameter of that name is written as, or null when none in scope has the name.
	 */
	function typeParam(name:String, ?params:Array<CType>):Null<CType> {
		if (!isTypeParam(name))
			return null;

		var bound:Null<CType> = openBounds[openTypeParams.lastIndexOf(name)];
		return CTPath(['Dynamic'], [CTNamed(name, bound ?? CTPath(['Dynamic'], params))]);
	}

	/** @return Whether a bare type name is a type parameter of something being parsed. */
	function isTypeParam(name:String):Bool {
		var i:Int = openTypeParams.length;

		while (i-- > 0) {
			if (openTypeParams[i] == name)
				return true;
		}

		return false;
	}

	/**
	 * Parses a dotted type/module path.
	 *
	 * @return The path segments.
	 */
	function parsePath() {
		var path = [getIdent()];
		while (true) {
			var t = token();
			if (t != TDot) {
				push(t);
				break;
			}
			path.push(getIdent());
		}
		return path;
	}

	/**
	 * Parses a type annotation (paths with parameters, function types, anonymous structures,
	 * parentheses, and optionals).
	 *
	 * @return The parsed type.
	 */
	function parseType():CType {
		var t = token();
		switch (t) {
			case TId(v):
				push(t);
				var path = parsePath();
				var params = parseTypeArgs();

				/**
				 * A type parameter is written out as `Dynamic` here rather than left to be resolved.
				 * No value is checked against a constraint in this library, so a parameter accepts anything,
				 * and an annotation naming one that survived to runtime was a name to look up: it
				 * found nothing, or worse, it found a real type that happened to share the letter and
				 * then rejected every value that was not one. Its name stays as an argument of the
				 * `Dynamic`, which tells two parameters of the same type from two of any, and so does
				 * its constraint, which may be an abstract with methods of its own.
				 */
				return parseTypeNext((path.length == 1 ? typeParam(path[0], params) : null) ?? CTPath(path, params));
			case TQuestion:
				return switch (parseType()) {
					case CTFun(args, ret): CTFun([CTOpt(args[0])].concat(args.slice(1)), ret);
					case other: CTOpt(other);
				}
			case TPOpen:
				var args:Array<CType> = parseArgumentTypes();

				if (args.length == 1 && !args[0].match(CTNamed(_, _)))
					return parseTypeNext(CTParent(args[0]));

				ensureToken(TOp("->"));
				return CTFun(args, parseType());
			case TBrOpen:
				return parseTypeNext(parseAnonymous());
			default:
				return unexpected(t);
		}
	}

	/**
	 * Parses the arguments of a function type, the opening bracket already read: `Int, ?String, name:Bool, ...rest:Int`.
	 *
	 * @return Their types, with the names of those that have one.
	 */
	function parseArgumentTypes():Array<CType> {
		var args:Array<CType> = [];
		if (maybe(TPClose))
			return args;

		do {
			var opt:Bool = maybe(TQuestion);
			var rest:Bool = maybe(TOp("..."));
			var first = token();
			var name:Null<String> = switch (first) {
				case TId(id) if (maybe(TDoubleDot)): id;
				case _:
					push(first);
					null;
			}

			var t:CType = parseType();
			if (rest)
				t = CTPath(["haxe", "Rest"], [t]);
			if (opt)
				t = CTOpt(t);
			args.push(name == null ? t : CTNamed(name, t));

			if (maybe(TOp("="))) {
				var value:Expr = parseExpr();
				error(ECustom('Default values not allowed in function types'), pmin(value), pmax(value));
			}
		} while (maybe(TComma));

		ensure(TPClose);
		return args;
	}

	/**
	 * Parses a structure type, its opening brace already read, in either of the ways to write one:
	 * `{a:Int, ?b:Int}` or `{var a:Int; function f():Void;}`.
	 *
	 * @return The structure, together with those it extends.
	 */
	function parseAnonymous():CType {
		var extended:Array<CType> = [];
		var fields:Array<{name:String, t:CType, ?meta:Metadata}> = [];
		var meta:Metadata = null;

		function mark(name:String, params:Array<Expr>):Void {
			if (meta == null)
				meta = [];
			meta.push({name: name, params: params});
		}

		function add(name:String, t:CType):Void {
			fields.push({name: name, t: t, meta: meta});
			Site.note(t);
			meta = null;
		}

		while (true) {
			var t = token();
			switch (t) {
				case TBrClose:
					break;
				case TOp(">"):
					extended.push(parseType());
					maybe(TComma);
				case TQuestion:
					mark(":optional", []);
				case TMeta(name, _):
					mark(name, parseMetaArgs());
				case TId("public"), TId("private"):
				case TId(kind) if (kind == "var" || kind == "final"):
					if (maybe(TQuestion))
						mark(":optional", []);
					if (kind == "final")
						mark(":final", []);

					var name:String = getIdent();

					if (maybe(TPOpen)) {
						getIdent();
						ensure(TComma);
						getIdent();
						ensure(TPClose);
					}

					ensure(TDoubleDot);
					var t:CType = parseType();
					add(name, t);
					endField(t);
				case TId("function"):
					var name:String = getIdent();
					var outer:Int = openParams(parseParams());

					ensure(TPOpen);
					var args:Array<CType> = argumentTypes(parseFunctionArgs());
					var ret:CType = maybe(TDoubleDot) ? parseType() : CTPath(["Void"]);
					add(name, CTFun(args, ret));

					closeParams(outer);
					endField(ret);
				case TId(name):
					ensure(TDoubleDot);
					add(name, parseType());

					t = token();
					switch (t) {
						case TComma:
						case TBrClose: break;
						default: unexpected(t);
					}
				default:
					unexpected(t);
					break;
			}
		}

		return extended.length == 0 ? CTAnon(fields) : CTIntersect(extended.concat([CTAnon(fields)]));
	}

	/**
	 * @param args The arguments of a function type.
	 * @return Their types, with their names.
	 */
	function argumentTypes(args:Array<Argument>):Array<CType> {
		return [
			for (arg in args) {
				if (arg.value != null)
					error(ECustom('Default values not allowed in function types'), arg.value.pos.pmin,
						arg.value.pos.pmax);

				var t:CType = arg.t ?? CTPath(["Dynamic"]);
				CTNamed(arg.name, arg.opt ? CTOpt(t) : t);
			}
		];
	}

	/**
	 * Resolves `new Map<K, V>()` to the concrete map class its key type selects.
	 *
	 * @param path The constructed type path.
	 * @param targs Its written type arguments, or null when it had none.
	 * @return The class to construct.
	 */
	function mapClassFor(path:String, targs:Array<CType>):String {
		if (targs == null || targs.length == 0 || (path != "Map" && path != "haxe.ds.Map"))
			return path;

		return switch (targs[0]) {
			case CTPath(["String"], _): "haxe.ds.StringMap";
			case CTPath(["Int"], _): "haxe.ds.IntMap";
			default: path;
		}
	}

	/**
	 * Parses the `<...>` argument list that may follow a type path, or returns null when the next
	 * token does not open one.
	 *
	 * The closing `>` of a nested list arrives glued to its parent's as a single `>>` operator token,
	 * so the tail is pushed back for the enclosing list to consume.
	 *
	 * @return The type arguments, or null when there were none.
	 */
	function parseTypeArgs():Array<CType> {
		var t = token();

		switch (t) {
			case TOp(op) if (op == "<"):
			default:
				push(t);
				return null;
		}

		var params:Array<CType> = [];
		while (true) {
			switch (token(false)) {
				case TConst(c):
					params.push(CTExpr(mk(EConst(c))));
				case TOp("-"):
					var start:Int = tokenMin;
					switch (token()) {
						case TConst(c): params.push(CTExpr(makeUnop("-", mk(EConst(c)), start)));
						case tk: unexpected(tk);
					}
				case TBkOpen:
					var start:Int = tokenMin;
					params.push(CTExpr(mk(EArrayDecl(parseExprList(TBkClose)), start, tokenMax)));
				case tk:
					push(tk);
					params.push(parseType());
			}
			t = token();
			switch (t) {
				case TComma:
					continue;
				case TOp(op):
					if (op == ">")
						break;
					if (op.charCodeAt(0) == ">".code) {
						tokens.unshift({t: TOp(op.substr(1)), min: tokenMax - op.length - 1, max: tokenMax});
						break;
					}
				default:
			}
			unexpected(t);
			break;
		}

		return params;
	}

	/**
	 * Parses whatever can follow a type: the `->` that turns it into a function type, or `&` and another.
	 *
	 * @param t The type parsed so far.
	 * @return The (possibly extended) type.
	 */
	function parseTypeNext(t:CType) {
		var tk = token();
		switch (tk) {
			case TOp("->"):
			case TOp("&"):
				return switch (parseType()) {
					case CTIntersect(types): CTIntersect([t].concat(types));
					case other: CTIntersect([t, other]);
				}
			default:
				push(tk);
				return t;
		}
		var t2 = parseType();
		switch (t2) {
			case CTFun(args, _):
				args.unshift(t);
				return t2;
			default:
				return CTFun([t], t2);
		}
	}

	/**
	 * Parses a comma-separated list of expressions terminated by a given closing token.
	 *
	 * @param etk The token that closes the list.
	 * @return The parsed expressions.
	 */
	function parseExprList(etk) {
		var args = new Array();
		var tk = token();
		if (tk == etk)
			return args;
		push(tk);
		while (true) {
			if (maybe(TOp("..."))) {
				var start:Int = tokenMin;
				args.push(makeUnop("...", parseExpr(), start));
			} else
				args.push(parseExpr());

			tk = token();
			switch (tk) {
				case TComma:
				default:
					if (tk == etk)
						break;
					unexpected(tk);
					break;
			}
		}
		return args;
	}

	/**
	 * Parses a whole module (a sequence of top-level declarations).
	 *
	 * @param content The source text.
	 * @param origin The source origin for error positions.
	 * @param position The starting byte offset.
	 * @param pack The package to parse into.
	 * @param importModule Whether this is an `import.hx` prelude (restricted to imports/usings).
	 * @return The parsed declarations.
	 */
	public function parseModule(content:String, ?origin:String = "hscript", position:Int = 0, ?pack:Array<String>,
			importModule:Bool = false) {
		this.pack = pack;
		input = content;
		initParser(origin, position);
		allowTypes = true;
		allowMetadata = true;

		var decls = [];
		while (true) {
			var tk = token();
			if (tk == TEof)
				break;
			push(tk);
			decls.push(parseModuleDecl(decls, importModule));
		}
		decls = Overloads.ofModule(decls);

		// An empty module declares nothing to place, so it cannot be in the wrong package. Hosts that
		// want parse errors reported have to build the module before its error handlers exist, which
		// means building it empty and parsing after, and that was raising here every time.
		if (!importModule && decls.length > 0) {
			pack ??= [];
			var fullPack = pack.join('.');
			var thisPack = (switch (decls[0]?.d) {
				case DPackage(path): path;
				default: [];
			}).join('.');
			if (thisPack != fullPack) {
				throw new haxe.Exception('"package${thisPack.length > 0 ? ' ' : ''}$thisPack;" in $origin should be "package${fullPack.length > 0 ? ' ' : ''}$fullPack;"');
			}
		}

		return decls;
	}

	/**
	 * Parses a run of `@name`/`@:name(args)` metadata.
	 *
	 * @return The parsed metadata entries.
	 */
	function parseMetadata():Metadata {
		var meta = [];
		while (true) {
			var tk = token();
			switch (tk) {
				case TMeta(name, _):
					meta.push({name: name, params: parseMetaArgs()});
				default:
					push(tk);
					break;
			}
		}
		return meta;
	}

	/**
	 * Parses a `<...>` type-parameter list. What the parameters are constrained to, which may name one in front of them,
	 * stays in `bounds` for `openParams`.
	 *
	 * @return The type-parameter names.
	 */
	function parseParams():Array<String> {
		var params:Array<String> = [];
		var found:Array<Null<CType>> = [];
		bounds = found;
		if (!maybe(TOp("<")))
			return params;

		var outer:Int = openTypeParams.length;

		while (true) {
			parseMetadata();
			var name = getIdent();
			if (!name.isTypeIdentifier())
				error(ECustom('Type parameter name should start with an uppercase letter'), tokenMin, tokenMax);
			params.push(name);
			openTypeParams.push(name);
			openBounds.push(null);

			if (maybe(TDoubleDot)) {
				/** Several constraints stand in brackets, which is also how a function type begins. */
				if (maybe(TPOpen)) {
					var types:Array<CType> = parseArgumentTypes();
					if (maybe(TOp("->")) || maybe(TOp("&")))
						parseType();
					else
						found[params.length - 1] = types.length == 1 ? types[0] : CTIntersect(types);
				} else {
					found[params.length - 1] = parseType();
				}
			}

			if (maybe(TOp("=")))
				parseType();
			openBounds[openBounds.length - 1] = found[params.length - 1];

			var t = token();
			switch (t) {
				case TComma:
					continue;
				case TOp(op):
					if (op == ">")
						break;
					if (op.charCodeAt(0) == ">".code) {
						tokens.unshift({t: TOp(op.substr(1)), min: tokenMax - op.length - 1, max: tokenMax});
						break;
					}
				default:
			}
			unexpected(t);
			break;
		}

		closeParams(outer);
		bounds = found;
		return params;
	}

	/**
	 * Parses an `abstract` (or `enum abstract`) declaration.
	 *
	 * @param name The abstract's name.
	 * @param meta Metadata already parsed for it.
	 * @param params Its type-parameter names.
	 * @param isEnum Whether it is an `enum abstract`.
	 * @param isPrivate Whether it is `private`.
	 * @return The resulting declaration.
	 */
	function parseAbstractDecl(name:String, meta:Metadata, params:Array<String>, isEnum:Bool,
			isPrivate:Bool):ModuleDecl {
		var underlying:Null<CType> = null;
		if (maybe(TPOpen)) {
			underlying = parseType();
			ensure(TPClose);
		}

		var from:Array<CType> = [];
		var to:Array<CType> = [];
		while (true) {
			var t = token();
			switch (t) {
				case TId("from"):
					from.push(parseType());
				case TId("to"):
					to.push(parseType());
				default:
					push(t);
					break;
			}
		}

		var fields = [];
		ensure(TBrOpen);
		while (!maybe(TBrClose))
			fields.push(parseField(true));
		liftStaticLocals(fields);

		return mkd(DAbstract({
			name: name,
			meta: meta,
			params: params,
			extend: null,
			implement: [],
			fields: fields,
			isPrivate: isPrivate,
			isExtern: false,
			underlying: underlying,
			from: from,
			to: to,
			isEnum: isEnum,
		}), tokenMin, tokenMax);
	}

	/**
	 * Makes fields of the static locals of a class that was just parsed.
	 *
	 * @param fields The fields of the class.
	 */
	function liftStaticLocals(fields:Array<FieldDecl>):Void {
		if (!hasStaticLocals)
			return;

		hasStaticLocals = false;
		StaticLocals.lift(fields);
	}

	/**
	 * Looks one token ahead without consuming it.
	 *
	 * @param id The identifier to test for.
	 * @return True if the next token is that identifier.
	 */
	function peekIdent(id:String):Bool {
		var t = token();
		push(t);
		return t.match(TId(_ == id => true));
	}

	/**
	 * Parses one top-level declaration: `package`, `import`, `using`, `class`, `interface`, `enum`,
	 * `typedef`, `abstract`, or a module-level field.
	 *
	 * @param decls The declarations parsed so far (some forms append to this directly).
	 * @param importModule Whether only imports/usings are allowed (an `import.hx` prelude).
	 * @return The parsed declaration.
	 */
	function parseModuleDecl(?decls:Array<ModuleDecl>, importModule:Bool = false):ModuleDecl {
		var meta = parseMetadata();
		var ident = getIdent();
		var isPrivate = false,
			isExtern = false,
			isFinal = false,
			isAbstract = false;
		while (true) {
			switch (ident) {
				case "private":
					isPrivate = true;
				case "extern":
					isExtern = true;
				case "final" | "abstract":
					var peek = token();
					push(peek);
					if (!peek.match(TId("class" | "private" | "extern" | "final" | "abstract")))
						break;

					if (ident == "final")
						isFinal = true;
					else
						isAbstract = true;
				default:
					break;
			}
			ident = getIdent();
		}
		if (ident != 'package' && ident != 'import' && ident != 'using')
			decl = true;

		return switch (ident) {
			case "using":
				if (decl)
					error(ECustom('import and using may not appear after a declaration'), tokenMin, tokenMax);

				var path:Array<String> = [getIdent()];

				while (true) {
					var t = token();
					if (t != TDot) {
						push(t);
						break;
					}

					t = token();
					switch (t) {
						case TId(id):
							path.push(id);
						default:
							unexpected(t);
					}
				}

				ensure(TSemicolon);

				return mkd(DUsing(path), tokenMin, tokenMax);
			case "package":
				if (decls != null && decls.length > 0)
					error(EUnexpected(ident), tokenMin, tokenMax);

				var noPath = maybe(TSemicolon);
				var path = (noPath ? [] : parsePath());
				if (!noPath)
					ensure(TSemicolon);

				return mkd(DPackage(path), tokenMin, tokenMax);
			case "import":
				if (decl)
					error(ECustom('import and using may not appear after a declaration'), tokenMin, tokenMax);

				var path:Array<String> = [getIdent()];
				var mode:ImportMode = INormal;
				var tid:String = null;

				if (path[0].isTypeIdentifier())
					tid = path[0];

				while (true) {
					var t = token();
					if (t != TDot) {
						push(t);
						break;
					}

					t = token();
					switch (t) {
						case TId(id):
							if (mode == IAll)
								unexpected(t);

							if (tid != null || id.isTypeIdentifier())
								tid = id;

							path.push(id);
						case TOp("*"):
							mode = IAll;
						default:
							unexpected(t);
					}
				}

				if (mode != IAll && (maybe(TId('as')) || maybe(TId('in')))) {
					if (tid == null)
						error(ECustom('Module name must start with an uppercase letter'), tokenMin, tokenMax);

					var t = token();
					switch (t) {
						case TId(id):
							if (!id.isTypeIdentifier() && tid.isTypeIdentifier())
								error(ECustom('Type aliases must start with an uppercase letter'), tokenMin, tokenMax);

							mode = IAsName(id);
						default:
							unexpected(t);
					}
				}

				ensure(TSemicolon);

				return mkd(DImport(path, mode), tokenMin, tokenMax);
			case "class":
				if (importModule)
					error(EImportHx, tokenMin, tokenMax);

				var name = getIdent();
				if (!name.isTypeIdentifier())
					error(ECustom('Type name should start with an uppercase letter'), tokenMin, tokenMax);

				var params = parseParams();
				var outerParams = openParams(params);
				var extend = null;
				var implement = [];

				while (true) {
					var t = token();
					switch (t) {
						case TId("extends"):
							extend = parseType();
						case TId("implements"):
							implement.push(parseType());
						default:
							push(t);
							break;
					}
				}

				var fields = [];
				ensure(TBrOpen);
				while (!maybe(TBrClose))
					fields.push(parseField(isExtern));
				liftStaticLocals(fields);
				fields = Overloads.ofClass(fields);

				var asks:Null<Asks> = closeParams(outerParams, meta);

				return mkd(DClass({
					name: name,
					meta: meta,
					params: params,
					extend: extend,
					implement: implement,
					fields: fields,
					isPrivate: isPrivate,
					isExtern: isExtern,
					isFinal: isFinal,
					isAbstract: isAbstract,
					asks: asks,
				}), tokenMin, tokenMax);
			case "interface":
				if (importModule)
					error(EImportHx, tokenMin, tokenMax);

				var name = getIdent();
				if (!name.isTypeIdentifier())
					error(ECustom('Type name should start with an uppercase letter'), tokenMin, tokenMax);

				var params = parseParams();
				var outerParams = openParams(params);
				var implement = [];

				while (true) {
					var t = token();
					switch (t) {
						case TId("extends"), TId("implements"):
							implement.push(parseType());
						default:
							push(t);
							break;
					}
				}

				var fields = [];
				ensure(TBrOpen);
				while (!maybe(TBrClose))
					fields.push(parseField(true));

				closeParams(outerParams);

				return mkd(DInterface({
					name: name,
					meta: meta,
					params: params,
					extend: null,
					implement: implement,
					fields: fields,
					isPrivate: isPrivate,
					isExtern: isExtern,
				}), tokenMin, tokenMax);
			case "enum":
				if (importModule)
					error(EImportHx, tokenMin, tokenMax);

				var enumPeek = token();
				if (enumPeek.match(TId("abstract"))) {
					var aName = getIdent();
					if (!aName.isTypeIdentifier())
						error(ECustom('Type name should start with an uppercase letter'), tokenMin, tokenMax);

					var aParams = parseParams();
					var outerParams = openParams(aParams);
					var decl = parseAbstractDecl(aName, meta, aParams, true, isPrivate);
					closeParams(outerParams);
					return decl;
				}
				push(enumPeek);

				var name = getIdent();
				if (!name.isTypeIdentifier())
					error(ECustom('Type name should start with an uppercase letter'), tokenMin, tokenMax);

				var params = parseParams();
				var outerParams = openParams(params);
				var names:Array<String> = [];
				var constructs:Map<String, EnumFieldDecl> = [];

				ensure(TBrOpen);
				while (!maybe(TBrClose)) {
					var field:EnumFieldDecl = parseEnumField();
					constructs.set(field.name, field);

					names.push(field.name);
				}

				closeParams(outerParams);

				return mkd(DEnum({
					name: name,
					meta: meta,
					params: params,
					isPrivate: isPrivate,
					constructs: constructs,
					names: names
				}), tokenMin, tokenMax);
			case "abstract":
				if (importModule)
					error(EImportHx, tokenMin, tokenMax);

				var name = getIdent();
				if (!name.isTypeIdentifier())
					error(ECustom('Type name should start with an uppercase letter'), tokenMin, tokenMax);

				var params = parseParams();
				var outerParams = openParams(params);
				var isEnumAbstract = false;
				for (m in meta)
					if (m.name == ':enum')
						isEnumAbstract = true;
				var decl = parseAbstractDecl(name, meta, params, isEnumAbstract, isPrivate);
				closeParams(outerParams);
				return decl;
			case "typedef":
				if (importModule)
					error(EImportHx, tokenMin, tokenMax);

				var name = getIdent();
				if (!name.isTypeIdentifier())
					error(ECustom('Type name should start with an uppercase letter'), tokenMin, tokenMax);

				var params = parseParams();
				var outerParams = openParams(params);

				ensureToken(TOp("="));

				var t = parseType();
				closeParams(outerParams);

				maybe(TSemicolon);

				return mkd(DTypedef({
					name: name,
					meta: meta,
					params: params,
					isPrivate: isPrivate,
					t: t,
				}), tokenMin, tokenMax);
			case "var", "final", "function", "inline", "dynamic", "macro", "overload":
				push(TId(ident));

				var f = parseField(isExtern);
				isPrivate = isPrivate || f.access.contains(APrivate);

				if (hasStaticLocals && decls != null) {
					hasStaticLocals = false;

					var names:Array<String> = [];
					var first:Int = decls.length;
					for (i => d in decls) {
						switch (d.d) {
							case DField(other):
								names.push(other.name);
								if (i < first)
									first = i;
							case _:
						}
					}

					for (made in StaticLocals.liftBeside(f.name, f.kind, names))
						decls.insert(first, mkd(DField({
							name: made.name,
							meta: made.meta,
							kind: made.kind,
							params: null,
							isPrivate: true,
						}), tokenMin, tokenMax));
				}

				return mkd(DField({
					name: f.name,
					meta: meta.concat(f.meta),
					kind: f.kind,
					params: null,
					isPrivate: isPrivate,
				}), tokenMin, tokenMax);
			default:
				unexpected(TId(ident));
		}
		return null;
	}

	/**
	 * Parses one enum constructor, with its optional argument list.
	 *
	 * @return The parsed constructor.
	 */
	function parseEnumField():EnumFieldDecl {
		var arguments:Array<Argument> = null;
		var meta = parseMetadata();
		var id = getIdent();
		var outer:Int = openParams(parseParams());

		if (maybe(TPOpen))
			arguments = parseFunctionArgs(false);

		if (maybe(TDoubleDot))
			parseType();

		closeParams(outer);
		ensure(TSemicolon);

		return {
			name: id,
			meta: meta,
			arguments: arguments
		};
	}

	/**
	 * Parses one class/interface field: its metadata, access modifiers, and either a variable/property
	 * or a function.
	 *
	 * @param allowNoBody Whether a bodyless member (interface/extern) is permitted.
	 * @return The parsed field.
	 */
	function parseField(allowNoBody:Bool = false):FieldDecl {
		var meta = parseMetadata();
		var access = [];
		while (true) {
			var id = getIdent();
			switch (id) {
				case "override":
					access.push(AOverride);
				case "dynamic":
					access.push(ADynamic);
				case "public":
					access.push(APublic);
				case "private":
					access.push(APrivate);
				case "inline":
					access.push(AInline);
				case "static":
					access.push(AStatic);
				case "macro":
					access.push(AMacro);
				case "extern":
					access.push(AExtern);
				case "abstract":
					var peek = token();
					push(peek);
					if (!peek.match(TId("function" | "public" | "private" | "override" | "extern" | "overload" | "dynamic")))
						unexpected(TId("abstract"));
					access.push(AAbstract);
				case "overload":
					meta.push({name: Overloads.MARK, params: []});
				case "function":
					var name = getIdent();
					var inf = parseFunctionDecl(allowNoBody || access.contains(AAbstract) || access.contains(AExtern), meta);
					maybe(TSemicolon);
					return {
						name: name,
						meta: meta,
						access: access,
						kind: KFunction({
							args: inf.args,
							expr: inf.body,
							ret: inf.ret,
							params: inf.params,
							asks: inf.asks
						}),
					};
				case "var", "final":
					if (id == 'final') {
						var peek = token();
						push(peek);
						if (peek.match(TId("function" | "public" | "private" | "static" | "inline" | "override" | "dynamic" | "extern" | "overload" | "macro")))
							continue;
					}
					var name = getIdent();
					var get = null, set = null;
					if (id != 'final' && maybe(TPOpen)) {
						get = getIdent();
						ensure(TComma);
						set = getIdent();
						ensure(TPClose);
					}
					var type = maybe(TDoubleDot) ? parseType() : null;
					var expr = maybe(TOp("=")) ? parseExpr() : null;

					if (expr != null) {
						if (isBlock(expr))
							maybe(TSemicolon);
						else
							ensure(TSemicolon);
					} else
						endField(type);

					return {
						name: name,
						meta: meta,
						access: access,
						kind: KVar({
							get: get,
							set: set,
							type: type,
							expr: expr,
							isFinal: (id == 'final')
						}),
					};
				default:
					unexpected(TId(id));
					break;
			}
		}
		return null;
	}

	/** Creates a parser with the default grammar flags. */
	public function new() {
		super();
	}

	/**
	 * Resets scanner and grammar state for a fresh parse.
	 *
	 * @param origin The source origin, used for error positions.
	 * @param pos The starting byte offset.
	 */
	function initParser(origin, pos) {
		initLexer(origin, pos);
		decl = false;
		fid = uid = 0;
	}

	/**
	 * Parses the condition of a `#if` / `#elseif` as a full expression, so comparisons against
	 * compilation defines work rather than only bare flags.
	 *
	 * @return The condition expression.
	 */
	override function preproExpr():Expr {
		var was:Bool = decl;
		var e:Expr = parseExpr();

		// A condition is no declaration: an `import` may still follow it.
		decl = was;
		return e;
	}
}
