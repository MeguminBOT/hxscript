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

/** A recursive-descent parser/lexer that turns script source into `Expr`/`ModuleDecl` trees. */
class Lexer {
	/**
	 * The token of the assignment that writes only where null is, put together at runtime: written out, a C or C++
	 * compiler that knows trigraphs reads it as `#`.
	 */
	public static final NULL_ASSIGN:String = '??' + String.fromCharCode('='.code);

	/** Operator precedence, keyed by operator (lower binds looser). */
	public var opPriority:Map<String, Int>;

	/** Which operators are right-associative. */
	public var opRightAssoc:Map<String, Bool>;

	/** Whether to accept JSON-style syntax. */
	public var allowJSON:Bool;

	/** Whether to accept type declarations. */
	public var allowTypes:Bool;

	/** Whether to accept Haxe metadata. */
	public var allowMetadata:Bool;

	/** The 1-based line being read. */
	public var line(get, never):Int;

	/** Characters that may appear in operators. */
	public var opChars:String;

	/** Characters that may appear in identifiers. */
	public var identChars:String;

	/** Preprocessor values used to evaluate `#if`/`#else`. */
	public var preprocessorValues:Map<String, Dynamic> = new Map();

	/** Whether to recover from parse errors (e.g. for completion over incomplete code) rather than throw. */
	public var resumeErrors:Bool;

	/** The source origin (for error positions). */
	var origin:String;

	/** The source text. */
	var input:String;

	/** The current read offset into `input`. */
	var readPos:Int;

	/** Base offset added to positions. */
	var offset:Int;

	/** The absolute current position (`readPos + offset`). */
	var currentPos(get, never):Int;

	/** Where in `input` each line begins. */
	var lineStarts:Array<Int>;

	/** The line `lineAt` answered last, counted from 0. Positions are asked for near one another. */
	var lineFound:Int;

	/** The most recently read character code. */
	var char:Int;

	/** Lookup of which character codes are operator characters. */
	var ops:Array<Bool>;

	/** Lookup of which character codes are identifier characters. */
	var idents:Array<Bool>;

	/** Start offset of the current token. */
	var tokenMin:Int;

	/** End offset of the current token. */
	var tokenMax:Int;

	/** Start offset of the previous token. */
	var oldTokenMin:Int;

	/** End offset of the previous token. */
	var oldTokenMax:Int;

	/**
	 * Pushed-back tokens, innermost LAST.
	 */
	var tokens:Array<TokenEntry>;

	#if hl
	/** The texts written in the source so far. */
	var texts(default, never):Map<String, String> = [];
	#end

	/** @return The absolute current read position. */
	inline function get_currentPos()
		return readPos + offset;

	function get_line():Int {
		return lineStarts == null ? 1 : lineAt(currentPos);
	}

	/**
	 * Notes where the lines of the source begin.
	 */
	function countLines():Void {
		lineStarts = [0];
		lineFound = 0;

		var at:Int = input.indexOf('\n');
		while (at >= 0) {
			lineStarts.push(at + 1);
			at = input.indexOf('\n', at + 1);
		}
	}

	/**
	 * @param at An absolute position.
	 * @return The 1-based line it is on.
	 */
	function lineAt(at:Int):Int {
		var pos:Int = at - offset;
		var found:Int = lineFound;

		while (found > 0 && lineStarts[found] > pos)
			found--;
		while (found + 1 < lineStarts.length && lineStarts[found + 1] <= pos)
			found++;

		lineFound = found;
		return found + 1;
	}

	/**
	 * Raises a parse error (unless in resume-errors mode).
	 *
	 * @param err The error kind.
	 * @param pmin Start offset of the offending span.
	 * @param pmax End offset of the offending span.
	 */
	public inline function error(err, pmin, pmax) {
		if (!resumeErrors)
			throw new ParserException(err, pmin, pmax, origin, lineAt(pmin));
	}

	/**
	 * Raises an invalid-character error at the current position.
	 *
	 * @param c The offending character code.
	 */
	public function invalidChar(c) {
		error(EInvalidChar(c), currentPos - 1, currentPos - 1);
	}

	/**
	 * Raises an "unexpected token" error.
	 *
	 * @param tk The unexpected token.
	 * @return Never returns; typed `Dynamic` to stand in an expression.
	 */
	function unexpected(tk):Dynamic {
		error(EUnexpected(tokenString(tk)), tokenMin, tokenMax);
		return null;
	}

	/**
	 * Pushes a token back for re-reading (one-token lookahead).
	 *
	 * @param tk The token to push back.
	 */
	inline function push(tk) {
		tokens.push({t: tk, min: tokenMin, max: tokenMax});
		tokenMin = oldTokenMin;
		tokenMax = oldTokenMax;
	}

	/**
	 * Consumes the next token, erroring unless it equals `tk`.
	 *
	 * @param tk The expected token.
	 */
	inline function ensure(tk) {
		var t = token();
		if (t != tk)
			unexpected(t);
	}

