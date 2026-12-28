package twins.beside;

import twins.beside.Till;

/** Values of abstracts without operators changed in place, asked as conditions and put into texts. */
class Changed {
	public static function assignWhole():Void {
		Say.that({ var x = Till.vIa; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vIb; x += Till.di; Std.string(x); });
		Say.that({ var x = 3; x += Till.vIb; Std.string(x); });
		Say.that({ var x = 1.5; x += Till.vIb; Std.string(x); });
		Say.that({ var x = 3; x -= Till.vIb; Std.string(x); });
		Say.that({ var x = 1.5; x -= Till.vIb; Std.string(x); });
		Say.that({ var x = 3; x *= Till.vIb; Std.string(x); });
		Say.that({ var x = 1.5; x *= Till.vIb; Std.string(x); });
		Say.that({ var x = 3; x |= Till.vIb; Std.string(x); });
		Say.that({ var x = Till.vIc; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vId; x += Till.three; Std.string(x); });
		Say.that({ var x = Till.vId; x += Till.di; Std.string(x); });
		Say.that({ var x = 3; x += Till.vId; Std.string(x); });
		Say.that({ var x = 1.5; x += Till.vId; Std.string(x); });
		Say.that({ var x = Till.vId; x -= Till.three; Std.string(x); });
		Say.that({ var x = 3; x -= Till.vId; Std.string(x); });
		Say.that({ var x = 1.5; x -= Till.vId; Std.string(x); });
		Say.that({ var x = Till.vId; x *= Till.three; Std.string(x); });
		Say.that({ var x = 3; x *= Till.vId; Std.string(x); });
		Say.that({ var x = 1.5; x *= Till.vId; Std.string(x); });
		Say.that({ var x = Till.vId; x |= Till.three; Std.string(x); });
		Say.that({ var x = Till.vId; x |= Till.di; Std.string(x); });
		Say.that({ var x = 3; x |= Till.vId; Std.string(x); });
		Say.that({ var x = Till.vIe; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vIf; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vIg; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vIh; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vIi; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vIj; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vIk; x += Till.di; Std.string(x); });
		Say.that({ var x = 1.5; x += Till.vIk; Std.string(x); });
		Say.that({ var x = Till.vIl; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vIm; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vIn; x += Till.w; Std.string(x); });
		Say.that({ var x = Till.vIn; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vIo; x += Till.di; Std.string(x); });
		Say.that({ var x = 3; x += Till.vIo; Std.string(x); });
		Say.that({ var x = 1.5; x += Till.vIo; Std.string(x); });
		Say.that({ var x = 3; x -= Till.vIo; Std.string(x); });
		Say.that({ var x = 1.5; x -= Till.vIo; Std.string(x); });
	}

	public static function assignWholeMore():Void {
		Say.that({ var x = 3; x *= Till.vIo; Std.string(x); });
		Say.that({ var x = 1.5; x *= Till.vIo; Std.string(x); });
		Say.that({ var x = 3; x |= Till.vIo; Std.string(x); });
		Say.that({ var x = Till.vIp; x += Till.di; Std.string(x); });
		Say.that({ var x = 3; x += Till.vIp; Std.string(x); });
		Say.that({ var x = 1.5; x += Till.vIp; Std.string(x); });
		Say.that({ var x = 3; x -= Till.vIp; Std.string(x); });
		Say.that({ var x = 1.5; x -= Till.vIp; Std.string(x); });
		Say.that({ var x = 3; x *= Till.vIp; Std.string(x); });
		Say.that({ var x = 1.5; x *= Till.vIp; Std.string(x); });
		Say.that({ var x = 3; x |= Till.vIp; Std.string(x); });
		Say.that({ var x = Till.level; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.grade; x += Till.three; Std.string(x); });
		Say.that({ var x = Till.grade; x += Till.di; Std.string(x); });
		Say.that({ var x = 3; x += Till.grade; Std.string(x); });
		Say.that({ var x = 1.5; x += Till.grade; Std.string(x); });
		Say.that({ var x = Till.grade; x -= Till.three; Std.string(x); });
		Say.that({ var x = 3; x -= Till.grade; Std.string(x); });
		Say.that({ var x = 1.5; x -= Till.grade; Std.string(x); });
		Say.that({ var x = Till.grade; x *= Till.three; Std.string(x); });
		Say.that({ var x = 3; x *= Till.grade; Std.string(x); });
		Say.that({ var x = 1.5; x *= Till.grade; Std.string(x); });
		Say.that({ var x = Till.grade; x |= Till.three; Std.string(x); });
		Say.that({ var x = Till.grade; x |= Till.di; Std.string(x); });
		Say.that({ var x = 3; x |= Till.grade; Std.string(x); });
	}

