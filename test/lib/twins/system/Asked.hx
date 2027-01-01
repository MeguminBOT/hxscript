package twins.system;

/** What `Sys` answers. */
class Asked {
	public static function clocks():Void {
		#if sys
		var before:Float = Sys.time();
		Say.that(before > 1000000000);
		Say.that(Sys.cpuTime() >= 0);
		Sys.sleep(0.02);
		Say.that(Sys.time() > before);
		Say.that(Sys.time() - before < 60);
		#end
	}

	public static function functionsAsValues():Void {
		#if sys
		var clock:Void->Float = Sys.time;
		var wait:Float->Void = Sys.sleep;
		var end:Int->Void = Sys.exit;
		var read:Bool->Int = Sys.getChar;
		var named:Void->String = Sys.systemName;
		wait(0.001);
		Say.that(clock() > 1000000000);
		Say.that([Sys.time, Sys.cpuTime].map(f -> f() >= 0));
		Say.that(end != null && read != null);
		Say.that(named() == Sys.systemName());
		Say.that(Reflect.isFunction(Sys.exit));
		Say.that((Reflect.callMethod(Sys, Sys.time, []) : Float) > 1000000000);
		#end
	}

	public static function names():Void {
		#if sys
		Say.that(Sys.systemName());
		Say.that(Sys.args().length);
		Say.that(Sys.getCwd() == Sys.getCwd() && Sys.getCwd().length > 0);
		Say.that(Sys.programPath() != null);
		#end
	}

	public static function environment():Void {
		#if sys
		Say.that(Sys.getEnv("HXSCRIPT_TWIN_OF_NOBODY"));
		Sys.putEnv("HXSCRIPT_TWIN", "one two");
		Say.that(Sys.getEnv("HXSCRIPT_TWIN"));
		Say.that(Sys.environment().get("HXSCRIPT_TWIN"));
		Say.that([for (name => value in Sys.environment()) if (name == "HXSCRIPT_TWIN") value]);
		Sys.putEnv("HXSCRIPT_TWIN", null);
		Say.that(Sys.getEnv("HXSCRIPT_TWIN"));
		#end
	}

	public static function commands():Void {
		#if sys
		Say.that(Sys.command("exit 3"));
		Say.that(Sys.command("exit 0"));
		#end
	}
}
