package hxscript.macro;

#if macro
import haxe.macro.Context;
import haxe.macro.Expr;
import haxe.macro.Printer;
import haxe.macro.Type;

using haxe.macro.TypeTools;
using haxe.macro.TypedExprTools;

/** A parameter of a function of the host. */
private typedef Taken = {
	var name:String;
	var t:Type;
	var opt:Bool;

	/** Its default value, which the host's function fills in. */
	var value:Null<Expr>;

	/** Whether it stands for all that is given from there on. Its type is that of one of them. */
	var isRest:Bool;
}

/** What a function of the host takes and does. */
private typedef Shape = {
	/** What it takes, the value it is asked of left out. */
	var args:Array<Taken>;

	var ret:Type;

	/** Whether it is a function of a value of the abstract. */
	var isAsked:Bool;

	/** Whether it gives the value it is asked of another one. */
	var isChanging:Bool;
}

/**
 * Writes one abstract down in a form scripts can use.
 *
 * All a compiled program has of an abstract are functions working on the value underneath, and not even those for a
 * member that is always inlined. So it is written down twice: as a class the host compiles, with one function per
 * member, typed by Haxe itself, and as the abstract a script would declare, whose members call these functions. A script
 * then holds the same values as the host.
 */
class AbstractWriter {
	/** How many structures inside each other are written down. */
	static inline var DEPTH:Int = 3;

	/** What the value a member is asked of is called in the host's functions. */
	static inline var SELF:String = '__self';

	/** The typedefs that are named rather than followed. */
	static final NAMED:Array<String> = ['Iterator', 'Iterable', 'KeyValueIterator', 'KeyValueIterable', 'haxe.PosInfos'];

	/** The types of a platform that hold a whole number. */
	static final WHOLE:Array<String> = [
		'haxe.Int32', 'cpp.Int8', 'cpp.Int16', 'cpp.Int32', 'cpp.UInt8', 'cpp.UInt16', 'cpp.Char', 'hl.UI8', 'hl.UI16'
	];

	/** The types of a platform that hold a broken number. */
	static final BROKEN:Array<String> = ['Single', 'cpp.Float32', 'cpp.Float64', 'hl.F32', 'hl.F64'];

	/** What a member may say about itself that a script has to know too. */
	static final MARKS:Array<String> = [':op', ':arrayAccess', ':commutative', ':from', ':to', ':resolve'];

	/** What an abstract may say about itself that a script has to know too. */
	static final TRAITS:Array<String> = [':forward', ':forwardStatics', ':forward.new', ':callable', ':transitive'];

	/** The declaration. */
	var text:String = '';

	/** The host's functions. */
	var functions:Array<Field> = [];

	/** The abstract. */
	var type:AbstractType;

	/** Whether scripts reach what is not public too. */
	var isOpen:Bool;

	/** The private abstracts that are written down as well, by path. */
	var parts:Array<String>;

	/** What is of the abstract, when no other module can write its name. */
	var sample:Null<Expr>;

	/** The abstract as the host writes it, with nothing said about its type parameters. */
	var self:ComplexType;

	/** The names of its type parameters and of those of the function being written. */
	var known:Array<String>;

	/** How many structures are around what is being written. */
	var depth:Int = 0;

	var printer:Printer = new Printer();
	var pos:Position;

	/**
	 * @param type The abstract.
	 * @param isOpen Whether scripts reach what is not public too.
	 * @param parts The private abstracts that are written down as well, by path.
	 * @param sample An expression that is of the abstract, for one no other module can name.
	 */
	public function new(type:AbstractType, isOpen:Bool, parts:Array<String>, ?sample:Expr) {
		this.type = type;
		this.isOpen = isOpen;
		this.parts = parts;
		this.sample = sample;
		pos = Context.currentPos();
		known = [for (param in type.params) param.name];
		self = hostType(sample != null ? type.type : TAbstract({get: () -> type, toString: () -> pathOf(type)}, [for (param in type.params) param.t]));
	}

	/** @return The path a type is known by at runtime, which its module is no part of. */
	public static function pathOf(type:BaseType):String {
		return type.pack.concat([type.name]).join('.');
	}

	/**
	 * Writes the abstract down.
	 *
	 * @param host The path of the class to put the host's functions in.
	 * @return An expression for its path, the declaration and that class.
	 */
	public function define(host:Array<String>):Expr {
		write();
		if (functions.length == 0)
			return macro {path: $v{pathOf(type)}, source: $v{text}, host: (null : Dynamic)};

		Context.defineType({
			pack: host.slice(0, -1),
			name: host[host.length - 1],
			pos: pos,
			meta: [
				{name: ':keep', pos: pos},
				{name: ':nullSafety', params: [macro Off], pos: pos},
				{name: ':haxe.warning', params: [macro '-WDeprecated'], pos: pos}
			],
			kind: TDClass(),
			fields: functions
		});

		return macro {path: $v{pathOf(type)}, source: $v{text}, host: ($p{host} : Dynamic)};
	}

