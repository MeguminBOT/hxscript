package twins.lent;

import HostLending;
import twins.lent.Lenders;
import twins.lent.Shots;

/** Classes of a script that the host is handed: it makes objects by them and asks about them. */
class Classes {
	public static function made():Void {
		Say.that(cast(HostLending.made(Shot, []), Shot).name());
		Say.that(cast(HostLending.made(Homing, []), Shot).name());
		Say.that(cast(HostLending.made(Called, ["a", 3]), Called).name());
		Say.that(cast(HostLending.made(Called, ["b", null]), Called).name());
		Say.that(HostLending.made(HostBase, []).kept);
		var type:Class<HostBase> = Shot;
		Say.that(cast(HostLending.made(type, []), Shot).name());
		var types:Array<Class<HostBase>> = [Homing, Shot];
		for (one in types)
			Say.that(cast(HostLending.made(one, []), Shot).name());
		Say.that(Shot.count > 0);
	}

	public static function blank():Void {
		var one:Shot = cast HostLending.blank(Shot);
		Say.that(one.n);
		Say.that(one.kept);
		one.n = 5;
		Say.that(one.name());
	}

	public static function asked():Void {
		var shot:Shot = new Shot();
		var homing:Homing = new Homing();
		var foe:Foe = new Foe();
		for (o in ([shot, homing, foe, new HostBase()] : Array<HostBase>)) {
			Say.that(HostLending.isOf(o, Shot));
			Say.that(HostLending.isOf(o, Homing));
			Say.that(HostLending.isOf(o, Foe));
			Say.that(HostLending.isOf(o, HostBase));
			Say.that(HostLending.isExactly(o, Shot));
			Say.that(HostLending.isExactly(o, Homing));
			Say.that(HostLending.isExactly(o, HostBase));
		}
		Say.that(HostLending.isOf(null, Shot));
		Say.that(HostLending.isOf("a", Shot));
		Say.that(HostLending.isOf(new Alone(), Alone));
		Say.that(HostLending.isOf(new Alone(), Shot));
		Say.that(HostLending.isOf(shot, Alone));
	}

	public static function named():Void {
		Say.that(HostLending.line(Shot));
		Say.that(HostLending.line(Homing));
		Say.that(HostLending.line(Alone));
		Say.that(HostLending.line(HostLending.ofObject(new Homing())));
		Say.that(HostLending.kindOf(new Shot()));
		Say.that(HostLending.kindOf(new Homing()));
		Say.that(HostLending.kindOf(new Alone()));
		Say.that(HostLending.kindOf({a: 1}));
	}

	public static function described():Void {
		Say.that(HostLending.hasMember(Shot, "n"));
		Say.that(HostLending.hasMember(Shot, "name"));
		Say.that(HostLending.hasMember(Homing, "name"));
		Say.that(HostLending.hasMember(Shot, "kept"));
		Say.that(HostLending.hasMember(Shot, "nothing"));
		Say.that(HostLending.held(Shot, "speed"));
		Say.that(HostLending.held(Shot, "nothing"));
		Say.that(HostLending.tag(Shot, "swift"));
		Say.that(HostLending.tag(Shot, "slow"));
		Say.that(HostLending.tag(Homing, "swift"));
	}

	public static function again():Void {
		var one:Homing = new Homing();
		one.n = 8;
		Say.that(HostLending.again(one).name());
		Say.that(HostLending.again(new Shot()).name());
		Say.that(HostLending.again(HostLending.again(one)).name());
	}

	public static function pooled():Void {
		var pool:HostPool<Shot> = new HostPool<Shot>();
		var first:Shot = pool.take(Shot);
		var second:Shot = pool.take(Homing);
		Say.that(first.name());
		Say.that(second.name());
		second.kept = -1;
		Say.that(pool.take(Homing) == second);
		second.kept = -1;
		Say.that(pool.take(Shot, true) == second);
		Say.that(pool.members.length);
		Say.that(pool.take(Shot) == second);
		first.kept = -1;
		second.kept = -1;
		Say.that(pool.take(Shot, true) == first);
		Say.that(pool.take(Homing, true) == second);
		Say.that(pool.members.length);
		first.kept = -1;
		Say.that(pool.take() == first);

		var mixed:HostPool<HostBase> = new HostPool<HostBase>();
		mixed.take(Foe).kept = -1;
		Say.that(HostLending.kindOf(mixed.take(Shot)));
		Say.that(HostLending.kindOf(mixed.take(Foe)));
		Say.that(mixed.members.length);
	}

