package twins.beside;

import twins.beside.Till;

/** Values of two abstracts without operators compared. */
class Together {
	public static function sameWhole():Void {
		Say.that(Till.vIp == Till.vIa);
		Say.that(Till.vIp == Till.vIb);
		Say.that(Till.vIp == Till.vIc);
		Say.that(Till.vIp == Till.vId);
		Say.that(Till.vIp == Till.vIe);
		Say.that(Till.vIp == Till.vIf);
		Say.that(Till.vIp == Till.vIg);
		Say.that(Till.vIp == Till.vIh);
		Say.that(Till.vIp == Till.vIi);
		Say.that(Till.vIp == Till.vIj);
		Say.that(Till.vIp == Till.vIk);
		Say.that(Till.vIp == Till.vIl);
		Say.that(Till.vIp == Till.vIm);
		Say.that(Till.vIp == Till.vIn);
		Say.that(Till.vIp == Till.vIo);
		Say.that(Till.vIp == Till.level);
		Say.that(Till.vIp == Till.grade);
		Say.that(Till.vIe == Till.vTj);
		Say.that(Till.vIg == Till.vTj);
		Say.that(Till.vIj == Till.vTj);
		Say.that(Till.vId == Till.vTj);
	}

	public static function sameText():Void {
		Say.that(Till.vTa == Till.vTj);
		Say.that(Till.vTa != Till.nvTj);
		Say.that(Till.vTb == Till.vTj);
		Say.that(Till.vTb != Till.nvTj);
		Say.that(Till.vTc == Till.vTj);
		Say.that(Till.vTc != Till.nvTj);
		Say.that(Till.vTd == Till.vTj);
		Say.that(Till.vTd != Till.nvTj);
		Say.that(Till.vTe == Till.vTj);
		Say.that(Till.vTe != Till.nvTj);
		Say.that(Till.vTf == Till.vTj);
		Say.that(Till.vTf != Till.nvTj);
		Say.that(Till.vTg == Till.vTj);
		Say.that(Till.vTg != Till.nvTj);
		Say.that(Till.vTh == Till.vTj);
		Say.that(Till.vTh != Till.nvTj);
		Say.that(Till.vTi == Till.vTj);
		Say.that(Till.vTi != Till.nvTj);
		Say.that(Till.vTj == Till.vTa);
		Say.that(Till.vTj != Till.nvTa);
		Say.that(Till.vTj == Till.vTb);
		Say.that(Till.vTj != Till.nvTb);
		Say.that(Till.vTj == Till.vTc);
		Say.that(Till.vTj != Till.nvTc);
		Say.that(Till.vTj == Till.vTd);
		Say.that(Till.vTj != Till.nvTd);
		Say.that(Till.vTj == Till.vTe);
		Say.that(Till.vTj != Till.nvTe);
		Say.that(Till.vTj == Till.vTf);
		Say.that(Till.vTj != Till.nvTf);
		Say.that(Till.vTj == Till.vTg);
		Say.that(Till.vTj != Till.nvTg);
		Say.that(Till.vTj == Till.vTh);
		Say.that(Till.vTj != Till.nvTh);
		Say.that(Till.vTj == Till.vTi);
		Say.that(Till.vTj != Till.nvTi);
		Say.that(Till.vTj == Till.word);
		Say.that(Till.vTj != Till.nword);
		Say.that(Till.word == Till.vTj);
		Say.that(Till.word != Till.nvTj);
	}

	public static function sameTextMore():Void {
		Say.that(Till.vTj == Till.vIe);
		Say.that(Till.vTj == Till.vIg);
		Say.that(Till.vTj == Till.vIj);
		Say.that(Till.vTj == Till.vId);
	}
}