	function write():Void {
		var isEnum:Bool = type.meta.has(':enum');
		var body:Array<String> = [];
		var names:Array<String> = [];

		for (field in members()) {
			names.push(field.name);
			var line:Null<String> = isEnum && field.meta.has(':enum') ? constant(field) : member(field);
			if (line != null)
				body.push(line);
		}

		text = (type.pack.length > 0 ? 'package ${type.pack.join('.')};\n' : '') + marked(type.meta, TRAITS) + (isEnum ? 'enum ' : '') + 'abstract '
			+ type.name + (type.params.length == 0 ? '' : '<' + known.join(', ') + '>') + '(' + spell(type.type) + ')' + conversions('from', type.from)
			+ conversions('to', type.to) + ' {\n' + [for (line in body.concat(forwarded(names))) '\t$line\n'].join('') + '}\n';
	}

	/** @return Its members. A function that only names an operator is not among the statics it is compiled to. */
	function members():Array<ClassField> {
		var all:Array<ClassField> = type.impl.get().statics.get().copy();
		var names:Array<String> = [for (field in all) field.name];

		for (field in [for (one in type.binops) one.field].concat([for (one in type.unops) one.field]))
			if (!names.contains(field.name)) {
				names.push(field.name);
				all.push(field);
			}

		return all;
	}

	/** @return The metadata of these names, as it is written in front of what it says something about. */
	function marked(meta:MetaAccess, names:Array<String>):String {
		return [
			for (entry in meta.get())
				if (names.contains(entry.name))
					printer.printMetadata(entry) + ' '
		].join('');
	}

	/** @return What a value becomes, or becomes one, by itself. The functions doing it say so in their metadata. */
	function conversions(word:String, list:Array<{t:Type, field:Null<ClassField>}>):String {
		var out:String = '';

		for (one in list) {
			if (one.field != null)
				continue;

			var name:String = spell(one.t);
			if (name != 'Dynamic')
				out += ' $word $name';
			else
				switch (Context.follow(one.t)) {
					case TDynamic(null): out += ' $word Dynamic';
					case TDynamic(_) if (word == 'from'): out += ' from {}';
					case _:
				}
		}

		return out;
	}

	/** @return A constant of an enum abstract. */
	function constant(field:ClassField):Null<String> {
		var value:Null<String> = literalOf(field.expr());
		if (value == null && reads(field))
			value = 'cast ${Library.HOST}.get_${field.name}()';
		return value == null ? null : 'var ${field.name} = $value;';
	}

	/** @return The value of a constant as it is written, or null when it is worked out. */
	static function literalOf(e:Null<TypedExpr>):Null<String> {
		return e == null ? null : switch (e.expr) {
			case TConst(TInt(i)): '$i';
			case TConst(TFloat(f)): f;
			case TConst(TBool(b)): '$b';
			case TConst(TString(s)): new Printer().printExpr(macro $v{s});
			case TCast(inner, _) | TParenthesis(inner) | TMeta(_, inner): literalOf(inner);
			case TUnop(OpNeg, false, inner):
				var value:Null<String> = literalOf(inner);
				value == null ? null : '-$value';
			case _: null;
		}
	}

	/** Writes one member down, together with the host's function for it. */
	function member(field:ClassField):Null<String> {
		return switch (field.kind) {
			case FMethod(MethMacro): null;
			case FMethod(_): method(field);
			case FVar(read, write): variable(field, read, write);
		}
	}

	/** @return Whether a member is one of its values, whose function takes the value first. */
	function isAsked(field:ClassField):Bool {
		return switch (field.kind) {
			case FMethod(_):
				switch (Context.follow(field.type)) {
					case TFun(args, _): args.length > 0 && args[0].name == 'this';
					case _: false;
				}
			case FVar(_, _):
				Lambda.exists(type.impl.get().statics.get(),
					other -> (other.name == 'get_${field.name}' || other.name == 'set_${field.name}') && other.kind.match(FMethod(_)) && isAsked(other));
		}
	}

	function access(field:ClassField, isStatic:Bool):String {
		return (isOpen || field.isPublic ? 'public ' : 'private ') + (isStatic ? 'static ' : '');
	}

