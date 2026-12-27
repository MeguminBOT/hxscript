package hxscript.macro;

#if macro
import haxe.macro.Context;
import haxe.macro.Expr;
import haxe.macro.Printer;
import haxe.macro.Type;

using haxe.macro.Tools;
#end

/**
 * Writes down abstracts of the standard library in a form scripts can use.
 *
 * All a compiled program has of an abstract are functions working on the value underneath, and not even those for a
 * member that is always inlined. So each abstract is written down twice: as a class the host compiles, with one function
 * per member, typed by Haxe itself, and as the abstract a script would declare, whose members call these functions. A
 * script then holds the same values as the host.
 */
class Library {
	/** What the class with the host's functions is called inside a declaration. */
	public static inline var HOST:String = '__host';

	/**
	 * @param paths The abstracts, by path. One the Haxe in use does not have is left out.
	 * @param others Those whose declarations are written by hand, which the ones written here may name.
	 * @return A map from the path to the declaration, as a script reads it, and the class with the host's functions.
	 */
	public static macro function declare(paths:Array<String>, others:Array<String>):Expr {
		var entries:Array<Expr> = [];

		for (path in others)
			abstractAt(path);

		for (path in paths) {
			var found:Null<AbstractType> = abstractAt(path);
			if (found == null)
				continue;

			var parts:Array<{type:AbstractType, path:String, sample:Expr}> = partsOf(found);
			var known:Array<String> = paths.concat(others).concat([for (part in parts) part.path]);

			for (part in parts.concat([{type: found, path: path, sample: null}])) {
				var writer:AbstractWriter = new AbstractWriter(part.type, known, part.sample);
				var host:Array<String> = ['hxscript', 'lib', 'stdlib', 'host', 'Host' + [for (name in part.path.split('.')) name.charAt(0).toUpperCase() + name.substr(1)].join('')];
				writer.write();

				Context.defineType({
					pack: host.slice(0, -1),
					name: host[host.length - 1],
					pos: Context.currentPos(),
					meta: [{name: ':keep', pos: Context.currentPos()}, {name: ':nullSafety', params: [macro Off], pos: Context.currentPos()}],
					kind: TDClass(),
					fields: writer.functions
				});

				entries.push(macro $v{part.path} => {source: $v{writer.text}, host: ($p{host} : Dynamic)});
			}
		}

		return entries.length == 0 ? macro [] : macro $a{entries};
	}

	#if macro
	/** @return The private abstracts of the same module its properties are of, each with an expression that is of one. */
	static function partsOf(type:AbstractType):Array<{type:AbstractType, path:String, sample:Expr}> {
		var module:Array<String> = type.module.split('.');
		var owner:ComplexType = TPath({pack: module.slice(0, -1), name: module[module.length - 1], sub: module[module.length - 1] == type.name ? null : type.name});

		return [
			for (field in type.impl.get().statics.get())
				switch (field) {
					case {kind: FVar(AccCall, _), type: TAbstract(_.get() => of, _)} if (of.isPrivate && of.impl != null && of.module == type.module):
						{type: of, path: of.pack.concat([of.name]).join('.'), sample: {expr: EField(macro (null : $owner), field.name), pos: Context.currentPos()}};
					case _: continue;
				}
		];
	}

	static function abstractAt(path:String):Null<AbstractType> {
		return try {
			switch (Context.getType(path)) {
				case TAbstract(r, _) if (r.get().impl != null): r.get();
				case _: null;
			}
		} catch (e:Dynamic) {
			null;
		}
	}
	#end
}

#if macro
/** Writes one abstract down. */
private class AbstractWriter {
	/** The declaration. */
	public var text:String = '';

	/** The host's functions. */
	public var functions:Array<Field> = [];

	/** The abstract. */
	var type:AbstractType;

	/** Every abstract written down, by path. */
	var known:Array<String>;

	var printer:Printer = new Printer();
	var pos:Position;

	/** The abstract as the host writes it, with nothing said about its type parameters. */
	var self:ComplexType;

	/** What is of the abstract, when no other module can write its name. */
	var sample:Null<Expr>;

	/** The names of its type parameters and those of the member being written. */
	var erased:Array<String> = [];

	public function new(type:AbstractType, known:Array<String>, sample:Null<Expr>) {
		this.type = type;
		this.known = known;
		this.sample = sample;
		pos = Context.currentPos();
		erased = [for (p in type.params) p.name];
		self = sample != null ? hostType(type.type) : hostType(TAbstract(refTo(type), [for (p in type.params) p.t]));
	}

	static function refTo(type:AbstractType):Ref<AbstractType> {
		return {get: () -> type, toString: () -> pathOf(type)};
	}