	/**
	 * Consumes the next token, erroring unless it structurally equals `tk`.
	 *
	 * @param tk The expected token.
	 */
	inline function ensureToken(tk) {
		var t = token();
		if (!Type.enumEq(t, tk))
			unexpected(t);
	}

	/**
	 * Consumes the next token only if it matches `tk`.
	 *
	 * @param tk The token to look for.
	 * @return True if it was consumed, false (and pushed back) otherwise.
	 */
	function maybe(tk) {
		var t = token();
		if (t == tk || Type.enumEq(t, tk))
			return true;
		push(t);
		return false;
	}

	/**
	 * Consumes and returns an identifier, erroring on anything else.
	 *
	 * @return The identifier text.
	 */
	function getIdent() {
		var tk = token();
		switch (tk) {
			case TId(id):
				return id;
			default:
				unexpected(tk);
				return null;
		}
	}

	/**
	 * @param e An expression.
	 * @return Its definition.
	 */
	inline function expr(e:Expr) {
		return e.e;
	}

	/**
	 * @param e An expression.
	 * @return Its start offset.
	 */
	inline function pmin(e:Expr) {
		return e.pos.pmin;
	}

	/**
	 * @param e An expression.
	 * @return Its end offset.
	 */
	inline function pmax(e:Expr) {
		return e.pos.pmax;
	}

	/**
	 * Wraps an expression definition with a position.
	 *
	 * @param e The expression definition.
	 * @param pmin Optional start offset (defaults to the current token's).
	 * @param pmax Optional end offset (defaults to the current token's).
	 * @return The positioned expression.
	 */
	inline function mk(e, ?pmin:Int, ?pmax:Int):Expr {
		return {e: e, pos: getPos(pmin, pmax)};
	}

	/**
	 * Wraps what is done with an earlier expression, such as a call of it. Its line and column are those of
	 * `at` and not of where the expression starts, which in a chain over several lines is another line.
	 *
	 * @param e The expression definition.
	 * @param pmin Start offset of the earlier expression.
	 * @param at The position a failure of this is reported at.
	 * @return The positioned expression.
	 */
	function mkAt(e, pmin:Int, at:Int):Expr {
		var line:Int = lineAt(at);

		return {
			e: e,
			pos: {
				pmin: pmin,
				pmax: tokenMax,
				origin: origin,
				line: line,
				column: at - offset - lineStarts[line - 1] + 1
			}
		};
	}

	/**
	 * Wraps a call of an expression, or an access to an element of it, with that expression's line and column.
	 *
	 * @param e The expression definition.
	 * @param of The expression it is done with.
	 * @return The positioned expression.
	 */
	function mkAfter(e, of:Expr):Expr {
		return {
			e: e,
			pos: {
				pmin: of.pos.pmin,
				pmax: tokenMax,
				origin: origin,
				line: of.pos.line,
				column: of.pos.column
			}
		};
	}

	/**
	 * Wraps a declaration definition with a position.
	 *
	 * @param d The declaration definition.
	 * @param pmin Optional start offset.
	 * @param pmax Optional end offset.
	 * @return The positioned declaration.
	 */
	inline function mkd(d, ?pmin:Int, ?pmax:Int):ModuleDecl {
		return {d: d, pos: getPos(pmin, pmax)};
	}

	/**
	 * Builds a position from offsets, with the line and column it starts at.
	 *
	 * @param pmin Start offset, or -1 for the current token's.
	 * @param pmax End offset, or -1 for the current token's.
	 * @return The position.
	 */
	function getPos(pmin:Int = -1, pmax:Int = -1):Position {
		if (pmin < 0)
			pmin = tokenMin;
		if (pmax < 0)
			pmax = tokenMax;

		var line:Int = lineAt(pmin);

		return {
			pmin: pmin,
			pmax: pmax,
			origin: origin,
			line: line,
			column: pmin - offset - lineStarts[line - 1] + 1
		};
	}

	/** @return The next character code from the input, advancing the read position. */
	inline function readChar() {
		return StringTools.fastCodeAt(input, readPos++);
	}

	/**
	 * @param ahead How many characters to look past the next one.
	 * @return A character code without reading it.
	 */
	inline function peekChar(ahead:Int = 0):Int {
		var at:Int = readPos + ahead;
		return at < input.length ? StringTools.fastCodeAt(input, at) : -1;
	}

	/** @return Whether a character is a decimal digit. */
	static inline function isDigit(c:Int):Bool {
		return c >= '0'.code && c <= '9'.code;
	}

	/** @return Whether a character can be part of a name. The end of the source, which is -1, cannot. */
	inline function isIdent(c:Int):Bool {
		return c >= 0 && idents[c] == true;
	}

	/** @return What a character is worth as a digit of any base up to 16, or 16 where it is none. */
	static function digitOf(c:Int):Int {
		if (StringTools.isEof(c))
			return 16;
		if (c >= '0'.code && c <= '9'.code)
			return c - '0'.code;
		if (c >= 'a'.code && c <= 'f'.code)
			return c - 'a'.code + 10;
		if (c >= 'A'.code && c <= 'F'.code)
			return c - 'A'.code + 10;
		return 16;
	}

