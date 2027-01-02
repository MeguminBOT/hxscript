package hxscript.compile;

#if (hxscript_cppia || hxscript_hl)
import hxscript.compile.Frame.Local;
import hxscript.compile.Kind;
import hxscript.compile.Names.Named;
import hxscript.runtime.Gaps.Gap;
import hxscript.runtime.Interp;
import hxscript.runtime.Origin;
import hxscript.syntax.Expr;
import hxscript.syntax.ExprTools;
import hxscript.syntax.Site;
import hxscript.types.ArgumentTools;
import hxscript.types.Externs;
import hxscript.types.ScriptedAbstract;
import hxscript.types.ScriptedClass;
import hxscript.types.ScriptedEnum;
import hxscript.types.ScriptedInterface;
import hxscript.types.ScriptedTypedef;
import hxscript.types.TypeCollection;
import hxscript.types.TypeTools;

/** Reaches locals, fields, statics and elements. */
@:access(hxscript.types.ScriptedClass)
@:access(hxscript.types.ScriptedInterface)
@:access(hxscript.types.ScriptedAbstract)
@:access(hxscript.runtime.Interp)
class Access {
	var body:Body;

	/** @param body The function it works for. */
	public function new(body:Body) {
		this.body = body;
	}

	/**
	 * @param e What stands before `=`.
	 * @return The place it means.
	 */
	public function placeOf(e:Expr):Place {
		body.at = e.pos;
		return switch (e.e) {
			case EParent(inner): placeOf(inner);
			case EMeta(name, _, inner):
				var before:Int = body.bare;
				if (name == ':bypassAccessor')
					body.bare = before + 1;
				var made:Place = placeOf(inner);
				body.bare = before;
				made;
			case EIdent('this') if (body.local('this') == null): throw new Unsupported('an assignment to this', e.pos);
			case EIdent(name):
				var known:Null<Local> = body.local(name);
				known == null ? named(name, body.names.find(name)) : local(known);
			case EField(owner, name, _): fieldOf(owner, name);
			case EArray(owner, index): element(owner, index);
			case _: throw new Unsupported('an assignment to something that cannot be assigned to', e.pos);
		}
	}

	/**
	 * Puts a value somewhere.
	 *
	 * @param target The place as it is written.
	 * @param e The value.
	 * @param isDropped Whether nobody asks for what that gives.
	 * @return What it gives. Null that a map was given is 0 or false there where it holds numbers or truth values, see `Origin.firmBack`.
	 */
	public function assign(target:Expr, e:Expr, isDropped:Bool = false):Term {
		var from:Position = body.at;
		if (isSafe(target))
			return safely({e: EBinop('=', target, e), pos: from}, null);

		var place:Place = placeOf(target);
		var mark:Int = body.out.length;
		var given:Term = body.value(e, wantedIn(place, e));
		body.at = from;
		if (given.kind == KNever)
			return given;

		var isKeyed:Bool = place.isIndexed || isOfMap(place);
		if (isBegun(place))
			given = body.firmed(given, e, false, isKeyed);
		else if (isKeyed && Types.mayBeNull(given.kind))
			place.isOpen = place.isOpen || body.isHandedOn(e);
		else if (place.isOpen && Origin.isTakingOn(e))
			given = body.firmed(given, e);
		var isLeft:Bool = place.isOpen && Types.isAnything(given.kind) && Types.isBasic(Types.solid(place.kind)) && body.isLeftThere(e);
		given = isLeft ? body.convert.open(given) : place.fitted(given);
		place.keep(mark);
		var made:Term = place.write(given);
		return isKeyed && !isDropped && (place.isOpen || Types.mayBeNull(made.kind)) ? body.withoutNull(made, target, true) : made;
	}

	/** @return Whether a place is the value of a key in a map. */
	static inline function isOfMap(place:Place):Bool {
		return place.parts.length > 0 && Types.solid(place.parts[0].kind).match(KMap(_, _));
	}

	/**
	 * @return What is wanted of something that is put in a place. That is nothing for a choice where a map or a function of an
	 *         abstract takes a value of an abstract: Haxe looks for that function by what is written, and converts it as a whole.
	 */
	static function wantedIn(place:Place, e:Expr):Null<Kind> {
		var wanted:Kind = place.takes ?? place.kind;
		var isServed:Bool = place.isIndexed || isOfMap(place);
		return isServed && Types.isAbstract(wanted) && ExprTools.isChoice(e) ? null : wanted;
	}

	/** @return Whether only what a place began with tells what it holds, and not what is known of it here. */
	static inline function isBegun(place:Place):Bool {
		return place.local == null ? Types.isOpen(place.kind) : !place.local.isWritten;
	}

	/** Works out something with what a place holds, and puts it back there. */
	public function change(op:String, target:Expr, e:Expr):Term {
		var from:Position = body.at;
		if (isSafe(target))
			return safely({e: EBinop('$op=', target, e), pos: from}, null);

		var place:Place = placeOf(target);
		body.at = from;
		place.hold();
		var now:Term = body.asParameter(target, present(place));

		if (op == '??')
			return fillIn(place, now, e);

		var terms:Array<Term> = [now];
		var mark:Int = body.out.length;
		terms.push(body.value(e));
		body.at = from;
		body.keep(terms, 1, mark);

		var made:Null<Term> = Types.isAbstract(now.kind) ? body.abstracts.change(op, place, terms) : null;
		if (made != null)
			return made;

		made = body.operators.between(op, terms, target, e);
		if (op == '+' && Types.isAnything(terms[1].kind) && isBegun(place) && Types.solid(body.told(target) ?? KUnknown) == KInt)
			made = body.convert.to(made.as(KAny, false), KInt);
		return place.write(place.fitted(made));
	}

	/** @return What a place that is about to be changed holds. Of two direct accesses the write is the first. */
	function present(place:Place):Term {
		var isBare:Bool = place.isBare;
		place.isBare = isBare && body.takeBare();
		var now:Term = place.read();
		place.isBare = isBare;
		return now;
	}

