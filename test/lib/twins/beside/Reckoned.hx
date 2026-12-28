package twins.beside;

import twins.beside.Till;

/** Reckoning with a value of an abstract without operators and a plain one. */
class Reckoned {
	public static function reckonWhole():Void {
		Say.that(Std.string(Till.vIb - Till.three));
		Say.that(Std.string(Till.three - Till.vIb));
		Say.that(Std.string(Till.vIb - Till.half));
		Say.that(Std.string(Till.half - Till.vIb));
		Say.that(Std.string(Till.vIb - Till.vIb));
		Say.that(Std.string(Till.vIb * Till.three));
		Say.that(Std.string(Till.three * Till.vIb));
		Say.that(Std.string(Till.vIb * Till.half));
		Say.that(Std.string(Till.half * Till.vIb));
		Say.that(Std.string(Till.vIb * Till.vIb));
		Say.that(Std.string(Till.vIb / Till.three));
		Say.that(Std.string(Till.three / Till.vIb));
		Say.that(Std.string(Till.vIb / Till.half));
		Say.that(Std.string(Till.half / Till.vIb));
		Say.that(Std.string(Till.vIb / Till.vIb));
		Say.that(Std.string(Till.vIb % Till.three));
		Say.that(Std.string(Till.three % Till.vIb));
		Say.that(Std.string(Till.vIb % Till.half));
		Say.that(Std.string(Till.half % Till.vIb));
		Say.that(Std.string(Till.vIb % Till.vIb));
		Say.that(Std.string(Till.vIb & Till.three));
		Say.that(Std.string(Till.three & Till.vIb));
		Say.that(Std.string(Till.vIb & Till.vIb));
		Say.that(Std.string(Till.vIb << Till.three));
		Say.that(Std.string(Till.three << Till.vIb));
		Say.that(Std.string(Till.vIb << Till.vIb));
		Say.that(Std.string(Till.vIb >>> Till.three));
		Say.that(Std.string(Till.three >>> Till.vIb));
		Say.that(Std.string(Till.vIb >>> Till.vIb));
		Say.that(Std.string(Till.vId - Till.three));
		Say.that(Std.string(Till.three - Till.vId));
		Say.that(Std.string(Till.vId - Till.half));
		Say.that(Std.string(Till.half - Till.vId));
		Say.that(Std.string(Till.vId - Till.vId));
		Say.that(Std.string(Till.vId * Till.three));
		Say.that(Std.string(Till.three * Till.vId));
		Say.that(Std.string(Till.vId * Till.half));
		Say.that(Std.string(Till.half * Till.vId));
		Say.that(Std.string(Till.vId * Till.vId));
		Say.that(Std.string(Till.vId / Till.three));
	}

	public static function reckonWholeMore():Void {
		Say.that(Std.string(Till.three / Till.vId));
		Say.that(Std.string(Till.vId / Till.half));
		Say.that(Std.string(Till.half / Till.vId));
		Say.that(Std.string(Till.vId / Till.vId));
		Say.that(Std.string(Till.vId % Till.three));
		Say.that(Std.string(Till.three % Till.vId));
		Say.that(Std.string(Till.vId % Till.half));
		Say.that(Std.string(Till.half % Till.vId));
		Say.that(Std.string(Till.vId % Till.vId));
		Say.that(Std.string(Till.vId & Till.three));
		Say.that(Std.string(Till.three & Till.vId));
		Say.that(Std.string(Till.vId & Till.vId));
		Say.that(Std.string(Till.vId << Till.three));
		Say.that(Std.string(Till.three << Till.vId));
		Say.that(Std.string(Till.vId << Till.vId));
		Say.that(Std.string(Till.vId >>> Till.three));
		Say.that(Std.string(Till.three >>> Till.vId));
		Say.that(Std.string(Till.vId >>> Till.vId));
		Say.that(Std.string(Till.vIo - Till.three));
		Say.that(Std.string(Till.three - Till.vIo));
		Say.that(Std.string(Till.vIo - Till.half));
		Say.that(Std.string(Till.half - Till.vIo));
		Say.that(Std.string(Till.vIo - Till.vIo));
		Say.that(Std.string(Till.vIo * Till.three));
		Say.that(Std.string(Till.three * Till.vIo));
		Say.that(Std.string(Till.vIo * Till.half));
		Say.that(Std.string(Till.half * Till.vIo));
		Say.that(Std.string(Till.vIo * Till.vIo));
		Say.that(Std.string(Till.vIo / Till.three));
		Say.that(Std.string(Till.three / Till.vIo));
		Say.that(Std.string(Till.vIo / Till.half));
		Say.that(Std.string(Till.half / Till.vIo));
		Say.that(Std.string(Till.vIo / Till.vIo));
		Say.that(Std.string(Till.vIo % Till.three));
		Say.that(Std.string(Till.three % Till.vIo));
		Say.that(Std.string(Till.vIo % Till.half));
		Say.that(Std.string(Till.half % Till.vIo));
		Say.that(Std.string(Till.vIo % Till.vIo));
		Say.that(Std.string(Till.vIo & Till.three));
		Say.that(Std.string(Till.three & Till.vIo));
	}

