#if macro
import haxe.macro.Context;
import haxe.macro.Expr;
#else
import hxscript.syntax.Expr;
import hxscript.syntax.Parser;
#end

/**
 * Checks that a script is read the way Haxe reads the same text: which operator takes which operand, and where
 * an expression ends.
 *
 * Haxe's own parser answers what is right while this is compiled, so the lists below only have to say what to
 * ask. Both trees are written out in one form with every operand in brackets, and compared as text.
 */
class ParserTest {
	static final BINARY:Array<String> = [
		'%', '*', '/', '+', '-', '<<', '>>', '>>>', '|', '&', '^', '==', '!=', '>', '<', '>=', '<=', '...', '&&',
		'||', '??', '=', '+=', '??=', '>>>=', '=>'
	];

	static final PREFIX:Array<String> = ['-', '!', '~', '++', '--'];

	/** What can stand before or around an operator, with `$` for where it goes. */
	static final AROUND:Array<String> = [
		'a ? b $ c : d',
		'a ? b : c $ d',
		'a $ b ? c : d',
		'cast a $ b',
		'cast(a) $ b',
		'cast(a, B) $ b',
		'(a : B) $ b',
		'untyped a $ b',
		'new A() $ b',
		'new A().b $ c',
		'function(a) return a $ b',
		'a -> a $ b',
		'(a, b) -> a $ b',
		'a.b $ c.d',
		'a[b] $ c[d]',
		'a(b) $ c(d)',
		'a?.b $ c',
		'if (a) b $ c else d',
		'if (a) b else c $ d',
		'(if (a) b else c) $ d',
		'switch (a) { case b: c; } $ d',
		'[a $ b, c]',
		'[for (a in b) a $ c]',
		'{a: b $ c}',
		'a(b $ c, d)',
		'@m a $ b',
		'a $ @m b',
		'throw a $ b',
		'return a $ b',
		'a $ (b ? c : d)',
		'a is B $ c',
		'a $ b is C',
		'(a is B) $ c',
		'a++ $ b',
		'a $ b++',
		"'a' $ \"b\"",
		'1 $ 2.5',
		'a $ if (b) c else d',
		'a $ switch (b) { case c: d; }',
		'a $ function() b',
		'a $ cast b',
		'a $ new B()',
		'a $ [b]',
		'a $ {b: c}',
		'a $ b.c()[d]',
		'a $ b ? c : d ? e : f'
	];