	/**
	 * @return A variable or a property. A variable, which only a static can be, is asked of the host unless it is a
	 *         constant.
	 */
	function variable(field:ClassField, read:VarAccess, write:VarAccess):Null<String> {
		var name:String = field.name;
		var of:String = spell(field.type);

		if (isAsked(field))
			return access(field, false) + 'var $name(' + (read == AccCall ? 'get' : 'never') + ', ' + (write == AccCall ? 'set' : 'never') + '):$of;';

		if (!field.isPublic && read != AccCall && write != AccCall)
			return null;

		var head:String = access(field, true);
		if (read == AccInline) {
			var value:Null<String> = literalOf(field.expr());
			if (value != null)
				return head + 'inline var $name:$of = ' + held(value, field.type) + ';';
		}

		var isRead:Bool = read.match(AccNormal | AccInline | AccCtor) && reads(field);
		var isWritten:Bool = write == AccNormal && writes(field);
		if (!isRead && !isWritten && read != AccCall && write != AccCall)
			return null;

		var line:String = head + 'var $name(' + (isRead || read == AccCall ? 'get' : 'never') + ', ' + (isWritten || write == AccCall ? 'set' : 'never')
			+ '):$of;';
		if (isRead)
			line += '\n\tpublic static function get_$name():$of return ' + held('${Library.HOST}.get_$name()', field.type) + ';';
		if (isWritten)
			line += '\n\tpublic static function set_$name(value:$of):$of return ' + held('${Library.HOST}.set_$name(value)', field.type) + ';';
		return line;
	}

	/** Adds the host's function reading a static, unless the compiler refuses it. */
	function reads(field:ClassField):Bool {
		var name:String = field.name;
		return add('get_$name', [], macro return @:privateAccess $p{owner()}.$name);
	}

	/** Adds the host's function writing a static, unless the compiler refuses it. */
	function writes(field:ClassField):Bool {
		var name:String = field.name;
		return add('set_$name', [{name: 'value', type: hostType(field.type)}], macro return @:privateAccess $p{owner()}.$name = value);
	}

	/** @return The path the host writes the abstract by. */
	function owner():Array<String> {
		var module:Array<String> = type.module.split('.');
		return module[module.length - 1] == type.name ? module : module.concat([type.name]);
	}

	/**
	 * @param e An expression that answers what lies underneath already where it is of an abstract.
	 * @param t Its type.
	 * @return It, written so that it is not converted once more.
	 */
	static function held(e:String, t:Type):String {
		return switch (t) {
			case TLazy(f): held(e, f());
			case TMono(r) if (r.get() != null): held(e, r.get());
			case TType(_, _): held(e, Context.follow(t, true));
			case TAbstract(_.get() => {name: 'Null', pack: []}, [of]): held(e, of);
			case TAbstract(_.get() => {name: 'Int' | 'Float' | 'Bool' | 'Void', pack: []}, _): e;
			case TAbstract(_, _): 'cast $e';
			case _: e;
		}
	}

	/** Writes a function down, together with the host's one that does its work. */
	function method(field:ClassField):Null<String> {
		var outer:Array<String> = known;
		known = known.concat([for (param in field.params) param.name]);
		var line:Null<String> = field.overloads.get().length > 0 ? overloaded(field) : plain(field);
		known = outer;
		return line;
	}

	/** @return What a function takes and does, or null when it is none. */
	function shapeOf(field:ClassField):Null<Shape> {
		var signature:{args:Array<{name:String, opt:Bool, t:Type}>, ret:Type} = switch (Context.follow(field.type)) {
			case TFun(args, ret): {args: args, ret: ret};
			case _: return null;
		}

		var isAsked:Bool = isAsked(field);
		var body:Null<TypedExpr> = field.expr();
		var given:Array<{v:TVar, value:Null<TypedExpr>}> = switch (body == null ? null : body.expr) {
			case TFunction(fn): fn.args;
			case _: [];
		}

		return {
			args: [
				for (i => arg in signature.args)
					if (i > 0 || !isAsked)
						taken(arg, i < given.length ? given[i].value : null)
			],
			ret: signature.ret,
			isAsked: isAsked,
			isChanging: isAsked && (changes(body) || isCounting(field))
		};
	}

	function taken(arg:{name:String, opt:Bool, t:Type}, value:Null<TypedExpr>):Taken {
		var of:Null<Type> = switch (arg.t) {
			case TAbstract(_.get() => {name: 'Rest', pack: ['haxe']}, [of]): of;
			case _: null;
		}
		var filled:Null<Expr> = switch (value) {
			case null | {expr: TConst(TNull)}: null;
			case _: Context.getTypedExpr(value);
		}

		return {name: arg.name, t: of ?? arg.t, opt: arg.opt && of == null, value: filled, isRest: of != null};
	}

