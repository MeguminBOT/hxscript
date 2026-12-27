#!/bin/sh
# shadow.sh <tree> <folder> : a copy of the backend of a tree whose batches go through Emitted
mkdir -p "$2/hxscript/cppia"
sed -e 's/^	public static function compile(inputs:Array<Unit>, ?ambient:Array<String>, ?external:Array<String>,$/	public static function compile(inputs:Array<Unit>, ?ambient:Array<String>, ?external:Array<String>, ?statics:Array<String>):Result {\n		return Emitted.answer(inputs, () -> emitted(inputs, ambient, external, statics));\n	}\n\n	static function emitted(inputs:Array<Unit>, ?ambient:Array<String>, ?external:Array<String>,/' "$1/src/hxscript/cppia/Backend.hx" > "$2/hxscript/cppia/Backend.hx"
grep -c 'Emitted.answer' "$2/hxscript/cppia/Backend.hx"