	/** Expressions of other shapes. */
	static final OTHERS:Array<String> = [
		'a is B',
		'!a is B',
		'-a is B',
		'a.b is C',
		'a() is B',
		'a is b.C',
		'a is B ? c : d',
		'a ? b is C : d',
		'a is B == true',
		'a = b is C',
		'- -a',
		'-a.b',
		'!a[b]',
		'~a(b)',
		'-a++',
		'!a.b()',
		'++a.b',
		'a ? b : c ? d : e',
		'a ? b ? c : d : e',
		'a = b ? c : d',
		'a = b = c',
		'a.b.c.d',
		'a(b)(c)',
		'a[b][c]',
		'a().b[c](d)',
		'a?.b?.c',
		'-1',
		'- 1',
		'-1.5',
		'-1 + 2',
		'a - -1',
		'a-1',
		'a -1',
		'1...5',
		'1 ... 5',
		'-1...1',
		'0x1F',
		'0xFFFFFFFF',
		'1e3',
		'1.5e-3',
		'1E+2',
		'.5',
		'1.',
		'1_000',
		'0b101',
		'0x1F_FF',
		'1i32',
		'7u32',
		'1.5f64',
		'2f64',
		'1_0i32',
		'"\\x41"',
		'"\\101"',
		'"\\u0041"',
		'"\\u{1F600}"',
		"'\\x41'",
		'"a\\tb\\n"',
		'~/a\\.b/gi',
		'1.max(2)',
		'1.5.max(2)',
		'a(...b)',
		'a(b, ...c)',
		'new A(...b)',
		'new A<B>()',
		'new a.B<C, D<E>>()',
		'inline a(b)',
		'inline new A()',
		'() -> a',
		'(a) -> b',
		'a -> b -> c',
		'(a:B) -> c',
		'(a, ?b) -> c',
		'(?a) -> b',
		'(a = 1) -> b',
		'(a:B = 1, ?c:D) -> e',
		'(...a) -> b',
		'(a:B, ...c:D) -> e',
		'() -> {}',
		'() -> {a: b}',
		'function() {}',
		'function(a:B, ?c:D):E return a',
		'function<T>(a:T) return a',
		'function a<T:B & C>(b:T) return b',
		'function a<T:(B, C)>(b:T) return b',
		'function a<T = B>(b:T) return b',
		'function(...a:B) return a',
		'cast a',
		'cast (a) + 1',
		'cast(a, B).c',
		'(cast a : B)',
		'(a : B)',
		'(a : Array<B>)',
		'(a : B -> C)',
		'(a : (b:B, ?c:C) -> D)',
		'(a : {b:C})',
		'(a : {b:C, ?d:E})',
		'(a : {var b:C; var ?d:E;})',
		'(a : {function b(c:D):E;})',
		'(a : {final b:C;})',
		'(a : {> B, c:D})',
		'(a : {> B, > C, d:E})',
		'(a : B & C)',
		'(a : B & {c:D})',
		'(a : Null<B>)',
		'(a : B.C<D>)',
		'(a : Void -> Void)',
		'(a : (B, C) -> D)',
		'(a : B -> C -> D)',
		'(a : (B -> C) -> D)',
		'{}',
		'{a: 1}',
		'{a: 1, b: 2,}',
		'{"a-b": 1}',
		'{"a": 1, b: 2}',
		"{'a': 1}",
		'[]',
		'[a, b,]',
		'[a => b, c => d]',
		'[for (a in b) a => c]',
		'[while (a) b]',
		'[for (a in b) if (c) a]',
		'[for (a in b) for (c in d) a]',
		'[for (a => b in c) a]',
		'{a; b;}',
		'{a; }',
		'{var a = 1; a;}',
		'{var a:B; a = 1;}',
		'{var a = 1, b = 2; a + b;}',
		'{final a = 1; a;}',
		'{final a:B = 1, b = 2;}',
		'{static var a = 1; a;}',
		'{if (a) b; else c; d;}',
		'{if (a) {b;} c;}',
		'{if (a) b else c; d;}',
		'{for (a in b) c; d;}',
		'{for (a in 0...b) {c;} d;}',
		'{while (a) b; c;}',
		'{while (a) {b;} c;}',
		'{do a while (b); c;}',
		'{do {a;} while (b); c;}',
		'{switch (a) {case b: c;} d;}',
		'{try a catch (b) c; d;}',
		'{try {a;} catch (b:C) {d;} catch (e:Dynamic) {f;} g;}',
		'{function a() {b;} a();}',
		'{function a() return b; a();}',
		'{return; }',
		'{return a;}',
		'{break; }',
		'{continue; }',
		'{throw a; }',
		'{a = {b: c}; d;}',
		'{a = function() {b;}; c;}',
		'{(a); b;}',
		'{[a]; b;}',
		'{{a;} {b;}}',
		'{inline function a() return b; a();}',
		'{a++; ++b;}',
		'{var a = {b: 1}; a;}',
		'{var a = switch (b) {case c: d;} a;}',
		'switch (a) {case 1: b; case 2, 3: c; default: d;}',
		'switch (a) {case 1 | 2: b; case _: c;}',
		'switch a {case b: c;}',
		'switch (a) {case b if (c): d; case _:}',
		'switch (a) {case A(b, _): c; case B: d;}',
		'switch (a) {case b = C(d): e;}',
		'switch (a) {case {b: c}: d;}',
		'switch (a) {case [b, c]: d;}',
		'switch [a, b] {case [1, _]: c; case _: d;}',
		'switch (a) {case _.b() => c: d;}',
		'switch (a) {case var b: c;}',
		'switch (a) {case (1 | 2): b;}',
		'switch (a) {case 1: b; c; case _: }',
		'switch (a) {case -1: b;}',
		'switch (a) {case "b": c;}',
		'switch (a) {case B.C: d;}',
		'switch (a) {case null: b;}',
		'if (a) b',
		'if (a) b else c',
		'if (a) b else if (c) d else e',
		'if (a) if (b) c else d',
		'if (a) {b;} else {c;}',
		'while (a) b',
		'do a while (b)',
		'for (a in b) c',
		'for (a => b in c) d',
		'for (a in 0...b) c',
		'try a catch (b) c',
		'try a catch (b:C) d catch (e:F) g',
		'throw a',
		'return a',
		'@a b',
		'@a(1) b',
		'@:a("b", c) d',
		'@a {b;}',
		'@a @b c',
		'untyped a',
		'untyped {a;}',
		'"a".b',
		'"a" + b',
		'[a].b()',
		'{a: b}.a',
		'(a).b',
		'(a)(b)',
		'macro_',
		'a.new_',
		'this.a',
		'super.a()',
		'super(a)',
		'null',
		'true',
		'a.b = c',
		'a[b] = c',
		'a[b] += c',
		'a.b++',
		'a[b]--',
		'a || b && c == d',
		'a /* b */ + c',
		'a // b\n + c',
		'a\n.b',
		'a\n(b)',
		'#if x a #else b #end',
		'#if (haxe_ver >= 4) a #else b #end',
		'#if !x a #end',
		'#if (x || !y) a #elseif macro b #else c #end',
		'#if (haxe >= "4.0.0") a #else b #end',
		'a + #if x b #else c #end',
		'#if x a #elseif macro b #else c #end',
		'#if !x a #elseif macro b #else c #end',
		'#if !x a #elseif !y b #else c #end',
		'#if macro #if !x a #else b #end #else c #end',
		'#if (macro > 0) a #else b #end',
		'#if (macro == 1 && !x) a #else b #end',
		'#if macro a #else b #end',
		'#if (x > 0) a #else b #end',
		'#if (x == 0) a #else b #end',
		'#if (macro == "1") a #else b #end',
		'#if haxe a #else b #end',
		'#if (haxe_ver) a #else b #end',
		'#if (haxe_ver < 4) a #else b #end',
		'#if (haxe < version("4.3.0")) a #else b #end',
		'#if (haxe >= version("4.3.0")) a #else b #end',
		'a is B || c is D',
		'!(a is B)',
		'a is B ? c is D : e is F',
		'a is B && b is C && c',
		'a is (B)',
		'@m function() a',
		'@m a.b',
		'@m a ? b : c',
		'@m (a)',
		'@m -a',
		'@m a = b',
		'@m a(b)',
		'@m a[b]',
		'@m(1, 2) a.b(c)',
		'@m return a',
		'@m a -> b',
		'a -> b ? c : d',
		'a = b -> c',
		'return a -> b',
		'f(a -> b, c)',
		'a ?? b ?? c',
		'cast a.b',
		'cast a ? b : c',
		'throw a ? b : c',
		'return a ? b : c',
		'new A()[b]',
		'new A().b()',
		'if (a) b.c else d.e',
		'a ? b -> c : d',
		'a -> {b: c}',
		'a -> {b;}',
		'(a -> b)(c)',
		'if (a) -b',
		'for (a in b) -c',
		'a[b -> c]',
		'{a: b -> c}',
		'a++ + ++b',
		'a-- - b',
		'!a && !b',
		'-a * -b',
		'a.b++ + c',
		'untyped a.b = c',
		'cast(a : B)',
		'a>>b',
		'a>>=b',
		'a>=b',
		'a<b',
		'(a<b)',
		'a...b',
		'a?b:c',
		'a?.b',
		'a?(.5):b',
		'a? .5:b',
		'a??b',
		'a!=b',
		'a=-b',
		'a=!b',
		'a--b',
		'a- -b',
		'a&&b||c',
		'a<<b<<c',
		'a|b|c',
		'function(a) {b;}',
		'function(a:B->C, d:Array<Array<E>>) {b;}',
		'function():Void {}',
		'function a():Array<Array<B>> {c;}',
		'function(a = -1, b = "c") return a',
		'function(a:Null<B> = null) return a',
		'function(a = null, ?b = null, c = 1) return a',
		'(a = null, b:C = null) -> a',
		'function(?a:B = 1) return a',
		'function(a, b) return function(c) return d',
		'(a:Array<B>, c) -> d',
		'if (a) {b: c} else d',
		'return {a: b}',
		'a({b: c})',
		'[{a: b}, {a: c}]',
		'[a => {b: c}]',
		'[[a, b], [c]]',
		'[a => [b => c]]',
		'{a: {b: {c: d}}}',
		'[for (a in b) {c: a}]',
		'[for (a in b) [a]]',
		'[for (a in b) {c; d;}]',
		'[for (a in b) if (c) a else d]',
		'[for (a in b) for (c in d) if (e) a => c]',
		'[do a while (b)]',
		'[while (a) if (b) c]',
		'a.b.c()',
		'a.b().c()',
		'a.b[c].d',
		'(a, b, c) -> {d;}',
		'a.b = c.d = e',
		'a += b += c',
		'a = b == c',
		'a == b == c',
		'a - b - c',
		'a / b / c',
		'a << b >> c',
		'a...b + c',
		'a + b...c',
		'a in b',
		'a ? b : c -> d',
		'#if (x != 0) a #else b #end',
		'#if (x != "1") a #else b #end',
		'#if (x == null) a #else b #end',
		'#if (haxe == "4.3.7") a #else b #end',
		'#if (macro != "1") a #else b #end',
		'#if target.name a #else b #end',
		'#if (target.name == "none") a #else b #end',
		'#if (target.name != "none") a #else b #end',
		'#if !macro #if x a #else b #end #else c #end',
		'#if x #if macro a #else b #end #elseif macro c #else d #end',
		'#if (!x && !y) a #else b #end',
		'#if (macro) a #end',
		'#if 1 a #else b #end',
		'#if 0 a #else b #end',
		'#if "x" a #else b #end',
		'a /* #if x */ + b',
		'{a; #if x b; #elseif macro c; #else d; #end e;}',
		'a(#if x b #else c #end, d)',
		'#if (haxe >= 4) a #else b #end',
		'#if (haxe_ver > 5) a #else b #end',
		'#if (x) a #elseif (macro) b #end',
		'#if (x == y) a #else b #end',
		'#if (macro >= x) a #else b #end',
		'#if (!(macro)) a #else b #end',
		'#if !(x || macro) a #else b #end',
		'#if true a #else b #end',
		'#if false a #else b #end',
		'#if (macro == true) a #else b #end',
		'@m a is B',
		'#if (haxe_ver >= 4 && macro) a #else b #end',
		'#if (haxe > version("5.0.0-alpha.1")) a #else b #end'
	];

