package hxscript.runtime;

import haxe.Constraints.IMap;
import haxe.ds.BalancedTree;
import Reflect as HaxeReflect;
import hxscript.proxy.TypeProxy;
import hxscript.proxy.TypeProxy.ICustomEnumValueType;

/** A map keyed by the values of a script's enum, told apart by constructor and arguments as Haxe's own does. */
class ScriptedEnumMap extends BalancedTree<Dynamic, Dynamic> implements IMap<Dynamic, Dynamic> {
	override function compare(k1:Dynamic, k2:Dynamic):Int {
		if (isEnumValue(k1) && isEnumValue(k2)) {
			var apart:Int = TypeProxy.enumIndex(k1) - TypeProxy.enumIndex(k2);
			return apart != 0 ? apart : compareAll(TypeProxy.enumParameters(k1), TypeProxy.enumParameters(k2));
		}

		if (k1 is Array && k2 is Array)
			return compareAll(k1, k2);

		return HaxeReflect.compare(k1, k2);
	}

	/** @return Which list comes first: the shorter one, else the one whose first differing element does. */
	function compareAll(a:Null<Array<Dynamic>>, b:Null<Array<Dynamic>>):Int {
		var length:Int = a == null ? 0 : a.length;
		var apart:Int = length - (b == null ? 0 : b.length);
		if (apart != 0)
			return apart;

		for (i in 0...length) {
			apart = compare(a[i], b[i]);
			if (apart != 0)
				return apart;
		}

		return 0;
	}

	static function isEnumValue(v:Dynamic):Bool {
		return v is ICustomEnumValueType || HaxeReflect.isEnumValue(v);
	}

	override public function copy():ScriptedEnumMap {
		var copied:ScriptedEnumMap = new ScriptedEnumMap();
		copied.root = root;
		return copied;
	}
}