	/**
	 * Decodes an escape sequence into the output buffer, as Haxe does: `\n`, `\r`, `\t`, the quotes, the
	 * backslash, `\xHH`, three octal digits, `\uHHHH` and `\u{H...}`.
	 *
	 * @param c The character following the backslash.
	 * @param b The buffer to append the decoded character to.
	 * @param start Where the literal started, for error reporting.
	 */
	function parseEscape(c:Int, b:StringBuf, start:Int):Void {
		switch (c) {
			case 'n'.code:
				b.addChar('\n'.code);
			case 'r'.code:
				b.addChar('\r'.code);
			case 't'.code:
				b.addChar('\t'.code);
			case "'".code, '"'.code, '\\'.code:
				b.addChar(c);
			case '/'.code if (allowJSON):
				b.addChar(c);
			case 'x'.code:
				addCode(b, parseDigits(16, 2, start));
			case 48, 49, 50, 51:
				readPos--;
				addCode(b, parseDigits(8, 3, start));
			case 'u'.code:
				parseUnicode(b, start);
			default:
				invalidChar(c);
		}
	}

	/**
	 * Reads the digits of an escape.
	 *
	 * @param base What they are written in.
	 * @param count How many there are.
	 * @param start Where the literal started, for error reporting.
	 * @return Their value.
	 */
	function parseDigits(base:Int, count:Int, start:Int):Int {
		var out:Int = 0;

		for (_ in 0...count) {
			var c:Int = readChar();
			var digit:Int = digitOf(c);

			if (digit >= base) {
				if (StringTools.isEof(c))
					error(EUnterminatedString, start, start);
				else
					invalidChar(c);
				break;
			}

			out = out * base + digit;
		}

		return out;
	}

	/**
	 * Reads what follows `\u`: four digits, or as many as it takes in braces.
	 *
	 * @param b The buffer to append the character to.
	 * @param start Where the literal started, for error reporting.
	 */
	function parseUnicode(b:StringBuf, start:Int):Void {
		var code:Int = 0;

		if (peekChar() == '{'.code) {
			readPos++;

			while (true) {
				var c:Int = readChar();
				if (c == '}'.code)
					break;

				var digit:Int = digitOf(c);
				code = code * 16 + digit;

				if (digit == 16 || code > 0x10FFFF) {
					if (StringTools.isEof(c))
						error(EUnterminatedString, start, start);
					else
						invalidChar(c);
					return;
				}
			}
		} else {
			code = parseDigits(16, 4, start);

			// JSON writes a character past 0xFFFF as two of these.
			if (code >= 0xD800 && code < 0xDC00 && peekChar() == '\\'.code && peekChar(1) == 'u'.code) {
				readPos += 2;
				var low:Int = parseDigits(16, 4, start);

				if (low >= 0xDC00 && low < 0xE000)
					code = 0x10000 + ((code - 0xD800) << 10) + (low - 0xDC00);
				else {
					addCode(b, code);
					code = low;
				}
			}
		}

		addCode(b, code);
	}

	/**
	 * Adds a character to a text by its Unicode number.
	 *
	 * @param b The text.
	 * @param code The number.
	 */
	static function addCode(b:StringBuf, code:Int):Void {
		#if neko
		if (code < 0x80)
			b.addChar(code);
		else if (code < 0x800) {
			b.addChar(0xC0 | (code >> 6));
			b.addChar(0x80 | (code & 63));
		} else if (code < 0x10000) {
			b.addChar(0xE0 | (code >> 12));
			b.addChar(0x80 | ((code >> 6) & 63));
			b.addChar(0x80 | (code & 63));
		} else {
			b.addChar(0xF0 | (code >> 18));
			b.addChar(0x80 | ((code >> 12) & 63));
			b.addChar(0x80 | ((code >> 6) & 63));
			b.addChar(0x80 | (code & 63));
		}
		#else
		b.addChar(code);
		#end
	}

	/**
	 * Copies a character of the source. Where a text is made of UTF-16 units, one past 0xFFFF stands there as two halves,
	 * which are added together: HashLink takes neither alone.
	 *
	 * @param b The buffer to append the character to.
	 * @param c The character just read.
	 */
	inline function copyChar(b:StringBuf, c:Int):Void {
		var low:Int = (c >= 0xD800 && c < 0xDC00) ? peekChar() : 0;

		if (low >= 0xDC00 && low < 0xE000) {
			readPos++;
			b.addChar(0x10000 + ((c - 0xD800) << 10) + (low - 0xDC00));
		} else
			b.addChar(c);
	}

	/**
	 * @param text What was written between two quotes.
	 * @return It, on HashLink the same object each time it is written, as in a program made by Haxe: `AtomicObject` asks for that.
	 *         A map takes two texts for one that are the same up to a zero.
	 */
	inline function shared(text:String):String {
		#if hl
		var held:Null<String> = texts.get(text);
		if (held != text)
			texts.set(text, held = text);
		return held;
		#else
		return text;
		#end
	}