	public static function textWhole():Void {
		Say.that({ var x = "s"; x += Till.vIa; x; });
		Say.that({ var x = "s"; x += Till.nvIa; x; });
		Say.that('${Till.vIa}');
		Say.that({ var x = Till.vIa; var y = Till.nvIa; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vIb; x; });
		Say.that({ var x = "s"; x += Till.nvIb; x; });
		Say.that('${Till.vIb}');
		Say.that({ var x = Till.vIb; var y = Till.nvIb; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vIc; x; });
		Say.that({ var x = "s"; x += Till.nvIc; x; });
		Say.that('${Till.vIc}');
		Say.that({ var x = Till.vIc; var y = Till.nvIc; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vId; x; });
		Say.that({ var x = "s"; x += Till.nvId; x; });
		Say.that('${Till.vId}');
		Say.that({ var x = Till.vId; var y = Till.nvId; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vIe; x; });
		Say.that({ var x = "s"; x += Till.nvIe; x; });
		Say.that('${Till.vIe}');
		Say.that({ var x = Till.vIe; var y = Till.nvIe; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vIf; x; });
		Say.that({ var x = "s"; x += Till.nvIf; x; });
		Say.that('${Till.vIf}');
		Say.that({ var x = Till.vIf; var y = Till.nvIf; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vIg; x; });
		Say.that({ var x = "s"; x += Till.nvIg; x; });
		Say.that('${Till.vIg}');
		Say.that({ var x = Till.vIg; var y = Till.nvIg; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vIh; x; });
		Say.that({ var x = "s"; x += Till.nvIh; x; });
		Say.that('${Till.vIh}');
		Say.that({ var x = Till.vIh; var y = Till.nvIh; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vIi; x; });
		Say.that({ var x = "s"; x += Till.nvIi; x; });
		Say.that('${Till.vIi}');
		Say.that({ var x = Till.vIi; var y = Till.nvIi; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vIj; x; });
		Say.that({ var x = "s"; x += Till.nvIj; x; });
		Say.that('${Till.vIj}');
		Say.that({ var x = Till.vIj; var y = Till.nvIj; '$x and $y'; });
	}

	public static function textWholeMore():Void {
		Say.that({ var x = "s"; x += Till.vIk; x; });
		Say.that({ var x = "s"; x += Till.nvIk; x; });
		Say.that('${Till.vIk}');
		Say.that({ var x = Till.vIk; var y = Till.nvIk; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vIl; x; });
		Say.that({ var x = "s"; x += Till.nvIl; x; });
		Say.that('${Till.vIl}');
		Say.that({ var x = Till.vIl; var y = Till.nvIl; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vIm; x; });
		Say.that({ var x = "s"; x += Till.nvIm; x; });
		Say.that('${Till.vIm}');
		Say.that({ var x = Till.vIm; var y = Till.nvIm; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vIn; x; });
		Say.that({ var x = "s"; x += Till.nvIn; x; });
		Say.that('${Till.vIn}');
		Say.that({ var x = Till.vIn; var y = Till.nvIn; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vIo; x; });
		Say.that({ var x = "s"; x += Till.nvIo; x; });
		Say.that('${Till.vIo}');
		Say.that({ var x = Till.vIo; var y = Till.nvIo; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vIp; x; });
		Say.that({ var x = "s"; x += Till.nvIp; x; });
		Say.that('${Till.vIp}');
		Say.that({ var x = Till.vIp; var y = Till.nvIp; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.level; x; });
		Say.that({ var x = "s"; x += Till.nlevel; x; });
		Say.that('${Till.level}');
		Say.that({ var x = Till.level; var y = Till.nlevel; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.grade; x; });
		Say.that({ var x = "s"; x += Till.ngrade; x; });
		Say.that('${Till.grade}');
		Say.that({ var x = Till.grade; var y = Till.ngrade; '$x and $y'; });
	}