	public static function reckonWholeRest2():Void {
		Say.that(Std.string(Till.vIo & Till.vIo));
		Say.that(Std.string(Till.vIo << Till.three));
		Say.that(Std.string(Till.three << Till.vIo));
		Say.that(Std.string(Till.vIo << Till.vIo));
		Say.that(Std.string(Till.vIo >>> Till.three));
		Say.that(Std.string(Till.three >>> Till.vIo));
		Say.that(Std.string(Till.vIo >>> Till.vIo));
		Say.that(Std.string(Till.vIp - Till.three));
		Say.that(Std.string(Till.vIp - Till.half));
		Say.that(Std.string(Till.vIp * Till.three));
		Say.that(Std.string(Till.vIp * Till.half));
		Say.that(Std.string(Till.vIp / Till.three));
		Say.that(Std.string(Till.vIp / Till.half));
		Say.that(Std.string(Till.vIp % Till.three));
		Say.that(Std.string(Till.vIp % Till.half));
		Say.that(Std.string(Till.vIp & Till.three));
		Say.that(Std.string(Till.vIp << Till.three));
		Say.that(Std.string(Till.vIp >>> Till.three));
		Say.that(Std.string(Till.grade - Till.three));
		Say.that(Std.string(Till.three - Till.grade));
		Say.that(Std.string(Till.grade - Till.half));
		Say.that(Std.string(Till.half - Till.grade));
		Say.that(Std.string(Till.grade - Till.grade));
		Say.that(Std.string(Till.grade * Till.three));
		Say.that(Std.string(Till.three * Till.grade));
		Say.that(Std.string(Till.grade * Till.half));
		Say.that(Std.string(Till.half * Till.grade));
		Say.that(Std.string(Till.grade * Till.grade));
		Say.that(Std.string(Till.grade / Till.three));
		Say.that(Std.string(Till.three / Till.grade));
		Say.that(Std.string(Till.grade / Till.half));
		Say.that(Std.string(Till.half / Till.grade));
		Say.that(Std.string(Till.grade / Till.grade));
		Say.that(Std.string(Till.grade % Till.three));
		Say.that(Std.string(Till.three % Till.grade));
		Say.that(Std.string(Till.grade % Till.half));
		Say.that(Std.string(Till.half % Till.grade));
		Say.that(Std.string(Till.grade % Till.grade));
		Say.that(Std.string(Till.grade & Till.three));
		Say.that(Std.string(Till.three & Till.grade));
	}

	public static function reckonWholeRest3():Void {
		Say.that(Std.string(Till.grade & Till.grade));
		Say.that(Std.string(Till.grade << Till.three));
		Say.that(Std.string(Till.three << Till.grade));
		Say.that(Std.string(Till.grade << Till.grade));
		Say.that(Std.string(Till.grade >>> Till.three));
		Say.that(Std.string(Till.three >>> Till.grade));
		Say.that(Std.string(Till.grade >>> Till.grade));
	}
}