	/**
	 * Reads a string literal up to its closing quote, decoding escapes.
	 *
	 * @param until The closing quote character code.
	 * @param interpolate Whether this is a single-quoted, interpolatable string.
	 * @return The literal's contents.
	 */
	function parseString(until:Int, interpolate:Bool = false) {
		var b = new StringBuf();
		var esc = false;
		var p1 = currentPos - 1;

		while (true) {
			var c = readChar();
			if (StringTools.isEof(c)) {
				error(EUnterminatedString, p1, p1);
				break;
			}
			if (esc) {
				esc = false;
				parseEscape(c, b, p1);
			} else if (c == 92) {
				esc = true;
			} else if (c == until) {
				break;
			} else if (interpolate && c == '$'.code) {
				var next = readChar();
				var startsIdent:Bool = (idents[next] == true && !(next >= '0'.code && next <= '9'.code));
				if (startsIdent || next == '{'.code) {
					readPos--;
					return TConst(CString(shared(b.toString()), true));
				} else if (next == '$'.code) {
					b.addChar(c);
				} else {
					b.addChar(c);
					readPos--;
				}
			} else
				copyChar(b, c);
		}
		return TConst(CString(shared(b.toString())));
	}

	/**
	 * Writes an escape of a regular-expression literal to the pattern.
	 *
	 * An escape a string also has (`\n`, `\r`, `\t`, `\"`, `\'`, and `\u` where JSON escapes are allowed) is decoded
	 * as a string's, as it always was, though Haxe refuses the quotes. `\/` gives the slash. The regular expression's
	 * own escapes (`\d`, `\.`, `\w`...), refused before, reach the pattern with their backslash, as in Haxe. Until then
	 * scripts wrote them with two, so `~/^panel_\\d+$/` still is the pattern `^panel_\d+$`. Before anything else `\\`
	 * reaches the pattern whole and is a backslash.
	 *
	 * @param c The character following the backslash.
	 * @param p The buffer holding the pattern.
	 * @param start Where the literal started, for an unterminated `\u`.
	 */
	inline function parseRegexEscape(c:Int, p:StringBuf, start:Int) {
		switch (c) {
			case '\\'.code:
				p.addChar(c);
				if (!isRegexEscape(StringTools.fastCodeAt(input, readPos)))
					p.addChar(c);
			case 'n'.code, 'r'.code, 't'.code, '"'.code, "'".code:
				parseEscape(c, p, start);
			case 'u'.code if (allowJSON):
				parseEscape(c, p, start);
			case '/'.code:
				p.addChar(c);
			case _ if (isRegexEscape(c) && c != 'u'.code && c != 'U'.code):
				p.addChar('\\'.code);
				p.addChar(c);
			case 'u'.code, 'U'.code:
				p.addChar('\\'.code);
				p.addChar(c);
				for (i in 0...4) {
					var digit = readChar();
					if (!((digit >= 48 && digit <= 57) || (digit >= 65 && digit <= 70) || (digit >= 97 && digit <= 102)))
						invalidChar(digit);
					p.addChar(digit);
				}
			default:
				invalidChar(c);
		}
	}

	/** @return Whether a letter behind a backslash is an escape of regular expressions and of nothing else. */
	static function isRegexEscape(c:Int):Bool {
		return switch (c) {
			case '$'.code, '.'.code, '*'.code, '+'.code, '^'.code, '|'.code, '{'.code, '}'.code, '['.code, ']'.code, '('.code, ')'.code,
				'?'.code, '-'.code, 'w'.code, 'W'.code, 'b'.code, 'B'.code, 's'.code, 'S'.code, 'd'.code, 'D'.code, 'x'.code, 'u'.code,
				'U'.code:
				true;
			case _:
				c >= '0'.code && c <= '9'.code;
		}
	}

	/**
	 * Reads a `~/.../flags` regular-expression literal.
	 *
	 * @return The regex token.
	 */
	function parseRegex() {
		var p1 = currentPos - 1;
		var esc = false;

		var p = new StringBuf();
		var m = new StringBuf();

		while (true) {
			var c = readChar();

			if (StringTools.isEof(c) || c == 10) {
				error(EUnterminatedRegex, p1, p1);
				break;
			}

			if (esc) {
				esc = false;
				parseRegexEscape(c, p, p1);
			} else if (c == '\\'.code) {
				esc = true;
			} else if (c == '/'.code) {
				while (true) {
					var c = readChar();
					if (StringTools.isEof(c) || c < 97 || c > 122)
						break;

					switch (c) {
						case 'i'.code, 'g'.code, 'm'.code, 's'.code, 'u'.code:
							m.addChar(c);
						default:
							error(ECustom('Invalid regular expression option'), p1, p1);
					}
				}
				break;
			} else {
				p.addChar(c);
			}
		}

		readPos--;
		return TConst(CReg(p.toString(), m.toString()));
	}