	/** @return Whether a function gives its first argument, which is `this`, another value. */
	static function changes(e:Null<TypedExpr>):Bool {
		var own:Null<TVar> = switch (e == null ? null : e.expr) {
			case TFunction({args: args}) if (args.length > 0 && args[0].v.name == 'this'): args[0].v;
			case _: return false;
		}

		var found:Bool = false;
		function look(e:TypedExpr):Void {
			switch (e.expr) {
				case TBinop(OpAssign | OpAssignOp(_), {expr: TLocal(v)}, _) | TUnop(OpIncrement | OpDecrement, _, {expr: TLocal(v)}) if (v.id == own.id):
					found = true;
				case _:
			}
			e.iter(look);
		}
		look(e);
		return found;
	}

	/** @return Whether a function counts up or down, which it may leave to a function of the target that changes what it is given. */
	static function isCounting(field:ClassField):Bool {
		return operatorOf(field)?.expr.match(EUnop(OpIncrement | OpDecrement, _, _)) == true;
	}

	/** @return What an `@:op` in front of a function shows. */
	static function operatorOf(field:ClassField):Null<Expr> {
		var declared:Array<MetadataEntry> = field.meta.extract(':op');
		return declared.length == 0 || declared[0].params.length == 0 ? null : declared[0].params[0];
	}

	/** Writes down a function that is not overloaded. */
	function plain(field:ClassField):Null<String> {
		var shape:Null<Shape> = shapeOf(field);
		if (shape == null)
			return null;

		var name:String = field.name;
		var given:Array<Expr> = [for (arg in shape.args) handed(arg)];
		var call:Expr = called(field, shape, given);
		var applied:Null<Expr> = field.expr() == null ? operatorOf(field) : null;

		if (type.meta.has(':multiType')) {
			if (name == '_new' && field.expr() == null)
				return access(field, false) + 'function new' + shown(shape.args) + ';';
			if (!shape.isAsked && field.meta.has(':to'))
				return making(field, shape);
		}

		if (applied != null) {
			if (isBasic(type.type))
				return marked(field.meta, MARKS) + access(field, !shape.isAsked) + 'function $name' + shown(shape.args) + ':${spell(shape.ret)};';

			var operands:Array<Expr> = shape.isAsked ? [macro $i{SELF}].concat(given) : given;
			switch (applied.expr) {
				case EBinop(op, _, _):
					call = {expr: EBinop(op, operands[0], operands[1]), pos: pos};
				case EUnop(op, isPostfix, _):
					call = {expr: EUnop(op, isPostfix, operands[0]), pos: pos};
					shape.isChanging = shape.isAsked && op.match(OpIncrement | OpDecrement);
				case _:
			}
		}

		if (!add(name, parametersOf(shape), body(shape, call)))
			return null;

		return line(field, shape, '${Library.HOST}.$name(' + (shape.isAsked ? ['this'] : []).concat([for (arg in shape.args) arg.name]).join(', ') + ')');
	}

	/**
	 * Writes down a function that makes values of an abstract with `@:multiType`. Only `new` calls it, so the host's function
	 * is a `new` of what it is meant for.
	 */
	function making(field:ClassField, shape:Shape):Null<String> {
		var path:Null<TypePath> = switch (self) {
			case TPath(path): path;
			case _: null;
		}
		var given:Array<Type> = [for (_ in type.params) Context.typeof(macro null)];
		if (path == null || shape.args.length == 0 || !Context.unify(type.type.applyTypeParameters(type.params, given), shape.args[0].t))
			return null;

		var rest:Array<Taken> = shape.args.slice(1);
		var made:Expr = {
			expr: ENew({pack: path.pack, name: path.name, sub: path.sub, params: [for (t in given) TPType(madeFor(t))]},
				[for (arg in rest) macro cast $i{arg.name}]),
			pos: pos
		};
		if (!add(field.name, parametersOf({args: rest, ret: shape.ret, isAsked: false, isChanging: false}), macro return $made))
			return null;

		var own:Array<String> = [
			for (param in field.params) {
				var by:Null<Type> = boundOf(param.t);
				param.name + (by == null ? '' : ':' + (isAnyObject(by) ? '{}' : by.match(TAbstract(_.get() => {name: 'Function'}, _)) ? 'haxe.Constraints.Function' : spell(by)));
			}
		];
		return marked(field.meta, MARKS) + access(field, true) + 'function ${field.name}' + (own.length == 0 ? '' : '<' + own.join(', ') + '>')
			+ shown(shape.args) + ':' + spell(shape.ret) + ' return cast ${Library.HOST}.${field.name}(' + [for (arg in rest) arg.name].join(', ') + ');';
	}

	/** @return What a type parameter is constrained to, or null when it is not or the type is none. */
	static function boundOf(t:Type):Null<Type> {
		return switch (Context.follow(t)) {
			case TInst(_.get().kind => KTypeParameter([by]), _): by;
			case _: null;
		}
	}

