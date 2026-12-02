# Changelog

## Unreleased

### Added

- **A preset for NME.** An NME build wires `nme.app`, `display`, `events`, `filters`, `geom`,
  `media`, `net`, `system`, `text`, `ui`, `utils` and the smaller runtime packages, plus `nme.Lib`
  and `nme.Assets`, bridges `nme.display.Sprite`, and gives the enum abstracts of `nme.text` and
  `nme.net` a runtime form. It does so on JavaScript too, NME's `jsprime` target, leaving out
  `Stage3D` and `OpenGLView` there, since `nme.gl.GL` is a stub on that target. `nme.net.http`, the
  server NME's tool serves a web build with, is left out everywhere. `-D hxscript_setup_skip=nme`
  turns it off.
- **`requires` can name a define that must be unset**, written after a `!`.
- **A preset for ceramic.** A ceramic project wires the whole `ceramic` package, including what its
  enabled plugins add there, and the asset names its tool generates under `assets`, so
  `assets.add(Images.HERO)` works from a script. It bridges `Entity`, `Visual`, `Quad`, `Scene`,
  `Text` and `System`, and wraps the package's abstracts, thirty-nine with no plugin enabled,
  leaving out the four whose wrapper does not build. `-D hxscript_setup_skip=ceramic` turns it off.
- **ceramic's overloaded members are callable from a script.** ceramic writes them as
  `extern inline overload`, which leaves no runtime form, so `input.keyPressed(KeyCode.SPACE)` or
  `visual.scale(2)` found nothing to call. Thirty-four now have a shim in
  `hxscript.lib.ceramic.Shims`: key, scan code, gamepad, mouse and touch polling, `Visual.scale` and
  `hits`, `Assets.add`, `shader` and `shaderAsset`, `App.onceImmediate` and
  `oncePostFlushImmediate`, the `NineSlice`, `Repeat` and `Shader` shorthands, `Fragment.get` and
  both `toPng`. Each picks the overload from its arguments and calls it, so the body that runs is
  ceramic's own.
- **`Library.typeFirst`**, classes typed whole before any bridge is generated, for a library whose
  own typing would otherwise build a bridge part-way through one of its classes. Only the ceramic
  preset sets it, for `ceramic.Entity`.

### Changed

- **The openfl preset is off in an NME build.** NME's build tool defines `openfl` and remaps
  `openfl` onto `nme` by default, so the preset switched on and wired NME a second time under
  OpenFL's names, `openfl.display.Sprite` arriving as a second bridge of `nme.display.Sprite`. It
  now asks for `openfl,!nme`. A build without NME is not affected.
- **No libhxcpp warning in a ceramic build.** ceramic's tool points every project at the hxcpp it
  ships and rewrites that on each setup, so the advice to install libhxcpp could not be taken there.
  The banner says `hxcpp 4.3.0, ceramic's own` instead of calling it a fallback, and
  `-D hxscript_require_libhxcpp` still stops the build.
- **A call shim answers a bare name and `super`.** Inside a scripted subclass, `scale(2)` was a
  null function and `super.scale(2)` an unknown name while `this.scale(2)` worked, and a script
  bound to an object through `Interp.parent` could not call a shimmed member of it by name at all.
  Only calls that failed reach the new path: one that resolves never asks the shim table.
- **`test/run.sh` runs the JavaScript suite under node** when node is on `PATH`, rather than only
  generating it.

### Fixed

- **A static holding null reads as null on hxcpp.** A class answers `is Enum` there, and a read
  that found null went on to build an enum value out of the class's statics, so
  `Screen.matchedHitVisual` read as a function and `!= null` said it was set. Interpreted scripts
  only: compiled ones read the static directly.
- **JavaScript.** The suite had never run there, and under node it failed thirty-one of its own
  tests. None fail now.
  - An abstract's wrapper could not find the abstract's implementation, which JavaScript emits
    under the abstract's name and leaves out of `$hxClasses`, so every member, operator and
    constructor of a host abstract failed with `Cannot read properties of null (reading 'apply')`.
  - A host method called by bare name, through `super`, or from a bridge into the script ran with
    `this` null or on the wrong object, since a method read off an object is not bound to it there.
    Inside a scripted subclass of NME's `Sprite`, `addEventListener` stored its listener on the
    interpreter. The same was true on neko.
  - An abstract value with no `toString` of its own printed `[object Object]`.
  - `insert`, `remove`, `contains`, `copy`, `resize`, `iterator` and `keyValueIterator` on an
    `Array`, which Haxe inlines there, had nothing to call. They have shims now.
  - A `@:forward` abstract over an `Array` pushed onto its box rather than onto the array, on neko
    as well.
  - A module importing an enum abstract stopped loading on `copy is not a function`.
- **neko** passes `a parent method can be called`, `bare forwards everything` and `forwarded method
  mutates`, three of the four failures `test/known-failing.txt` recorded for it, all the unbound
  method above.

## 2.1.0

Fifty-six pull requests from Tutez64 and a handful of follow-ups. Almost all of it is compiled
scripts and generated bridges now doing what the interpreter and Haxe already did, so a module that
was refused, crashed or answered differently compiled now runs compiled and agrees. Where a change
touches something that already worked, it says so below.

### Changed