	/**
	 * Reads the next token from the input (or replays a pushed-back one), skipping whitespace and
	 * comments and handling metadata and preprocessor tokens.
	 *
	 * @param interpolateStrings Whether single-quoted strings should be tokenized as interpolatable.
	 * @return The next token.
	 */
	function token(interpolateStrings:Bool = true) {
		var t = tokens.pop();
		if (t != null) {
			tokenMin = t.min;
			tokenMax = t.max;
			return t.t;
		}
		oldTokenMin = tokenMin;
		oldTokenMax = tokenMax;
		tokenMin = (this.char < 0) ? currentPos : currentPos - 1;
		var t = _token(interpolateStrings);
		tokenMax = (this.char < 0) ? currentPos - 1 : currentPos - 2;
		return t;
	}

	/**
	 * Reads the next token. `token` wraps this to record the token's extent for error positions.
	 *
	 * @param interpolateStrings Whether a single-quoted string is scanned for `$` interpolation.
	 * @return The token.
	 */
	function _token(interpolateStrings:Bool = true) {
		var char;
		if (this.char < 0)
			char = readChar();
		else {
			char = this.char;
			this.char = -1;
		}
		while (true) {
			if (StringTools.isEof(char)) {
				this.char = char;
				return TEof;
			}
			switch (char) {
				case 0:
					return TEof;
				case 32, 9, 13:
					tokenMin++;
				case 10:
					tokenMin++;
				case 48, 49, 50, 51, 52, 53, 54, 55, 56, 57:
					return parseNumber(char);
				case ";".code:
					return TSemicolon;
				case "(".code:
					return TPOpen;
				case ")".code:
					return TPClose;
				case ",".code:
					return TComma;
				case ".".code:
					char = readChar();
					switch (char) {
						case 48, 49, 50, 51, 52, 53, 54, 55, 56, 57:
							readPos--;
							return parseNumber(".".code);
						case ".".code:
							char = readChar();
							if (char != ".".code)
								invalidChar(char);
							return TOp("...");
						default:
							this.char = char;
							return TDot;
					}
				case "~".code:
					char = readChar();
					if (char == "/".code)
						return parseRegex();
					this.char = char;
					return TOp("~");
				case "{".code:
					return TBrOpen;
				case "}".code:
					return TBrClose;
				case "[".code:
					return TBkOpen;
				case "]".code:
					return TBkClose;
				case "'".code, '"'.code:
					return parseString(char, interpolateStrings && char == "'".code);
				case "?".code:
					char = readChar();
					if (char == ".".code) {
						return TQuestionDot;
					} else if (char == '?'.code) {
						char = readChar();
						if (char == "=".code)
							return TOp(NULL_ASSIGN);
						this.char = char;
						return TOp('??');
					}
					this.char = char;
					return TQuestion;
				case ":".code:
					return TDoubleDot;
				case '='.code:
					char = readChar();
					if (char == '='.code)
						return TOp("==");
					else if (char == '>'.code)
						return TOp("=>");
					this.char = char;
					return TOp("=");
				case '@'.code:
					char = readChar();
					if (idents[char] == true || char == ':'.code) {
						var start:Int = readPos - 1;
						while (true) {
							char = readChar();
							if (StringTools.isEof(char))
								char = 0;
							if (char == '.'.code && StringTools.fastCodeAt(input, start) == ':'.code
								&& idents[StringTools.fastCodeAt(input, readPos)] == true)
								continue;
							if (idents[char] != true) {
								this.char = char;
								return TMeta(input.substr(start, readPos - 1 - start), char == '('.code);
							}
						}
					}
					invalidChar(char);
				case '#'.code:
					char = readChar();
					if (idents[char] == true) {
						var start:Int = readPos - 1;
						while (true) {
							char = readChar();
							if (StringTools.isEof(char))
								char = 0;
							if (idents[char] != true) {
								this.char = char;
								var id:String = input.substr(start, readPos - 1 - start);
								return skipping ? TPrepro(id) : preprocess(id);
							}
						}
					}
					invalidChar(char);
				default:
					if (ops[char] == true) {
						var op = String.fromCharCode(char);
						while (true) {
							char = readChar();
							if (StringTools.isEof(char))
								char = 0;
							if (ops[char] != true) {
								this.char = char;
								return TOp(op);
							}
							var pop = op;
							op += String.fromCharCode(char);
							if (!opPriority.exists(op) && opPriority.exists(pop)) {
								if (op == "//" || op == "/*")
									return tokenComment(op, char);
								this.char = char;
								return TOp(pop);
							}
						}
					}
					if (idents[char] == true) {
						var start:Int = readPos - 1;
						while (true) {
							char = readChar();
							if (StringTools.isEof(char))
								char = 0;
							if (idents[char] != true) {
								this.char = char;
								return TId(input.substr(start, readPos - 1 - start));
							}
						}
					}
					invalidChar(char);
			}
			char = readChar();
		}
		return null;
	}