	/** Reads `??=`, which only writes where nothing is yet. */
	function fillIn(place:Place, now:Term, e:Expr):Term {
		if (now.isSure && Types.isBasic(now.kind))
			return now;

		var from:Position = body.at;
		var held:Term = body.hold(now);
		var made:Null<Term> = null;
		var out:Array<Expr> = body.aside(function():Void {
			var given:Term = body.value(e, wantedIn(place, e));
			body.at = from;
			if (isBegun(place))
				given = body.firmed(given, e, false, place.isIndexed || isOfMap(place));
			made = given.kind == KNever ? given : place.write(place.fitted(given));
		});

		var known:Term = held.kind == KNothing ? held.as(KNever, true) : held.as(Types.solid(held.kind), held.isSure && !Types.isBasic(Types.solid(held.kind)));
		return body.joined(body.convert.isNull(held), {out: out, term: made}, {out: [], term: known}, null);
	}

	/** Counts a place up or down. */
	public function step(target:Expr, isPrefix:Bool, by:Int, isDropped:Bool = false):Term {
		var from:Position = body.at;
		if (isSafe(target))
			return safely({e: EUnop(by > 0 ? '++' : '--', isPrefix, target), pos: from}, null);

		var place:Place = placeOf(target);
		body.at = from;
		place.hold();

		var now:Term = body.asParameter(target, present(place));
		if (Types.isAbstract(now.kind)) {
			var made:Null<Term> = body.abstracts.step(place, now, isPrefix, by, isDropped);
			if (made != null)
				return made;
		}
		isPrefix = isPrefix || isDropped;

		if (now.isSure && now.kind.match(KNull(_)))
			now = body.convert.to(now, Types.solid(now.kind));
		now = body.operators.counted(now, target);
		var old:Term = isPrefix ? now : body.hold(now);
		var next:Term = body.operators.between(by > 0 ? '+' : '-', [old, body.whole(1)], target, target);
		var made:Term = place.write(place.fitted(next));
		if (isPrefix)
			return made;

		body.drop(made);
		return old;
	}

	/** @return The place a local is. */
	public function local(known:Local):Place {
		known.isUsed = true;

		if (known.kept != null) {
			var at:Expr = body.mk(EField(body.mk(EIdent(World.nameOf(body.shape.declared))), known.kept, false));
			return new Place(body, [], known.kind, parts -> body.make(at.e, known.kind, known.isSure),
				(parts, v) -> body.make(EBinop('=', at, v.e), known.kind, known.isSure));
		}

		if (known.get != null || known.set != null)
			throw new Unsupported('a local property', body.at);

		var at:ExprDef = known.isCell ? EArray(body.mk(EIdent(known.id)), body.whole(0).e) : EIdent(known.id);
		var made:Place = new Place(body, [], known.kind, parts -> body.make(at, known.kind, known.isSure),
			(parts, v) -> body.make(EBinop('=', body.make(at, known.kind, known.isSure).e, v.e), known.kind, known.isSure));
		made.local = known;
		return made;
	}

	/** @return A place that can only be read. */
	public function fixed(term:Term):Place {
		return new Place(body, [], term.kind, parts -> term, null);
	}

	/**
	 * @param name A name that is no local.
	 * @param what What it stands for, or null when nothing has it.
	 * @return The place it means.
	 */
	public function named(name:String, what:Null<Named>):Place {
		var isBare:Bool = what != null && what.match(NMember(_, _) | NStatic(_, _) | NHosted(_) | NField(_, _)) && body.takeBare();
		var made:Place = switch (what) {
			case null if (name == 'Class' || name == 'Enum' || name == 'Dynamic'): fixed(body.helper('type', [body.text(name)], KUnknown, false));
			case null: throw new Unsupported('Unknown identifier: $name', body.at);
			case NMember(holder, field): ofInstance(body.self(), holder, field, body.paramsAt(holder));
			case NStatic(holder, field): ofClass(holder, field);
			case NHosted(field): open(body.self(), field);
			case NType(type): fixed(typeTerm(type));
			case NField(type, field): ofHost(type, field);
			case NConstructor(type, constructor): fixed(this.constructor(type, constructor, null));
			case NBound: global(name);
		}
		made.isBare = isBare;
		return made;
	}

	/** @return Something the host has put into reach by its name, of which an instance that gives it another value has its own. */
	function global(name:String):Place {
		if (body.isStatic)
			return new Place(body, [], KUnknown, parts -> body.make(EIdent(name), KUnknown, false), function(parts:Array<Term>, v:Term):Term {
				if (body.world.hasRelatives(body.shape))
					throw new Unsupported('$name, which the host has put into reach, is given another value by a class with others above or below it', body.at);
				return body.make(EBinop('=', body.mk(EIdent(name)), v.e), v.kind, v.isSure);
			});

		inline function own():Expr
			return body.mk(EField(body.self().e, name + World.OWN, false));

		return new Place(body, [], KUnknown, function(parts:Array<Term>):Term {
			var given:Expr = body.mk(EIdent(name));
			if (!body.world.keepsOwn(body.shape, name))
				return new Term(given.e, given.pos, KUnknown, false);

			var isPlain:Expr = body.mk(EBinop('==', guarded(body.self(), o -> body.make(EField(o.e, name + World.OWN, false), KUnknown, false)).e, body.mk(EIdent('null'))));
			return body.make(ETernary(isPlain, given, body.mk(EArray(own(), body.whole(0).e))), KUnknown, false);
		}, function(parts:Array<Term>, v:Term):Term {
			body.world.rebind(body.shape, name);
			var held:Term = body.hold(body.convert.open(v));
			body.put(EBinop('=', own(), body.mk(EArrayDecl([held.e]))));
			return held;
		});
	}

	/** @return A type as a value. */
	public function typeTerm(type:Dynamic):Term {
		type = unalias(type);
		if (type is ScriptedAbstract)
			body.world.rulesOf(cast type);
		return body.make(EIdent(World.nameOf(type)), KType(type));
	}

	/** @return What a typedef stands for, and any other type as it is. */
	public static function unalias(type:Dynamic):Dynamic {
		if (!(type is ScriptedTypedef))
			return type;

		var alias:Dynamic = (cast type : ScriptedTypedef).alias;
		if (alias == null)
			throw new Unsupported('${(cast type : ScriptedTypedef).path} as a value');
		return unalias(alias);
	}