	static function pathOf(type:BaseType):String {
		return type.pack.concat([type.name]).join('.');
	}

	public function write():Void {
		var isEnum:Bool = type.meta.has(':enum');
		var body:Array<String> = [];

		for (field in members()) {
			var line:Null<String> = isEnum && field.meta.has(':enum') ? constant(field) : member(field);
			if (line != null)
				body.push('\t' + line);
		}

		text = (type.pack.length > 0 ? 'package ${type.pack.join('.')};\n' : '') + forwards() + (isEnum ? 'enum ' : '') + 'abstract '
			+ type.name + (type.params.length > 0 ? '<' + [for (p in type.params) p.name].join(', ') + '>' : '') + '(' + scriptType(type.type)
			+ ')' + conversions('from', type.from) + conversions('to', type.to) + ' {\n' + body.join('\n') + '\n}\n';
	}

	/** @return Its members. A function that only names an operator is not among the statics it is compiled to. */
	function members():Array<ClassField> {
		var all:Array<ClassField> = type.impl.get().statics.get().copy();
		var names:Array<String> = [for (field in all) field.name];
		var named:Array<ClassField> = [for (one in type.binops) one.field].concat([for (one in type.unops) one.field]);

		for (field in named)
			if (!names.contains(field.name)) {
				names.push(field.name);
				all.push(field);
			}

		return all;
	}

	/** @return The metadata of the abstract that says what it hands on to the value underneath. */
	function forwards():String {
		return [
			for (entry in type.meta.get())
				if (entry.name == ':forward' || entry.name == ':forwardStatics')
					printer.printMetadata(entry) + ' '
		].join('');
	}

	/** @return What a value becomes, or becomes one, by itself. The functions doing it say so in their metadata. */
	function conversions(word:String, list:Array<{t:Type, field:Null<ClassField>}>):String {
		var out:String = '';

		for (one in list) {
			if (one.field != null)
				continue;

			var name:String = scriptType(one.t);
			if (name != 'Dynamic')
				out += ' $word $name';
			else if (word == 'from' && isStructure(one.t))
				out += ' from {}';
		}

		return out;
	}

	/** @return Whether it is `Dynamic<T>`, any structure whose fields are of one type. */
	static function isStructure(t:Type):Bool {
		return switch (Context.follow(t)) {
			case TDynamic(of): of != null;
			case _: false;
		}
	}

	/** @return A constant of an enum abstract. */
	function constant(field:ClassField):Null<String> {
		return switch (withoutCasts(field.expr())) {
			case {expr: TConst(TInt(i))}: 'var ${field.name} = $i;';
			case {expr: TConst(TFloat(f))}: 'var ${field.name} = $f;';
			case {expr: TConst(TBool(b))}: 'var ${field.name} = $b;';
			case {expr: TConst(TString(s))}: 'var ${field.name} = ' + printer.printExpr(macro $v{s}) + ';';
			case _: null;
		}
	}

	static function withoutCasts(e:Null<TypedExpr>):Null<TypedExpr> {
		return e == null ? null : switch (e.expr) {
			case TCast(inner, _) | TParenthesis(inner) | TMeta(_, inner): withoutCasts(inner);
			case _: e;
		}
	}

	/** @return Whether a member is one of the values, whose function takes the value first. */
	function isInstance(field:ClassField):Bool {
		return switch (field.kind) {
			case FMethod(_): firstOf(field) == 'this';
			case FVar(_, _):
				var isOne:Bool = false;
				for (other in type.impl.get().statics.get())
					if (other.name == 'get_${field.name}' || other.name == 'set_${field.name}')
						isOne = isOne || isInstance(other);
				isOne;
		}
	}

	/** @return The name of the first argument of a function. */
	static function firstOf(field:ClassField):Null<String> {
		return switch (Context.follow(field.type)) {
			case TFun(args, _) if (args.length > 0): args[0].name;
			case _: null;
		}
	}

	/** Writes one member down, together with the host's function for it. */
	function member(field:ClassField):Null<String> {
		var isInstance:Bool = isInstance(field);
		var outer:Array<String> = erased;
		erased = erased.concat([for (p in field.params) p.name]);

		var line:Null<String> = switch (field.kind) {
			case FMethod(MethMacro): null;
			case FMethod(_): method(field, isInstance);
			case FVar(read, write): variable(field, read, write, isInstance);
		}

		erased = outer;
		return line;
	}

	static function access(field:ClassField, isInstance:Bool):String {
		return (field.isPublic ? 'public ' : 'private ') + (isInstance ? '' : 'static ');
	}