	static function isAnyObject(t:Type):Bool {
		return Context.follow(t).match(TAnonymous(_.get().fields.length => 0));
	}

	/** @return What stands for a type parameter where a value is made: what it is constrained to. */
	function madeFor(t:Type):ComplexType {
		var by:Null<Type> = boundOf(t);
		return by == null ? hostType(t) : isAnyObject(by) ? TAnonymous([]) : hostType(by);
	}

	/** @return How the host's function hands an argument on. */
	function handed(arg:Taken):Expr {
		if (arg.isRest)
			return {expr: EUnop(OpSpread, false, macro $i{arg.name}), pos: pos};
		return Members.isClass(arg.t) ? macro cast hxscript.types.Lending.given($i{arg.name}) : macro $i{arg.name};
	}

	/** @return The call of a member, as the host writes it. */
	function called(field:ClassField, shape:Shape, given:Array<Expr>):Expr {
		var name:String = field.name;

		if (name == '_new')
			return switch (self) {
				case TPath(path): {expr: EMeta({name: ':privateAccess', pos: pos}, {expr: ENew(path, given), pos: pos}), pos: pos};
				case _: macro null;
			}

		return shape.isAsked ? macro @:privateAccess $i{SELF}.$name($a{given}) : macro @:privateAccess $p{owner()}.$name($a{given});
	}

	/** @return The parameters of the host's function for a member. */
	function parametersOf(shape:Shape):Array<FunctionArg> {
		var all:Array<FunctionArg> = [
			for (arg in shape.args)
				{
					name: arg.name,
					opt: arg.opt && arg.value == null,
					type: arg.isRest ? TPath({pack: [], name: 'Array', params: [TPType(hostType(arg.t))]}) : Members.isClass(arg.t) ? macro :Dynamic : hostType(arg.t),
					value: arg.value
				}
		];
		if (shape.isAsked)
			all.unshift({name: SELF, type: self});
		return all;
	}

	/**
	 * @param shape What a member does.
	 * @param call The call of it.
	 * @return The body of the host's function for it. One that gives the value another one answers that too, in front of what
	 *         the member answers.
	 */
	function body(shape:Shape, call:Expr):Expr {
		var isVoid:Bool = isVoid(shape.ret);
		var work:Expr = if (shape.isChanging) {
			isVoid ? macro {
				$call;
				return $i{SELF};
			} : macro {
				var answer = $call;
				return ([$i{SELF}, answer] : Array<Dynamic>);
			};
		} else if (isVoid) {
			call;
		} else if (isWalked(shape.ret)) {
			macro return hxscript.runtime.Iterators.toIterator($call);
		} else {
			macro return $call;
		}

		if (sample == null || !shape.isAsked)
			return work;

		var typed:Expr = {expr: EVars([{name: SELF, type: null, expr: macro if (false) $sample else cast $i{SELF}}]), pos: pos};
		return macro {
			$typed;
			$work;
		};
	}

	/** @return A function as the declaration has it, which hands its work to the host's. */
	function line(field:ClassField, shape:Shape, call:String):String {
		var taken:String = shown(shape.args);

		if (field.name == '_new')
			return access(field, false) + 'function new$taken this = cast $call;';

		var own:Array<String> = [for (param in field.params) if (!Lambda.exists(type.params, other -> other.name == param.name)) param.name];
		var head:String = marked(field.meta, MARKS) + access(field, !shape.isAsked) + (field.kind.match(FMethod(MethInline)) ? 'inline ' : '')
			+ 'function ${field.name}' + (own.length == 0 ? '' : '<' + own.join(', ') + '>') + taken + ':' + spell(shape.ret);
		var isVoid:Bool = isVoid(shape.ret);

		if (shape.isChanging)
			return head + (isVoid ? ' { this = cast $call; }' : ' { var both = $call; this = cast both[0]; return ${held('both[1]', shape.ret)}; }');
		return head + (isVoid ? ' { $call; }' : ' return ${held(call, shape.ret)};');
	}

	/** @return The parameters of a function as the declaration has them. */
	function shown(args:Array<Taken>):String {
		return '(' + [for (arg in args) (arg.isRest ? '...' : arg.opt ? '?' : '') + arg.name + ':' + spell(arg.t)].join(', ') + ')';
	}

