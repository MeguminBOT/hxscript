package twins.renamed;

import twins.renamed.Basic;

/** What variables read that nothing was written to, declared with typedefs, and what these take. */
class Unset {
	public static function ofObjects():Void {
		var held:UnsetHeld = new UnsetHeld();
		Say.that(held.num);
		Say.that(held.frac);
		Say.that(held.yes);
		Say.that(held.numAgain);
		Say.that(held.bits);
		Say.that(held.sameInt);
		Say.that(held.sameFloat);
		Say.that(held.sameBool);
		Say.that(held.text);
		Say.that(held.maybeInt);
		Say.that(held.maybeNum);
		Say.that(held.maybeAgain);
		Say.that(held.maybeOfInt);
		Say.that(held.maybeOfNum);
		Say.that(held.maybeShape);
		Say.that(held.maybeList);
		Say.that(held.maybeYes);
		Say.that(held.inside);
		Say.that(held.meters.raw());
		Say.that(held.feet.raw());
		Say.that(held.miles.raw());
		Say.that(held.far.raw());
	}

	public static function ofBases():Void {
		var held:UnsetBelow = new UnsetBelow();
		Say.that(held.num);
		Say.that(held.frac);
		Say.that(held.yes);
		Say.that(held.numAgain);
		Say.that(held.bits);
		Say.that(held.sameInt);
		Say.that(held.sameFloat);
		Say.that(held.sameBool);
		Say.that(held.text);
		Say.that(held.maybeInt);
		Say.that(held.maybeNum);
		Say.that(held.maybeAgain);
		Say.that(held.maybeOfInt);
		Say.that(held.maybeOfNum);
		Say.that(held.maybeShape);
		Say.that(held.maybeList);
		Say.that(held.maybeYes);
		Say.that(held.inside);
		Say.that(held.meters.raw());
		Say.that(held.feet.raw());
		Say.that(held.miles.raw());
		Say.that(held.far.raw());
		Say.that(held.own);
		Say.that(held.ownMaybe);
	}

	public static function ofClasses():Void {
		Say.that(UnsetKept.num);
		Say.that(UnsetKept.frac);
		Say.that(UnsetKept.yes);
		Say.that(UnsetKept.numAgain);
		Say.that(UnsetKept.bits);
		Say.that(UnsetKept.sameInt);
		Say.that(UnsetKept.sameFloat);
		Say.that(UnsetKept.sameBool);
		Say.that(UnsetKept.text);
		Say.that(UnsetKept.maybeInt);
		Say.that(UnsetKept.maybeNum);
		Say.that(UnsetKept.maybeAgain);
		Say.that(UnsetKept.maybeOfInt);
		Say.that(UnsetKept.maybeOfNum);
		Say.that(UnsetKept.maybeShape);
		Say.that(UnsetKept.maybeList);
		Say.that(UnsetKept.maybeYes);
		Say.that(UnsetKept.inside);
		Say.that(UnsetKept.meters.raw());
		Say.that(UnsetKept.feet.raw());
		Say.that(UnsetKept.miles.raw());
		Say.that(UnsetKept.far.raw());
	}

	public static function ofTheModule():Void {
		Say.that(num);
		Say.that(frac);
		Say.that(yes);
		Say.that(numAgain);
		Say.that(bits);
		Say.that(sameInt);
		Say.that(sameFloat);
		Say.that(sameBool);
		Say.that(text);
		Say.that(maybeInt);
		Say.that(maybeNum);
		Say.that(maybeAgain);
		Say.that(maybeOfInt);
		Say.that(maybeOfNum);
		Say.that(maybeShape);
		Say.that(maybeList);
		Say.that(maybeYes);
		Say.that(inside);
		Say.that(meters.raw());
		Say.that(feet.raw());
		Say.that(miles.raw());
		Say.that(far.raw());
	}

