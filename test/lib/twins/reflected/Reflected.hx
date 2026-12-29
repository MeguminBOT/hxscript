package twins.reflected;

import twins.reflected.Till;

/** What `Type`, `Reflect` and `Std` say about types and values of another module. */
class Reflected {
	public static function kinds():Void {
		Say.that(Type.typeof("a").match(TClass(String)));
		Say.that(Type.typeof("a").match(TClass(_)));
		Say.that(Type.typeof(1).match(TInt) + "" + Type.typeof(1.5).match(TFloat) + Type.typeof(null).match(TNull) + Type.typeof(true).match(TBool) + Type.typeof({}).match(TObject));
		Say.that(Type.typeof(Nil).match(TEnum(Kind)) + "" + Type.typeof(Nil).match(TEnum(_)) + Type.typeof(x -> x).match(TFunction));
		Say.that(switch (Type.typeof("a")) { case TClass(String): "text"; case TClass(c): "class"; case _: "other"; });
		Say.that(switch (Type.typeof(new Low())) { case TClass(Till): "till"; case TClass(Low): "low"; case _: "other"; });
		Say.that(switch (Type.typeof([1])) { case TClass(c): Type.getClassName(c); case _: "other"; });
		Say.that(switch (Type.typeof(One(1))) { case TEnum(e): Type.getEnumConstructs(e).join(","); case _: "other"; });
	}

	public static function names():Void {
		Say.that(Type.getClassName(Type.getClass(new Low())) + " " + Type.getClassName(Type.getSuperClass(Low)) + (Type.getSuperClass(Till) == null));
		Say.that(Type.getInstanceFields(Low).length + "," + Type.getClassFields(Till).length);
		Say.that({ var a = Type.getInstanceFields(Low); a.sort(Reflect.compare); a.join(","); });
		Say.that({ var a = Type.getClassFields(Till); a.sort(Reflect.compare); a.join(","); });
		Say.that({ var a = Reflect.fields(new Low()); a.sort(Reflect.compare); a.join(","); });
		Say.that({ var a = Reflect.fields({b: 1, a: 2}); a.sort(Reflect.compare); a.join(","); });
		Say.that(Type.getEnumName(Type.getEnum(One(1))) + " " + Type.getEnumName(Kind));
	}

	@:judges(cpp, hl)
	public static function empty():Void {
		Say.that(Type.createEmptyInstance(Low).n + "|" + Type.createInstance(Low, []).more);
	}

	public static function enums():Void {
		Say.that(Type.createEnum(Kind, "One", [3]) + "" + Type.createEnumIndex(Kind, 0) + Type.allEnums(Kind).length + Type.enumIndex(Two(1, "")) + Type.enumConstructor(One(1)) + Type.enumParameters(Two(1, "x")).join("-"));
		Say.that(Type.enumEq(One(1), One(1)) + "" + Type.enumEq(One(1), One(2)) + Type.enumEq(Two(1, "a"), Two(1, "a")) + Type.enumEq(Nil, Nil));
		Say.that(One(5).getName() + One(5).getIndex() + One(5).getParameters().length + Kind.createByName("Nil") + Kind.createByIndex(1, [7]) + Kind.createAll().length + One(5).equals(One(5)) + Kind.getConstructors().join("/"));
		Say.that(haxe.EnumTools.EnumValueTools.getName(Nil));
	}

	public static function fields():Void {
		Say.that(Reflect.field(new Till(), "n") + "" + Reflect.getProperty(new Till(), "n") + Reflect.hasField({a: 1}, "a") + Reflect.hasField({a: 1}, "b"));
		Say.that({ var o = new Till(); Reflect.setField(o, "n", 5); Reflect.setProperty(o, "s", "x"); o.n + o.s; });
		Say.that({ var o:Dynamic = {a: 1}; Reflect.deleteField(o, "a") + "" + Reflect.deleteField(o, "a") + Reflect.hasField(o, "a"); });
		Say.that({ var o = {a: 1, b: "x"}; var c = Reflect.copy(o); c.a = 5; o.a + c.a + c.b; });
	}

