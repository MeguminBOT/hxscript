package twins.untold;

import twins.untold.Till;

/** Lists that are empty for another reason than `[]`. */
class Lists {
	public static function chosenCalled():Void {
		Say.that({ var l = Till.yes ? [] : null; l.push(new Cents(6)); l[0].show(); });
		Say.that({ var l = Till.yes ? [] : null; l[0] = new Cents(6); l[0].show(); });
		Say.that({ var l = Till.yes ? [] : null; Till.take(l); l[0].show(); });
		Say.that({ var l = if (Till.yes) [] else []; l.push(new Cents(6)); l[0].show(); });
		Say.that({ var l = if (Till.yes) [] else []; l[0] = new Cents(6); l[0].show(); });
		Say.that({ var l = if (Till.yes) [] else []; Till.take(l); l[0].show(); });
		Say.that({ var l = switch (1) { case 1: []; case _: null; }; l.push(new Cents(6)); l[0].show(); });
		Say.that({ var l = switch (1) { case 1: []; case _: null; }; l[0] = new Cents(6); l[0].show(); });
		Say.that({ var l = switch (1) { case 1: []; case _: null; }; Till.take(l); l[0].show(); });
		Say.that({ var l = [for (i in 0...0) null]; l.push(new Cents(6)); l[0].show(); });
		Say.that({ var l = [for (i in 0...0) null]; l[0] = new Cents(6); l[0].show(); });
		Say.that({ var l = new Array(); l.push(new Cents(6)); l[0].show(); });
		Say.that({ var l = new Array(); l[0] = new Cents(6); l[0].show(); });
		Say.that({ var l = new Array(); Till.take(l); l[0].show(); });
		Say.that({ var l = ([] : Array<Cents>); l.push(new Cents(6)); l[0].show(); });
		Say.that({ var l = ([] : Array<Cents>); l[0] = new Cents(6); l[0].show(); });
		Say.that({ var l = ([] : Array<Cents>); Till.take(l); l[0].show(); });
		Say.that({ var l = new Array<Cents>(); l.push(new Cents(6)); l[0].show(); });
		Say.that({ var l = new Array<Cents>(); l[0] = new Cents(6); l[0].show(); });
		Say.that({ var l = new Array<Cents>(); Till.take(l); l[0].show(); });
	}