	#if !macro
	public static function run():Void {
		var texts:Array<String> = all();
		var wanted:Array<String> = answers();
		var values:Map<String, String> = defines();
		var asked:Int = 0;

		for (i in 0...texts.length) {
			// A script may accept what Haxe does not.
			if (wanted[i] == '')
				continue;

			asked++;

			var got:String;

			try {
				got = ours(read(texts[i], values));
			} catch (e:Dynamic) {
				got = 'refused: ' + Std.string(e).split('\n')[0];
			}

			if (got != wanted[i])
				TestCase.bad('reads ' + StringTools.replace(StringTools.replace(texts[i], '\n', '\\n'), '|', '{or}'),
					'got $got want ${wanted[i]}');
		}

		TestCase.ok('$asked expressions are asked about', asked > 2000);
	}

	static function read(text:String, values:Map<String, String>):Expr {
		var parser:Parser = new Parser();
		parser.allowTypes = true;
		parser.allowMetadata = true;
		parser.allowJSON = true;
		parser.preprocessorValues = values;
		return parser.parseScript(text);
	}

	static function main():Void {
		run();
		TestCase.exit();
	}
	#end

	/** @return Every expression to ask about, in the same order while this is compiled and while it runs. */
	static function all():Array<String> {
		var out:Array<String> = [];

		for (one in BINARY)
			for (other in BINARY)
				out.push('a $one b $other c');

		for (around in AROUND)
			for (op in BINARY)
				out.push(StringTools.replace(around, '$', op));

		for (prefix in PREFIX) {
			for (op in BINARY) {
				out.push('$prefix a $op b');
				out.push('a $op $prefix b');
			}

			out.push('$prefix a ? b : c');
			out.push('$prefix a.b');
			out.push('$prefix a(b)');
			out.push('$prefix(a)');
		}

		return out.concat(OTHERS);
	}