	/**
	 * @param e An expression.
	 * @return The names it is made of, or null when there is something else in it or when it begins with something that has a
	 *         value.
	 */
	function pathOf(e:Expr):Null<Array<String>> {
		var dotted:Null<String> = ScriptedClass.dotted(e);
		if (dotted == null)
			return null;

		var path:Array<String> = dotted.split('.');
		var head:String = path[0];
		return head == 'this' || head == 'super' || body.local(head) != null || body.names.own(head) != null || body.names.hosts(head) ? null : path;
	}

	/**
	 * @param e An expression.
	 * @param behind The name behind the dot that follows, if one does.
	 * @return The type it names, or null when it is anything else.
	 */
	public function typeNamedBy(e:Expr, ?behind:String):Dynamic {
		switch (e.e) {
			case EParent(inner):
				return typeNamedBy(inner, behind);

			case EIdent(name):
				if (pathOf(e) == null)
					return null;
				return switch (body.names.find(name)) {
					case NType(type): behind != null && isValueBefore(name, behind) ? null : type;
					case _: null;
				}

			case EField(owner, name, _):
				var path:Null<Array<String>> = pathOf(e);
				if (path == null || !TypeTools.isTypeIdentifier(name))
					return null;

				var above:Dynamic = typeNamedBy(owner, name);
				if (above != null)
					return body.names.staticOf(above, name) != null ? null : body.names.typeOf(path);
				return body.names.typeOf(path);

			case _:
				return null;
		}
	}

	/**
	 * Tells which one is meant in front of a dot where a type and a value have the same name, as `Interp.typeBefore` does.
	 *
	 * @param name The name.
	 * @param behind The one behind the dot.
	 * @return Whether it is the value.
	 */
	function isValueBefore(name:String, behind:String):Bool {
		switch (body.names.value(name)) {
			case null | NType(_):
				return false;
			case NConstructor(type, of) if (behind != 'match'):
				return body.calls.isBrought(constructor(type, of, null).kind, behind);
			case NStatic(holder, field) if (holder.of != null && holder.of.constants.contains(field.name)):
				var rules:Rules = body.world.rulesOf(holder.of);
				return rules.member(behind) != null || rules.forwards(behind) || rules.operators.exists('.')
					|| body.calls.isBrought(body.world.held(holder, field), behind);
			case _:
				return true;
		}
	}

	/**
	 * Reads a name behind a dot.
	 *
	 * @param e The whole expression.
	 * @param want What is wanted in its place, if that is known.
	 * @return What it gives.
	 */
	public function field(e:Expr, want:Null<Kind>):Term {
		if (isSafe(e))
			return safely(e, want);

		return switch (e.e) {
			case EField(owner, name, _):
				var type:Dynamic = typeNamedBy(e);
				type == null ? fieldOf(owner, name).read() : typeTerm(type);
			case _: throw new Unsupported('not a field', e.pos);
		}
	}

	/** @return The place a name behind a dot means. */
	function fieldOf(owner:Expr, name:String):Place {
		var from:Position = body.at;
		if (owner.e.match(EIdent('super')))
			return ofBase(name);

		var type:Dynamic = typeNamedBy(owner, name);
		if (type != null)
			return ofType(type, name);

		var bare:Int = body.bare;
		var mark:Int = body.out.length;
		var held:Term = body.value(owner);
		body.at = from;

		if (body.abstracts.isChangedBySetting(held.kind, name)) {
			body.out.resize(mark);
			body.bare = bare;
			var home:Null<Place> = body.abstracts.homeOf(owner);
			if (home != null)
				home.hold();
			var now:Term = home == null ? body.hold(body.value(owner)) : home.read();
			body.at = from;
			return body.abstracts.member(now.as(held.kind, now.isSure), name, home);
		}
		return member(held, name);
	}

	/** @return What a base makes of a member. */
	public function ofBase(name:String):Place {
		var above:Null<Shape> = body.shape.above;
		var holder:Null<Shape> = above == null ? null : above.holderOf(name);
		if (holder == null)
			throw new Unsupported('super.$name', body.at);

		var field:FieldDecl = holder.members.get(name);
		switch (field.kind) {
			case KVar(v):
				var kind:Kind = body.world.held(holder, field);
				var isSure:Bool = v.type != null && !Types.isUnplaced(kind);
				var base:Expr = body.mk(EIdent('super'));
				var made:Place = null;
				made = new Place(body, [], kind, function(parts:Array<Term>):Term {
					made.isGot = v.get == 'get';
					return made.isGot ? body.make(ECall(body.mk(EField(base, 'get_$name', false)), []), kind, isSure) : ofInstance(body.self(), holder, field, body.paramsAt(holder)).read();
				}, function(parts:Array<Term>, given:Term):Term {
					if (made.isLeft)
						return ofInstance(body.self(), holder, field, body.paramsAt(holder)).leave(given);
					return v.set == 'set' ? body.make(ECall(body.mk(EField(base, 'set_$name', false)), [given.e]), kind, isSure) : ofInstance(body.self(), holder, field, body.paramsAt(holder)).write(given);
				});
				return made;
			case KFunction(_):
				throw new Unsupported('super.$name as a value', body.at);
		}
	}

	/**
	 * @param type A type.
	 * @param name A name behind it.
	 * @return The place that is.
	 */
	public function ofType(type:Dynamic, name:String):Place {
		type = unalias(type);
		if (name == 'new')
			return fixed(body.calls.maker(type));
		var found:Null<Named> = body.names.staticOf(type, name);
		if (found != null)
			return named(name, found);
		if (body.calls.isBrought(KType(type), name))
			return fixed(body.calls.brought(typeTerm(type), name));
		throw new Unsupported('${TypeTools.pathOf(type)} has no field $name', body.at);
	}

	/**
	 * @param owner A value.
	 * @param name A name behind it.
	 * @return The place that is.
	 */
	public function member(owner:Term, name:String):Place {
		if (Types.solid(owner.kind).match(KType(_)))
			return memberOf(owner, name);

		var isBare:Bool = body.takeBare();
		var made:Place = memberOf(owner, name);
		made.isBare = isBare;
		return made;
	}

