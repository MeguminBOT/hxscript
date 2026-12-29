package twins.given;

import twins.given.Coins;

/** Containers of amounts another module fills. */
class Hold {
	public var ll:Array<Array<Cents>> = [];
	public var ml:Map<String, Array<Cents>> = [];
	public var l:Array<Cents> = [];
	public var o:{c:Cents, l:Array<Cents>} = {c: 1.5, l: []};
	public var lo:Array<{c:Cents}> = [];

	public function new() {}

	public function lists():String return [for (l in ll) [for (c in l) c.show()].join(",")].join(";");

	public function maps():String {
		var keys = [for (k in ml.keys()) k];
		keys.sort((a, b) -> a < b ? -1 : 1);
		return [for (k in keys) k + [for (c in ml[k]) c.show()].join(",")].join(";");
	}

	public function one():String return [for (c in l) c.show()].join(",");

	public function made():String return o.c.show() + [for (c in o.l) c.show()].join(",");

	public function objects():String return [for (c in lo) c.c.show()].join(",");
}