	public static function turnWhole():Void {
		Say.that(Std.string(-Till.vIb));
		Say.that(Std.string(~Till.vIb));
		Say.that(Std.string(-Till.vId));
		Say.that(Std.string(~Till.vId));
		Say.that(Std.string(-Till.vIo));
		Say.that(Std.string(~Till.vIo));
		Say.that(Std.string(-Till.grade));
		Say.that(Std.string(~Till.grade));
	}

	public static function stepWhole():Void {
		Say.that({ var x = Till.vIb; x++; Std.string(x); });
		Say.that({ var x = Till.vIb; Std.string(--x); });
		Say.that({ var x = Till.vId; x++; Std.string(x); });
		Say.that({ var x = Till.vId; Std.string(--x); });
		Say.that({ var x = Till.vIo; x++; Std.string(x); });
		Say.that({ var x = Till.vIo; Std.string(--x); });
		Say.that({ var x = Till.vIp; x++; Std.string(x); });
		Say.that({ var x = Till.vIp; Std.string(--x); });
		Say.that({ var x = Till.grade; x++; Std.string(x); });
		Say.that({ var x = Till.grade; Std.string(--x); });
	}

	public static function conditionWhole():Void {
		Say.that((Till.vIl ? "yes" : "no"));
		Say.that({ var r = "no"; if (Till.vIl) r = "yes"; r; });
	}

	public static function assignFraction():Void {
		Say.that({ var x = Till.vFa; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vFb; x += Till.half; Std.string(x); });
		Say.that({ var x = Till.vFb; x += Till.di; Std.string(x); });
		Say.that({ var x = 1.5; x += Till.vFb; Std.string(x); });
		Say.that({ var x = Till.vFc; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vFd; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vFe; x += Till.di; Std.string(x); });
		Say.that({ var x = 1.5; x += Till.vFe; Std.string(x); });
	}

	public static function textFraction():Void {
		Say.that({ var x = "s"; x += Till.vFa; x; });
		Say.that({ var x = "s"; x += Till.nvFa; x; });
		Say.that('${Till.vFa}');
		Say.that({ var x = Till.vFa; var y = Till.nvFa; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vFb; x; });
		Say.that({ var x = "s"; x += Till.nvFb; x; });
		Say.that('${Till.vFb}');
		Say.that({ var x = Till.vFb; var y = Till.nvFb; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vFc; x; });
		Say.that({ var x = "s"; x += Till.nvFc; x; });
		Say.that('${Till.vFc}');
		Say.that({ var x = Till.vFc; var y = Till.nvFc; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vFd; x; });
		Say.that({ var x = "s"; x += Till.nvFd; x; });
		Say.that('${Till.vFd}');
		Say.that({ var x = Till.vFd; var y = Till.nvFd; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vFe; x; });
		Say.that({ var x = "s"; x += Till.nvFe; x; });
		Say.that('${Till.vFe}');
		Say.that({ var x = Till.vFe; var y = Till.nvFe; '$x and $y'; });
	}

