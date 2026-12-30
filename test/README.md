# Tests

One idea runs through all of this: **a script gives the same answer on every platform and in every mode, and it
is the answer Haxe gives.** So a script construct is tested once, in one list, and every platform and every way
of running a script is asked the whole list.

## Running

Everything that can run on this machine:

```sh
sh test/all.sh                 # --quick for the script cases alone, --no-sandbox without the two sandboxes
```

Or one part of it, from the repository root:

| command | asks |
| --- | --- |
| `sh test/run.sh` | does the library build and pass its suites on each Haxe target |
| `sh test/run.sh cpp js` | the same for some of them |
| `sh test/run.sh variants` | the suite built other ways: full dead code elimination, null checks, modern js |
| `sh test/steps.sh` | does what the library does to a host's build come out right |
| `haxe test/lib/judge.hxml` | are the answers written beside the cases Haxe's own |
| `sh test/lib/conformance.sh` | collects what every way of running a script answers |
| `haxe test/lib/table.hxml` | is any of that wrong, and writes [`docs/support-table.md`](../docs/support-table.md) |
| `sh test/sandbox.sh` | do projects over lime, openfl and flixel give the same in every mode and every mix |

All of it runs on GitHub for every push and pull request, see [`tests.yml`](../.github/workflows/tests.yml).
Eval, python, lua, php and java have no job there and are asked only by name: `sh test/run.sh python`,
`sh test/lib/conformance.sh python-interp`.

While working on something:

```sh
# one test
haxe -cp src -cp test/common -cp test/common/fixtures -cp test/lib -main ReturnTest --interp

# one column, and only the cases whose name starts with something
sh test/lib/conformance.sh hxcpp-cppia
cd bin_test/conformance/hxcpp-cppia && ./ConformanceProbe.exe --nojit --only enums/
```

`sh test/lib/pinned.sh <command>` keeps a command and everything it starts on some of the cores (Windows).

## The cases

`lib/cases` holds the programs, by part of the language, and `lib/Corpus.hx` and `lib/Frontier.hx` the older ones.
A case is a name, the body of a function, and what that function returns, as text:

```haxe
check('split without separator', "return 'abc'.split('');", '[a,b,c]');
```

A third text holds other members of the class around it, a fourth what stands before that class. A case of
several modules gives their sources instead, the one with `answer()` among them.

Write what **Haxe** answers. `lib/Judge.hx` compiles every case as the ordinary Haxe program it also is, on eval
and on hxcpp, and fails when neither gives the written answer.

Two more kinds of questions need no written answer:

- **Twins**, in [`lib/twins`](lib/twins): a file Haxe compiles into the program and the program also loads as a
  script. Each of its functions says what it works out line by line, and both have to say the same.
- **Haxe's own tests**, which `sh test/lib/haxe-tests.sh` fetches for the Haxe in use. They are loaded as they
  are. [`lib/haxe-tests.txt`](lib/haxe-tests.txt) names those that ask the compiler rather than a program.

What is made of a case, by [`Conformance.hx`](lib/Conformance.hx):

- once as a class, which the interpreted columns interpret and the compiled ones compile,
- once as a loose script, when it needs nothing around its body,
- a world of several modules once for every mix of compiled and interpreted modules.

A column is one way of running a script on one target, see [`Columns.hx`](lib/Columns.hx). In a compiled column a
case also has to have been compiled: a module the compiler refuses is interpreted without a word, which answers
right and is not what that column is about.

Three lists stand beside the cases:

- [`lib/differences.txt`](lib/differences.txt): where a script answers differently from Haxe on purpose, and why.
  These hold for every column alike.
- [`lib/limits.txt`](lib/limits.txt): what stays another way than in Haxe in some columns, because a platform makes it
  impossible or because one of Haxe's own tests asks for something that is another way on purpose. A line whose case
  answers right fails the run.
- [`known-failing.txt`](known-failing.txt): what is wrong today, one case per line. A failure it does not name fails
  the run, and so does a line whose case answers right, so it only gets shorter. After a fix,
  `HXS_RECORD=1 haxe test/lib/table.hxml` takes the lines out. What is wrong on one system only names it behind
  the column: `hxcpp-cppia@Windows`.

## The suites

What is not a question with one answer: errors and their text, what the host sees, options of the library, the
steps of a build. Each test has a `run()`, called by the list its suite runs, and a `main()` to run it alone.

| path | holds |
| --- | --- |
| `common/` | what every target runs, listed in `AllCommon` |
| `common/fixtures/` | the host classes scripts name, extend and call |
| `cpp/` | scripts compiled on hxcpp, listed in `AllCpp`, and a few tools for a person to run |
| `hl/` | scripts compiled on HashLink, listed in `AllHlc` |
| `js/` `neko/` `python/` | what goes wrong on that target alone |
| `lib/` | the cases, what runs and judges them, `host.hxml`, which every suite and column is built with |
| `bench/` | timings, not tests: see [benchmarks.md](../docs/benchmarks.md) |

A new fixture that a script names or extends goes into the lists of [`lib/host.hxml`](lib/host.hxml).

`common/ParserTest.hx` needs no written answers: Haxe's own parser reads the same expressions while the test is
compiled, and the two trees are compared. New syntax only has to be added to its lists.

A check that is known to fail is listed in `known-failing.txt` by its name, under `suite-` and the target.

### Checks of a build

Scripts of their own, because each builds something:

| script | checks |
| --- | --- |
| `completion.sh` | an editor's completion still answers with the library in the build |
| `preset.sh` | a host's own preset is applied, whichever macro runs first |
| `warm-server.sh` | a compilation server gives the same program every time |
| `closed-output.sh` | a script's error does not end a program that has no console |
| `bridge-*.sh` | the bridges of classes that are awkward to extend |

`completion.sh` needs a game library to mean anything, flixel unless `GAME` names another.

## Results

Every run leaves its outcome in `bin_test/results`, with the exact source it was made from, so that a release can
tell whether what it is about to publish has been tested.