	/**
	 * Writes down a function there are several of under one name. The host's function takes any arguments and picks the
	 * first that takes them, one made for just their types before one that converts a number.
	 */
	function overloaded(field:ClassField):Null<String> {
		var name:String = field.name;
		var all:Array<Shape> = [];
		var exact:Array<Expr> = [];
		var converting:Array<Expr> = [];

		for (one in [field].concat(field.overloads.get())) {
			var shape:Null<Shape> = shapeOf(one);
			if (shape == null || shape.isChanging || Lambda.exists(shape.args, arg -> arg.isRest))
				continue;

			var given:Array<Expr> = [
				for (i => arg in shape.args) {
					var of:ComplexType = hostType(arg.t);
					arg.value == null ? macro (cast given[$v{i}] : $of) : macro (given[$v{i}] == null ? ${arg.value} : (cast given[$v{i}] : $of));
				}
			];

			/** One that is given no more than it takes is called with no more, so that its own default values count. */
			var calls:Array<Expr> = [];
			for (count in Lambda.count(shape.args, arg -> !arg.opt)...shape.args.length + 1) {
				var call:Expr = called(one, shape, given.slice(0, count));
				var answered:Expr = isVoid(shape.ret) ? macro {
					$call;
					return null;
				} : macro return ($call : Dynamic);
				var check:Array<FunctionArg> = [{name: 'given', type: macro :Array<Dynamic>}];
				if (shape.isAsked)
					check.unshift({name: SELF, type: self});
				if (!types(check, answered))
					continue;

				for (isExact in [true, false]) {
					var test:Expr = macro given.length == $v{count};
					for (i in 0...count)
						test = macro $test && ${fits(macro given[$v{i}], shape.args[i].t, isExact)};
					(isExact ? exact : converting).push(macro if ($test) $answered);
				}
				calls.push(call);
			}

			if (calls.length > 0)
				all.push(shape);
		}

		if (all.length == 0)
			return null;

		var shape:Shape = all[0];
		var ret:String = spell(shape.ret);
		for (other in all)
			if (spell(other.ret) != ret || isVoid(other.ret))
				ret = 'Dynamic';

		var args:Array<FunctionArg> = [{name: 'given', type: macro :Array<Dynamic>}];
		if (shape.isAsked)
			args.unshift({name: SELF, type: self});
		if (!add(name, args, macro {
			$b{exact.concat(converting)};
			throw $v{'No function ' + type.name + '.$name takes these arguments'};
		}))
			return null;

		return access(field, !shape.isAsked) + 'function $name(...given:Dynamic):$ret return ' + (ret == 'Dynamic' ? '' : 'cast ')
			+ '${Library.HOST}.$name(' + (shape.isAsked ? 'this, ' : '') + 'given);';
	}

	/** @return A test whether a value can be given where a type is taken, as far as that shows at runtime. */
	function fits(v:Expr, t:Type, isExact:Bool):Expr {
		return switch (t) {
			case TLazy(f): fits(v, f(), isExact);
			case TMono(r) if (r.get() != null): fits(v, r.get(), isExact);
			case TType(_, _): fits(v, Context.follow(t, true), isExact);
			case TAbstract(_.get() => {name: 'Null', pack: []}, [of]): macro ($v == null || ${fits(v, of, isExact)});
			case TAbstract(_.get() => {name: 'Int', pack: []}, _): macro Std.isOfType($v, Int);
			case TAbstract(_.get() => {name: 'Bool', pack: []}, _): macro Std.isOfType($v, Bool);
			case TAbstract(_.get() => {name: 'Float', pack: []}, _):
				isExact ? macro (Std.isOfType($v, Float) && !Std.isOfType($v, Int)) : macro Std.isOfType($v, Float);
			case TAbstract(_.get() => {meta: meta, type: of}, _) if (!meta.has(':coreType')): fits(v, of, isExact);
			case TInst(_.get() => {kind: KTypeParameter(_)}, _): macro true;
			case TInst(_.get() => c, _) if (!c.isPrivate && (!c.isExtern || c.name == 'String' || c.name == 'Array')): tested(v, c);
			case TEnum(_.get() => e, _) if (!e.isPrivate): tested(v, e);
			case TFun(_, _): macro Reflect.isFunction($v);
			case _: macro true;
		}
	}

	/** @return A test whether a value is of a class or an enum, which one that is made anew for every use of it is not at runtime. */
	static function tested(v:Expr, of:BaseType):Expr {
		var path:Array<String> = of.module.split('.');
		if (path[path.length - 1] != of.name)
			path.push(of.name);
		return types([], macro return Std.isOfType(null, $p{path})) ? macro Std.isOfType($v, $p{path}) : macro true;
	}