	public static function chosenAdded():Void {
		Say.that({ var l = Till.yes ? [] : null; l.push(new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = Till.yes ? [] : null; l[0] = new Cents(6); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = Till.yes ? [] : null; Till.take(l); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = if (Till.yes) [] else []; l.push(new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = if (Till.yes) [] else []; l[0] = new Cents(6); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = if (Till.yes) [] else []; Till.take(l); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = switch (1) { case 1: []; case _: null; }; l.push(new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = switch (1) { case 1: []; case _: null; }; l[0] = new Cents(6); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = switch (1) { case 1: []; case _: null; }; Till.take(l); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = [for (i in 0...0) null]; l.push(new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = [for (i in 0...0) null]; l[0] = new Cents(6); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = new Array(); l.push(new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = new Array(); l[0] = new Cents(6); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = new Array(); Till.take(l); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = ([] : Array<Cents>); l.push(new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = ([] : Array<Cents>); l[0] = new Cents(6); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = ([] : Array<Cents>); Till.take(l); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = new Array<Cents>(); l.push(new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = new Array<Cents>(); l[0] = new Cents(6); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = new Array<Cents>(); Till.take(l); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
	}

	public static function chosenTold():Void {
		Say.that({ var l = Till.yes ? [] : null; l.push(new Cents(6)); "" + l[0]; });
		Say.that({ var l = Till.yes ? [] : null; l[0] = new Cents(6); "" + l[0]; });
		Say.that({ var l = Till.yes ? [] : null; Till.take(l); "" + l[0]; });
		Say.that({ var l = if (Till.yes) [] else []; l.push(new Cents(6)); "" + l[0]; });
		Say.that({ var l = if (Till.yes) [] else []; l[0] = new Cents(6); "" + l[0]; });
		Say.that({ var l = if (Till.yes) [] else []; Till.take(l); "" + l[0]; });
		Say.that({ var l = switch (1) { case 1: []; case _: null; }; l.push(new Cents(6)); "" + l[0]; });
		Say.that({ var l = switch (1) { case 1: []; case _: null; }; l[0] = new Cents(6); "" + l[0]; });
		Say.that({ var l = switch (1) { case 1: []; case _: null; }; Till.take(l); "" + l[0]; });
		Say.that({ var l = [for (i in 0...0) null]; l.push(new Cents(6)); "" + l[0]; });
		Say.that({ var l = [for (i in 0...0) null]; l[0] = new Cents(6); "" + l[0]; });
		Say.that({ var l = new Array(); l.push(new Cents(6)); "" + l[0]; });
		Say.that({ var l = new Array(); l[0] = new Cents(6); "" + l[0]; });
		Say.that({ var l = new Array(); Till.take(l); "" + l[0]; });
		Say.that({ var l = ([] : Array<Cents>); l.push(new Cents(6)); "" + l[0]; });
		Say.that({ var l = ([] : Array<Cents>); l[0] = new Cents(6); "" + l[0]; });
		Say.that({ var l = ([] : Array<Cents>); Till.take(l); "" + l[0]; });
		Say.that({ var l = new Array<Cents>(); l.push(new Cents(6)); "" + l[0]; });
		Say.that({ var l = new Array<Cents>(); l[0] = new Cents(6); "" + l[0]; });
		Say.that({ var l = new Array<Cents>(); Till.take(l); "" + l[0]; });
	}

	public static function chosenWalked():Void {
		Say.that({ var l = Till.yes ? [] : null; l.push(new Cents(6)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = Till.yes ? [] : null; l[0] = new Cents(6); [for (q in l) q.show()].join(","); });
		Say.that({ var l = Till.yes ? [] : null; Till.take(l); [for (q in l) q.show()].join(","); });
		Say.that({ var l = if (Till.yes) [] else []; l.push(new Cents(6)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = if (Till.yes) [] else []; l[0] = new Cents(6); [for (q in l) q.show()].join(","); });
		Say.that({ var l = if (Till.yes) [] else []; Till.take(l); [for (q in l) q.show()].join(","); });
		Say.that({ var l = switch (1) { case 1: []; case _: null; }; l.push(new Cents(6)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = switch (1) { case 1: []; case _: null; }; l[0] = new Cents(6); [for (q in l) q.show()].join(","); });
		Say.that({ var l = switch (1) { case 1: []; case _: null; }; Till.take(l); [for (q in l) q.show()].join(","); });
		Say.that({ var l = [for (i in 0...0) null]; l.push(new Cents(6)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = [for (i in 0...0) null]; l[0] = new Cents(6); [for (q in l) q.show()].join(","); });
		Say.that({ var l = new Array(); l.push(new Cents(6)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = new Array(); l[0] = new Cents(6); [for (q in l) q.show()].join(","); });
		Say.that({ var l = new Array(); Till.take(l); [for (q in l) q.show()].join(","); });
		Say.that({ var l = ([] : Array<Cents>); l.push(new Cents(6)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = ([] : Array<Cents>); l[0] = new Cents(6); [for (q in l) q.show()].join(","); });
		Say.that({ var l = ([] : Array<Cents>); Till.take(l); [for (q in l) q.show()].join(","); });
		Say.that({ var l = new Array<Cents>(); l.push(new Cents(6)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = new Array<Cents>(); l[0] = new Cents(6); [for (q in l) q.show()].join(","); });
		Say.that({ var l = new Array<Cents>(); Till.take(l); [for (q in l) q.show()].join(","); });
	}

	public static function chosenCopied():Void {
		Say.that({ var l = Till.yes ? [] : null; l.push(new Cents(6)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = Till.yes ? [] : null; l[0] = new Cents(6); { var d = l[0]; d.show(); }; });
		Say.that({ var l = Till.yes ? [] : null; Till.take(l); { var d = l[0]; d.show(); }; });
		Say.that({ var l = if (Till.yes) [] else []; l.push(new Cents(6)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = if (Till.yes) [] else []; l[0] = new Cents(6); { var d = l[0]; d.show(); }; });
		Say.that({ var l = if (Till.yes) [] else []; Till.take(l); { var d = l[0]; d.show(); }; });
		Say.that({ var l = switch (1) { case 1: []; case _: null; }; l.push(new Cents(6)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = switch (1) { case 1: []; case _: null; }; l[0] = new Cents(6); { var d = l[0]; d.show(); }; });
		Say.that({ var l = switch (1) { case 1: []; case _: null; }; Till.take(l); { var d = l[0]; d.show(); }; });
		Say.that({ var l = [for (i in 0...0) null]; l.push(new Cents(6)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = [for (i in 0...0) null]; l[0] = new Cents(6); { var d = l[0]; d.show(); }; });
		Say.that({ var l = new Array(); l.push(new Cents(6)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = new Array(); l[0] = new Cents(6); { var d = l[0]; d.show(); }; });
		Say.that({ var l = new Array(); Till.take(l); { var d = l[0]; d.show(); }; });
		Say.that({ var l = ([] : Array<Cents>); l.push(new Cents(6)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = ([] : Array<Cents>); l[0] = new Cents(6); { var d = l[0]; d.show(); }; });
		Say.that({ var l = ([] : Array<Cents>); Till.take(l); { var d = l[0]; d.show(); }; });
		Say.that({ var l = new Array<Cents>(); l.push(new Cents(6)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = new Array<Cents>(); l[0] = new Cents(6); { var d = l[0]; d.show(); }; });
		Say.that({ var l = new Array<Cents>(); Till.take(l); { var d = l[0]; d.show(); }; });
	}

	public static function chosenFilled():Void {
		Say.that({ var l = Till.yes ? [] : null; l.push(new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = Till.yes ? [] : null; l[0] = new Cents(6); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = Till.yes ? [] : null; Till.take(l); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = if (Till.yes) [] else []; l.push(new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = if (Till.yes) [] else []; l[0] = new Cents(6); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = if (Till.yes) [] else []; Till.take(l); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = switch (1) { case 1: []; case _: null; }; l.push(new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = switch (1) { case 1: []; case _: null; }; l[0] = new Cents(6); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = switch (1) { case 1: []; case _: null; }; Till.take(l); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = [for (i in 0...0) null]; l.push(new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = [for (i in 0...0) null]; l[0] = new Cents(6); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = new Array(); l.push(new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = new Array(); l[0] = new Cents(6); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = new Array(); Till.take(l); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = ([] : Array<Cents>); l.push(new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = ([] : Array<Cents>); l[0] = new Cents(6); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = ([] : Array<Cents>); Till.take(l); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = new Array<Cents>(); l.push(new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = new Array<Cents>(); l[0] = new Cents(6); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = new Array<Cents>(); Till.take(l); { l.push(2.5); l[l.length - 1].show(); }; });
	}

	public static function laterCalled():Void {
		Say.that({ var l = null; l = []; l.push(new Cents(6)); l[0].show(); });
		Say.that({ var l = null; l = []; l[0] = new Cents(6); l[0].show(); });
		Say.that({ var l = null; l = []; Till.take(l); l[0].show(); });
	}

	public static function laterAdded():Void {
		Say.that({ var l = null; l = []; l.push(new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = null; l = []; l[0] = new Cents(6); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = null; l = []; Till.take(l); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
	}

	public static function laterTold():Void {
		Say.that({ var l = null; l = []; l.push(new Cents(6)); "" + l[0]; });
		Say.that({ var l = null; l = []; l[0] = new Cents(6); "" + l[0]; });
		Say.that({ var l = null; l = []; Till.take(l); "" + l[0]; });
	}

	public static function laterWalked():Void {
		Say.that({ var l = null; l = []; l.push(new Cents(6)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = null; l = []; l[0] = new Cents(6); [for (q in l) q.show()].join(","); });
		Say.that({ var l = null; l = []; Till.take(l); [for (q in l) q.show()].join(","); });
	}

	public static function laterCopied():Void {
		Say.that({ var l = null; l = []; l.push(new Cents(6)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = null; l = []; l[0] = new Cents(6); { var d = l[0]; d.show(); }; });
		Say.that({ var l = null; l = []; Till.take(l); { var d = l[0]; d.show(); }; });
	}

	public static function laterFilled():Void {
		Say.that({ var l = null; l = []; l.push(new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = null; l = []; l[0] = new Cents(6); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = null; l = []; Till.take(l); { l.push(2.5); l[l.length - 1].show(); }; });
	}

	public static function answeredCalled():Void {
		Say.that({ var l = Till.empty(); l.push(new Cents(6)); l[0].show(); });
		Say.that({ var l = Till.empty(); l[0] = new Cents(6); l[0].show(); });
		Say.that({ var l = Till.empty(); Till.take(l); l[0].show(); });
	}

	public static function answeredAdded():Void {
		Say.that({ var l = Till.empty(); l.push(new Cents(6)); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = Till.empty(); l[0] = new Cents(6); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
		Say.that({ var l = Till.empty(); Till.take(l); { var c:Cents = 1.0; c += l[0]; c.show(); }; });
	}

	public static function answeredTold():Void {
		Say.that({ var l = Till.empty(); l.push(new Cents(6)); "" + l[0]; });
		Say.that({ var l = Till.empty(); l[0] = new Cents(6); "" + l[0]; });
		Say.that({ var l = Till.empty(); Till.take(l); "" + l[0]; });
	}

	public static function answeredWalked():Void {
		Say.that({ var l = Till.empty(); l.push(new Cents(6)); [for (q in l) q.show()].join(","); });
		Say.that({ var l = Till.empty(); l[0] = new Cents(6); [for (q in l) q.show()].join(","); });
		Say.that({ var l = Till.empty(); Till.take(l); [for (q in l) q.show()].join(","); });
	}

	public static function answeredCopied():Void {
		Say.that({ var l = Till.empty(); l.push(new Cents(6)); { var d = l[0]; d.show(); }; });
		Say.that({ var l = Till.empty(); l[0] = new Cents(6); { var d = l[0]; d.show(); }; });
		Say.that({ var l = Till.empty(); Till.take(l); { var d = l[0]; d.show(); }; });
	}

	public static function answeredFilled():Void {
		Say.that({ var l = Till.empty(); l.push(new Cents(6)); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = Till.empty(); l[0] = new Cents(6); { l.push(2.5); l[l.length - 1].show(); }; });
		Say.that({ var l = Till.empty(); Till.take(l); { l.push(2.5); l[l.length - 1].show(); }; });
	}

	public static function linkedCalled():Void {
		Say.that({ var l = new List(); l.add(new Cents(6)); l.first().show(); });
		Say.that({ var l = new List(); l.add(new Cents(6)); l.last().show(); });
		Say.that({ var l = new List(); l.add(new Cents(6)); l.pop().show(); });
		Say.that({ var l = new List(); l.add(new Cents(6)); l.map(q -> q.show()).first(); });
		Say.that({ var l = new List(); l.add(new Cents(6)); l.filter(q -> true).first().show(); });
		Say.that({ var l = new List(); l.add(new Cents(6)); Lambda.array(l)[0].show(); });
		Say.that({ var l = new List(); l.push(new Cents(6)); l.first().show(); });
		Say.that({ var l = new List(); l.push(new Cents(6)); l.last().show(); });
		Say.that({ var l = new List(); l.push(new Cents(6)); l.pop().show(); });
		Say.that({ var l = new List(); l.push(new Cents(6)); l.map(q -> q.show()).first(); });
		Say.that({ var l = new List(); l.push(new Cents(6)); l.filter(q -> true).first().show(); });
		Say.that({ var l = new List(); l.push(new Cents(6)); Lambda.array(l)[0].show(); });
		Say.that({ var l = new List(); for (i in 0...1) l.add(new Cents(6)); l.first().show(); });
		Say.that({ var l = new List(); for (i in 0...1) l.add(new Cents(6)); l.last().show(); });
		Say.that({ var l = new List(); for (i in 0...1) l.add(new Cents(6)); l.pop().show(); });
		Say.that({ var l = new List(); for (i in 0...1) l.add(new Cents(6)); l.map(q -> q.show()).first(); });
		Say.that({ var l = new List(); for (i in 0...1) l.add(new Cents(6)); l.filter(q -> true).first().show(); });
		Say.that({ var l = new List(); for (i in 0...1) l.add(new Cents(6)); Lambda.array(l)[0].show(); });
	}

	public static function linkedAdded():Void {
		Say.that({ var l = new List(); l.add(new Cents(6)); { var c:Cents = 1.0; c += l.first(); c.show(); }; });
		Say.that({ var l = new List(); l.push(new Cents(6)); { var c:Cents = 1.0; c += l.first(); c.show(); }; });
		Say.that({ var l = new List(); for (i in 0...1) l.add(new Cents(6)); { var c:Cents = 1.0; c += l.first(); c.show(); }; });
	}

	public static function linkedTold():Void {
		Say.that({ var l = new List(); l.add(new Cents(6)); "" + l.first(); });
		Say.that({ var l = new List(); l.push(new Cents(6)); "" + l.first(); });
		Say.that({ var l = new List(); for (i in 0...1) l.add(new Cents(6)); "" + l.first(); });
	}

	public static function linkedWalked():Void {
		Say.that({ var l = new List(); l.add(new Cents(6)); [for (q in l) q.show()].join(""); });
		Say.that({ var l = new List(); l.push(new Cents(6)); [for (q in l) q.show()].join(""); });
		Say.that({ var l = new List(); for (i in 0...1) l.add(new Cents(6)); [for (q in l) q.show()].join(""); });
	}

	public static function linkedCopied():Void {
		Say.that({ var l = new List(); l.add(new Cents(6)); { var d = l.first(); d.show(); }; });
		Say.that({ var l = new List(); l.push(new Cents(6)); { var d = l.first(); d.show(); }; });
		Say.that({ var l = new List(); for (i in 0...1) l.add(new Cents(6)); { var d = l.first(); d.show(); }; });
	}

	public static function linkedFilled():Void {
		Say.that({ var l = new List(); l.add(new Cents(6)); { l.add(2.5); l.last().show(); }; });
		Say.that({ var l = new List(); l.push(new Cents(6)); { l.add(2.5); l.last().show(); }; });
		Say.that({ var l = new List(); for (i in 0...1) l.add(new Cents(6)); { l.add(2.5); l.last().show(); }; });
	}
}
