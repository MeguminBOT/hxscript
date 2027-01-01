import Question.Asked;

/**
 * Questions that are wrong on purpose, each in its own way.
 *
 * They go the whole way of every other question, on every platform and in every mode, and `Table` has to find each
 * of them wrong. A column where one comes out right fails: what let it through would let others through as well.
 */
class Decoys {
	/** What they are called as a part. */
	public static inline final PART:String = 'wrong on purpose';

	/** What a twin leaves behind for the next time it runs. */
	static var left:Int = 0;

	/** @return Those `Judge` has to find wrong as well. */
	public static function judged():Array<Question> {
		return [
			asked('another answer', 'return 1;', '2'),
			asked('an error in place of an answer', 'throw "one";', '1'),
			asked('an answer in place of an error', 'return 1;', 'threw one'),
			asked('another error', 'throw "one";', 'threw two'),
			asked('a name there is not', 'return nowhere;', '1')
		];
	}

	/** @return All of them. */
	public static function all():Array<Question> {
		var out:Array<Question> = judged();
		var refused:String = 'var n:Int = 1; if (n == 2) return nowhere; return n;';

		out.push(made('no answer at all', [], '1'));
		out.push(made('nothing to call', [{path: 'world.T', code: 'package world;\n\nclass T {}\n'}], '1'));
		out.push(made('an ended process', source('Sys.exit(3); return 1;'), '1', Twins.JUDGES));

		out.push(only(made('a loose script with another answer', [{path: 'loose', code: 'return 1;'}], '2'), Interpreted));
		out.push(only(made('a loose script that ends with an error', [{path: 'loose', code: 'throw "one";'}], '1'), Interpreted));

		out.push(only(made('left interpreted', source(refused), '1'), Compiled));
		var beside:Question = only(made('left interpreted for no fault of the other module',
			source(refused).concat([{path: 'world.Other', code: 'package world;\n\nclass Other {}\n'}]), '1'), Compiled);
		beside.interpreted = ['world.Other'];
		out.push(beside);

		out.push(made('a report nobody expects', source('return 1;', 'static var bad:Int = fails(); static function fails():Int { throw "one"; }'), '1'));
		var silent:Question = made('a report that does not come', source('return 1;'), '1');
		silent.said = 'T.bad: one';
		out.push(silent);

		out.push(made('a test with a check that fails', source('Verdict.same(1, 2); return Verdict.all();'), 'ok', Twins.JUDGES));
		out.push(made('a test without a check', source('return Verdict.all();'), 'ok', Twins.JUDGES));
		out.push(made('a test that expects an error', source('Verdict.raises(function() {}); return Verdict.all();'), 'ok', Twins.JUDGES));

		out.push(twin('a twin that says something else', () -> Say.that(1), 'Say.that(2);'));
		out.push(twin('a twin that says it as a text', () -> Say.that(1), 'Say.that("1");'));
		out.push(twin('a twin that says less', () -> { Say.that(1); Say.that(2); }, 'Say.that(1);'));
		out.push(twin('a twin that says more', () -> Say.that(1), 'Say.that(1); Say.that(2);'));
		out.push(twin('a twin that ends with an error', () -> Say.that(1), 'Say.that(1); throw "one";'));
		out.push(twin('twins that say nothing', () -> {}, ''));
		out.push(twin('twins that end with the same error', () -> throw 'one', 'throw "one";'));
		out.push(twin('a twin Haxe answers another way each time', () -> Say.that(++left), 'Say.that(1);'));

		var here:Question = twin('a twin that says what Haxe says on this platform alone', () -> Say.that(1), 'Say.that(1);');
		here.disputed = [1 => '2'];
		out.push(here);
		var agreed:Question = twin('a twin with a disputed answer nobody disputes', () -> Say.that(1), 'Say.that(1);');
		agreed.disputed = [1 => '1'];
		agreed.targets = ['cpp'];
		out.push(agreed);

		return out;
	}

	/** @return A question that is one body, as `Conformance` makes them. */
	static function asked(label:String, body:String, want:String):Question {
		return made(label, source(body), want);
	}

	/** @return A question that compares what a body says with what a function of this program does. */
	static function twin(label:String, haxe:Void->Void, body:String):Question {
		var out:Question = made(label, source(body), 'as Haxe', Twins.JUDGES);
		out.haxe = haxe;
		return out;
	}

	static function only(question:Question, asked:Asked):Question {
		question.asked = asked;
		if (asked == Interpreted)
			question.entry = null;
		return question;
	}

	static function made(label:String, modules:Array<Question.Source>, want:String, ?targets:Array<String>):Question {
		return {
			id: '$PART/$label',
			part: PART,
			want: want,
			modules: modules,
			entry: 'world.T',
			method: 'run',
			interpreted: [],
			asked: Everywhere,
			targets: targets ?? [],
			isDecoy: true
		};
	}

	static function source(body:String, members:String = ''):Array<Question.Source> {
		return [{path: 'world.T', code: 'package world;\n\nclass T {\n\t$members\n\n\tpublic static function run():Dynamic {\n\t\t$body\n\t\treturn null;\n\t}\n}\n'}];
	}
}
