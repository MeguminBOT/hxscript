package hxscript.macro;

#if macro
import haxe.macro.Context;
import haxe.macro.Type;
import haxe.macro.TypeTools;

/**
 * Writes down what the members of every class of the build take and hold, for `types.Members` to read. A running
 * program does not know that of its classes, and Haxe goes by it: a bare `X` handed to a function that takes a
 * `FlxAxes` is that constant.
 *
 * The first line holds the names the others mention, by their place. The second holds the names of members that give a
 * value of an abstract, and the third those of members that take or hold one which functions of its abstract can make, or a class.
 * Each line after that is one class, enum or structure.
 */
class Members {
	static inline var DIGITS:String = '0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ';

	/** Abstracts of the library that are not told apart from what lies underneath by the members they have. */
	static final PLAIN:Array<String> = [
		'Int', 'Float', 'Bool', 'Void', 'Single', 'UInt', 'Dynamic', 'Any', 'Class', 'Enum', 'EnumValue', 'haxe.ds.Map', 'haxe.ds.Vector', 'haxe.Rest',
		'haxe.Function', 'haxe.Constraints.Function'
	];

	var names:Array<String> = [];
	var places:Map<String, String> = [];
	var lines:Array<String> = [];
	var structures:Map<String, Bool> = [];

	/** The typedefs being written, so one that names itself ends. */
	var opened:Array<String> = [];
	var boxed:Map<String, Bool> = [];
	var making:Map<String, Bool> = [];

	function new() {}

	/**
	 * @param types Every type of the build.
	 * @return What is written down of them.
	 */
	public static function write(types:Array<ModuleType>):String {
		var members:Members = new Members();
		for (type in types)
			switch (type) {
				case TClassDecl(_.get() => cls) if (!cls.isExtern && cls.pack[0] != 'hxscript' && !cls.kind.match(KAbstractImpl(_))):
					members.addClass(cls);
				case TEnumDecl(_.get() => type) if (!type.isExtern && type.pack[0] != 'hxscript'):
					members.addEnum(type);
				case _:
			}
		return [members.names.join(','), [for (name in members.boxed.keys()) name].join(','), [for (name in members.making.keys()) name].join(',')].concat(members.lines).join('\n');
	}

	static function pathOf(type:BaseType):String {
		return type.pack.concat([type.name]).join('.');
	}

	static function paramsOf(type:BaseType):String {
		return [for (param in type.params) param.name].join(',');
	}

	function addClass(cls:ClassType):Void {
		var overridden:Array<String> = [for (field in cls.overrides) field.get().name];
		var out:StringBuf = new StringBuf();
		if (cls.constructor != null) {
			out.add('new.' + written(cls.constructor.get().type));
			if (isTaking(cls.constructor.get().type))
				making.set('new', true);
		}
		for (field in cls.fields.get())
			if (!overridden.contains(field.name))
				out.add(member(field, '.'));
		for (field in cls.statics.get())
			out.add(member(field, '!'));

		var above:Array<Type> = cls.superClass == null ? [] : [TInst(cls.superClass.t, cls.superClass.params)];
		if (cls.isInterface)
			above = [for (one in cls.interfaces) TInst(one.t, one.params)];
		lines.push('${pathOf(cls)};${paramsOf(cls)};${above.map(written).join('')};$out');
	}

	/** @return A member with its type. What stands behind a property is left out, which the property tells. */
	function member(field:ClassField, mark:String):String {
		if (StringTools.startsWith(field.name, 'get_') || StringTools.startsWith(field.name, 'set_'))
			return '';
		if (isBoxed(field.type) || field.type.match(TFun(_, isBoxed(_) => true)))
			boxed.set(field.name, true);
		if (isTaking(field.type) || field.kind.match(FVar(_, _)) && isMade(field.type))
			making.set(field.name, true);
		return field.name + mark + written(field.type);
	}

	function addEnum(type:EnumType):Void {
		var out:String = [
			for (name in type.names)
				switch (type.constructs.get(name).type) {
					case TFun(args, _): '$name!${written(TFun(args, Context.getType('Void')))}';
					case _: continue;
				}
		].join('');
		for (name in type.names)
			if (isTaking(type.constructs.get(name).type))
				making.set(name, true);
		if (out.length > 0)
			lines.push('${pathOf(type)};${paramsOf(type)};;$out');
	}

	/**
	 * @return Whether a function takes a value of an abstract that has functions which make one of something else, or a class,
	 *         also in a list, in a structure or from a function.
	 */
	static function isTaking(t:Type):Bool {
		return switch (t) {
			case TLazy(f): isTaking(f());
			case TFun(args, _): Lambda.exists(args, arg -> isMade(arg.t));
			case _: false;
		}
	}