	public static function kept():Void {
		var one:HostLending = new HostLending(Shot);
		Say.that(cast(one.make(), Shot).name());
		Say.that(one.type == Shot);
		Say.that(Shot == one.type);
		Say.that(one.type != Shot);
		Say.that(one.type == Homing);
		one.type = Homing;
		Say.that(cast(one.make(), Shot).name());
		Say.that(one.type == Homing);
		Say.that(Type.getClassName(one.type));
		Say.that(cast(Type.createInstance(one.type, []), Shot).name());
		Say.that(Std.isOfType(new Homing(), one.type));
		Say.that(Std.isOfType(new Shot(), one.type));
		HostLending.last = Foe;
		Say.that(HostLending.last == Foe);
		Say.that(cast(Type.createInstance(HostLending.last, []), Foe).anger);
		HostLending.last = null;
		Say.that(HostLending.last == null);
		one.type = null;
		Say.that(one.make() == null);
	}

	public static function inherited():Void {
		var one:Maker = new Maker();
		Say.that(cast(one.make(), Shot).name());
		Say.that(cast(one.makeChosen(), Shot).name());
		Say.that(one.turn());
		Say.that(cast(one.make(), Foe).anger);
		one.isWild = true;
		Say.that(cast(one.makeChosen(), Foe).anger);
	}

	public static function givenBack():Void {
		var shot:Shot = new Shot();
		Say.that(HostLending.same(Shot) == Shot);
		Say.that(HostLending.same(Shot) == Homing);
		Say.that(HostLending.ofObject(shot) == Shot);
		Say.that(HostLending.ofObject(shot) == Type.getClass(shot));
		Say.that(Type.getClass(shot) == Shot);
		Say.that(Type.getClassName(HostLending.ofObject(new Homing())));
		Say.that(Type.getSuperClass(HostLending.same(Homing)) == Shot);
		Say.that(Type.getInstanceFields(HostLending.same(Shot)).contains("n"));
		Say.that(Reflect.field(HostLending.same(Shot), "speed"));
		Say.that(switch (HostLending.ofObject(shot) : Class<Dynamic>) {
			case Homing: "homing";
			case Shot: "shot";
			case _: "other";
		});
	}

	public static function several():Void {
		var types:Array<Class<HostBase>> = [Shot, Homing, HostBase];
		Say.that(HostLending.all(types));
		Say.that(HostLending.all([Shot, Foe]));
		Say.that(types[0] == Shot);
		Say.that(types.length);
		Say.that(HostLending.many(Shot, Homing));
		Say.that(HostLending.many());
	}

	public static function inLists():Void {
		HostLending.known = [Shot, Homing];
		Say.that(HostLending.known[0] == Shot);
		Say.that(HostLending.known.indexOf(Homing));
		Say.that(HostLending.known.contains(Foe));
		Say.that(HostLending.all(HostLending.known));
		for (type in HostLending.known)
			Say.that(Type.getClassName(type));
		Say.that([for (type in HostLending.known) type == Homing]);
		HostLending.known.push(Foe);
		HostLending.known[0] = Foe;
		HostLending.known.unshift(Homing);
		Say.that(HostLending.all(HostLending.known));
		Say.that(HostLending.kindOf(HostLending.made(HostLending.known[3], [])));
		HostLending.known.remove(Foe);
		Say.that([for (type in HostLending.known) Type.getClassName(type)].join(" "));
		HostLending.known = [];
	}