	/** @return What a member holds that an object of a script's class or behind a script's interface has, or null when it has none. */
	public function kindIn(owner:Kind, name:String):Null<Kind> {
		return switch (Types.solid(owner)) {
			case KClass(type, params):
				var holder:Null<Shape> = body.world.shapeOf(type).holderOf(name);
				holder == null ? null : Types.substitute(body.world.held(holder, holder.members.get(name)),
					Types.bind(holder.declaration().params, Types.asBase(type, params, holder.type) ?? []));
			case KInterface(type, params): Types.memberKind(type, params, name);
			case _: null;
		}
	}

	/** Finds a field like `member`, for one that is no access of its own. */
	public function memberOf(owner:Term, name:String):Place {
		switch (Types.solid(owner.kind)) {
			case KNever:
				return fixed(owner);
			case KType(type):
				return ofType(type, name);
			case KClass(type, params):
				var holder:Null<Shape> = body.world.shapeOf(type).holderOf(name);
				if (holder != null)
					return ofInstance(owner, holder, holder.members.get(name), Types.asBase(type, params, holder.type) ?? []);
				if (body.world.shapeOf(type).host == null && !body.calls.isBrought(owner.kind, name))
					throw new Unsupported('${type.path} has no field $name', body.at);
				return open(owner, name);
			case KInterface(type, params):
				return ofInterface(owner, type, params, name);
			case KStructure(shape):
				var kind:Null<Kind> = shape.kindOf(name);
				if (kind == null)
					return open(owner, name);
				return kept(new Place(body, [owner], kind, parts -> body.make(EField(parts[0].e, name, false), kind, false),
					(parts, v) -> store(parts[0], name, v, kind)));
			case KAbstract(_, _):
				return body.abstracts.member(owner, name);
			case KParameter(_, by) if (by != null):
				return memberOf(owner.bounded(), name);
			case KNothing:
				return fixed(body.nothing());
			case KVoid:
				throw new Unsupported('a field of something that has no value', body.at);
			case KCaught(raised):
				return ofCaught(owner, raised, name);
			case _:
				return open(owner, name);
		}
	}

	/** @return What an untyped `catch` holds is asked first, and the exception around it then. */
	function ofCaught(owner:Term, raised:String, name:String):Place {
		if (!Patterns.answersCaught(name))
			return open(owner, name);

		var asked:Term = body.helper('raised', [owner.as(KUnknown, false), body.make(EIdent(raised), KUnknown, false), body.text(name)], KUnknown, false);
		return open(asked, name);
	}

	/** @return A field only the value itself knows. */
	function open(owner:Term, name:String):Place {
		var known:Null<Kind> = Known.fieldOf(owner.kind, name);
		if (known != null && owner.isSure)
			return new Place(body, [owner], known, parts -> guarded(parts[0], o -> body.make(EField(o.e, name, false), known, !Types.isUnplaced(known))), null);

		var isOpen:Bool = Types.isOpen(owner.kind);
		var holders:Array<Dynamic> = known == null ? body.calls.holdersOf(owner.kind, name) : [];
		if (holders.length > 0 && (!isOpen || body.calls.forAnything(owner.kind, name) != null))
			return fixed(body.calls.brought(owner, name));

		var kind:Kind = known ?? told(Known.hosted(owner.kind, name, body.shape.scope), Known.isFilled(owner.kind)) ?? Types.within(owner.kind);
		var made:Place = null;
		made = new Place(body, [owner], kind, parts -> holders.length > 0 ? body.helper('eitherOf', [parts[0], body.text(name)].concat(body.calls.asked(name, holders)), kind, false)
			: isPacking(name, kind) && !made.isBare ? body.helper('valueOf', [parts[0], body.text(name)], kind, false)
			: straight(made, body.make(EField(parts[0].e, name, false), kind, false)),
			(parts, v) -> made.isBare && !(made.isLeft && isGiven(owner.kind, name))
				? body.make(EBinop('=', straight(made, body.make(EField(parts[0].e, name, false), v.kind)).e, v.e), v.kind, v.isSure)
				: store(parts[0], name, v, KUnknown));
		made.isHosted = true;
		return made;
	}

	/** @return Whether a member of an object of the host comes from a getter. */
	function isGiven(kind:Kind, name:String):Bool {
		return switch (Types.solid(kind)) {
			case KHost(path, _): Calls.hasHosted(Type.resolveClass(path), 'get_$name');
			case KClass(type, _): Calls.hasHosted(body.world.shapeOf(type).host, 'get_$name');
			case _: false;
		}
	}

	/** @return Whether a member may be a function of the host that takes any number of arguments. */
	static function isPacking(name:String, kind:Kind):Bool {
		return ArgumentTools.gathers(name) && (Types.isOpen(kind) || Types.solid(kind).match(KCallable(_, _)));
	}

	/**
	 * @param kind What a member of the host holds, or null.
	 * @param isFilled Whether it is told what its class has for type parameters.
	 * @return That, as far as a script can go by it: a type parameter of the host tells nothing.
	 */
	static function told(kind:Null<Kind>, isFilled:Bool = false):Null<Kind> {
		return kind == null || Types.isFree(kind) && !(isFilled && !kind.match(KCallable(_, _) | KParameter(_, _))) ? null : Types.loosened(kind);
	}

	/** Writes a field of something that only the value itself knows, which must not be null. */
	function store(owner:Term, name:String, v:Term, kind:Kind):Term {
		if (body.isPresent(owner))
			return body.make(EBinop('=', body.mk(EField(owner.e, name, false)), v.e), v.kind, v.isSure);
		return body.helper('assign', [owner, body.text(name), v], v.kind, false);
	}

	/** Refuses what the script may not reach. */
	public function reach(holder:Shape, name:String):Void {
		var declaring:Null<ScriptedClass> = body.isAdmitted ? null : holder.type.privateOwnerOf(name);
		var own:ScriptedClass = body.shape.type;
		var isBeside:Bool = declaring != null && declaring.module != null && declaring.module == own.module && declaring.module.moduleFields == declaring;
		if (declaring != null && !isBeside && !declaring.lets(own, name, body.member))
			throw new Unsupported('Cannot access private field $name of ${declaring.path}', body.at);
	}