	/**
	 * Reads a number whose first character, a digit or the dot before one, has been read.
	 *
	 * @param first That character.
	 * @return The number's token.
	 */
	function parseNumber(first:Int):Token {
		var start:Int = readPos - 1;
		var whole:Bool = first != '.'.code;

		if (first == '0'.code) {
			switch (peekChar()) {
				case 'x'.code:
					return parseBits(4);
				case 'b'.code:
					return parseBits(1);
				case _:
			}
		}

		skipDigits();

		if (whole && peekChar() == '.'.code) {
			var after:Int = peekChar(1);

			// The dot of `1...5` and of `1.max(2)` is not the number's.
			if (after != '.'.code && (isDigit(after) || !isIdent(after) || isExponent(1))) {
				readPos++;
				skipDigits();
				whole = false;
			}
		}

		if (isExponent(0)) {
			readPos += 2;
			skipDigits();
			whole = false;
		}

		var text:String = StringTools.replace(input.substring(start, readPos), '_', '');
		var suffix:String = parseSuffix();

		if (whole && suffix == 'i64') {
			var value:haxe.Int64 = haxe.Int64.parseString(text);
			return typed(value.high, value.low);
		}

		var value:Float = Std.parseFloat(text);

		if (!whole || suffix == 'f64' || value > 2147483647)
			return TConst(CFloat(value));

		return suffix == 'u32' ? unsigned(Std.int(value)) : TConst(CInt(Std.int(value)));
	}

	/**
	 * Reads the digits of a number written `0x` or `0b`, whose letter is the next character.
	 *
	 * @param bits How many bits a digit stands for.
	 * @return The number's token.
	 */
	function parseBits(bits:Int):Token {
		var high:haxe.Int32 = 0;
		var low:haxe.Int32 = 0;

		readPos++;

		while (true) {
			var c:Int = peekChar();

			if (c != '_'.code) {
				var digit:Int = digitOf(c);
				if (digit >= 1 << bits)
					break;

				high = (high << bits) | (low >>> (32 - bits));
				low = (low << bits) | digit;
			}

			readPos++;
		}

		return switch (parseSuffix()) {
			case 'i64': typed(high, low);
			case 'u32': unsigned(low);
			case _: TConst(CInt(low));
		}
	}

	/** Reads the digits that follow, and the `_` between them. */
	function skipDigits():Void {
		while (isDigit(peekChar()) || peekChar() == '_'.code)
			readPos++;
	}

	/** @return Whether an exponent such as `e3` or `E-3` stands a number of characters ahead. */
	function isExponent(ahead:Int):Bool {
		var letter:Int = peekChar(ahead);
		if (letter != 'e'.code && letter != 'E'.code)
			return false;

		var sign:Int = peekChar(ahead + 1);
		return isDigit(sign) || ((sign == '-'.code || sign == '+'.code) && isDigit(peekChar(ahead + 2)));
	}

	/** @return The type a number names behind its digits, as `1i64` does, or an empty text. */
	function parseSuffix():String {
		var c:Int = peekChar();
		if (c != 'i'.code && c != 'u'.code && c != 'f'.code)
			return '';

		var suffix:String = input.substr(readPos, 3);
		if ((suffix != 'i32' && suffix != 'u32' && suffix != 'i64' && suffix != 'f64') || isIdent(peekChar(3)))
			return '';

		readPos += 3;
		return suffix;
	}

	/**
	 * Gives a 64-bit number as the call that makes one.
	 *
	 * @param high Its upper half.
	 * @param low Its lower half.
	 * @return The call's first token, the others being pushed back.
	 */
	function typed(high:Int, low:Int):Token {
		return instead([
			TId('haxe'), TDot, TId('Int64'), TDot, TId('make'), TPOpen, TConst(CInt(high)), TComma, TConst(CInt(low)), TPClose
		]);
	}

	/**
	 * Gives an unsigned number as `(value : UInt)`.
	 *
	 * @param value Its 32 bits.
	 * @return The first token of that, the others being pushed back.
	 */
	function unsigned(value:Int):Token {
		return instead([TPOpen, TConst(CInt(value)), TDoubleDot, TId('UInt'), TPClose]);
	}

	/**
	 * Lets several tokens stand for the one being read.
	 *
	 * @param with The tokens.
	 * @return The first of them.
	 */
	function instead(with:Array<Token>):Token {
		while (with.length > 1)
			tokens.push({t: with.pop(), min: tokenMin, max: currentPos});

		return with[0];
	}

	/** How many `#if` are open whose `#end` has not been read. */
	var conditions:Int;

	/** Whether what is being read lies in a branch that is not taken, where directives are only counted. */
	var skipping:Bool;

	/**
	 * Looks up what a build defines.
	 *
	 * @param id The name.
	 * @return Its text, a `Bool` where the host gave one, or null where it is not defined.
	 */
	function preprocValue(id:String):Dynamic {
		var value:Dynamic = preprocessorValues.get(id) ?? Config.preprocessorValues.get(id);
		return value == null || value is Bool ? value : Std.string(value);
	}