	public static function functions():Void {
		Say.that(Reflect.callMethod(new Till(), new Till().go, [4]) + Reflect.callMethod(null, Till.st, [2]));
		Say.that({ var o = new Till(); Reflect.callMethod(o, Reflect.field(o, "go"), [4]); });
		Say.that({ var f = Till.st; var g = Till.st; Reflect.compareMethods(f, g) + "" + Reflect.compareMethods(f, new Till().go); });
		Say.that({ var o = new Till(); Reflect.compareMethods(o.go, o.go) + "" + Reflect.isFunction(o.go) + Reflect.isFunction(1); });
		Say.that(Reflect.makeVarArgs(a -> a.length)(1, 2, 3));
		Say.that({ var f = Reflect.makeVarArgs(function(a:Array<Dynamic>):Dynamic return a.join("+")); f("a", 1); });
	}

	public static function asking():Void {
		Say.that(Reflect.compare(1, 2) + "," + Reflect.compare("b", "a") + "," + Reflect.compare(1.5, 1.5));
		Say.that(Reflect.isObject({}) + "" + Reflect.isObject("a") + Reflect.isObject(1) + Reflect.isObject(new Till()) + Reflect.isObject(Till) + Reflect.isEnumValue(Nil) + Reflect.isEnumValue(1));
		Say.that((new Low() is Till) + "" + (new Till() is Low) + (new Does() is Can) + (new Till() is Can) + (Nil is Kind) + ([1] is Array) + (1 is Float) + (1.5 is Int) + (null is Till) + ("" is Dynamic));
		Say.that(Std.isOfType(new Low(), Till) + "" + Std.isOfType(1, Int) + Std.isOfType(1, Float) + Std.isOfType(true, Bool) + Std.isOfType([1], Array) + Std.isOfType(new Does(), Can));
		Say.that(Std.downcast(new Low(), Low).more + "" + Std.downcast(new Till(), Low));
		Say.that(cast(new Low(), Till).n);
		Say.that(try { cast(new Till(), Low).more; "no"; } catch (e:Dynamic) "caught");
		Say.that(try { var x:Dynamic = "s"; cast(x, Int) + 1 + ""; } catch (e:Dynamic) "caught");
	}

	public static function loose():Void {
		Say.that({ var x:Dynamic = 5; var y:Int = x; y + 1; });
		Say.that({ var x:Any = 5; (x : Int) + 1; });
		Say.that({ var p:Pair = {a: 1}; p.b == null; });
		Say.that({ var p:Pair = {a: 1, b: "z"}; p.b + p.a; });
		Say.that({ var c:Can = new Does(); c.can(); });
		Say.that({ var c:Array<Can> = [new Does(), new Does()]; c.map(x -> x.can()).join("+"); });
		Say.that({ var f:Int->Int = new Till().go; f(3); });
		Say.that({ var c:Class<Till> = Low; Type.createInstance(c, []).go(1); });
		Say.that({ var d:Dynamic = Till; d.st(4); });
		Say.that({ var d:Dynamic = new Till(); d.n = 7; d.n++; d.n += 2; d.n; });
		Say.that({ var d:Dynamic = {a: {b: [1, 2]}}; d.a.b[1] = 5; d.a.c = "x"; d.a.b.join(",") + d.a.c; });
		Say.that({ var d:Dynamic = [1, 2, 3]; d.push(4); d.length + d[3]; });
		Say.that({ var d:Dynamic = "text"; d.length + d.toUpperCase() + d.charAt(1); });
	}

	public static function found():Void {
		Say.that(Type.resolveClass("a.Till") == null);
		Say.that(Type.resolveClass("haxe.ds.StringMap") != null);
		Say.that(Type.resolveEnum("nope") == null);
		Say.that(Till.any(null) == null);
		Say.that(Till.any(Till.any) != null);
		Say.that(haxe.rtti.Meta.getType(Till) != null);
	}
}
