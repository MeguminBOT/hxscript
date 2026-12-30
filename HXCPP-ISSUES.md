# hxcpp issues

Faults that live in hxcpp rather than in this library, found while making compiled scripts agree with
the interpreter. Everything here reproduces with hxcpp's own bytecode grammar and most of it affects
Haxe's own cppia output too, so none of it is about how this emitter writes things.

Paths are relative to the root of an hxcpp checkout. Which checkout a build actually links is
whatever `haxelib path hxcpp` reports, which is not always the one being read.

## Applying the fixes

**libhxcpp, which hxScript asks for.** [libhxcpp](https://github.com/openfl/libhxcpp) is the
continuation of hxcpp, and carries the fixes for issues 1, 2, 3, 7, 9, 10, 12 and 13 in code of its own
rather than the texts below. Issue 11 it never had. Its setup points the name `hxcpp` at it, so the compiler, `-lib hxcpp`
and every library that depends on hxcpp use it with no other change:

```sh
haxelib install libhxcpp
haxelib run libhxcpp setup
```

A build against an hxcpp without the fixes is warned once and goes on; `-D hxscript_allow_hxcpp` silences
that, and `-D hxscript_require_libhxcpp` stops every build that does not use libhxcpp.
`python patches/apply-hxcpp.py` recognises a libhxcpp checkout and leaves it alone.

**On hxcpp, two ways, with the same fixes.**

**A prepatched hxcpp.** They are already applied on
[`MeguminBOT/hxcpp`, branch `patched-hxscript`](https://github.com/MeguminBOT/hxcpp/tree/patched-hxscript):

```sh
haxelib git hxcpp https://github.com/MeguminBOT/hxcpp patched-hxscript
```

Nothing else about it diverges from upstream, so this is the ordinary hxcpp with the fixes in it.
The trade is the usual one for tracking a fork: `haxelib upgrade` will not move it, so it wants
pulling by hand when upstream moves.

**Or patch the hxcpp you already have.** The script is in the library's package too, so it is at
`$(haxelib libpath hxscript)/patches/apply-hxcpp.py` where the library is installed.

```sh
python patches/apply-hxcpp.py            # apply, and say what was already there
python patches/apply-hxcpp.py --check    # report only, change nothing
python patches/apply-hxcpp.py --revert   # put the originals back
```

It finds hxcpp through `haxelib path hxcpp` unless given `--path`, and it is idempotent, so run it
again after every `haxelib upgrade`. Nothing is written unless every fix that is not already there
matched exactly: a half applied hxcpp is a state nobody has tested. `--revert` restores the files
byte for byte, and `--check` exits 1 when there is work to do and 0 when there is not, so it can gate
a build. It reports which issues below it closes when it runs, so the two files cannot drift about
what "covered" means.

**hxcpp compiles its runtime into each project** either way, so anything built before applying keeps
the old behaviour until it is rebuilt. Delete the binary rather than trusting a rebuild to notice.

Issues 1, 2, 3, 7 and 9 to 13 are covered by libhxcpp, by the fork and by the script, which knows hxcpp
4.3.2 and git master. The rest have no patch yet.

**Issue 1's fix is required, not optional.** This library declares a `Bool` field with its real type
by default, which is what makes a boolean read back as `true` in every mode including jitted. Against
a stock hxcpp that field gets an integer slot instead. `-D hxscript_cppia_bool_compat` is the way out
for a build that cannot patch: it emits no type and marks the value, which is right interpreted and
still wrong jitted, because the jitted store of a boolean into an object slot is a separate fault
that is not understood. So the choice is libhxcpp or a patched hxcpp and agreement everywhere, or a
stock hxcpp and agreement only while interpreting.

| # | issue | status |
| --- | --- | --- |
| 1 | A member field declared `Bool` never gets `fsBool` storage | fixed in libhxcpp 6.0.0, patched on the fork |
| 2 | `DataVal<T>` does not report itself as a boolean to the JIT | fixed in libhxcpp 6.0.0, patched on the fork |
| 3 | `convert` moves registers without a width, and the JIT refuses | fixed in libhxcpp 6.0.0, patched on the fork |
| 4 | `CallMember` trusts a vtable slot it did not verify, and segfaults | open, no patch |
| 5 | `Type.getEnumConstructs` on a non-enum ends the process | open, avoided rather than fixed |
| 6 | An hxcpp binary writing to `NUL` on Windows ends there | open, avoided rather than fixed |
| 7 | A jitted `throw` never leaves the context, so the caller reads null | fixed in libhxcpp 6.0.0, patched on the fork |
| 8 | A `Bool` put in a `Map` from a script comes back an `Int` | open, and it is Haxe's std rather than hxcpp |
| 9 | A value of one enum passes for a value of every enum | fixed in libhxcpp, patched on the fork |
| 10 | A class passes for an `Enum` and an enum for a `Class` | fixed in libhxcpp, patched on the fork |
| 11 | A setter over a field that holds an object calls itself without end | in git master from March to November 2026 only, patched on the fork |
| 12 | A script that uses null ends the process | fixed in libhxcpp, patched on the fork |
| 13 | Whole numbers of a script leave 32 bits where a `Float` or a `Dynamic` is wanted | fixed in libhxcpp, patched on the fork |

Everything listed here has been reproduced. Something suspected and not yet pinned down does not go
in this file, because a wrong entry costs more than a missing one.

---

## 1. A member field declared `Bool` never gets `fsBool` storage

**`src/hx/cppia/CppiaVars.cpp`, `CppiaVar::linkVarTypes(CppiaModule &cppia, int &ioOffset)`.**

There are two `linkVarTypes`. The static one asks `fieldStorageFromType(type)`, which is the function
that knows about booleans:

```cpp
case etInt:
   if (inType->name==HX_CSTRING("Bool"))
      return fsBool;
   return fsInt;
```

The member one does not call it. It re-derives storage from `exprType` alone:

```cpp
switch(exprType)
{
   case etInt: ioOffset += sizeof(int); storeType=fsInt; break;
   ...
}
```

`TypeData::link` maps the name `Bool` to `etInt` beside `Int` (`Cppia.cpp`, around line 8247), so by
the time this switch runs the distinction is already gone. **A `Bool` member therefore gets an integer
slot, and reading it back through reflection answers `1` rather than `true`.** `fsBool` is reachable
for a static and unreachable for a member.

Everything downstream is already in place, which is what makes this look like an oversight rather
than a design decision:

- `Cppia.cpp:4641` builds `MemReference<bool,locObj>` / `MemReference<bool,locThis>` for `fsBool`.
- `CppiaVars.cpp:210` and `:228` read and write `*(bool *)(base)`, which boxes a real `Bool`.
- `MemReferenceSetter::genCode` handles a one-byte target: `sizeof(T)==1` picks `jtByte` and takes the
  `useTemp` path.

**This affects Haxe's own cppia output.** `script_type_string` writes `bool` for such a field and
`TypeData::link` renames it to `Bool`, so a Haxe-generated module hits exactly the same switch. It
has probably gone unnoticed because typed code reading `o.flag` is fine with an integer 0 or 1; only
reflection, `Std.string` and dynamic access can tell.

### The patch

Mirror the static variant, then size from the storage rather than from `exprType`. This is the exact
text `patches/apply-hxcpp.py` writes, replacing the `switch(exprType)` above:

```cpp
      storeType = typeId==0 ? fsObject : fieldStorageFromType(type);

      switch(storeType)
      {
         case fsBool: ioOffset += sizeof(int); break;
         case fsByte: ioOffset += sizeof(int); break;
         case fsInt: ioOffset += sizeof(int); break;
         case fsFloat: ioOffset += sizeof(Float); break;
         case fsString: ioOffset += sizeof(String); break;
         case fsObject: ioOffset += sizeof(hx::Object *); break;
         case fsUnknown:
            break;
      }
```

Every case is written out rather than left to a `default`, so a storage kind added upstream fails to
compile here instead of silently getting no offset. `sizeof(int)` for the boolean rather than
`sizeof(bool)` keeps the layout and the surrounding `AlignOffset` call exactly as they are, so a
one-byte field simply leaves three bytes unused. Getting the size back is a separate change and is not
worth coupling to a correctness fix.

### Confirmed by building it

Patched, with the field declared `Bool` for real, every boolean reads back as `true` under the JIT
and interpreted alike, including one with no annotation whose type is inferred from its initialiser.
`test/cpp/BoolProbe.hx` is the reading, and the conformance table's `hxcpp-cppia-jit` column went to
0 differ with it.

### The way out for a stock hxcpp

`-D hxscript_cppia_bool_compat` emits a `Bool` field with **no declared type** and writes `CASTBOOL`
on the value. See `hxscript.Config.nativeBoolSlots`, `hxscript.cppia.Backend.isBool` and
`hxscript.cppia.Layout.fieldOfType`.

That is correct interpreted and still reads back as `1` under the JIT, so it is a fallback rather
than a substitute. Why it fails there has not been established, and it is deliberately not written up
as an hxcpp fault, since it may equally be this library's: the store is confirmed to reach an
`fsObject` slot with a `CASTBOOL` value, and a diagnostic in `MemReferenceSetter::genCode` never
fires for it, so the write is taking a route that has not been identified.

---

## 2. `DataVal<T>` does not report itself as a boolean to the JIT

**`src/hx/cppia/Cppia.cpp`, `struct DataVal<T>`, around line 4805.**

`tok=="true"` builds `new DataVal<bool>(true)`. Interpreted, `DataVal<bool>::runObject` does
`Dynamic(data)` with a C++ `bool`, so a real `Bool` is boxed. Under the JIT, `CppiaCompiler::convert`
chooses between `intToObj` and the branchy `Dynamic(true)`/`Dynamic(false)` pair by an `asBool` flag
that callers take from `CppiaExpr::isBoolInt()`, and **`DataVal` never overrides it**
(`Cppia.h:186` defaults to false) even though `ExprTypeOf<bool>` is `etInt` precisely because a bool
is carried as one.

So the same bytecode stores a boxed `Bool` interpreted and a boxed `Int` jitted.

### The patch

```cpp
bool isBoolInt() HXCPP_OVERRIDE { return ExprTypeIsBool<T>::value; }
```

`MemReference` already reports itself the same way for the same reason, so this is consistency rather
than invention.

---

## 3. `convert` moves registers without a width, and the JIT refuses

**`src/hx/cppia/CppiaCompiler.cpp`, three sites in `convert`, around lines 901, 920 and 947.**

`move(sJitArg0, inSrc)` with neither side given a width. sljit then rejects the move with
`Bad move target`, which takes down whatever was being compiled.

### The patch

```cpp
move(sJitArg0.as(jtInt), inSrc.as(jtInt));          // the etString case
move(sJitArg0.as(jtPointer), inSrc.as(jtPointer));  // the two etObject cases
```

Committed as `78d8605d` on branch `fix-cppia-jit-untyped-register-move`.

---

## 4. `CallMember` trusts a vtable slot it did not verify

**`src/hx/cppia/Cppia.cpp`, `CallMember::link`.**

When the named class resolves to a cppia class, the call becomes
`CallMemberVTable(..., type->cppiaClass->findFunctionSlot(fieldId), ...)` and dispatch goes through
that slot. hxcpp's own comment elsewhere says the order functions are written in is load bearing
("The order is important because cppia looks up functions by index"), and nothing checks that the
producer honoured it.

A producer that numbers its functions differently gets a **segfault** rather than an error naming the
class and the field. That is a real cost even for a producer at fault, because the fault is silent
until it is a crash in jitted code with no Haxe stack.

Writing an empty class name in `CALLMEMBER` forces dispatch by name and is order independent, which
is what this library does and why. The cost is that the call loses the callee's declared return type.

---

## 5. `Type.getEnumConstructs` on a non-enum ends the process

Passing a `Class` where an `Enum` is expected does not throw where a script can catch it; the process
goes down. Worked around here by only asking where the type is already known to be an enum.

Not investigated further, so there is no file and line yet.

---

## 6. An hxcpp binary writing to `NUL` on Windows ends there

Redirecting a binary's stderr to `/dev/null` from a POSIX shell on Windows sends it to `NUL`, and an
hxcpp binary writing its first report to it stops at that point. Nine conformance cases read as
having killed the process when every one of them was a refusal that had simply printed its reason.

Worked around in `test/lib/conformance.sh` by sending stderr to a real file, never to `/dev/null`,
which is worth doing anyway because the reasons are what a refusal is worth reading for.

---

## 7. A jitted `throw` never leaves the context, so the caller reads null and the process stays poisoned

**`src/hx/cppia/CppiaFunction.cpp`, `ScriptCallable::runFunction`, `ScriptCallable::runFunctionClosure`,
and the compiled branch of `CppiaClosure::__run`.**

Jitted cppia does not throw. `ThrowExpr::genCode` writes the value to `ctx->exception` and calls
`addThrow()`, which jumps to the function epilogue, and the epilogue is a plain return. Every call
jitted code makes to other jitted code follows it with `checkException()`, so within jitted code the
unwind is complete and correct.

Nothing did that at the boundary back to native code. `runFunction` calls `compiled(ctx)` and returns
without ever looking at `ctx->exception`. The closure path does look, but only to decide not to read
a return value, and then answers `null()` with the exception still set.

Two things follow, and the second is the worse one:

1. The immediate caller reads `null` where it should have caught something.
2. `ctx->exception` is never cleared, so the next jitted function to run hits its first
   `checkException()` and returns at once. Every call after the first throw answers `null`, for the
   life of the process.

### Confirmed by building it

A script whose compiled body throws is the only way to reach this, and until a compiled body could
throw at all, nothing here ever did. Two conformance cases now do: reading a local declared
`var x(never, default)` and writing one declared `var x(default, never)`. Interpreted cppia raises
both correctly. Jitted cppia answered `null` for the case itself and then `null` for all 49 cases
after it, in case order, whichever case was placed first.

### The patch

At each of the three sites, raise it where the interpreter would have and clear it:

```cpp
if (ctx->exception)
{
   Dynamic caught = ctx->exception;
   ctx->exception = nullptr;
   HX_STACK_DO_THROW(caught);
}
```

This is the same shape `TryExpr::runVoid` already uses on the interpreted path, which ends its own
unwind with `if (ctx->exception) handleException(ctx, ctx->exception);`.

---

## 8. A `Bool` put in a `Map` from a script comes back an `Int`, and the cause is in Haxe's std

**`std/cpp/_std/haxe/ds/StringMap.hx`, the `#if (scriptable)` block, `setBool`. Not an hxcpp file.**

```haxe
var flag:Bool = true;
var m:Map<String, Bool> = new Map();
m.set('k', flag);
Type.typeof(m.get('k'));   // TInt, where every other target says TBool
```

`Std.string` of it prints `1`, and `false` prints `0`. A condition still reads correctly, because `1`
is truthy, which is what keeps this quiet. It happens interpreted and jitted alike, for a variable
and for a constant, for `Map<String,Bool>` and `Map<String,Dynamic>` and a bare
`haxe.ds.StringMap<Bool>`.

### Why

`StringMap` carries a set of specialised setters that exist only under `-D scriptable`, which is to
say only for cppia hosts. `setBool` is one of them, and it stores through the integer setter:

```haxe
#if (scriptable)
private function setBool(key:String, val:Bool):Void {
   untyped __string_hash_set_int(__cpp__("HX_MAP_THIS"), key, val);
}
```

A native build never sees these, uses `set`, and stores a value that keeps its type. A cppia host
dispatches to `setBool`, the boolean is stored as an integer, and `get` is typed `Null<T>` with `T`
erased, so nothing converts it back on the way out. Natively the typed `get` is what restores the
boolean, and cppia has no type left to do that with.

This is why pre-boxing avoids it. Handing `set` a value already typed `Dynamic` picks the generic
setter rather than `setBool`:

```haxe
var boxed:Dynamic = flag;
b.set('k', boxed);         // TBool
```

### What it is not

Every hxcpp boxing site reached for this was already correct, and three were ruled out by building
the change and measuring no difference: `MemReference::runObject` and `CppiaBoolExpr::runObject` both
ask `isBoolInt()`, `DataVal<bool>::runObject` holds a real `bool`, and teaching the `sigObject`
argument case at `Cppia.cpp:1779` to ask changes no answer. Nothing in hxcpp boxes a boolean wrongly.

### The fix

`setBool` should store the value the way `set` does, so it keeps its type rather than being flattened
to an integer no one can widen again. That belongs in a pull request against Haxe rather than hxcpp.

`IntMap` and `ObjectMap` want checking for the same shape, and an `Int` keyed map shows the same
symptom here.

### Still open, and separate from this

Three constructs are wrong only with the JIT on, are fine interpreted, and are not explained by the
above:

| construct | interpreted | jitted |
| --- | --- | --- |
| `Array<Dynamic>.push(true)` | `TBool` | `TInt` |
| a `Dynamic` instance field assigned `true` | `TBool` | `TInt` |
| a mixed `Array<Dynamic>` literal inside an anonymous object | `TBool` | `TInt` |

Measured against the same code compiled natively, which answers `TBool` everywhere.

---

## 9. A value of one enum passes for a value of every enum

`v is SomeEnum`, a cast to an enum and `Std.downcast` compare class ids. A generated class has an id of
its own, a generated enum has none and inherits `hx::clsIdEnum` from `EnumBase_obj`, so every enum value
is a value of every enum:

```haxe
enum A { One; }
enum B { Two(o:Dynamic); }

var v:Dynamic = One;
trace(v is B);             // true
```

What was taken for a `B` is then read as one, and `Two`'s parameter is whatever lies behind an `A`. Here
that ended the process whenever a script named `Float`: the library keeps `Int`, `Float` and `Bool` as
values of an enum of its own, and asks whether what a name stands for is a `Reference`, which is another.

### The patch

`HX_DO_ENUM_RTTI` gives an enum `_hx_isEnumValueOf`, which compares the class of the value with the enum's,
and `TCanCast` and `ObjectPtr::CastPtr` ask it where there is one. This is how libhxcpp does it.

---

## 10. A class passes for an `Enum` and an enum for a `Class`

`Enum` is a typedef of `hx::Class`, so `v is Class` and `v is Enum` are one question, and both answer true
for a class and for an enum.

### The patch

`Enum` becomes a type with a class object of its own, and `__instanceof` asks `__IsEnum()` where one of the
two is meant. This is how libhxcpp does it.

---

## 11. A setter over a field that holds an object calls itself without end

**`src/hx/cppia/Cppia.cpp`, `GetFieldByLinkage::link`, from upstream's `c389c87c` of 2026-03-22 up to
`23514a5f` (#1457) of 2026-11-05.** hxcpp 4.3.2 is older and does not have it, a git master of today is newer
and does not have it either.

Between the two, a field that holds an object was reached by its name rather than at its place in the
instance. By its name a property is written through its setter, also inside that setter:

```haxe
public var child(default, set):Sprite;

function set_child(v:Sprite):Sprite
	return child = v;          // calls set_child again
```

The process ended or hung, in any compiled class with a setter over an object, a function, an array or a
`Null<Int>`.

### The patch

Upstream's own: such a field is reached at its place again, except for Haxe 5.

---

## 12. A script that uses null ends the process

**`src/hx/cppia/Cppia.h`, `Cppia.cpp`, `ArrayBuiltin.cpp` and `ArrayVirtual.cpp`, `include/hx/Scriptable.h`.**

Cppia asks whether an object is null before it writes to it or calls it only in a program built with
`HXCPP_CHECK_POINTER`, which slows down the whole host, and for lists it never asks:

```haxe
try {
	var list:Array<Int> = null;
	list.push(1);          // the process ends here
} catch (e) {}
```

### The patch

`HXCPP_CPPIA_CHECK_POINTER`, a define libhxcpp has as well, has scripts alone ask: before a field is written,
before a method is called, and before a list, a text or a map is worked with, in jitted code too. What is
raised can be caught. hxScript sets it in every build with `-D hxscript_cppia`.

### Confirmed by building it

The same uses of null, each in a program of its own, on hxcpp 4.3.2 and on the fork, with the JIT off and on:
writes to fields and properties, calls of methods, functions of lists, texts and maps, elements read and
written. They ended the process before and are caught now.

---

## 13. Whole numbers leave 32 bits where a `Float` or a `Dynamic` is wanted

**`src/Dynamic.cpp`, `src/hx/cppia/Cppia.cpp`, `Cppia.h` and `GlobalBuiltin.cpp`, `include/hx/StdLibs.h` and
`Variant.h`.**

Two `Int` added, subtracted or multiplied are an `Int`, which wraps, wherever the result goes. Cppia works
such an operation out as a `Float` when a `Float` or a `Dynamic` is wanted, and `Dynamic + Dynamic` does it
with two `Int` as well:

```haxe
var most = 2147483647;
var sum:Float = most + 1;        // 2147483648, Haxe says -2147483648
```

The other way round, a `Float` beyond the `Int` turned into one is whatever the processor makes of it.

### The patch

Two `Int` are worked out as an `Int` and then turned into what is wanted, in jitted code too, and a `Float`
is made an `Int` in one place that wraps it.

### Confirmed by building it

The tests about sums, negations and counting at the ends of the 32 bits, in variables, fields, properties and
lists, on hxcpp 4.3.2 and on hxcpp's own `master`, interpreted and compiled, with the JIT off and on: they
answered otherwise before and agree with Haxe now.