	public static function reckoned():Void {
		var held:UnsetHeld = new UnsetHeld();
		held.num++;
		held.frac += 0.5;
		held.numAgain -= 3;
		held.bits |= 6;
		held.sameInt = held.num + 1;
		held.yes = !held.yes;
		Say.that(held.num);
		Say.that(held.frac);
		Say.that(held.numAgain);
		Say.that(held.bits);
		Say.that(held.sameInt);
		Say.that(held.yes);
		held.maybeInt = held.num;
		held.maybeInt++;
		Say.that(held.maybeInt);
		held.maybeInt = null;
		Say.that(held.maybeInt == null);
		Say.that(held.maybeInt ?? 9);
		held.maybeNum ??= 4;
		Say.that(held.maybeNum);
		held.maybeOfInt = 5;
		Say.that(held.maybeOfInt + 1);
		held.maybeShape = {a: 1};
		Say.that(held.maybeShape.a);
		Say.that(held.maybeShape.b);
		held.maybeList = [1, 2];
		Say.that(held.maybeList.length);
	}

	static function taken(?n:MaybeInt, ?m:MaybeNum, ?f:MaybeCall, ?y:MaybeYes):Void {
		Say.that(n);
		Say.that(m);
		Say.that(f == null ? -1 : f(3));
		Say.that(y);
	}

	static function given(n:Int):MaybeInt return n > 0 ? n : null;

	static function called(f:Call, n:Int):Int return f(n);

	public static function handedOver():Void {
		taken();
		taken(1, 2, v -> v * 2, false);
		taken(null, 3);
		Say.that(given(1));
		Say.that(given(0));
		Say.that(called(v -> v + 1, 4));
		var nothing:MaybeAgain = null;
		Say.that(nothing);
		var list:Array<MaybeInt> = [1, null, 3];
		Say.that(list.length);
		Say.that(list[1]);
		Say.that(list[0] + list[2]);
		var map:Map<Num, MaybeNum> = [1 => null, 2 => 3];
		Say.that(map.exists(1));
		Say.that(map[1]);
		Say.that(map[2]);
	}
}

class UnsetHeld {
	public var num:Num;
	public var frac:Frac;
	public var yes:Yes;
	public var numAgain:NumAgain;
	public var bits:Bits;
	public var sameInt:Same<Int>;
	public var sameFloat:Same<Float>;
	public var sameBool:Same<Bool>;
	public var text:Text;
	public var maybeInt:MaybeInt;
	public var maybeNum:MaybeNum;
	public var maybeAgain:MaybeAgain;
	public var maybeOfInt:MaybeOf<Int>;
	public var maybeOfNum:MaybeOf<Num>;
	public var maybeShape:MaybeShape;
	public var maybeList:MaybeList;
	public var maybeYes:MaybeYes;
	public var inside:Inside;
	public var meters:Meters;
	public var feet:Feet;
	public var miles:Miles;
	public var far:Far;

	public function new() {}
}

class UnsetBelow extends UnsetHeld {
	public var own:Num;
	public var ownMaybe:MaybeNum;
}

class UnsetKept {
	public static var num:Num;
	public static var frac:Frac;
	public static var yes:Yes;
	public static var numAgain:NumAgain;
	public static var bits:Bits;
	public static var sameInt:Same<Int>;
	public static var sameFloat:Same<Float>;
	public static var sameBool:Same<Bool>;
	public static var text:Text;
	public static var maybeInt:MaybeInt;
	public static var maybeNum:MaybeNum;
	public static var maybeAgain:MaybeAgain;
	public static var maybeOfInt:MaybeOf<Int>;
	public static var maybeOfNum:MaybeOf<Num>;
	public static var maybeShape:MaybeShape;
	public static var maybeList:MaybeList;
	public static var maybeYes:MaybeYes;
	public static var inside:Inside;
	public static var meters:Meters;
	public static var feet:Feet;
	public static var miles:Miles;
	public static var far:Far;
}

var num:Num;
var frac:Frac;
var yes:Yes;
var numAgain:NumAgain;
var bits:Bits;
var sameInt:Same<Int>;
var sameFloat:Same<Float>;
var sameBool:Same<Bool>;
var text:Text;
var maybeInt:MaybeInt;
var maybeNum:MaybeNum;
var maybeAgain:MaybeAgain;
var maybeOfInt:MaybeOf<Int>;
var maybeOfNum:MaybeOf<Num>;
var maybeShape:MaybeShape;
var maybeList:MaybeList;
var maybeYes:MaybeYes;
var inside:Inside;
var meters:Meters;
var feet:Feet;
var miles:Miles;
var far:Far;