	/** @return Whether what only the class of a member may do with it may be done here as well. */
	function isAllowed(holder:Shape, name:String):Bool {
		return body.isAdmitted || holder.type.lets(body.shape.type, name, body.member);
	}

	/** @return Whether the function being read is the accessor `prefix` of a property, for which the property is what lies behind it. */
	function isAccessor(place:Place, prefix:String, name:String, isOwn:Bool):Bool {
		return place.isBare || isOwn && body.name == prefix + name;
	}

	/** @return A field of something the host has, read or written without its accessors when the access is a direct one. */
	function straight(place:Place, term:Term):Term {
		return place.isBare ? new Term(EMeta(':bypassAccessor', null, term.e), term.e.pos, term.kind, term.isSure) : term;
	}

	/**
	 * @param owner An instance.
	 * @param holder The class that declares the member.
	 * @param field The member.
	 * @param params What is given for the type parameters of that class.
	 * @return The place that is.
	 */
	public function ofInstance(owner:Term, holder:Shape, field:FieldDecl, params:Array<Kind>):Place {
		var name:String = field.name;
		var isOwn:Bool = body.isSelf(owner);
		if (!isOwn)
			reach(holder, name);

		var bound:Map<String, Kind> = Types.bind(holder.declaration().params, params);
		var written:Kind = body.world.held(holder, field);
		var kind:Kind = Types.substitute(written, bound);

		switch (field.kind) {
			case KFunction(fn):
				var isCovering:Bool = holder.host != null && Calls.hasHosted(holder.host, name) && Lower.takesRest(body.world.parameters(fn.args, holder.scope));
				return new Place(body, [owner], kind, parts -> guarded(parts[0], function(o:Term):Term {
					if (!isCovering)
						return body.make(EField(o.e, name, false), kind, true);
					var fixed:Term = body.hold(o);
					return body.make(Lower.gathering(body.mk(EField(fixed.e, name + Lower.REST, false)), fn.args.length - 1, body.at).e, kind, true);
				}), (parts, v) -> body.make(EBinop('=', body.mk(EField(parts[0].e, name, false)), v.e), kind, true));

			case KVar(v):
				var isSure:Bool = v.type != null && !Types.isUnplaced(written);
				var isStored:Bool = ScriptedClass.isStored(field, v);

				var made:Place = null;
				made = new Place(body, [owner], kind, function(parts:Array<Term>):Term {
					if ((v.get == 'get' || v.get == 'dynamic') && !isAccessor(made, 'get_', name, isOwn)) {
						made.isGot = true;
						var alone:Null<Expr> = body.calls.alone(parts[0], 'get_$name', []);
						return alone != null ? body.make(alone.e, Types.loosened(kind), isSure) : guarded(parts[0], o -> body.make(ECall(body.mk(EField(o.e, 'get_$name', false)), []), Types.loosened(kind), isSure));
					}
					if (v.get == 'never' || v.get == 'null' && !isAllowed(holder, name))
						throw new Unsupported('$name cannot be read here', body.at);
					if (!isStored)
						throw new Unsupported('$name has nothing behind it', body.at);
					return guarded(parts[0], o -> direct(body.make(EField(o.e, name, false), kind, isSure), v.get));
				}, function(parts:Array<Term>, given:Term):Term {
					if ((v.set == 'set' || v.set == 'dynamic') && !isAccessor(made, 'set_', name, isOwn))
						return body.make((body.calls.alone(parts[0], 'set_$name', [given.e]) ?? body.mk(ECall(body.mk(EField(parts[0].e, 'set_$name', false)), [given.e]))).e,
							Types.loosened(kind), isSure);
					if (!made.isLeft && (v.set == 'never' || v.set == 'null' && !isAllowed(holder, name)) || v.isFinal == true && body.name != 'new')
						throw new Unsupported('$name cannot be written here', body.at);
					if (!isStored)
						throw new Unsupported('$name has nothing behind it', body.at);
					if (Types.isLoose(given.kind, kind))
						body.world.loosen(holder, field);
					var at:Term = direct(body.make(EField(parts[0].e, name, false), kind, isSure), v.set);
					return body.make(EBinop('=', at.e, given.e), kind, isSure);
				});
				made.from = v.type == null ? v : null;
				made.isOpen = written.match(KParameter(_, _));
				return made;
		}
	}

	/** @return A field, marked as what lies behind the property where it is one. */
	function direct(term:Term, by:Null<String>):Term {
		return by == null || by == 'default' || by == 'null' ? term : new Term(EMeta(':bypassAccessor', null, term.e), term.e.pos, term.kind, term.isSure);
	}

	/**
	 * Reads something of a value that may be null, which gives null then.
	 *
	 * @param owner The value.
	 * @param read Reads it of a value that is there.
	 * @return What it gives.
	 */
	public function guarded(owner:Term, read:Term->Term):Term {
		if (body.isPresent(owner) || !owner.isSure)
			return read(owner);

		var held:Term = body.hold(owner);
		var made:Term = read(held);
		return new Term(ETernary(body.convert.isNull(held), body.mk(EIdent('null')), made.e), body.at, made.kind,
			made.isSure && !Types.isFilled(made.kind));
	}

	/** @return A member an interface asks for. */
	function ofInterface(owner:Term, type:ScriptedInterface, params:Array<Kind>, name:String):Place {
		var kind:Null<Kind> = Types.memberKind(type, params, name);
		if (kind == null)
			return open(owner, name);

		return new Place(body, [owner], kind, parts -> body.make(EField(parts[0].e, name, false), kind, false), (parts, v) -> store(parts[0], name, v, kind));
	}