	/**
	 * Writes down what the abstract hands on to a class underneath and nothing is left of at runtime: members that are
	 * always inlined, and with full dead code elimination those the host happens to inline.
	 *
	 * @param taken The names of its own members.
	 */
	function forwarded(taken:Array<String>):Array<String> {
		var all:Bool = false;
		var names:Array<String> = [];
		for (entry in type.meta.extract(':forward')) {
			all = all || entry.params.length == 0;
			for (param in entry.params)
				names.push(printer.printExpr(param));
		}

		var cls:Null<ClassType> = !all && names.length == 0 ? null : switch (Context.follow(type.type)) {
			case TInst(_.get() => c, _) if (c.kind.match(KNormal | KGeneric | KGenericInstance(_, _))): c;
			case _: null;
		}

		var isFull:Bool = Context.definedValue('dce') == 'full';
		var accessors:Map<String, Bool> = [];
		var fields:Array<ClassField> = [];
		while (cls != null) {
			for (field in cls.fields.get()) {
				if (!accessors.exists(field.name))
					accessors.set(field.name, isInlined(field, isFull));
				if (field.isPublic && !taken.contains(field.name) && (all || names.contains(field.name))) {
					taken.push(field.name);
					fields.push(field);
				}
			}
			cls = cls.superClass == null ? null : cls.superClass.t.get();
		}

		var lines:Array<String> = [];
		var kept:Array<Expr> = [];
		for (field in fields) {
			var name:String = field.name;
			var line:Null<String> = switch (field.kind) {
				case FMethod(_): isInlined(field, isFull) ? through(field) : null;
				case FVar(read, write):
					read == AccCall && accessors.get('get_$name') == true || write == AccCall && accessors.get('set_$name') == true ? reached(field) : null;
			}

			if (line != null)
				lines.push(line);
			else if (isFull && types([{name: SELF, type: self}], macro ($i{SELF}.$name : Dynamic)))
				kept.push(macro ($i{SELF}.$name : Dynamic));
		}

		if (kept.length > 0)
			add('__kept', [{name: SELF, type: self}], macro return ($a{kept} : Array<Dynamic>));
		return lines;
	}

	/** @return Whether nothing of a member of a class can be found at runtime. */
	static function isInlined(field:ClassField, isFull:Bool):Bool {
		return field.isExtern || field.overloads.get().length > 0 || isFull && field.kind.match(FMethod(MethInline));
	}

	/** @return A method of the class underneath, as one of the abstract. */
	function through(field:ClassField):Null<String> {
		if (field.overloads.get().length > 0)
			return null;

		var shape:Null<Shape> = shapeOf(field);
		if (shape == null)
			return null;

		shape.isAsked = true;
		var name:String = field.name;
		var given:Array<Expr> = [for (arg in shape.args) handed(arg)];
		if (!add(name, parametersOf(shape), body(shape, macro $i{SELF}.$name($a{given}))))
			return null;

		return line(field, shape, '${Library.HOST}.$name(' + ['this'].concat([for (arg in shape.args) arg.name]).join(', ') + ')');
	}

	/** @return A property of the class underneath, as one of the abstract. */
	function reached(field:ClassField):Null<String> {
		var name:String = field.name;
		var of:String = spell(field.type);
		var isRead:Bool = add('get_$name', [{name: SELF, type: self}], macro return $i{SELF}.$name);
		var isWritten:Bool = add('set_$name', [{name: SELF, type: self}, {name: 'value', type: hostType(field.type)}], macro return $i{SELF}.$name = value);

		return !isRead && !isWritten ? null : 'public var $name(' + (isRead ? 'get' : 'never') + ', ' + (isWritten ? 'set' : 'never') + '):$of;'
			+ (isRead ? '\n\tpublic function get_$name():$of return ' + held('${Library.HOST}.get_$name(this)', field.type) + ';' : '')
			+ (isWritten ? '\n\tpublic function set_$name(value:$of):$of return ' + held('${Library.HOST}.set_$name(this, value)', field.type) + ';' : '');
	}

	/** @return Whether it is something a `for` calls `hasNext` and `next` of, which are often always inlined. */
	static function isWalked(t:Type):Bool {
		return Context.unify(t, Context.resolveType(macro :Iterator<Dynamic>, Context.currentPos())) && !Context.follow(t).match(TDynamic(_));
	}

	static function isVoid(t:Type):Bool {
		return Context.follow(t).match(TAbstract(_.get() => {name: 'Void', pack: []}, _));
	}

	/** @return Whether a type is one whose operators work without the host. */
	static function isBasic(t:Type):Bool {
		return switch (Context.follow(t)) {
			case TAbstract(_.get() => {name: 'Int' | 'Float' | 'Bool', pack: []}, _) | TInst(_.get() => {name: 'String', pack: []}, _): true;
			case _: false;
		}
	}

	/** @return Whether the compiler takes a function. */
	static function types(args:Array<FunctionArg>, body:Expr):Bool {
		return refusal(args, body) == null;
	}