	/**
	 * Parses the condition of a `#if` or `#elseif`: one name, or anything in brackets.
	 *
	 * @return The condition.
	 */
	function parsePreproCond():Expr {
		var tk = token(false);

		switch (tk) {
			case TPOpen:
				var e:Expr = preproExpr();
				ensure(TPClose);
				return e;
			case TId(id):
				var min:Int = tokenMin;

				// `target.sys` is one name, and only where nothing stands between its parts.
				while (this.char == '.'.code) {
					token();
					id += '.' + getIdent();
				}

				return mk(EIdent(id), min, tokenMax);
			case TConst(c):
				return mk(EConst(c));
			case TOp('!'):
				return mk(EUnop('!', true, parsePreproCond()));
			case _:
				return unexpected(tk);
		}
	}

	/**
	 * Evaluates a condition the way Haxe does.
	 *
	 * @param e The condition.
	 * @return A `Bool`, a number, a text, a `version(...)`, or null for a name that is not defined.
	 */
	function evalPreproCond(e:Expr):Dynamic {
		switch (expr(e)) {
			case EIdent(id):
				return preprocValue(id);
			case EField(_, _):
				return preprocValue(dotted(e));
			case EConst(CInt(v)):
				return v;
			case EConst(CFloat(v)):
				return v;
			case EConst(CString(v)):
				return v;
			case EParent(e):
				return evalPreproCond(e);
			case EUnop('!', _, e):
				return !isTrue(evalPreproCond(e));
			case EBinop('&&', a, b):
				return isTrue(evalPreproCond(a)) && isTrue(evalPreproCond(b));
			case EBinop('||', a, b):
				return isTrue(evalPreproCond(a)) || isTrue(evalPreproCond(b));
			case EBinop(op, a, b):
				var by:Null<Int> = Version.compare(evalPreproCond(a), evalPreproCond(b));

				return switch (op) {
					case '==': by != null && by == 0;
					case '!=': by == null || by != 0;
					case '>': by != null && by > 0;
					case '>=': by != null && by >= 0;
					case '<': by != null && by < 0;
					case '<=': by != null && by <= 0;
					case _:
						error(EInvalidPreprocessor('Unsupported operation $op'), currentPos, currentPos);
						null;
				}
			case ECall({e: EIdent('version')}, [{e: EConst(CString(v))}]):
				return new Version(v);
			case other:
				error(EInvalidPreprocessor(other.getName()), currentPos, currentPos);
				return null;
		}
	}

	/** @return The text of a dotted name. */
	function dotted(e:Expr):String {
		return switch (expr(e)) {
			case EIdent(v): v;
			case EField(of, f): dotted(of) + '.' + f;
			case _: '';
		}
	}

	/** @return Whether a condition of this value lets its branch in. */
	static function isTrue(value:Dynamic):Bool {
		if (value == null)
			return false;
		if (value is Bool)
			return value;
		return !(value is Float) || (value : Float) != 0;
	}

	/**
	 * Applies a directive (`#if`, `#elseif`, `#else`, `#end`, `#error`), skipping the branches that are not
	 * taken.
	 *
	 * @param id The directive's name.
	 * @return The next token after it.
	 */
	function preprocess(id:String):Token {
		switch (id) {
			case 'if':
				conditions++;
				if (!isTrue(evalPreproCond(parsePreproCond())))
					skipBranch(true);
			case 'else', 'elseif' if (conditions > 0):
				skipBranch(false);
			case 'end' if (conditions > 0):
				conditions--;
			case 'error':
				var said:Token = token(false);

				switch (said) {
					case TConst(CString(text)):
						error(ECustom(text), tokenMin, tokenMax);
					case _:
						push(said);
						error(ECustom('Not implemented'), tokenMin, tokenMax);
				}
			case _:
				return TPrepro(id);
		}

		return token();
	}

	/**
	 * Skips a branch that is not taken, and those after it that are not either.
	 *
	 * @param open Whether no branch of the condition has been taken yet, so that a later one may be.
	 */
	function skipBranch(open:Bool):Void {
		var start:Int = currentPos;
		var depth:Int = 0;

		while (true) {
			skipping = true;
			var tk:Token = token(false);
			skipping = false;

			switch (tk) {
				case TPrepro('if'):
					depth++;
				case TPrepro('end'):
					if (depth-- == 0) {
						conditions--;
						return;
					}
				case TPrepro('else') if (open && depth == 0):
					return;
				case TPrepro('elseif') if (open && depth == 0):
					if (isTrue(evalPreproCond(parsePreproCond())))
						return;
				case TEof:
					error(EInvalidPreprocessor('Unclosed'), start, start);
					return;
				case _:
			}
		}
	}