	/** @return What Haxe reads each of them as, empty where it does not accept one. */
	static macro function answers():Expr {
		var out:Array<String> = [];

		for (text in all()) {
			try {
				out.push(theirs(Context.parse(text, Context.currentPos())));
			} catch (e:Dynamic) {
				out.push('');
			}
		}

		return macro $v{out};
	}

	/** @return The values Haxe answered with, so that a condition is asked about the same ones. */
	static macro function defines():Expr {
		var values:Map<String, String> = Context.getDefines();
		var pairs:Array<Expr> = [];

		for (name in ['macro', 'haxe', 'haxe_ver', 'sys', 'target.name', 'target.sys'])
			if (values.exists(name))
				pairs.push(macro $v{name} => $v{values.get(name)});

		return macro $a{pairs};
	}

	/** @return A number as text that is the same on every platform. */
	static function number(value:Float):String {
		return 'n' + Math.round(value * 10000);
	}

	static function list<T>(of:Null<Array<T>>, one:T->String):String {
		return of == null ? '' : [for (item in of) one(item)].join(' ');
	}

	#if macro
	/** The type parameters of the function being written out, which a script takes as `Dynamic`. */
	static var open:Array<String> = [];

	static function theirs(e:Null<Expr>):String {
		if (e == null)
			return '-';

		return switch (e.expr) {
			case EConst(CInt(v, 'u32')): '(type ${number(valued(v))} UInt)';
			case EConst(CInt(v, _)) | EConst(CFloat(v, _)): number(valued(v));
			case EUnop(OpNeg, false, {expr: EConst(CInt(v, _)) | EConst(CFloat(v, _))}): number(-valued(v));
			case EConst(CString(v, _)): 's' + haxe.Json.stringify(v);
			case EConst(CIdent(v)): v;
			case EConst(CRegexp(r, o)): 'r$r/$o';
			case EArray(a, b): '(at ${theirs(a)} ${theirs(b)})';
			case EBinop(op, a, b): '(${symbol(op)} ${theirs(a)} ${theirs(b)})';
			case EField(a, f, kind): kind == Safe ? '(?. ${theirs(a)} $f)' : '(. ${theirs(a)} $f)';
			case EParenthesis({expr: ECheckType(a, t)}): '(type ${theirs(a)} ${theirType(t)})';
			case EParenthesis(a): '(par ${theirs(a)})';
			case EObjectDecl(fields): '(object ${list(fields, f -> f.field + ' ' + theirs(f.expr))})';
			case EArrayDecl(values): '(array ${list(values, theirs)})';
			case ECall(a, params): '(call ${theirs(a)} ${list(params, theirs)})';
			case ENew(t, params):
				var made:String = '(new ${t.pack.concat([t.name]).join('.')} ${list(params, theirs)})';
				t.params == null || t.params.length == 0 ? made : '(type $made ${theirType(TPath(t))})';
			case EUnop(op, postFix, a): '(${postFix ? 'post' : 'pre'} ${unary(op)} ${theirs(a)})';
			case EVars(vars): list(vars,
					v ->
						'(var ${v.name} ${theirType(v.type)} ${theirs(v.expr)}${v.isFinal ? ' final' : ''}${v.isStatic ? ' static' : ''})');
			case EFunction(kind, f):
				var name:String = switch (kind) {
					case FNamed(name, _): name;
					case _: '';
				}

				if (f.params != null)
					open = open.concat([for (param in f.params) param.name]);

				var body:String = switch (f.expr) {
					case null: '-';
					case {expr: EMeta({name: ':implicitReturn'}, {expr: EReturn(value)})}: '(return ${theirs(value)})';
					case other: theirs(other);
				}
				'(fun $name [${list(f.args, theirArgument)}] ${theirType(f.ret)} $body)';
			case EBlock([]): '(object )';
			case EBlock(exprs): '(block ${list(exprs, theirs)})';
			case EFor(it, a): '(for ${theirs(it)} ${theirs(a)})';
			case EIf(a, b, c): '(if ${theirs(a)} ${theirs(b)} ${theirs(c)})';
			case EWhile(a, b, normal): '(${normal ? 'while' : 'do'} ${theirs(a)} ${theirs(b)})';
			case ESwitch(a, cases, def):
				var subject:Expr = switch (a.expr) {
					case EParenthesis(inner): inner;
					case _: a;
				}
				'(switch ${theirs(subject)} '
				+ list(cases, c -> '(case [${list(c.values, theirs)}] ${theirs(c.guard)} ${theirBranch(c.expr)})')
				+ (def == null ? ' none' : ' (default ${theirBranch(def)})')
				+ ')';
			case ETry(a,
				catches): '(try ${theirs(a)} ${list(catches, c -> '(catch ${c.name} ${theirType(c.type)} ${theirs(c.expr)})')})';
			case EReturn(a): '(return ${theirs(a)})';
			case EBreak: 'break';
			case EContinue: 'continue';
			case EUntyped(a): theirs(a);
			case EThrow(a): '(throw ${theirs(a)})';
			case ECast(a, t): '(cast ${theirs(a)} ${theirType(t)})';
			case ETernary(a, b, c): '(? ${theirs(a)} ${theirs(b)} ${theirs(c)})';
			case ECheckType(a, t): '(type ${theirs(a)} ${theirType(t)})';
			case EMeta({name: ':inline'}, a): theirs(a);
			case EMeta(m, a): '(meta ${m.name} [${list(m.params, theirs)}] ${theirs(a)})';
			case EIs(a, t): '(is ${theirs(a)} ${theirType(t)})';
			case EDisplay(a, _): theirs(a);
		}
	}