	public static function inMaps():Void {
		HostLending.named = ["shot" => Shot];
		HostLending.named["homing"] = Homing;
		HostLending.named.set("foe", Foe);
		Say.that(cast(HostLending.byName("shot"), Shot).name());
		Say.that(cast(HostLending.byName("homing"), Shot).name());
		Say.that(cast(HostLending.byName("foe"), Foe).anger);
		Say.that(HostLending.named.get("foe") == Foe);
		Say.that(HostLending.named["shot"] == Homing);
		var names:Array<String> = [for (name => type in HostLending.named) name + " " + Type.getClassName(type) + " " + (type == Shot)];
		names.sort(Reflect.compare);
		Say.that(names);
		var own:Map<String, Class<HostBase>> = HostLending.named;
		own["foe"] = Homing;
		Say.that(cast(HostLending.byName("foe"), Shot).name());
		HostLending.named = [];
	}

	public static function inStructures():Void {
		Say.that(cast(HostLending.planned({type: Homing, args: []}), Shot).name());
		Say.that(cast(HostLending.planned({args: ["d"], other: Called}), Called).name());
		var plan:HostLendingPlan = {type: Shot, args: []};
		Say.that(cast(HostLending.planned(plan), Shot).name());
		Say.that(plan.type == Shot);
		plan.type = Homing;
		Say.that(cast(HostLending.planned(plan), Shot).name());
		Say.that(plan.type == Homing);
		Say.that(plan.other == null);
	}

	public static function inFunctions():Void {
		HostLending.last = Homing;
		Say.that(cast(HostLending.picked(last -> last == Homing ? Shot : Homing), Shot).name());
		Say.that(cast(HostLending.picked(last -> last == Homing ? Shot : Homing), Shot).name());
		Say.that(cast(HostLending.picked(last -> last), Shot).name());
		Say.that(cast(HostLending.picked(pick), Foe).anger);
		HostLending.known = [Shot, Homing];
		var seen:Array<String> = [];
		HostLending.each((type, at) -> seen.push('$at ${type == Shot} ${Type.getClassName(type)} ${cast(Type.createInstance(type, []), Shot).name()}'));
		Say.that(seen.join(","));
		HostLending.known = [];
	}

	static function pick(last:Class<HostBase>):Class<HostBase> {
		return last == null ? Shot : Foe;
	}

	public static function handedOn():Void {
		Say.that(cast(Lenders.made(Shot), Shot).name());
		Say.that(cast(Lenders.straight(Homing), Shot).name());
		Say.that(cast(Lenders.kept(Homing).make(), Shot).name());
		Say.that(Lenders.kept(Shot).type == Shot);
		Say.that(Lenders.isOf(new Shot(), Shot));
		Say.that(Lenders.isOf(new Shot(), Homing));
		Say.that(Lenders.named(Homing));
		Say.that(Lenders.same(Shot) == Shot);
		Say.that(Lenders.isSame(Shot, HostLending.ofObject(new Shot())));
		Say.that(Lenders.isSame(Shot, HostLending.ofObject(new Homing())));
		Say.that(cast(Lenders.all([Shot, Homing])[1], Shot).name());
		Say.that(cast(Lenders.pooled(Foe), Foe).anger);
	}

	public static function inEnums():Void {
		Say.that(cast(HostLending.by(Straight(Shot)), Shot).name());
		Say.that(cast(HostLending.by(Named("c", Called)), Called).name());
		var way:HostLendingWay = Straight(Homing);
		Say.that(cast(HostLending.by(way), Shot).name());
		Say.that(switch (way) {
			case Straight(type): type == Homing;
			case _: false;
		});
	}

	public static function inAbstracts():Void {
		Say.that(cast(HostLending.through(Shot), Shot).name());
		Say.that(cast(HostLending.through(Homing.new), Shot).name());
		var maker:HostMaker = Homing;
		Say.that(cast(maker.make(), Shot).name());
		Say.that(cast(HostLending.through(maker), Shot).name());
	}
}

class Alone {
	public function new() {}
}

class Maker extends HostLending {
	public var isWild:Bool = false;

	public function new() {
		super(Shot);
	}

	override public function chosen():Class<HostBase> {
		return isWild ? Foe : Homing;
	}

	public function turn():Bool {
		var was:Bool = type == Shot;
		type = Foe;
		return was && this.type == Foe && type != Shot;
	}
}
