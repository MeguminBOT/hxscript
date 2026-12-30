# Releasing

hxScript is released with [hxPush](https://github.com/MeguminBOT/hxPush). [`.hxpush.json`](../.hxpush.json) holds the
settings that have to be the same for everyone who does it.

1. In [`CHANGELOG.md`](../CHANGELOG.md) give the section `Unreleased` the name of the version to come. The notes there
   are written by hand, and hxPush leaves the file alone.
2. Push that to `main` and wait until the workflow `tests` has passed for it. It runs every suite
   and every way of running a script on Windows, Linux and macOS, see [`test/README.md`](../test/README.md).
3. `hxpush release` with the bump that leads to that version. hxPush asks once whether it may run the check below, and
   again when it changes.

Before anything is written hxPush runs `haxe test/release.hxml`, which can also be run by hand. It stops the release,
saying what to do, unless

- the workflow `tests` has passed on GitHub for exactly this commit, every job of it,
- [`test/known-failing.txt`](../test/known-failing.txt), the list of what is still answered wrongly, names nothing on
  a supported platform: hxcpp (interpreted, cppia, cppia with JIT), HashLink/C (interpreted, bytecode), JavaScript,
- the package holds `src`, `patches`, `extraParams.hxml`, `haxelib.json`, `README.md` and `LICENSE` and nothing else,
  and a host built with it runs a script,
- the changelog starts with a version that follows the last one.

A job can be left out by name, and the check then says so. The list cannot:

```sh
HXS_RELEASE_WITHOUT="heaps sandbox" hxpush release minor
```

The workflow alone is not enough: it passes while what fails is in the list, and fails only when something fails that
is not listed or something listed passes. What is another way than in Haxe and stays so does not stop a release. It is
in [`test/lib/differences.txt`](../test/lib/differences.txt) and [`test/lib/limits.txt`](../test/lib/limits.txt), with
the reason, and on the [support table](support-table.md).

The check is not told which bump was chosen. It prints the version the changelog names, so compare the two in the dry
run.

What goes into a package is decided by [`.gitattributes`](../.gitattributes). A new file or folder at the root stays
out unless it is named there. The same goes for the source archives GitHub offers with a release.

`bash package.sh` still makes the same package without hxPush.