	/** @return The body of a case, which Haxe keeps as a block and a script as the one expression it has. */
	static function theirBranch(body:Null<Expr>):String {
		return switch (body) {
			case null | {expr: null}
				| {expr: EBlock([])}: '-';
			case {expr: EBlock([one])}: theirs(one);
			case _: theirs(body);
		}
	}

	/** @return An argument as Haxe read it. To Haxe the word null as its value says no more than that it may be left out. */
	static function theirArgument(a:FunctionArg):String {
		var rest:Bool = false;
		var type:Null<ComplexType> = a.type;

		switch (type) {
			case TPath({pack: ['haxe'], name: 'Rest', params: [TPType(inner)]}):
				rest = true;
				type = inner;
			case _:
		}

		return (rest ? '...' : '')
			+ (a.opt || a.value != null ? '?' : '')
			+ a.name
			+ ':'
			+ theirType(type)
			+ (a.value == null || a.value.expr.match(EConst(CIdent('null'))) ? '' : '=' + theirs(a.value));
	}

	static function theirType(t:Null<ComplexType>):String {
		if (t == null)
			return '_';

		return switch (t) {
			case TPath({pack: ['haxe'], name: 'Rest', params: [TPType(TPath({name: '$', pack: []}))]}): '_';
			case TPath({pack: [], name: name}) if (open.contains(name)): 'Dynamic';
			case TPath(p):
				var name:String = p.pack.concat([p.name]).concat(p.sub == null ? [] : [p.sub]).join('.');
				name + (p.params == null || p.params.length == 0 ? '' : '<' + list(p.params, param -> switch (param) {
					case TPType(inner): theirType(inner);
					case TPExpr(e): theirs(e);
				}) + '>');
			case TFunction(args, ret): '(['
				+ list(args.length == 1 && theirType(args[0]) == 'Void' ? [] : args, theirType)
				+ '] -> ${theirType(ret)})';
			case TAnonymous(fields): '{${list(fields, theirField)}}';
			case TParent(inner): theirType(inner);
			case TExtend(paths, fields):
				'(& ${list(paths, p -> theirType(TPath(p)))} ${theirType(TAnonymous(fields))})';
			case TOptional(inner): '?' + theirType(inner);
			case TNamed(n, inner): '$n:' + theirType(inner);
			case TIntersection(types): '(& ${list(types, theirType)})';
		}
	}