	static function isMade(t:Type):Bool {
		return switch (t) {
			case TLazy(f): isMade(f());
			case TType(_, _): isMade(TypeTools.follow(t, true));
			case TMono(_.get() => inner) if (inner != null): isMade(inner);
			case TAbstract(_.get() => {name: 'Null', pack: []}, [inner]): isMade(inner);
			case TAbstract(_.get() => {name: 'Class', pack: []}, _): true;
			case TAbstract(_.get() => {name: 'Rest', pack: ['haxe']}, [inner]) | TInst(_.get() => {name: 'Array', pack: []}, [inner]): isClass(inner);
			case TAbstract(_.get() => {name: 'Map', pack: ['haxe', 'ds']}, [_, inner]): isClass(inner);
			case TAbstract(_.get() => type, _): isKnown(type) && !PLAIN.contains(pathOf(type)) && Lambda.exists(type.from, one -> one.field != null);
			case TAnonymous(_.get() => shape): Lambda.exists(shape.fields, field -> isClass(field.type));
			case TFun(_, ret): isClass(ret);
			case _: false;
		}
	}

	/** @return Whether a type is that of a class. */
	public static function isClass(t:Type):Bool {
		return switch (t) {
			case TLazy(f): isClass(f());
			case TType(_, _): isClass(TypeTools.follow(t, true));
			case TMono(_.get() => inner) if (inner != null): isClass(inner);
			case TAbstract(_.get() => {name: 'Null', pack: []}, [inner]): isClass(inner);
			case TAbstract(_.get() => {name: 'Class', pack: []}, _): true;
			case _: false;
		}
	}

	/** @return Whether the values of a type are of an abstract that has members of its own. */
	static function isBoxed(t:Type):Bool {
		return switch (t) {
			case TLazy(f): isBoxed(f());
			case TType(_, _): isBoxed(TypeTools.follow(t, true));
			case TMono(_.get() => inner) if (inner != null): isBoxed(inner);
			case TAbstract(_.get() => {name: 'Null', pack: []}, [inner]): isBoxed(inner);
			case TAbstract(_.get() => type, _): isKnown(type) && !PLAIN.contains(pathOf(type));
			case _: false;
		}
	}

	static function isKnown(type:AbstractType):Bool {
		return !['cpp', 'hl', 'js', 'python', 'neko', 'eval'].contains(type.pack[0]) && !type.meta.has(':coreType');
	}

	/** @return The place of a name in the first line. */
	function place(name:String):String {
		var known:Null<String> = places.get(name);
		if (known != null)
			return known;

		var at:Int = names.push(name) - 1;
		var out:String = ';';
		do {
			out = DIGITS.charAt(at % DIGITS.length) + out;
			at = Std.int(at / DIGITS.length);
		} while (at > 0);
		places.set(name, out);
		return out;
	}

	/** @return A name with what is given for its type parameters. */
	function named(letter:String, name:String, params:Array<Type>):String {
		return params.length == 0 ? letter + place(name) : letter.toUpperCase() + place(name) + params.map(written).join('') + '>';
	}

	function written(t:Type):String {
		return switch (t) {
			case null: 'd';
			case TLazy(f): written(f());
			case TMono(r): written(r.get());
			case TType(_.get() => type, params): ofTypedef(t, type, params);
			case TEnum(_.get() => type, params): named('c', pathOf(type), params);
			case TInst(_.get() => {kind: KTypeParameter(_), name: name}, _): 'p' + place(name);
			case TInst(_.get() => {name: 'String', pack: []}, _): 's';
			case TInst(_.get() => {name: 'Array', pack: []}, [of]): 'a' + written(of);
			case TInst(_.get() => type, params): named('c', pathOf(type), params);
			case TAbstract(_.get() => type, params): ofAbstract(type, params);
			case TFun(args, ret): '(' + [for (arg in args) (arg.opt ? '?' : '') + written(arg.t)].join('') + ')' + written(ret);
			case TAnonymous(_.get() => shape): fieldsOf(shape);
			case TDynamic(_): 'd';
		}
	}

	function ofTypedef(t:Type, type:DefType, params:Array<Type>):String {
		var path:String = pathOf(type);
		if (['Iterable', 'Iterator', 'KeyValueIterable', 'KeyValueIterator'].contains(path))
			return named('c', path, params);

		return switch (type.type) {
			case TAnonymous(_.get() => shape):
				if (!structures.exists(path)) {
					structures.set(path, true);
					lines.push('=$path;${paramsOf(type)};${fieldsOf(shape)}');
				}
				named('t', path, params);
			case _ if (opened.contains(path)):
				'd';
			case _:
				opened.push(path);
				var out:String = written(TypeTools.follow(t, true));
				opened.pop();
				out;
		}
	}

	function ofAbstract(type:AbstractType, params:Array<Type>):String {
		return switch (pathOf(type)) {
			case 'Int': 'i';
			case 'Float' | 'Single': 'f';
			case 'Bool': 'b';
			case 'Void': 'v';
			case 'Dynamic': 'd';
			case 'Any': 'y';
			case 'Null': 'n' + written(params[0]);
			case 'haxe.ds.Map': named('c', 'Map', params);
			case path: isKnown(type) || PLAIN.contains(path) ? named('c', path, params) : 'd';
		}
	}

	function fieldsOf(shape:AnonType):String {
		return '{' + [for (field in shape.fields) (field.meta.has(':optional') ? '?' : '') + field.name + '.' + written(field.type)].join('') + '}';
	}
}
#end