	/**
	 * @param holder A class.
	 * @param field One of its statics.
	 * @return The place that is.
	 */
	public function ofClass(holder:Shape, field:FieldDecl):Place {
		var name:String = field.name;
		if (holder.isReceiver(name))
			return body.abstracts.ofSelf(holder, field);
		if (holder != body.shape)
			reach(holder, name);

		var kind:Kind = body.world.held(holder, field);
		if (holder.of != null && holder.of.constants.contains(name)) {
			var known:Null<Term> = literal(holder.type.__vars.get(name)?.r);
			if (known != null)
				return fixed(body.convert.to(known, Types.plain(kind)).as(kind, true));
		}

		var owner:Expr = body.mk(EIdent(World.nameOf(holder.declared)));

		switch (field.kind) {
			case KFunction(_):
				return new Place(body, [], kind, parts -> body.make(EField(owner, name, false), kind, true),
					(parts, v) -> body.make(EBinop('=', body.mk(EField(owner, name, false)), v.e), kind, true));

			case KVar(v):
				var isConstant:Bool = ScriptedClass.isConstantField(field);
				var isSure:Bool = (v.type != null || isConstant) && !Types.isUnplaced(kind) && !Types.isOpen(kind);
				var isStored:Bool = ScriptedClass.isStored(field, v);
				var isOwn:Bool = holder == body.shape;

				var made:Place = null;
				made = new Place(body, [], kind, function(parts:Array<Term>):Term {
					if ((v.get == 'get' || v.get == 'dynamic') && !isAccessor(made, 'get_', name, isOwn)) {
						made.isGot = true;
						return body.make(ECall(body.mk(EField(owner, 'get_$name', false)), []), Types.loosened(kind), isSure);
					}
					if (v.get == 'never' || v.get == 'null' && !isOwn && !isAllowed(holder, name) || !isStored)
						throw new Unsupported('$name cannot be read here', body.at);
					return direct(body.make(EField(owner, name, false), kind, isSure), v.get);
				}, function(parts:Array<Term>, given:Term):Term {
					if ((v.set == 'set' || v.set == 'dynamic') && !isAccessor(made, 'set_', name, isOwn))
						return body.make(ECall(body.mk(EField(owner, 'set_$name', false)), [given.e]), Types.loosened(kind), isSure);
					if (isConstant || !made.isLeft && v.set == 'null' && !isOwn && !isAllowed(holder, name) || !isStored)
						throw new Unsupported('$name cannot be written here', body.at);
					if (Types.isLoose(given.kind, kind))
						body.world.loosen(holder, field);
					var at:Term = direct(body.make(EField(owner, name, false), kind, isSure), v.set);
					return body.make(EBinop('=', at.e, given.e), kind, isSure);
				});
				made.from = v.type == null ? v : null;
				return made;
		}
	}

	/**
	 * @param type A class of the host.
	 * @param name One of its statics.
	 * @return The place that is.
	 */
	public function ofHost(type:Dynamic, name:String):Place {
		var constant:Null<Term> = literal(TypeCollection.constant(type, name));
		if (constant != null)
			return fixed(constant);

		var path:String = World.nameOf(type);
		var owner:Expr = body.mk(EIdent(path));
		var known:Null<Kind> = Known.staticOf(path.substr(1), name);
		var kind:Kind = known ?? told(Known.hostedBy(type, name, true, body.shape.scope)) ?? KUnknown;
		var made:Place = null;
		made = new Place(body, [], known == null ? kind : KUnknown, parts -> isPacking(name, kind) && !made.isBare ? body.helper('valueOf', [typeTerm(type), body.text(name)], kind, false)
			: straight(made, body.make(EField(owner, name, false), kind, known != null)),
			(parts, v) -> {
				var at:Term = body.make(EField(owner, name, false), v.kind);
				if (!(made.isLeft && Type.getClassFields(type).contains('get_$name')))
					at = straight(made, at);
				body.make(EBinop('=', at.e, v.e), v.kind, v.isSure);
			});
		made.isHosted = true;
		return made;
	}

	/** @return A number, a text or a condition written down, or null for anything else. */
	public function literal(v:Dynamic):Null<Term> {
		if (v == null)
			return null;
		if (v is String)
			return body.text(v);
		if (v is Bool)
			return body.truth(v);
		if (hxscript.runtime.Numbers.kind(v) == hxscript.runtime.Numbers.INT)
			return body.whole(v);
		return v is Float ? body.make(EConst(CFloat(v)), KFloat) : null;
	}

	/**
	 * @param type An enum of a script or of the host.
	 * @param name One of its constructors.
	 * @param params What is given for its type parameters, where that is known.
	 * @return The value it makes, or the function that makes one when it takes something.
	 */
	public function constructor(type:Dynamic, name:String, params:Null<Array<Kind>>):Term {
		var made:ExprDef = EField(body.mk(EIdent(World.nameOf(type))), name, false);
		if (!(type is ScriptedEnum)) {
			var kind:Kind = KHost(Type.getEnumName(type), params ?? []);
			if (isConstant(type, name))
				return body.make(made, kind);
			var takes:Null<Array<Parameter>> = Known.takesOf(type, name, params == null ? null : Types.bind(Externs.enumOf(type)?.params, params));
			if (takes == null) {
				var known:Null<Array<Parameter>> = Known.constructed(type, name, body.shape.scope);
				return body.make(made, KCallable(known ?? [], kind), known != null);
			}
			return body.make(made, KCallable(takes, params != null ? kind : KHost(Type.getEnumName(type), [for (param in Externs.enumOf(type).params) KParameter(param)])));
		}

		var owner:ScriptedEnum = cast type;
		var args:Null<Array<Argument>> = owner.constructs.get(name).arguments;
		var kind:Kind = KEnum(owner, params ?? []);
		if (args == null || args.length == 0)
			return body.make(made, kind);
		return body.make(made, KCallable(Types.parameters(args, owner.module?.interp), kind));
	}

	/** @return Whether a constructor of an enum of the host takes nothing. */
	public static function isConstant(type:Dynamic, name:String):Bool {
		for (v in Type.allEnums(type))
			if (Type.enumConstructor(v) == name)
				return true;
		return false;
	}

	/**
	 * @param want What is wanted.
	 * @param name A name.
	 * @return The value of that name among those of the enum that is wanted, or null.
	 */
	public function constructorIn(want:Kind, name:String):Null<Term> {
		var found:Null<{type:Dynamic, params:Null<Array<Kind>>}> = enumIn(want, name);
		if (found == null)
			return null;
		if (!(found.type is ScriptedAbstract))
			return constructor(found.type, name, found.params);

		var holder:Shape = body.world.shapeOfAbstract(cast found.type);
		return ofClass(holder, holder.statics.get(name)).read();
	}