	/** @return A property as it is, and any other variable, which only a static can be, as one the host is asked for. */
	function variable(field:ClassField, read:VarAccess, write:VarAccess, isInstance:Bool):Null<String> {
		var name:String = field.name;

		if (read == AccCall || write == AccCall || isInstance)
			return access(field, isInstance) + 'var $name(' + (read == AccCall ? 'get' : 'never') + ', ' + (write == AccCall ? 'set' : 'never') + '):'
				+ scriptType(field.type) + ';';

		if (!field.isPublic || !add('get_$name', [], macro return @:privateAccess $p{owner()}.$name))
			return null;

		return 'public static var $name(get, never):' + scriptType(field.type) + ';\n\tstatic function get_$name():' + scriptType(field.type)
			+ ' return ${Library.HOST}.get_$name();';
	}

	function owner():Array<String> {
		var module:Array<String> = type.module.split('.');
		return module[module.length - 1] == type.name ? module : module.concat([type.name]);
	}

	function method(field:ClassField, isInstance:Bool):Null<String> {
		var signature:{args:Array<{name:String, opt:Bool, t:Type}>, ret:Type} = switch (Context.follow(field.type)) {
			case TFun(args, ret): {args: args, ret: ret};
			case _: return null;
		}

		var name:String = field.name;
		var isNew:Bool = name == '_new';
		var args:Array<{name:String, opt:Bool, t:Type}> = isInstance && !isNew ? signature.args.slice(1) : signature.args;
		var shape:Null<Expr> = operatorOf(field);
		var given:Array<Expr> = [for (arg in args) macro $i{arg.name}];
		var isVoid:Bool = Context.follow(signature.ret).match(TAbstract(_.get() => {name: 'Void'}, _));
		var step:Bool = false;

		var work:Expr = switch (shape) {
			case {expr: EUnop(op = OpIncrement | OpDecrement, postFix, _)}:
				step = true;
				var next:Expr = {expr: EUnop(op, false, macro self), pos: pos};
				macro {
					$next;
					return self;
				};
			case {expr: EBinop(op, _, _)} if (field.expr() == null):
				var operands:Array<Expr> = isInstance ? [macro self].concat(given) : given;
				var applied:Expr = {expr: EBinop(op, operands[0], operands[1]), pos: pos};
				macro return $applied;
			case {expr: EUnop(op, postFix, _)} if (field.expr() == null):
				var applied:Expr = {expr: EUnop(op, postFix, isInstance ? macro self : given[0]), pos: pos};
				macro return $applied;
			case _ if (isNew):
				var made:Expr = {expr: ENew(selfPath(), given), pos: pos};
				macro return @:privateAccess $made;
			case _ if (!isInstance):
				macro return @:privateAccess $p{owner()}.$name($a{given});
			case _ if (isVoid):
				macro {
					@:privateAccess self.$name($a{given});
					return self;
				};
			case _:
				macro return @:privateAccess self.$name($a{given});
		}

		if (sample != null && isInstance)
			work = macro {
				var self = if (false) $sample else cast self;
				$work;
			};

		var taken:Array<FunctionArg> = [for (arg in args) {name: arg.name, opt: arg.opt, type: hostType(arg.t)}];
		if (isInstance && !isNew)
			taken.unshift({name: 'self', type: self});
		if (!add(field.name, taken, work))
			return null;

		var passed:String = (isInstance && !isNew ? ['this'] : []).concat([for (arg in args) arg.name]).join(', ');
		var call:String = '${Library.HOST}.${field.name}($passed)';
		var shown:String = '(' + [for (arg in args) (arg.opt ? '?' : '') + arg.name + ':' + scriptType(arg.t)].join(', ') + ')';
		var marks:String = [
			for (entry in field.meta.get())
				if ([':op', ':arrayAccess', ':commutative', ':from', ':to'].contains(entry.name))
					printer.printMetadata(entry) + ' '
		].join('');

		if (isNew)
			return '${field.isPublic ? 'public' : 'private'} function new$shown this = $call;';

		var head:String = marks + access(field, isInstance) + 'function ${field.name}$shown:' + scriptType(signature.ret);

		if (isWalked(signature.ret))
			functions[functions.length - 1].kind = FFun({args: taken, ret: null, expr: macro return hxscript.runtime.Iterators.toIterator((() -> $work)())});

		if (step)
			return head + (shape.expr.match(EUnop(_, true, _)) ? ' { var before = this; this = $call; return before; }' : ' return this = $call;');
		if (isInstance && isVoid)
			return head + ' { this = $call; }';

		return head + (isVoid ? ' { $call; }' : ' return $call;');
	}