	/**
	 * Consumes a line (`//`) or block (`/* *\/`) comment.
	 *
	 * @param op The comment-opening operator text read so far.
	 * @param char The character following it.
	 * @return The next token after the comment.
	 */
	function tokenComment(op:String, char:Int) {
		var c = op.charCodeAt(1);
		var s = input;
		if (c == '/'.code) {
			while (char != '\r'.code && char != '\n'.code) {
				char = readChar();
				if (StringTools.isEof(char))
					break;
			}
			this.char = char;
			return token();
		}
		if (c == '*'.code) {/* comment */
			if (op == "/**/") {
				this.char = char;
				return token();
			}
			while (true) {
				while (char != '*'.code) {
					char = readChar();
					if (StringTools.isEof(char)) {
						error(EUnterminatedComment, tokenMin, tokenMin);
						break;
					}
				}
				char = readChar();
				if (StringTools.isEof(char)) {
					error(EUnterminatedComment, tokenMin, tokenMin);
					break;
				}
				if (char == '/'.code)
					break;
			}
			return token();
		}
		this.char = char;
		return TOp(op);
	}

	/**
	 * Renders a constant's literal text (for error messages and token strings).
	 *
	 * @param c The constant.
	 * @return Its source-like text.
	 */
	function constString(c) {
		return switch (c) {
			case CInt(v): Std.string(v);
			case CFloat(f): Std.string(f);
			case CString(s): s;
			case CReg(p, m): '~/$p/$m';
		}
	}

	/**
	 * Renders a token as source-like text (for error messages).
	 *
	 * @param t The token.
	 * @return Its display text.
	 */
	function tokenString(t) {
		return switch (t) {
			case TEof: "<eof>";
			case TConst(c): constString(c);
			case TId(s): s;
			case TOp(s): s;
			case TPOpen: "(";
			case TPClose: ")";
			case TBrOpen: "{";
			case TBrClose: "}";
			case TDot: ".";
			case TQuestionDot: "?.";
			case TComma: ",";
			case TSemicolon: ";";
			case TBkOpen: "[";
			case TBkClose: "]";
			case TQuestion: "?";
			case TDoubleDot: ":";
			case TMeta(id, _): "@" + id;
			case TPrepro(id): "#" + id;
		}
	}

	/**
	 * Sets up the character tables and the order of the operators.
	 */
	public function new() {
		opChars = "+*/-=!><&|^%~";
		identChars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_";

		/**
		 * One row per precedence level, loosest last, because the row's INDEX is the priority: the
		 * loop below writes `i` into `opPriority` and asks `i == 10` to mark the assignments
		 * right-associative. So a row moving is a silent change to how every expression parses, which
		 * is why the indices are written down and why `@formatter:off` keeps the rows one to a line.
		 */
		// @formatter:off
		var priorities = [
			/*  0 */ ["%"],
			/*  1 */ ["*", "/"],
			/*  2 */ ["+", "-"],
			/*  3 */ ["<<", ">>", ">>>"],
			/*  4 */ ["|", "&", "^"],
			/*  5 */ ["??"],
			/*  6 */ ["==", "!=", ">", "<", ">=", "<="],
			/*  7 */ ["..."],
			/*  8 */ ["&&"],
			/*  9 */ ["||"],
			/* 10 */ ["=", "+=", "-=", "*=", "/=", "%=", "<<=", ">>=", ">>>=", "|=", "&=", "^=", "=>", NULL_ASSIGN],
			/* 11 */ ["->"],
			/* 12 */ ["in"]
		];
		// @formatter:on
		opPriority = new Map();
		opRightAssoc = new Map();
		for (i in 0...priorities.length) {
			for (x in priorities[i]) {
				opPriority.set(x, i);
				if (i == 10)
					opRightAssoc.set(x, true);
			}
		}

		for (x in ["!", "++", "--", "~"])
			opPriority.set(x, x == "++" || x == "--" ? -1 : -2);
	}

	/**
	 * Resets the scanner for a fresh pass over `input`.
	 *
	 * @param origin The source origin, used for error positions.
	 * @param pos The starting byte offset.
	 */
	function initLexer(origin, pos) {
		countLines();
		conditions = 0;
		skipping = false;
		this.origin = origin;
		readPos = markLength();
		tokenMin = oldTokenMin = pos;
		tokenMax = oldTokenMax = pos;
		tokens = [];
		offset = pos;
		char = -1;
		ops = new Array();
		idents = new Array();
		for (i in 0...opChars.length)
			ops[opChars.charCodeAt(i)] = true;
		for (i in 0...identChars.length)
			idents[identChars.charCodeAt(i)] = true;
	}

	/** @return How much of the source is the mark some editors put first, which is one character or its three bytes. */
	function markLength():Int {
		return switch (StringTools.fastCodeAt(input, 0)) {
			case 0xFEFF: 1;
			case 0xEF if (StringTools.fastCodeAt(input, 1) == 0xBB && StringTools.fastCodeAt(input, 2) == 0xBF): 3;
			case _: 0;
		}
	}

	/**
	 * The expression inside a `#if (...)` condition. Conditions are the one place the scanner needs
	 * the grammar, so `Parser` overrides this; the scanner on its own has no expression parser.
	 *
	 * @return The parsed condition expression.
	 */
	function preproExpr():Expr {
		return unexpected(token());
	}
}