	/** @return The enum or the enum abstract that is wanted, when it has a constructor or a constant of that name. */
	public function enumIn(want:Kind, name:String):Null<{type:Dynamic, params:Null<Array<Kind>>}> {
		switch (want) {
			case KNull(of):
				return enumIn(of, name);
			case KEnum(type, params):
				return type.constructs.exists(name) ? {type: type, params: params} : null;
			case KAbstract(type, _):
				if (type.constants.contains(name))
					return {type: type, params: []};
				for (from in type.from) {
					var found = enumIn(Types.kindOf(from, type.impl?.interp), name);
					if (found != null)
						return {type: found.type, params: type.isTakingOne() ? found.params : null};
				}
				return null;
			case KHost(path, params):
				var type:Null<Enum<Dynamic>> = Type.resolveEnum(path);
				return type != null && Type.getEnumConstructs(type).indexOf(name) >= 0 ? {type: type, params: params} : null;
			case _:
				return null;
		}
	}

	/** @return The place `owner[index]` is. */
	public function element(owner:Expr, index:Expr):Place {
		var from:Position = body.at;
		var mark:Int = body.out.length;
		var held:Term = body.value(owner);

		if (body.abstracts.isChangedBySetting(held.kind, null)) {
			body.out.resize(mark);
			var home:Null<Place> = body.abstracts.homeOf(owner);
			if (home != null)
				home.hold();
			var now:Term = home == null ? body.hold(body.value(owner)) : home.read();
			var at:Term = body.value(index);
			body.at = from;
			return body.abstracts.element(now.as(held.kind, now.isSure), at, home);
		}

		var terms:Array<Term> = [held];
		mark = body.out.length;
		terms.push(body.value(index));
		body.at = from;
		body.keep(terms, 1, mark);
		return elementOf(terms[0], terms[1], owner, index);
	}

	/** @return Whether an expression names somewhere a value is kept. */
	public function isPlace(e:Expr):Bool {
		return switch (e.e) {
			case EParent(inner) | EMeta(_, _, inner): isPlace(inner);
			case EIdent('null' | 'true' | 'false' | 'super' | 'abstract'): false;
			case EIdent('this'): body.local('this') != null;
			case EIdent(name): body.local(name) != null || !body.names.find(name).match(null | NType(_) | NConstructor(_, _));
			case EField(_, _, _): !isSafe(e) && typeNamedBy(e) == null;
			case EArray(_, _): !isSafe(e);
			case _: false;
		}
	}

	/**
	 * @param owner What the index or the key is asked of.
	 * @param index The index or the key.
	 * @param list The first as it is written, or null for an index that is surely within a list.
	 * @param at The second as it is written.
	 * @return The place that leads to.
	 */
	public function elementOf(owner:Term, index:Term, ?list:Expr, ?at:Expr):Place {
		owner = owner.bounded();
		if (Types.isAbstract(owner.kind)) {
			var found:Null<Place> = body.abstracts.element(owner, index);
			return found ?? elementOf(body.convert.below(owner), index, list, at);
		}

		switch (Types.solid(owner.kind)) {
			case KArray(of, isFixed) if (owner.isSure):
				var isSure:Bool = isFixed && isStoredAs(of);
				of = Types.kept(of);
				var made:Place = new Place(body, [owner, body.convert.to(index, KInt, true)], of, function(parts:Array<Term>):Term {
					var gap:Gap = list == null ? GNull : gapOf(list, at, of, true);
					if (gap == GNull && list != null && isSure && Types.isBasic(Types.plain(of)))
						return indexing('sought', parts, Types.nullable(of), true);
					return gap == GNull || isSure ? body.make(EArray(parts[0].e, parts[1].e), of, isSure)
						: indexing('element', [parts[0], parts[1], toldOf(gap, of)], of, false);
				}, function(parts:Array<Term>, v:Term):Term {
					var gap:Gap = list == null || isSure ? GNull : gapOf(list, at, of, false);
					return gap == GNull ? body.make(EBinop('=', body.mk(EArray(parts[0].e, parts[1].e)), v.e), of, isSure && v.isSure)
						: indexing('place', [parts[0], parts[1], v, toldOf(gap, of)], of, false);
				});
				made.isHosted = isFixed;
				made.isKept = !(isFixed && isStoredAs(of));
				return made;

			case KMap(key, of) if (owner.isSure):
				of = Types.kept(of);
				return kept(new Place(body, [owner, body.convert.to(index, key, true)], of,
					parts -> body.make(ECall(body.mk(EField(parts[0].e, 'get', false)), [parts[1].e]), of, false), function(parts:Array<Term>, v:Term):Term {
						parts[0] = body.hold(parts[0]);
						parts[1] = body.hold(parts[1]);
						var held:Term = body.hold(v);
						body.put(ECall(body.mk(EField(parts[0].e, 'set', false)), [parts[1].e, held.e]));
						return held;
					}));

			case KNever:
				return fixed(owner);

			case kind:
				var of:Kind = Types.elementOf(kind);
				var key:Term = switch (kind) {
					case KMap(key, _) if (Types.isAbstract(key) || Types.isAbstract(index.kind)): body.convert.to(index, key);
					case _: index;
				}
				var isList:Bool = list != null && kind.match(KUnknown | KArray(_, _) | KParameter(_, _));
				return kept(new Place(body, [owner, body.convert.open(key)], of, function(parts:Array<Term>):Term {
					var gap:Gap = isList ? gapOf(list, at, of, true) : GNull;
					return gap == GNull ? indexing('get', parts, of, false) : indexing('find', [parts[0], parts[1], toldOf(gap, of)], of, false);
				}, function(parts:Array<Term>, v:Term):Term {
					var gap:Gap = isList ? gapOf(list, at, of, false) : GNull;
					return gap == GNull ? indexing('set', [parts[0], parts[1], v], v.kind, false)
						: indexing('store', [parts[0], parts[1], v, toldOf(gap, of)], v.kind, false);
				}));
		}
	}

	/** @return The place, marked as one that only stores what is put there. */
	static function kept(place:Place):Place {
		place.isKept = true;
		return place;
	}