- **hxScript asks for libhxcpp on hxcpp, and falls back to hxcpp.** [libhxcpp](https://github.com/openfl/libhxcpp)
  is the continuation of hxcpp, and its 6.0.0 carries the cppia fixes compiled scripts rely on
  (issues 1, 2, 3 and 7 of `HXCPP-ISSUES.md`). `-lib hxscript` now checks which runtime an hxcpp build
  links, from the `libhxcpp` and `hxcpp` defines or, without them, from what `haxelib libpath hxcpp`
  names, and the banner has a `runtime` line saying which. A build against hxcpp gets one warning and
  builds as before: `-D hxscript_allow_hxcpp` silences it, `-D hxscript_require_libhxcpp` makes it an
  error. It is a check rather than a haxelib dependency, because a dependency could not fall back and
  would reach HashLink and every other target too.

  `apps/sandbox`'s setup installs libhxcpp 6.0.0 and runs its setup inside the sandbox's own haxelib
  repository, falling back to hxcpp when that fails; `HXSCRIPT_RUNTIME=hxcpp` asks for hxcpp outright.
  `patches/apply-hxcpp.py` recognises a libhxcpp checkout and changes nothing in it.
- **A write or call through a null object raises `ENullAccess`.** It raised `EInvalidAccess` with a
  hint about `private` and `Config.strictAccess`, which was wrong for it. The text is now
  `Null access to field f`. A host matching on the kind or the message sees the change; `ENullAccess`
  is the last constructor of `ErrorKind`, so every existing index keeps its value. Reads through null
  still answer null unless `Config.strictNullAccess` is set (below).
- **What a scripted class throws is reported through `Sink`**, as `Script` already did and
  `embedding.md` said. With no listener these errors print once to stderr rather than through
  `trace`, so a host that watched them through a redirected `trace` wants `Sink.listen`, and a host
  that sets its own hook and never listens gets the stderr line as well.
- **Every enum abstract of OpenFL's roots has a runtime form.** The preset named four by hand
  (`BlendMode`, `CapsStyle`, `JointStyle`, `TextFormatAlign`); it now scans `openfl.display`,
  `events`, `filters`, `geom`, `text` and `utils`, so `TextFieldAutoSize.RIGHT` and thirty-nine more
  reach scripts. The abstracts that are not enumerations (`ByteArray`, `ChildAccess`, `Dictionary`,
  `EventType`, `Object`, `ShaderData`) are left as they were. The scan also reads OpenFL's
  `#if (haxe_ver >= 4.0) enum #else @:enum #end abstract` declarations, and a preset can leave
  packages out of it with the new `abstractIgnore` field, which OpenFL's sets to its `_internal`
  packages.
- **A rebuilt constructor keeps the type of an argument with a default** when it is a class,
  interface, enum, structure or function, so `for (k in m.keys())` over an optional `IMap` argument
  compiles. `String` keeps the rule it had (typed for a literal default only), and basic types stay
  untyped. In openfl's packages this changes the generated constructor of `ShaderJob` and
  `AMF3Reader`, both over a class argument that defaults to null.
- **Bridges are named apart when their names differ only in case.** hxcpp writes one file per
  class, so on Windows and macOS `ScriptedWebSocketEvent` and `ScriptedWebsocketEvent` overwrote each
  other and `__boot__.cpp` failed to compile. The second now takes its flattened path, as two
  identical names already did.

### Added

- **`Config.strictNullAccess`**, off by default: a field read, write or call on a null object
  raises, interpreted and compiled, and `?.` still reads null.
- **A script can index an `openfl.Vector` it was handed**, on hxcpp, at native speed: `v[i]` read
  null and `v[i] = x` wrote nowhere. `-D hxscript_no_vector_items` turns it off.
- **`@:allow` on script classes**, for private members and `null` accessors.
- **flixel's debugger console, watch expressions and console completion run on hxScript** when
  hscript is not installed. `-D hxscript_no_flixel_console` leaves them off.
- **`cast(e)` without a type** parses as an unsafe cast, as in Haxe: `var n:Int = cast(d);`,
  `cast(d).length`.
- **The escapes a regular expression has of its own**: `~/\d+/`, `\w`, `\s`, `\b`, `\.`, `\$`, back
  references, `\x` and `\U` reach the pattern instead of being refused. The escapes a string also has
  (`\n`, `\r`, `\t`, `\\`, `\"`, `\'`, and `\u` where JSON escapes are on) keep the reading they had,
  so `~/^panel_\\d+$/`, the usual way around the refusal, still matches `panel_12`.
- **Bridge scan flags**: `-D hxscript_bridge_exclude=<prefixes>` drops paths from a package,
  classpath or all scan; `-D hxscript_bridge_classpath=<dirs>` walks `-cp` entries with an empty
  package; `-D hxscript_bridge_eager` types each bridge before defining the next, for builds with a
  few hundred bases.

### Fixed

Compiled scripts (cppia and the JIT):

- A module refused, or ended the batch, over: a meta without arguments (`@:privateAccess new X()`);
  a throw inside the emitter itself, which now costs only that module; a dotted path naming a type
  used as a value (`Std.isOfType(v, openfl.display.Sprite)`, `haxe.Constraints.IMap`); a map entry
  written by index (`m["a"] = 3`, `+=`, `++`). A host abstract `new` that nothing wrapped segfaulted
  the JIT, and is now refused.
- Wrong values: a local named like the method or outer local its initialiser reads
  (`var value = value();`); a class without a constructor over a host class, which now gets the one
  Haxe generates, and the member initialisers of a class that declares none; what a script base
  declares taken for inherited; a bare host property read and written past its accessors
  (`visible = false` in a `Sprite` subclass threw, `alpha = 0.5` skipped `set_alpha`); a `case` on an
  inline, final or never-written static, which matched every value, while a plain `static var` stays
  a capture as in Haxe; a map built with `new Map<K, V>()` indexed as an array; an entry read by a
  `String` key through a `Dynamic` or a host type; `x = (h.f = 5)` giving null.
- Modules of a batch are told apart by path, so two `Main`s in two packages are two modules, and a
  module sees its package's types by bare name rather than another module's import.
- A static initialiser that throws stays in its module: it no longer leaves the frame wound and
  crashes the next static function, and no longer makes the loader refuse the whole batch.
- The JIT comes back on when a batch is refused with and without it, and keeps its one retry for a
  batch the JIT really refuses.

The interpreter:

- An instance's own class may write a field with a `null` setter, and an instance method sees its
  class's package types by bare name.
- Every static function is built before any static initialiser runs, so an initialiser may call a
  function declared below it, in every mode.
- `new Map()` in a module that imports a class named `Map` builds that class.

Generated bridges, mostly constructors rebuilt from their base:

- Package scans skip `@:generic` types and `Foo.macro.hx`. Bridges skip methods with `haxe.Rest`,
  count an inline `toString`, map untyped parameters to `Dynamic`, and leave an unbound return
  unannotated.
- A rebuilt constructor is refused, rather than miscompiled, when it assigns through an extern
  property setter or a final field, names a private type in its body or field initialisers, gives
  two loop temps one name, or calls an abstract instance member. Plain abstract statics are no
  longer refused.
- It follows private import aliases, calls `std.Type` and `std.Reflect` by their std path, renames an
  argument that hides a package path and the local `this` an inlined abstract method prints, keeps
  the instance's `this` in that call's arguments (lime's `NativeTrayIcon`), drops only the nulls the
  typer inserted, resolves bare names in a reprinted `switch` by position, qualifies an extractor's
  names, loops over an abstract with an inline iterator (OpenFL's `Vector`), and infers the type of a
  class held as a value.
- The `-D hxscript_verbose` trace no longer prints the hand-written placeholder.

### Performance

- The four helpers the emitter writes for host field reads and writes, map indexing and `using`
  calls are linked as statics instead of looked up by name on every call: about a third less time
  for a compiled loop that reads or writes a host field.

## 2.0.6

### Fixed

- **A host's own `Presets.custom` record never reached the build, and nothing said so.** A record
  pushed from an init macro was pushed successfully and then ignored. The build wired the shipped
  presets, generated no bridge for any class the record named, and reported the libraries it did
  wire without mentioning the one it had not, so the only symptom was a script failing at runtime
  with `Type not found` for a class the host had plainly described. Asking `Presets.active()` from
  the host's own macro answered with the record present, which made the report look wrong rather
  than the build.

  `Autowire.run` read the active libraries at the top of itself, during the init macro that
  `extraParams.hxml` runs, and no build file can fill `Presets.custom` before that point. Lime
  resolves each haxelib and writes its `extraParams.hxml` at the top of the generated hxml, beside
  that library's class path, while the project's own flags land some fifty lines below. So
  `--macro hxscript.setup.Autowire.run()` is always the earlier of the two, and the host's push
  always arrived after the list had been taken.

  The list is read from `onAfterInitMacros` now, and so is everything that reads it.
  `Compiler.include` could not come along, since it asserts it was called from an init macro, so the
  package walk is `Autowire.walk` here instead, deferred once more the way `Compiler.include` defers
  its own: the modules it loads have to arrive after the build metadata `Abstracts` registers for
  them, because metadata does nothing to a type that is already loaded.

  A build with no custom record wires exactly what it wired before, checked rather than assumed, by
  diffing the verbose output of a lime, openfl, flixel and flixel-addons build against 2.0.5. Same
  packages, same skip list, the same eighty-one abstracts in the same order. The one difference is
  that the verbose lines no longer carry an `(unknown) :` prefix, since they are no longer written
  from a position the compiler has no file for.

  One thing did move, and it is worth knowing about. Bridge generation is registered from inside the
  deferred pass rather than beside it, so it runs at the end of the `onAfterInitMacros` queue now
  instead of early in it, after the callbacks other libraries registered while the init macros were
  still running. Nothing measured changed because of it, on any configuration above or through a
  warm compilation server, but it is a different moment and a host doing its own work in that queue
  may care which side of it it is on.

  Nothing shipped covered this. No example, test or sandbox app fills `Presets.custom`, and the two
  apps that do describe host classes go through `-D hxscript_host`, which reads a define and scans
  files on disk and so was never sensitive to when it ran. `test/preset.sh` covers it now: it pushes
  a record from an init macro and asks the generated manifest whether the setup acted on it, in both
  macro orders. Run against the 2.0.5 setup it fails on the order a lime project produces and passes
  on the other, which is the shape of the bug. It also asserts the shipped presets survive, since a
  record whose `define` matches one replaces it rather than adding to it, and the first draft of the
  test lost `CORE` that way without failing.

## 2.0.5

### Changed

- **The per-library packages moved under `hxscript.lib`.** `hxscript.flixel`, `hxscript.heaps`,
  `hxscript.openfl` and `hxscript.stdlib` are now `hxscript.lib.flixel`, `hxscript.lib.heaps`,
  `hxscript.lib.openfl` and `hxscript.lib.stdlib`. Each of them is there to patch up a library
  hxScript does not own, and sitting beside `runtime`, `syntax` and `types` they read as though
  hxScript had a `flixel` of its own. The target backends stay where they are.

  **This renames types a script can reach.** A script that writes
  `import hxscript.openfl.SoundTools` has to say `hxscript.lib.openfl.SoundTools` instead. Nothing
  else moved and no member changed.

### Fixed

- **A static a script declared had two homes on the HashLink backend, and a write from a class
  extending a host type went to the one nobody read.** `Flat.pending = at` inside a
  `class Board extends h2d.Object` stored a value that the next module to read `Flat.pending` could
  not see, while the same two lines in a class extending nothing were fine. Reading was never
  wrong, which made it look like a value being lost rather than one never stored.

  A compiled class's statics move onto the class its batch laid out, and only code of that batch
  was sent there; everything else resolved the name to the scripted class and used its own map. The
  name now answers with the class the batch laid out, and the write side of the emitter gained the
  case for a static of another module that the read side has had since reads were fixed.

  The sandbox's tetris reported it as a screen that never changes, since `Nav.go` set what to show
  and the game object looked for it somewhere else. Nothing shipped covered the shape: the first
  person shooter template declares no statics at all, and the conformance project only wrote its
  shared static from a plain class. It does both now.

- **Every build after the first through a compilation server failed.** A plain `haxe build.hxml`
  always worked, which is why this read as an editor problem: an editor builds through the shared
  display server, so it always took the warm path and a terminal build never could.

  Warm off a server the compiler hands a macro a typed expression it has already reduced further,
  with the abstracts gone out of it. Three things here read those expressions back and none
  survived the reduction, so a bridge either failed to type or took the compiler with it.

- **Adding the library to the hxml an editor uses for completion broke completion.** A hover showed
  loading and then nothing, and every other request went the same way, which reads as the library
  being incompatible with the language server rather than as one macro that cannot run in one mode.

  Bridge generation was the whole of it. A bridge re-emits its base's constructor, which means reading
  that constructor back with `Context.getTypedExpr`, and a display compile does not type a function
  body it was not asked about: what comes back is not an expression, and the request died with
  `Invalid expression` thrown out of a macro rather than reported against any file. On a build with
  flixel in it, measured, a hover went from 474ms without the library to seventeen seconds and a crash
  with it.

  No bridge is generated for a display request now. That costs completion nothing, since a bridge is a
  generated class under `hxscript.wired` that scripts reach at runtime and no host writes against, and
  the same hover answers in 1.7 seconds. A real build is untouched and still wires every bridge.

- **`trace` refused its module on HashLink, so any script that traced was interpreted.** The two
  backends asked the world different questions. cppia wires the emitter to the module's own
  interpreter, so a bare name reaches everything `Interp.resolve` reaches; the HashLink backend
  checked the module's imports, the world's variables and the type table, and never the interpreter's
  own variable table, which is where `setDefaults` puts `trace`. It resolved to nothing, and the
  fallback that would have compiled it anyway is only armed for a module declaring module-level
  fields, so a module made of classes was refused whole over one call. Reported as `trace, which is
  neither a local nor a field here`, which reads like a parser complaint rather than a missing
  binding.

  Binding that closure would have compiled the call and lost the position: what it prints comes from
  `Interp.posInfos`, the interpreter's own current position, and nothing is interpreting a compiled
  method. So `trace` is now a call the emitter knows, with the file and line written in beside it as
  constants, which is what Haxe does with a `trace` and costs nothing at runtime. A compiled trace
  prints exactly what the interpreted one prints, `customParams` included. A script that declares its
  own `trace`, as a local, a member, a static, a module-level function or a host static, still means
  its own.

  hxcpp was never affected, checked rather than assumed: cppia already compiled the call and already
  reported the right line. Five cases cover it in the conformance corpus, which had none, and that is
  why nothing caught this: 350 cases now, and hl-bytecode agrees with hl-interp on all of them.

- **A module in the root package could not see its own siblings when the host derived the package
  from a directory path.** Walking a source tree gives the root the empty remainder of a path, and
  `''.split('/')` is `['']`, not `[]`. One segment that names nothing still reads as the root package
  everywhere a package is joined back into a string, so `Module.path` and the module's own type table
  looked right, and the world's index did not: a compile path is built by pushing the name onto the
  segments, so `Base` was indexed as `.Base` while every lookup for it asked for `Base`.

  A sibling was then unreachable from the root package alone, and the miss surfaced late and far from
  its cause, as `Type not found: Base` while the class that extended it was being initialized rather
  than where the name was written. A package now drops the segments that name nothing as the module
  is built, so `['']`, `[]` and `['', '']` are the one package they all mean. A null package is still
  a null package: a module with no package at all is a different thing from one in the root package,
  and a scripted class reads them apart to decide what its interpreter's package path is.

## 2.0.4

### Added

- **A name the host bound reaches compiled code on hxcpp, and costs what a local costs.** A host
  binds values into scripts five documented ways, and compiled code reached exactly one of them:
  `Compiler.statics`, which needs the value to already live as a host static. Every other one refused
  its module as `unresolved identifier`, and skips cascade, so a module that named a global cost its
  bytecode to everything naming that module. `world.variables` is the surface `docs/embedding.md`
  calls "the usual choice", so this was most projects. All five reach compiled code now, along with
  an `Interp` subclass overriding `resolve` or `setVar`, which no surface covered at all: reads and
  writes go through the interpreter the class already has, so a compiled module and an interpreted
  one cannot disagree about what a name holds.

  What a name compiles to is decided by what it held while the module compiled, cheapest first. A
  type becomes the type's own path, so a host alias for a class is now the class: `new Bucket()` and
  `Bucket.ping()` work where only `Sink` did, and it costs nothing at runtime. A host static is read
  where it lives. An `Int`, `Float`, `Bool` or `String` is read out of a real typed static holding a
  copy, which measures 2.3ns against the 92ns of asking the interpreter and against 2.3ns for a
  local. Anything else is a call, and its class is still what the emitter reasons with, so an operator
  overload, a map index against an array one, and how an optional is padded are all decided from it.

  **The type is the whole of why the fast path is fast.** A `Dynamic` static reads ten times slower
  than a typed one, so a global holding an object or a function stays on the call path deliberately:
  measured, a boxed slot buys it nothing.

  Nothing has to be registered twice for any of that. `Config.globalStatics` is merged into the
  emitter's own list rather than left to the host to mirror, which was a real gap: a name set there
  alone resolved interpreted and refused its module compiled, with nothing saying why.

- **`hxscript.runtime.Bindings`, which is what makes the copy safe.** `Interp.variables` is one of
  these rather than a bare `Map`, so a write to a name reaches the copy before anything can read a
  stale one. It matters because a host writes that table directly, and the alternative was a `rebind`
  call for hosts to remember, which fails the moment somebody forgets. `set`, `get`, `exists`,
  `remove`, `clear` and iteration all read as a map's do.

- **`Compiler.globalNames`, for the three cases a bound value cannot decide.** A name bound after the
  compile, one holding null, and one whose type the host means to change. Written `name` or
  `name:Type`, and a pin beats what the value says. `name:Dynamic` keeps one untyped on purpose.
  `examples/battle` shows the case: `round` and `log` reach scripts through a context that only
  exists once a fight starts, and naming them is the difference between eleven of its twelve scripts
  compiling and all twelve.

- **`Compiler.globals`, which turns the whole thing off.** On by default. Off restores the older
  behaviour, where such a name is reported as an unresolved identifier and its module left
  interpreted, for a host that would rather be told than served quietly. It reads on HashLink too,
  where it gates the bound-name lookup that backend already had.

- **`Report.globals`**, listing every bound name a compile reached and how each was spelled, so the
  ones still read through a call can be found and given a real home. `-D hxscript_verbose` names them
  as they happen.

### Fixed

- **A running total accumulated through a field of a host class wrapped at two billion.** hxcpp
  cannot tell a whole `Float` from an `Int`: `2.0` held as `Dynamic` answers true to `is Int` and
  `TInt` to `Type.typeof`, and so does the same value read straight out of a field declared `Float`.
  The declared type is the only thing that can say which it is, and the interpreter had that for its
  own slots and not for a field of a class the host compiled, since Haxe keeps no field types at
  runtime and the build's type index records what a type is rather than what its fields hold.

  So `sink.total = sink.total + i` against a `Float` field was added as an `Int` and wrapped, which
  `CppiaHostBench` had been reporting for some time as `-1455759936` where every compiled mode said
  `1999999000000`. A field nothing declares now promotes rather than wrapping. That costs a host field
  really declared `Int` its wraparound at 2^31, which is a shape scripts reach for deliberately and
  almost always through bitwise operators, and those never come this way. A field of a scripted
  object is still read from its own slot and still wraps when that slot says `Int`.

  Asking the question got cheaper at the same time. `x += y` used to work out whether either side
  widens before doing anything, and only an addition that carries past `Int` cares about the answer,
  so it is asked on the carry instead: `field` 118 to 111, `fieldGuard` 120 to 114, `instFieldGuard`
  82 to 68.

### Changed

- **A scripted instance stands on its class's names instead of copying them, so constructing one no
  longer costs more as the host's script API grows.** Every instance was handed a copy of the class's
  whole variable table, about 0.14us per bound value: 5.7us to construct at eight bound values,
  9.1us at thirty-three, 12.9us at fifty-eight, without limit. A host with a hundred names in scope
  paid for all hundred every time a script made an object.

  It is flat now, 3.95us whatever the host binds, and lower than it was even at eight. Reads fall
  through to the class and writes never do, so an instance assigning to one of those names gets an
  entry of its own from that moment, which is exactly what the copy gave it.

  Its `imports` table is stood on the same way, worth another 40%, and that one had to be measured
  rather than assumed: `imports.get` is the first thing `resolve` does for every bare identifier, so
  a fallback there lands on the hottest path there is. It costs nothing measurable. Together,
  `newInstBare` 145 to 56, `newInstFields` 237 to 149, `newInstGuard` 197 to 104, with `arith`,
  `locals`, `field`, `call` and `instCall` unmoved.

- **A typed write remembers how its annotation is enforced instead of resolving it every time,
  worth 32% on writing an annotated variable.** `tryCast` asked `imports` whether anything shadowed
  the written type name on every store, a map miss for `Int` or `String`, and then `castCoreType`
  worked out which type it had been asked about by comparing the name. The answer depends only on the
  annotation, which cannot change, and on the import table, which can, so `Bindings` carries a version
  and the slot remembers the plan against it. `varTyped` 109 to 74.

  Worth recording how it was got wrong first: keeping the plan, the stamp and the name as three
  fields on `Variable` measured a net 1% LOSS across the benchmark, spread over cases that never
  write a typed variable at all. A `Variable` is allocated per local per frame, so anything it
  carries is paid for by every script whether or not it uses the feature. Packed into one `Int` it is
  a net 2% gain instead, on the same control.

- **Operator dispatch is a jump table instead of a table of closures, worth 16 to 23% across the
  interpreter.** `binops` was a `Map<String, Expr->Expr->Dynamic>` built per interpreter, so every
  operator cost a string hash, a null test and a call through a closure field, and every interpreter
  allocated thirty-eight closures and a map before running anything. A scripted class gets its own
  interpreter, so that was thirty-eight per class too.

  Switching on the operator token is worse than the map, which is worth knowing because it is the
  obvious fix: hxcpp lays a string switch out as a chain of comparisons, so `<` in a loop condition
  paid for every operator ahead of it. Switching on the token's length and first character is two
  integer switches, which become jump tables. `arith` 211 to 172, `locals` 163 to 125, `noCall` 43 to
  33, `varPlain` 83 to 65, `newInstBare` 144 to 119. The instantiation rows are the closures no longer
  being built, which every scripted class and instance was paying for whether or not it evaluated an
  operator.

- **A compiled class resolves its bound names against its own interpreter, not its module's.** A
  scripted class runs on an interpreter seeded with a copy of the module's names rather than sharing
  them, so `damage` inside one class and `damage` inside its neighbour are two bindings. Reaching the
  module's meant a name written by an interpreted method and read by a compiled one answered what it
  held before the write.

- **A rebound global is reported at the write instead of the read.** A compiled read of a typed name
  is a static field access with no room for a check, so the write is both the only place that can
  notice and the better one: it names the line that broke the contract rather than a read far away.
  A refused write leaves the name as it was. Dropping such a name is not reported, because a slot has
  no value that means "gone"; a compiled read keeps answering the last value until something writes
  it again.

### Measured, and not done

Three things that looked worth doing and are not, each ruled out by building them:

- **Calling the helper as a closure rather than `CALLSTATIC`.** 25% cheaper in isolation and 60%
  worse in place: reading a static method as a closure allocates per read and loses the callee's
  declared return type, so the value comes back boxed.
- **Typing an object slot by its class.** 160ns against 163ns for a boxed one, because cppia
  dispatches member access by name whatever the receiver's type says (HXCPP-ISSUES.md, 4).
- **Reaching a `Variable` cell from bytecode.** Worse than the call it would replace, since reading
  the cell is itself a by-name member call.

### Still open

- **HashLink resolves a bound name to the value it held when the module loaded, and refuses writes.**
  It reached `Environment.variables` before this and still does, by folding a snapshot into a global
  rather than resolving through the interpreter, so a host writing the name afterwards is not seen and
  a script assigning to one leaves its module interpreted. Moving it onto the same hook is the
  follow-up; `Compiler.globalNames` is hxcpp-only until then.

## 2.0.3

### Fixed

- **A constant of a plain abstract had no bytecode spelling, so `FlxColor.RED` left its whole module
  interpreted.** An abstract's constant is its underlying value once compiled, which is why a backend
  has to write the value rather than a field access, and the test for which fields those are was
  whether the abstract was an `enum abstract`. `flixel.util.FlxColor` is not one: it is a plain
  `abstract FlxColor(Int)` whose fifteen colours are `static inline`, so all fifteen were refused, and
  one of them anywhere in a script cost every class in that module its bytecode. A script doing
  nothing more unusual than filling a rectangle red compiled zero classes and reported one
  interpreted. The wrapper now records which of an abstract's statics are `inline` or `final`, which
  is the set Haxe folds itself, and both backends fold exactly those. An ordinary `static var` is
  still refused, because a script may assign to it.

- **Nothing else a host abstract declares had a compiled form either, so `FlxColor` was unusable
  past its constants.** An abstract has no runtime form: Haxe moves everything it declares onto a
  companion class and passes the value that would be `this` as a first argument, so
  `FlxColor.fromRGB(r, g, b)` is `FlxColor_Impl_.fromRGB(r, g, b)` and `colour.getDarkened(f)` is
  `FlxColor_Impl_.getDarkened(colour, f)`. Asking the value itself for a member of that name finds
  nothing, because the value is only the `Int` the abstract wraps. A static method was refused, and
  an accessor was worse than refused: `colour.red` read `null` through `Reflect.getProperty` with
  nothing said about it. Both backends reach the implementation class now, so static methods,
  ordinary statics, accessors, methods on a value and `@:op` operators all work, while a member that
  is only forwarded is left to the dispatch that already reached it. The set is gated on the class
  really carrying the member, since cppia rejects a whole module for one name it cannot link.

- **cppia held a constructed host abstract as a wrapper where the host holds the value.** A constant
  folded to the underlying value while `new HostVec(3, 4)` handed back the box, so the two spellings
  of the same type were different things and a member call on one of them fed a wrapper to a static
  that had declared the underlying type. Compiled code holds what the host's own compiled code holds.

- **Annotating a local with the abstract it already is ended the script on eval and HashLink.**
  `var a:HostAxes = HostAxes.XY` casts a value against its own declared type, and the interpreter
  performed that by building the wrapper a second time around one it already had. Every route through
  `resolveFrom` is written for the value underneath, and the enum one showed it by asking `_enumMap`
  for a key that was a wrapper rather than a name: a `StringMap` refuses that on eval and HashLink
  where hxcpp answers false, so two targets out of three died on a lookup that could only have missed.
  A value that is already the wrapper now hands its contents over ahead of every other route, the name
  lookup runs only when a name arrived, and the cast returns what it was given rather than allocating a
  second wrapper per annotated declaration.

- **A constant whose name collided with an accessor was refused even on an enum abstract.** A wrapper
  normally offers each constant behind a lazy `get_NAME`, but when the abstract declares an accessor
  of that name already it holds the constant as a plain static instead, and only the getter was read.
  `flixel.util.FlxAxes` is that shape, so `X` and `Y` were refused where `XY` and `NONE` compiled,
  which is a difference nothing in a script accounts for. Both shapes are read now.

## 2.0.2

### Fixed

- **The package shipped without `extraParams.hxml`, so none of the library's setup ran.** haxelib
  applies that file to every build that says `-lib hxscript`, and it is the whole of how the three
  setup macros come to run. Installed from haxelib, the library therefore did nothing: dead code
  elimination stripped the standard-library members a script reaches by reflection, no game library
  was detected, no bridge or abstract wrapper was generated, the runtime half was never installed,
  and there was no banner to say any of it had been skipped. `package.sh` names what goes in the zip
  and listed `src`, the manifest, the readme and the licence, and `git archive` ships exactly what it
  is told. Nobody working from a checkout could see it, because `haxelib dev` points at the
  repository, where the file has always been.

## 2.0.1

### Fixed

- **The flixel shims registered on versions they cannot work on.** Every one of them is written
  against flixel 6.2.0, and the gate around them read `#if (flixel >= "6.0.0")`, which is two
  releases too low. On 6.1.2 that was not a wrong shim but a build that did not happen:
  `FlxSprite.clipToWorldRect` and the `clipToWorldBounds` it calls do not exist before 6.2.0, so the
  shim failed to compile and took the host's build with it. Under it sat a quieter one.
  `SoundFrontEnd.playMusic` is an ordinary method on 6.1.2 rather than the inline overload it became
  in 6.2.0, so it already has a runtime form and needs no shim, and registering one replaced a
  working member with a closure reading `(asset, group, volume, loop)` where that version passes
  `(asset, volume, looped, group)`. A script calling it got its group where its volume should be.
  The gate is now `#if (flixel > "6.1.2")`, so the shims register on 6.2.0 and later and nowhere
  else.

## 2.0.0

### Breaking: no preset offers a bare name any more

A preset's `globals` list used to be registered as global imports at startup, so `-lib flixel` beside
`-lib hxscript` put forty-three bare names into the scope of every script in the process. Every
shipped preset now offers an empty list, and a script reaches a game library by writing an `import`,
as in Haxe:

```haxe
import flixel.FlxSprite;   // in the script, and this is all that was ever needed
```

A host that wants some names bare says which:

```haxe
Boot.importGlobals(['flixel.FlxG', 'flixel.FlxSprite']);
```

**What breaks:** a script writing a bare `FlxG`, `FlxSprite` or any of the other forty-one now fails
with `Unknown identifier`, and the hint on that error names both fixes. Adding the `import` is the
one to prefer.

**Why.** A preset's job is to say what a script *can* import, which is steps 1 to 3 of the wiring:
include the types, bridge the bases, wrap the abstracts. What is already imported into every script
is a different question and not a library's to answer. Forty-three names in every script's global
scope shadow anything the host binds under the same name, and a script reading `FlxG` gives no clue
where it came from.

**The mechanism is unchanged**, only the shipped data. `globals` is still a field on
`hxscript.setup.Library`, `Presets.custom` still takes a record that fills it, `Boot.importGlobals()`
with no argument still takes whatever a record offers, and `-D hxscript_globals` still takes it at
startup. All three now find nothing to take unless you put it there.

`@:scriptAmbient` on your own class is unaffected and still automatic: marking one is the request, so
there is nothing to ask twice. `Boot.ambient` is that list, kept apart from `Boot.globals` for the
same reason.

### Breaking: renamed modules

Every one of these is a rename or a move. The behaviour is unchanged, so a host updates the name and
carries on. Sorted by how likely you are to have written it.

| Was | Now | You wrote it if you |
| --- | --- | --- |
| `hxscript.macro.AbstractMacro` | `hxscript.macro.Abstract` | made a native abstract scriptable with `@:build` |
| `hxscript.macro.ExposeMacro` | `hxscript.macro.Expose` | called `Expose.apply()` or `Expose.expose([...])` |
| `hxscript.runtime.InterpException` | `hxscript.error.InterpException` | caught a script failure by type |
| `hxscript.runtime.ParserException` | `hxscript.error.ParserException` | caught a parse failure by type |
| `hxscript.runtime.Error` | `hxscript.error.ErrorKind` | matched on an error kind |
| `hxscript.ImportModule` | `hxscript.runtime.ImportModule` | used a shared prelude module |
| `hxscript.compile.Cppia` | `hxscript.cppia.Backend` | called the cppia emitter rather than `Compiler` |
| `hxscript.compile.CppiaInput` | `hxscript.compile.Unit` | drove the cppia emitter yourself |
| `hxscript.compile.CppiaResult` | `hxscript.compile.Result` | drove the cppia emitter yourself |
| `hxscript.runtime.CallStack` | `hxscript.runtime.ScriptStack` | typed a variable as the interpreter's stack |

Internals renamed at the same time, unlikely to appear in a host: `CppiaEmitter` and `CppiaWriter`
drop their prefix and move to `hxscript.cppia`, beside the backend; `CppiaCapture` and
`CppiaUnsupported` drop theirs and stay in `hxscript.compile`, being shared with the second backend;
`KeepMacro`, `ScriptedMacro` and `TypeCollectionMacro` become `Keep`, `Scripted` and `Index`;
`HLMacro` becomes `Statics` and `proxy.HLMath` becomes `proxy.MathProxy`; `runtime.Mirror` becomes
`runtime.Reference`;
`types.DummyClass` becomes `types.ScriptedObject`; `tools.Tools` splits into `syntax.ExprTools` and
`types.TypeTools`, and `tools.Defines` moves to `setup.Defines`.

`Script`, `Environment`, `Module`, `Config`, `IScripted`, `Interp`, `ScriptedClass` and
`compile.Compiler` keep their names.

### Breaking for scripts, if you tracked the repo rather than releases

Three helpers were reachable from a script by a bare name, because the presets listed them in
`globals`. They were renamed with everything else, so a script written against the repo between 1.1.2
and now needs the new name. Nothing that shipped in 1.1.2 had them. As of the change at the top of
this file they also need an `import`, since no preset offers a bare name any more.

| Script wrote | Now writes |
| --- | --- |
| `Decode.toIntArray(...)` | `BytesTools.toIntArray(...)` |
| `Upload.quads(...)` | `TriangleTools.quads(...)` |
| `Encode.sound(...)` | `SoundTools.sound(...)` |

The failure is `Unknown identifier: Decode` at the call site, and under the bytecode compiler the
module holding it is reported as `unresolved identifier` and left interpreted, along with everything
that names it.

### Added

- **A second compiler backend, for HashLink.** The same declarations emitted as HashLink's own
  bytecode and loaded into a running process, under `hxscript.hl`. Bytecode compiling was hxcpp-only
  before this; it now needs only a target with bytecode of its own, and HashLink is the second.
  `-D hxscript_hl` is the whole of what a host writes: the VM's loader is compiled into `hl.exe`
  rather than into `libhl`, so the library carries the loader sources and the same macro builds the
  native module the backend needs, `hxscript.hdll` beside a `.hl` or linked in for HL/C. It is
  skipped when one is already there and was built for the same HashLink, recorded beside it rather
  than guessed from timestamps, because an upgraded VM leaves a module whose struct offsets are
  silently wrong. Nothing about it can fail a build: with no HashLink, no C compiler, or a version
  the carried loader does not match, you get one warning and every script is interpreted.
  HashLink jits what it loads, so there is no separate jitted mode the way there is on hxcpp.
- **One conformance corpus, six columns, and a table written from what came back.** `sh test/all.sh`
  runs every suite and reports by part rather than by file. The middle suite is the interesting one:
  332 constructs offered to six ways of running a script, interpreted on eval, hxcpp and HashLink,
  and compiled as cppia with and without the JIT and as HashLink bytecode, so that a part of the
  language working in one and not another is visible rather than inferred. `docs/support-table.md`
  is regenerated from those columns, never edited. A case that ends the process is recorded as
  `killed` and the run resumes past it, which is not a detail: hxcpp's cppia has taken the process
  down more than once, and losing that reading is worse than losing the case.
- **`apps/sandbox-heaps`**, the heaps sandbox, as a native HashLink binary: the same
  folder-of-`.hx`-files idea as the lime sandbox, on heaps, and where the 3D half is exercised.
  Nine project templates, seven of the heaps samples ported as examples listed apart from your own
  projects, and a first-person shooter whose physics is tested without opening a window. A project's
  assets are read from disk when it runs rather than baked in when it is built, and scripts reach
  the gamepad and the pointer that heaps already carried.
- **Your own classes, without writing a bridge.** Mark a class `@:scriptable` and name its package
  with `-D hxscript_host=<packages>`, and the bridge is generated. A hand-written bridge and
  `--macro include('bridges')` still work and are still the answer for a base in a library you do not
  own. `@:scriptAmbient` and `@:scriptStatic` are read from the same scan.
- **One diagnostic channel.** Parsing, building a type, running and compiling all report to
  `hxscript.error.Sink` as a `Diagnostic` carrying the origin, line, column, the source line it
  happened on and a likely cause. `Sink.listen` takes them over for a host with a window rather than
  a terminal.
- **Automatic setup for the game library already in your build.** `-lib hxscript` beside lime,
  openfl, flixel, flixel-addons, flixel-ui or heaps force-compiles their packages, generates the
  bridges, gives their abstracts a runtime form and registers emulations for members with no runtime
  form. `-D hxscript_verbose` prints what it did.
- **`apps/sandbox`**, the hxScript Sandbox, Lime HXCPP edition: a prototyping tool for lime, openfl
  and flixel whose projects are folders of `.hx` files read at runtime.
- **Per-library shim packages**: `hxscript.stdlib`, `hxscript.flixel`, `hxscript.openfl` and
  `hxscript.python` hold the closures standing in for members a target cannot reflect on.
- **heaps ships as two presets, so a 2D project can stop paying for the scene graph.** `heaps` is
  the 2D half and `heaps3d` the 3D one; both arrive with `-lib heaps` and nothing changes by
  default. `-D hxscript_setup_skip=heaps3d` drops the second: eleven bridges become two, and the
  sandbox binary goes from 8.68 MB to 7.56 MB. `h3d.Vector`, `h3d.Matrix` and `h3d.mat.Texture` stay
  in the 2D half, because `h2d.Drawable` and `h2d.Tile` name them. A `Library` record can now say
  `requires` where the define that switches it on is not its own name, which is what lets a preset
  describe half of a library.
- **A constructor call short in the middle is placed by type, the way Haxe places it.**
  `new Mesh(prim, parent)` against `(primitive, ?material, ?parent)` means the first parameter and
  the last, and binding it in order put the parent in the material and failed on a cast naming two
  types the script never wrote. It is the shape every scene graph is built on, so a 3D project could
  not be written without knowing to pass the `null` itself. The build's type table now records the
  parameters of the constructors this can matter for, and `new` and `super(...)` ask.
  `hxscript.types.ArgumentTools` answers with the call unchanged wherever it cannot be certain, so
  nothing that worked before is placed differently now. It also unwraps a boxed abstract on the way
  into a constructor, which every other call had always done.

- **Presets for five more libraries**, so `-lib` is still the whole of the setup for each.

  **hxvlc**, video playback through libVLC, which is the case a mod that plays a cutscene needs.
  `hxvlc.impl` is deliberately left out of the roots: it is the libVLC extern layer, written in
  `cpp.RawPointer` and `cpp.Callable`, and a script drives video through `FlxVideoSprite` or `Video`
  rather than below them. One bridge, `FlxVideoSprite`; `openfl.Video` is reachable but not
  extendable, because it inherits most of the openfl display list and holding one is how openfl is
  used anyway. `hxvlc.util.typeLimit.OneOfTwo` is wrapped, since `Location` is a typedef of it and it
  is the argument type of every `load` call.

  **extension-haptics**, vibration, as the one cross-platform class `extension.haptics.Haptic`. Every
  platform branch in it is behind a conditional and the library has no `#error` anywhere, so it
  compiles everywhere and does nothing where there is no hardware. `HapticAndroid` and `HapticIOS`
  are left out on purpose: naming them would undo exactly that.

  **extension-androidtools**, the Android system surface, and the one record here that is Android
  only. See the `requires` change below for why that had to become expressible.

  **haxe.ui**, as two records, because that is how it ships: `haxeui-core` is the components and the
  layout, and a backend library decides what they draw on. `haxe.ui.backend` is left to the backend
  record rather than named in core, since core ships that package as the shape a backend must fill
  and the backend library shadows it on the classpath. `abstractPackages` covers the whole of
  `haxe.ui`, because the toolkit is built out of abstracts: every constant is an enum abstract,
  `Variant` is what a component's value is typed as, and `EventType` is how an event is named. No
  bases in core, since a haxe.ui screen is composed rather than subclassed and `Component` would be
  the most expensive bridge in any preset shipped; `haxeui-flixel` bridges `UIState` and `UISubState`,
  which is where a flixel project does subclass.

- **A `Library` record may require several defines**, comma-separated in `requires`, all of which must
  hold. `extension-androidtools` answers `#error 'not supported on your current platform'` off
  Android, so a desktop build that merely had the library would have stopped compiling the moment the
  preset force-compiled its packages. Requiring `extension-androidtools` and `android` together keeps
  a project that lists the library unconditionally, and guards its own calls, building on every other
  target.

- **`docs/verified-imports.md`**, generated by `python test/lib/reach.py`: every type a script can
  `import` and use, per shipped stack, with the ones that cannot be used listed by name and reason.
  Nothing in it is read off `Presets`. `test/lib/Probe.hx` writes an `import` for every type in the
  build, runs it, and records whether the name came back with a runtime form behind it, which is the
  only way to catch the three failures that accept an `import` and then answer nothing: a type dead
  code elimination dropped, an abstract with no wrapper, and a typedef of a shape the interpreter
  cannot represent. 1882 usable and 377 not for the flixel stack; 414 and 60 for heaps 2D and 3D.

  **Measured on the targets a game ships as**, hxcpp first and HL/C second, rather than on the
  interpreter. That costs a real build per stack and is the only way the answer means anything: dead
  code elimination is what strips a member and is a property of the target, and a library is free to
  define a type per target the way heaps does with `hxd.FloatBuffer`. HL/C needs a HashLink
  installation for `hl.h` and `libhl`, which `src/hxscript/hl/native/build.sh` finds under
  `/c/hashlink/*` or takes from `HLPATH`. A stack neither target can build is reported as *not
  verified*, with both build errors, rather than guessed at.

### Fixed

Five portability faults, each one a target answering a reflection question differently:

- `for` over an interval or an iterator returned null on neko, because the loop pulled `hasNext` and
  `next` out with `Reflect.field` and called them unbound.
- The bridge table was built in a static initializer, which on python runs before `python.Boot` has
  its own statics, so every lookup returned null and the library looked installed and inert.
- `v is Class` is false for python's builtins, so import registration and `cast` skipped every branch
  meant for a class.
- `AbstractTools.resolveName` reported `unknown` for a scripted abstract.
- A registered shim now wins over reflection for a static call, since a shim exists precisely because
  reflection is unreliable for that member.

Neko went from 287 to 370 passing and python from 38 to 367. php, js, lua and hl build again.

Then a set found by running real projects rather than by reading the code, most of them where a
script meets the host:

- A closure naming something of the class around it resolved to nothing, so `hit.onClick =
  function(e) tapped();`, the most ordinary line in an interface, did not compile. The instance is
  captured now.
- A host property was written past rather than through: assigning to one stored the value and never
  ran the setter.
- A bridge could collide with itself, and a base named in full was not recognised as the same type
  as the base named short, so extending one dropped the bridge.
- A host abstract's forwarded members were unreachable from compiled code, and a host enum reached
  through a short name had no constructor built for it.
- An import binding a static rather than a type (`import HostDial.step;`) was recorded as a type, so
  the name evaluated to null where the interpreter gave the field's value.
- A typed array's elements were read back as something other than what the annotation promised,
  which reinterprets memory rather than misbehaving.
- A `break` or `continue` leaving a `try` did not give its trap back.
- A wildcard import reached nothing a package declared, because the filter that keeps a module's main
  type compared the whole module path against the type's name.
- An integer result stored where a float goes was not converted, and `Int` arithmetic that overflows
  now has one answer rather than one per mode.
- A world that failed to start died silently instead of reporting it.

- **`openfl.Lib` was offered without anything guaranteeing it was in the build.** The openfl preset
  names it in `globals`, but every included root is a sub-package of `openfl` and `Lib` sits at the
  package root, so nothing in the record puts it there. It may have arrived anyway, the way
  `h3d.Vector` does, by some included type naming it in a signature; what is certain is that nothing
  made it so. It is in `types` now, which does. Separately, a path that cannot be registered is
  **reported through `Sink`** rather than dropped in silence, which is what would have made this
  visible either way.
- **The abstract scanner invented three abstracts from flixel.** `abstract` is a type, a class
  modifier and a method modifier in Haxe 4, and the pattern took whatever word followed it, so
  `flixel.tile.FlxBaseTilemap`'s `abstract class`, `abstract public function` and `abstract function`
  produced `FlxBaseTilemap.class`, `.public` and `.function`. They were handed to
  `Compiler.addMetadata` as though they were types, which harmed nothing because metadata on a path
  nothing declares does nothing, but the count was three too high. `AbstractScan` now has cases for
  what the scanner must NOT report, which it never had: it only ever asked what the scanner finds,
  never what it invents.
- **A generated abstract wrapper failed a host library's null-safety pass, and took the build with
  it.** A wrapper is defined into the package of the abstract it wraps, because that is what lets
  `AbstractTools.resolve` find it, and that also puts it inside any `--macro nullSafety(...)` covering
  that package. hxvlc's `extraParams.hxml` has exactly that line for `hxvlc`, so wrapping
  `hxvlc.util.typeLimit.OneOfTwo` produced a class checked against a standard it was never written
  to: `_enumMap`, `_enumConstructors` and `_enumValues` have no initial value, and adding one library
  to a project stopped that project compiling for a reason nothing in it could act on. Wrappers now
  carry `@:nullSafety(Off)`. The library's own modules are unaffected, and this is generated code of a
  known shape rather than code anyone maintains, so nothing a person would have checked is lost.
- **Two thirds of the abstracts a preset scanned for were never actually wrapped.**
  `Compiler.addMetadata` takes the path a type is *declared* under, which is its package and its own
  name, and the scanner was passing the module as well: `flixel.text.FlxText.FlxTextAlign` rather
  than `flixel.text.FlxTextAlign`. Metadata on a path nothing declares is not an error, so every
  abstract that shared a module with another type was counted as wrapped and silently skipped, and
  only the eleven flixel wrote in a module of their own came out with a wrapper. Without one an
  abstract has no runtime form at all, so `FlxTextAlign.CENTER` answered nothing, assigning to
  `FlxText.alignment` did nothing, and `import flixel.text.FlxText.FlxTextAlign;` bound the name to
  null and failed on first use with `Module FlxTextAlign does not define type FlxTextAlign`, naming
  the type as though it were the module. The flixel stack now generates 71 wrappers where it
  generated 31, and every abstract these presets ask for is usable from a script.
  `docs/verified-imports.md` lists what is still not.

### Compiler and parser

- **A type in the module's own package resolves with no import**, the way Haxe resolves one. Naming
  a sibling module used to reach nothing, and the failure surfaced at the first use rather than at
  the name (`Invalid access to field` interpreted, `Cannot call` compiled), so both sides failed
  alike and it read as an unsupported construct rather than as a defect. Every module of a packaged
  project had to import its own siblings. Imports are still read first, so an explicit import of
  another package's type of the same name still wins.
- **An enum's constructors are bound when its type is imported on hxcpp.** A class and an enum are
  one runtime object there, so `t is Class` was true of an enum and took it down the class branch:
  `import haxe.ds.Option;` bound `Option` and neither `Some` nor `None`, and a bare `None` read
  whatever else was in scope under that name. This was the one case where two interpreters answered
  differently on different targets.
- **cppia refuses nothing in the conformance corpus**, down from 19 of 332 cases, with no case
  answering differently. Three causes: constructing an abstract the host compiled, which has no
  runtime class for a `NEW` to name and is now built through `hxscript.runtime.Construct`; a
  constructor call short of an optional in the middle, now placed by type rather than padded from
  the right into the wrong parameter; and a host name the module never imported, now resolved
  through the world's type table. Boxed abstracts also reach `Std.string` and their `@:op` methods
  from compiled code, which is what construction working made reachable.
- More constructs compile that used to be refused: `super.m` as a value, a local declared with
  property accessors, a static extension whose receiver type is only known at run time, a scripted
  abstract's operators (with what they return), optional arguments and their defaults, and the `is`
  operator. A typedef is emitted as the class it aliases rather than as itself, since a typedef has
  no runtime class and cppia resolved the name to null and then used it without looking.
- `a[i]` is decided the same way compiled as interpreted. It is three operations in Haxe depending on
  the value (a map keyed, an array indexed, an abstract's `@:arrayAccess`), and the two sides
  choosing differently on the same line is the whole hazard.
- A `Bool` survives the round trip through cppia and its JIT, which has several shapes because cppia
  has no boolean of its own and carries one as an integer.
- A nested function's locals belong to it rather than to its parent, and an argument the capture pass
  boxes has its declared type erased rather than kept and misapplied.
- Typedef chains are followed to the end when resolving a type, rather than one hop.
- `??`, `%=`, `case a | b:` and a `using` whose receiver type is known now compile instead of being
  refused. A typedef alias such as bare `List` resolves.
- `final class`, `abstract class` and `extern` members parse. The flags are recorded but not
  enforced, so a script may still extend a `final` class.

### Docs

`embedding.md` is restructured around what a host does, and lists every build flag, mark and runtime
setting. `internals.md` is new, holding the design rationale that used to live in oversized
docstrings. `how-it-works.md` is new and is the technical document: the interpreter everything else
is measured against, then the cppia half, then the HashLink one, each with a real method going in and
the bytecode coming out. `support-table.md` is new and generated. `modes.md` gains the fourth mode
and README no longer says compiling is hxcpp-only.

## 1.1.2

Three lexer and typing fixes. A dollar sign that begins no interpolation is now a literal dollar
without consuming the character after it; previously the character was appended blind, so a string
ending in a dollar swallowed its own closing quote and ran on to the next quote elsewhere in the
file, reporting the error on an unrelated line. Unary bit-complement is now lexed outside a regex,
where it was only ever reached through the regex path and otherwise rejected with the position of the
character after it. Nested array literals now carry their declared element type down to the inner
arrays, so an array of arrays no longer erases to objects one level in and read back as zeroes under
cppia.
