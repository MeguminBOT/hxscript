/**
 * Shared assertions, output and exit code for the test suites.
 *
 * The counters are static and shared on purpose. An aggregate runs many tests in one process and reports
 * once at the end, so the totals have to survive across them.
 *
 * What is known to fail is listed in `test/known-failing.txt` under this program's column, `suite-` and what
 * `-D hxs_suite` says or else the target, by the name of the check. A failure the list does not name fails the run, and so does a check it
 * names that passes, so the list can only get shorter.
 */
class TestCase {
	/** Assertions that held. */
	public static var pass:Int = 0;

	/** Assertions that did not, and are not known to. */
	public static var fail:Int = 0;

	/** Assertions that did not, as `known-failing.txt` says. */
	public static var known:Int = 0;

	/** What the list says about this program, by check. */
	static final expected:Map<String, String> = TestCaseList.read();

	/** The checks the list names that did fail. */
	static final seen:Map<String, Bool> = [];

	/**
	 * Compares by rendered value rather than with `==`: the results are `Dynamic` coming back from a
	 * script, and two equal arrays are not `==` on any target.
	 *
	 * @param name What is being checked, printed either way.
	 * @param got The value the script produced.
	 * @param want The value it should have produced.
	 */
	public static function eq(name:String, got:Dynamic, want:Dynamic):Void {
		if (Std.string(got) == Std.string(want)) {
			pass++;
			log('  ok   $name = $got');
		} else {
			missed(name, 'got $got want $want');
		}
	}

	/**
	 * @param name What is being checked.
	 * @param cond Whether it held.
	 */
	public static function ok(name:String, cond:Bool):Void {
		if (cond) {
			pass++;
			log('  ok   $name');
		} else {
			missed(name, 'did not hold');
		}
	}

	/**
	 * Records a failure that is not a comparison, for a test that threw where it should not have.
	 *
	 * @param name What was being checked.
	 * @param why The reason.
	 */
	public static function bad(name:String, why:String):Void {
		missed(name, why);
	}

	/**
	 * What the probes call, which sweep a broad surface for something a script cannot reach. A miss is a
	 * failure like any other.
	 *
	 * @param name The construct being probed.
	 * @param got What it produced.
	 * @param want What it should have produced.
	 */
	public static function gap(name:String, got:Dynamic, want:Dynamic):Void {
		eq(name, got, want);
	}

	static function missed(name:String, why:String):Void {
		var key:String = StringTools.trim(name);

		if (expected.exists(key)) {
			known++;
			seen.set(key, true);
			log('  known $name : $why');
		} else {
			fail++;
			log('  FAIL $name : $why');
		}
	}

	/**
	 * @param name A heading for the group of checks that follows.
	 */
	public static function section(name:String):Void {
		log('-- $name --');
	}

	/**
	 * Writes one line, on whichever target this is.
	 *
	 * @param s The line.
	 */
	public static function log(s:String):Void {
		Shell.line(s);
	}

	/** Prints the totals without ending the process, for an aggregate reporting between tests. */
	public static function summary():Void {
		log('== $pass passed, $fail failed, $known known to fail ==');
	}

	/** Prints the totals and ends the process, non-zero when anything failed that the list does not name. */
	public static function exit():Void {
		summary();
		Shell.exit(fail == 0 ? 0 : 1);
	}

	/**
	 * Ends an aggregate, which has run every check the list can name: one it names that did not fail is
	 * reported as a failure.
	 */
	public static function finish():Void {
		for (name in expected.keys()) {
			if (!seen.exists(name)) {
				fail++;
				log('  FAIL $name : is listed as failing, and does not');
			}
		}

		exit();
	}
}