	/** @return A call of one of the functions of `Indexing`. */
	function indexing(name:String, args:Array<Term>, kind:Kind, isSure:Bool):Term {
		return body.make(ECall(body.mk(EField(body.mk(EIdent('@hxscript.runtime.Indexing')), name, false)), [for (arg in args) arg.e]), kind, isSure);
	}

	/**
	 * @param list A list as it is written.
	 * @param at The index as it is written, or a length the list is given.
	 * @param of What the list holds.
	 * @param isRead Whether an element is read, which a script may ask for null.
	 * @return What the list has where nothing was put.
	 */
	function gapOf(list:Expr, at:Expr, of:Kind, isRead:Bool):Gap {
		var scope:Interp = body.shape.scope;
		var place:Site = scope.siteOf(at, list);
		var gap:Gap = isRead ? place.read : place.fill;
		if (gap == GUnasked)
			gap = scope.tellGap(place, body.placeOf(list), isRead, body.shape.origin);
		if (gap != GUntold)
			return gap;

		return switch (Types.plain(of)) {
			case KInt: GWhole;
			case KFloat: GNumber;
			case KBool: GTruth;
			case _ if (Types.isLong(of, true)): GLong;
			case KUnknown | KOpen(_) | KNothing | KNever | KVoid | KParameter(_, _): GShown;
			case _: GNull;
		}
	}

	/** @return What a list has where nothing was put, which the object or the function was told where only a type parameter is written. */
	function toldOf(gap:Gap, of:Kind):Term {
		return switch (gap == GShown ? of : KUnknown) {
			case KParameter(name, _): body.given.gapOf(name) ?? body.whole(gap);
			case _: body.whole(gap);
		}
	}

	/**
	 * Gives a list another length.
	 *
	 * @param owner The list.
	 * @param length The length.
	 * @param list The list as it is written.
	 * @param at The length as it is written.
	 * @return What does it, or null where the list does that by itself.
	 */
	public function resized(owner:Term, length:Expr, list:Expr, at:Expr):Null<Term> {
		if (owner.isSure && Types.isPacked(owner.kind))
			return null;
		var gap:Gap = gapOf(list, at, Types.elementOf(owner.kind), false);
		#if !cpp
		if (gap == GNull)
			return null;
		#end
		return indexing('resize', [owner, new Term(length.e, length.pos, KUnknown, false), toldOf(gap, Types.elementOf(owner.kind))], KVoid, true);
	}

	/** @return What a new vector of that length has as its elements, which its first use tells where it does not say what it will hold. */
	public function blankOf(length:Expr):Term {
		var made:Null<Expr> = body.placeOf(length)?.out(1).e;
		return switch (made == null ? GNull : gapOf(made, length, KUnknown, false)) {
			case GWhole: body.whole(0);
			case GNumber: body.make(EConst(CFloat(0.0)), KFloat);
			case GTruth: body.truth(false);
			case GLong: body.helper('toLong', [body.nothing(), body.truth(false)], KUnknown);
			case _: body.nothing();
		}
	}

	/** @return Whether a list with a written type keeps its elements as what they are, which the lists of scripts do on hxcpp alone. */
	public static function isStoredAs(kind:Kind):Bool {
		return #if hxscript_cppia Types.plain(kind).match(KInt | KFloat | KBool | KText) #else false #end;
	}

	/** @return Whether an expression has a `?.` in the line that leads to its value. */
	public static function isSafe(e:Expr):Bool {
		return switch (e.e) {
			case EField(owner, _, maybe): maybe == true || isSafe(owner);
			case ECall(callee, _): isSafe(callee);
			case EArray(owner, _): isSafe(owner);
			case EMeta(_, _, inner): isSafe(inner);
			case _: false;
		}
	}

	/**
	 * Reads something with a `?.` in it: when what stands before that is null, nothing behind it happens.
	 *
	 * @param e The whole expression.
	 * @param want What is wanted in its place, if that is known.
	 * @return What it gives.
	 */
	public function safely(e:Expr, want:Null<Kind>):Term {
		var from:Position = body.at;
		var holder:Null<Term> = null;
		var name:String = body.frame.name('safe@');

		function rest(e:Expr):Expr {
			var made:Expr = switch (e.e) {
				case EField(owner, field, maybe) if (isSafe(owner)): {e: EField(rest(owner), field, maybe), pos: e.pos};
				case EField(owner, field, _):
					holder = body.hold(body.value(owner));
					{e: EField({e: EIdent(name), pos: owner.pos}, field, false), pos: e.pos};
				case ECall(callee, args): {e: ECall(rest(callee), args), pos: e.pos};
				case EArray(owner, index): {e: EArray(rest(owner), index), pos: e.pos};
				case EMeta(meta, args, inner): {e: EMeta(meta, args, rest(inner)), pos: e.pos};
				case EBinop(op, target, given): {e: EBinop(op, rest(target), given), pos: e.pos};
				case EUnop(op, isPrefix, target): {e: EUnop(op, isPrefix, rest(target)), pos: e.pos};
				case _: throw new Unsupported('?. in a place like this', e.pos);
			}
			body.frame.stand(made, e);
			return made;
		}

		var then:Expr = rest(e);
		body.at = from;

		var id:String = switch (holder.e.e) {
			case EIdent(id): id;
			case _:
				holder = body.heldAt(holder, body.out.length);
				holder.e.e.getParameters()[0];
		}

		var mark:Int = body.mark();
		body.declare(name, {id: id, kind: Types.solid(holder.kind), isSure: holder.isSure, from: e, isWritten: true, isSteady: true});
		var made:Null<Term> = null;
		var out:Array<Expr> = body.aside(() -> made = body.value(then, want));
		body.restore(mark);
		body.at = from;

		if (made.kind == KVoid) {
			body.put(EIf(body.mk(EBinop('!=', holder.e, body.mk(EIdent('null')))), body.mk(EBlock(out.concat([made.e]))), null));
			return made.as(KNothing, true);
		}
		return body.joined(body.mk(EBinop('!=', holder.e, body.mk(EIdent('null')))), {out: out, term: made}, {out: [], term: body.nothing()}, null);
	}
}
#end