	static function theirField(f:Field):String {
		var optional:String = f.meta != null && Lambda.exists(f.meta, m -> m.name == ':optional') ? '?' : '';

		return optional + f.name + ':' + switch (f.kind) {
			case FVar(t, _): theirType(t);
			case FFun(fn): '(['
				+ list(fn.args, a -> a.name + ':' + (a.opt ? '?' : '') + theirType(a.type))
				+ '] -> ${theirType(fn.ret)})';
			case FProp(_, _, t, _): theirType(t);
		}
	}

	static function symbol(op:Binop):String {
		return new haxe.macro.Printer().printBinop(op);
	}

	static function unary(op:Unop):String {
		return new haxe.macro.Printer().printUnop(op);
	}

	/** @return A number's value, however it was written. */
	static function valued(text:String):Float {
		var plain:String = StringTools.replace(text, '_', '');

		if (StringTools.startsWith(plain, '0b')) {
			var out:Int = 0;
			for (i in 2...plain.length)
				out = out * 2 + (plain.charAt(i) == '1' ? 1 : 0);
			return out;
		}

		return StringTools.startsWith(plain, '0x') ? Std.parseInt(plain) : Std.parseFloat(plain);
	}
	#else
	static function ours(e:Null<Expr>):String {
		if (e == null)
			return '-';

		return switch (e.e) {
			case EConst(CInt(v)): number(v);
			case EConst(CFloat(v)): number(v);
			case EUnop('-', true, {e: EConst(CInt(v))}): number(-v);
			case EUnop('-', true, {e: EConst(CFloat(v))}): number(-v);
			case EConst(CString(v)): 's' + haxe.Json.stringify(v);
			case EConst(CReg(r, o)): 'r$r/$o';
			case EIdent(v): v;
			case EVar(n, t, value, _, _, isFinal, isStatic):
				'(var $n ${ourType(t)} ${ours(value)}${isFinal ? ' final' : ''}${isStatic ? ' static' : ''})';
			case EParent(a): '(par ${ours(a)})';
			case EBlock(exprs): '(block ${list(exprs, ours)})';
			case EField(a, f, maybe): maybe ? '(?. ${ours(a)} $f)' : '(. ${ours(a)} $f)';
			case EBinop('is', a, b): '(is ${ours(a)} ${dotted(b)})';
			case EBinop(op, a, b): '($op ${ours(a)} ${ours(b)})';
			case EUnop(op, prefix, a): '(${prefix ? 'pre' : 'post'} $op ${ours(a)})';
			case ECall(a, params): '(call ${ours(a)} ${list(params, ours)})';
			case EIf(a, b, c): '(if ${ours(a)} ${ours(b)} ${ours(c)})';
			case EWhile(a, b): '(while ${unbracketed(a)} ${ours(b)})';
			case EDoWhile(a, b): '(do ${unbracketed(a)} ${ours(b)})';
			case EFor(v, it, a): '(for (in $v ${ours(it)}) ${ours(a)})';
			case EForGen({e: EBinop('in', {e: EBinop('=>', key, value)}, it)},
				a): '(for (=> ${ours(key)} (in ${ours(value)} ${ours(it)})) ${ours(a)})';
			case EForGen(it, a): '(for ${ours(it)} ${ours(a)})';
			case EBreak: 'break';
			case EContinue: 'continue';
			case EFunction(args, a, name, ret,
				_): '(fun ${name == null ? '' : name} [${list(args, ourArgument)}] ${ourType(ret)} ${ours(a)})';
			case EReturn(a): '(return ${ours(a)})';
			case EArray(a, b): '(at ${ours(a)} ${ours(b)})';
			case EArrayDecl(values): '(array ${list(values, ours)})';
			case ENew(cl, params): '(new $cl ${list(params, ours)})';
			case EThrow(a): '(throw ${ours(a)})';
			case ETry(a, v, t, body, extra):
				'(try ${ours(a)} ' + list([{v: v, t: t, expr: body}].concat(extra == null ? [] : extra),
					c -> '(catch ${c.v} ${ourType(c.t)} ${ours(c.expr)})') + ')';
			case EObject(fields): '(object ${list(fields, f -> f.name + ' ' + ours(f.e))})';
			case ETernary(a, b, c): '(? ${ours(a)} ${ours(b)} ${ours(c)})';
			case ESwitch(a, cases, def):
				'(switch ${unbracketed(a)} '
				+ list(cases, c -> '(case [${list(c.values, ours)}] ${ours(c.guard)} ${ourBranch(c.expr)})')
				+ (def == null ? ' none' : ' (default ${ourBranch(def)})')
				+ ')';
			case EMeta(name, args, a): '(meta $name [${list(args, ours)}] ${ours(a)})';
			case ECheckType(a, t): '(type ${ours(a)} ${ourType(t)})';
			case ECast(a, t): '(cast ${ours(a)} ${ourType(t)})';
			case EDecl(_) | EImport(_, _) | EUsing(_): '?';
		}
	}