	/** @return Whether it is something a `for` calls `hasNext` and `next` of, which are often always inlined. */
	static function isWalked(t:Type):Bool {
		return Context.unify(t, Context.resolveType(macro :Iterator<Dynamic>, Context.currentPos())) && !Context.follow(t).match(TDynamic(_));
	}

	static function operatorOf(field:ClassField):Null<Expr> {
		var declared:Array<MetadataEntry> = field.meta.extract(':op');
		return declared.length == 0 || declared[0].params.length == 0 ? null : declared[0].params[0];
	}

	/**
	 * Adds one of the host's functions, unless the compiler refuses it.
	 *
	 * @return Whether it did.
	 */
	function add(name:String, args:Array<FunctionArg>, body:Expr):Bool {
		var fn:Function = {args: args, ret: null, expr: body};

		try {
			Context.typeof({expr: EFunction(FAnonymous, fn), pos: pos});
		} catch (e:Dynamic) {
			if (Context.defined('hxscript_verbose'))
				Context.info('  ${pathOf(type)}.$name is not available to scripts: $e', pos);
			return false;
		}

		functions.push({
			name: name,
			access: [APublic, AStatic],
			kind: FFun(fn),
			pos: pos
		});
		return true;
	}

	function selfPath():TypePath {
		return switch (self) {
			case TPath(p): p;
			case _: null;
		}
	}

	/** @return Whether a type is one of the type parameters nothing is known about here. */
	static function isParameter(t:Type):Bool {
		return switch (t) {
			case TInst(_.get().kind => KTypeParameter(_), _): true;
			case _: false;
		}
	}

	/** @return A type as the host's functions name it: a type parameter, and what cannot be named, is `Dynamic`. */
	function hostType(t:Type):ComplexType {
		return switch (t) {
			case _ if (isParameter(t)): macro :Dynamic;
			case TLazy(f): hostType(f());
			case TMono(r): r.get() == null ? macro :Dynamic : hostType(r.get());
			case TInst(_.get() => c, params): c.isPrivate ? macro :Dynamic : pathTo(c, params);
			case TEnum(_.get() => e, params): e.isPrivate ? macro :Dynamic : pathTo(e, params);
			case TAbstract(_.get() => a, params): a.isPrivate ? macro :Dynamic : pathTo(a, params);
			case TType(_.get() => d, params): d.isPrivate ? hostType(Context.follow(t, true)) : pathTo(d, params);
			case TFun(args, ret): TFunction([for (arg in args) hostType(arg.t)], hostType(ret));
			case _: macro :Dynamic;
		}
	}

	function pathTo(type:BaseType, params:Array<Type>):ComplexType {
		var module:Array<String> = type.module.split('.');
		var name:String = module.pop();
		return TPath({pack: module, name: name, sub: type.name == name ? null : type.name, params: [for (p in params) TPType(hostType(p))]});
	}

	/** @return A type as the declaration names it: only what a script can check, anything else is `Dynamic`. */
	function scriptType(t:Type):String {
		return switch (t) {
			case _ if (isParameter(t)): 'Dynamic';
			case TLazy(f): scriptType(f());
			case TMono(r): r.get() == null ? 'Dynamic' : scriptType(r.get());
			case TInst(_.get() => {name: 'String', pack: []}, _): 'String';
			case TInst(_.get() => {name: 'Array', pack: []}, params): 'Array<${scriptType(params[0])}>';
			case TInst(_.get() => c, _) if (!c.isPrivate && c.pack[0] == 'haxe'): pathOf(c);
			case TAbstract(_.get() => {name: 'Null', pack: []}, params): 'Null<${scriptType(params[0])}>';
			case TAbstract(_.get() => {name: name = 'Int' | 'Float' | 'Bool' | 'Void', pack: []}, _): name;
			case TAbstract(_.get() => a, _) if (pathOf(a) == pathOf(type)): type.name;
			case TAbstract(_.get() => {name: 'Int32', pack: ['haxe']}, _): 'Int';
			case TAbstract(_.get() => a, _) if (known.contains(pathOf(a))): pathOf(a);
			case TType(_.get() => {name: name = 'Iterator' | 'Iterable', pack: []}, [of]): '$name<${scriptType(of)}>';
			case TType(_, _): scriptType(Context.follow(t, true));
			case TAnonymous(_.get() => shape) if (shape.fields.length > 0 && !Lambda.exists(shape.fields, field -> field.kind.match(FMethod(_)))):
				'{' + [for (field in shape.fields) (field.meta.has(':optional') ? '?' : '') + field.name + ':' + scriptType(field.type)].join(', ') + '}';
			case _: 'Dynamic';
		}
	}
}
#end