	/** @return What the compiler says against a function, or null when it takes it. */
	static function refusal(args:Array<FunctionArg>, body:Expr):Null<String> {
		return try {
			Context.typeof({expr: EFunction(FAnonymous, {args: args, ret: null, expr: body}), pos: Context.currentPos()});
			null;
		} catch (e:haxe.Exception) {
			e.message;
		}
	}

	/**
	 * Adds one of the host's functions, unless the compiler refuses it.
	 *
	 * @return Whether it did.
	 */
	function add(name:String, args:Array<FunctionArg>, body:Expr):Bool {
		var refused:Null<String> = refusal(args, body);
		if (refused != null) {
			if (Context.defined('hxscript_verbose'))
				Context.info('  ${pathOf(type)}.$name is not available to scripts: $refused', pos);
			return false;
		}

		functions.push({
			name: name,
			access: [APublic, AStatic],
			kind: FFun({args: args, ret: null, expr: body}),
			pos: pos
		});
		return true;
	}

	/** @return A type as the host's functions name it: a type parameter, and what cannot be named, is `Dynamic`. */
	function hostType(t:Type):ComplexType {
		return switch (t) {
			case TInst(_.get().kind => KTypeParameter(_), _): macro :Dynamic;
			case TLazy(f): hostType(f());
			case TMono(r): r.get() == null ? macro :Dynamic : hostType(r.get());
			case TInst(_.get() => c, params): c.isPrivate ? macro :Dynamic : pathTo(c, params);
			case TEnum(_.get() => e, params): e.isPrivate ? macro :Dynamic : pathTo(e, params);
			case TAbstract(_.get() => a, params): a.isPrivate ? macro :Dynamic : pathTo(a, params);
			case TType(_.get() => d, params): d.isPrivate ? hostType(Context.follow(t, true)) : pathTo(d, params);
			case TFun(args, ret): TFunction([for (arg in args) arg.opt ? TOptional(hostType(arg.t)) : hostType(arg.t)], hostType(ret));
			case _: macro :Dynamic;
		}
	}

	function pathTo(type:BaseType, params:Array<Type>):ComplexType {
		var module:Array<String> = type.module.split('.');
		var name:String = module.pop();
		return TPath({pack: module, name: name, sub: type.name == name ? null : type.name, params: [for (p in params) TPType(hostType(p))]});
	}

	/** @return A type with its full path, or `Dynamic` for one that has no name a script can write. */
	function spell(t:Type):String {
		return switch (t) {
			case TLazy(f): spell(f());
			case TMono(r): r.get() == null ? 'Dynamic' : spell(r.get());
			case TInst(_.get() => {kind: KTypeParameter(_), name: name}, _): known.contains(name) ? name : 'Dynamic';
			case TInst(_.get() => {name: name = 'String' | 'Array', pack: []}, params): named(name, params);
			case TInst(_.get() => c, params): c.isPrivate || c.isExtern && c.pack[0] != 'haxe' ? 'Dynamic' : named(pathOf(c), params);
			case TEnum(_.get() => e, params): e.isPrivate ? 'Dynamic' : named(pathOf(e), params);
			case TAbstract(_.get() => a, params): spellAbstract(a, params);
			case TType(_.get() => d, params): NAMED.contains(pathOf(d)) ? named(pathOf(d), params) : spell(Context.follow(t, true));
			case TFun(args, ret): '((' + [for (arg in args) (arg.opt ? '?' : '') + spell(arg.t)].join(', ') + ') -> ' + spell(ret) + ')';
			case TAnonymous(_.get() => shape) if (depth < DEPTH && shape.fields.length > 0):
				depth++;
				var fields:String = [for (field in shape.fields) (field.meta.has(':optional') ? '?' : '') + field.name + ':' + spell(field.type)].join(', ');
				depth--;
				'{$fields}';
			case _: 'Dynamic';
		}
	}

	function spellAbstract(a:AbstractType, params:Array<Type>):String {
		var path:String = pathOf(a);

		return switch (path) {
			case 'Null' | 'Int' | 'Float' | 'Bool' | 'Void' | 'EnumValue': named(path, params);
			case 'haxe.ds.Map': named('Map', params);
			case _ if (path == pathOf(type)): named(type.name, params);
			case _ if (WHOLE.contains(path)): 'Int';
			case _ if (BROKEN.contains(path)): 'Float';
			case _: a.meta.has(':coreType') || a.isPrivate && !parts.contains(path) ? 'Dynamic' : named(path, params);
		}
	}

	function named(path:String, params:Array<Type>):String {
		return path + (params.length == 0 ? '' : '<' + [for (param in params) spell(param)].join(', ') + '>');
	}
}
#end