	static function ourBranch(body:Null<Expr>):String {
		return switch (body) {
			case null | {e: EBlock([])}
				| {e: EObject([])}: '-';
			case {e: EBlock([one])}: ours(one);
			case _: ours(body);
		}
	}

	/** @return A condition without the brackets Haxe does not keep around one. */
	static function unbracketed(e:Expr):String {
		return switch (e.e) {
			case EParent(a): ours(a);
			case _: ours(e);
		}
	}

	static function dotted(e:Expr):String {
		return switch (e.e) {
			case EIdent(v): v;
			case EField(a, f, _): dotted(a) + '.' + f;
			case EParent(a): dotted(a);
			case _: ours(e);
		}
	}

	static function ourArgument(a:Argument):String {
		return (a.rest ? '...' : '')
			+ (a.opt || a.value != null ? '?' : '')
			+ a.name
			+ ':'
			+ ourType(a.t)
			+ (a.value == null ? '' : '=' + ours(a.value));
	}

	static function ourType(t:Null<CType>):String {
		if (t == null)
			return '_';

		return switch (t) {
			case CTPath(['Dynamic'], [CTNamed(_, erased)]): erased.match(CTPath(['Dynamic'], _)) ? ourType(erased) : 'Dynamic';
			case CTPath(path, params): path.join('.')
				+ (params == null || params.length == 0 ? '' : '<' + list(params, ourType) + '>');
			case CTFun(args, ret): '(['
				+ list(args.length == 1 && ourType(args[0]) == 'Void' ? [] : args, ourType)
				+ '] -> ${ourType(ret)})';
			case CTAnon(fields):
				'{' + list(fields,
					f -> (f.meta != null && Lambda.exists(f.meta, m -> m.name == ':optional') ? '?' : '')
						+ f.name
						+ ':'
						+ ourType(f.t)) + '}';
			case CTParent(inner): ourType(inner);
			case CTOpt(inner): '?' + ourType(inner);
			case CTNamed(n, CTOpt(inner)): '?$n:' + ourType(inner);
			case CTNamed(n, inner): '$n:' + ourType(inner);
			case CTExpr(e): ours(e);
			case CTIntersect(types): '(& ${list(types, ourType)})';
		}
	}
	#end
}