	public static function assignText():Void {
		Say.that({ var x = Till.vTa; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vTb; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vTc; x += Till.w; Std.string(x); });
		Say.that({ var x = Till.vTc; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vTd; x += Till.w; Std.string(x); });
		Say.that({ var x = Till.vTd; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vTe; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vTf; x += Till.w; Std.string(x); });
		Say.that({ var x = Till.vTf; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vTg; x += Till.w; Std.string(x); });
		Say.that({ var x = Till.vTg; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vTh; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vTi; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.vTj; x += Till.w; Std.string(x); });
		Say.that({ var x = Till.vTj; x += Till.di; Std.string(x); });
		Say.that({ var x = Till.word; x += Till.di; Std.string(x); });
	}

	public static function textText():Void {
		Say.that({ var x = "s"; x += Till.vTa; x; });
		Say.that({ var x = "s"; x += Till.nvTa; x; });
		Say.that('${Till.vTa}');
		Say.that({ var x = Till.vTa; var y = Till.nvTa; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vTb; x; });
		Say.that({ var x = "s"; x += Till.nvTb; x; });
		Say.that('${Till.vTb}');
		Say.that({ var x = Till.vTb; var y = Till.nvTb; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vTc; x; });
		Say.that({ var x = "s"; x += Till.nvTc; x; });
		Say.that('${Till.vTc}');
		Say.that({ var x = Till.vTc; var y = Till.nvTc; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vTd; x; });
		Say.that({ var x = "s"; x += Till.nvTd; x; });
		Say.that('${Till.vTd}');
		Say.that({ var x = Till.vTd; var y = Till.nvTd; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vTe; x; });
		Say.that({ var x = "s"; x += Till.nvTe; x; });
		Say.that('${Till.vTe}');
		Say.that({ var x = Till.vTe; var y = Till.nvTe; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vTf; x; });
		Say.that({ var x = "s"; x += Till.nvTf; x; });
		Say.that('${Till.vTf}');
		Say.that({ var x = Till.vTf; var y = Till.nvTf; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vTg; x; });
		Say.that({ var x = "s"; x += Till.nvTg; x; });
		Say.that('${Till.vTg}');
		Say.that({ var x = Till.vTg; var y = Till.nvTg; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vTh; x; });
		Say.that({ var x = "s"; x += Till.nvTh; x; });
		Say.that('${Till.vTh}');
		Say.that({ var x = Till.vTh; var y = Till.nvTh; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vTi; x; });
		Say.that({ var x = "s"; x += Till.nvTi; x; });
		Say.that('${Till.vTi}');
		Say.that({ var x = Till.vTi; var y = Till.nvTi; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vTj; x; });
		Say.that({ var x = "s"; x += Till.nvTj; x; });
		Say.that('${Till.vTj}');
		Say.that({ var x = Till.vTj; var y = Till.nvTj; '$x and $y'; });
	}

	public static function textTextMore():Void {
		Say.that({ var x = "s"; x += Till.word; x; });
		Say.that({ var x = "s"; x += Till.nword; x; });
		Say.that('${Till.word}');
		Say.that({ var x = Till.word; var y = Till.nword; '$x and $y'; });
	}

	public static function conditionTruth():Void {
		Say.that(Std.string(!Till.vBa));
		Say.that((Till.vBa ? "yes" : "no"));
		Say.that({ var r = "no"; if (Till.vBa) r = "yes"; r; });
		Say.that(Std.string(Till.vBa && Till.yes));
		Say.that(Std.string(Till.yes && Till.vBa));
		Say.that(Std.string(!Till.vBa || Till.vBa));
		Say.that((Till.vBb ? "yes" : "no"));
		Say.that({ var r = "no"; if (Till.vBb) r = "yes"; r; });
	}

	public static function textTruth():Void {
		Say.that({ var x = "s"; x += Till.vBa; x; });
		Say.that({ var x = "s"; x += Till.nvBa; x; });
		Say.that('${Till.vBa}');
		Say.that({ var x = Till.vBa; var y = Till.nvBa; '$x and $y'; });
		Say.that({ var x = "s"; x += Till.vBb; x; });
		Say.that({ var x = "s"; x += Till.nvBb; x; });
		Say.that('${Till.vBb}');
		Say.that({ var x = Till.vBb; var y = Till.nvBb; '$x and $y'; });
	}
}
