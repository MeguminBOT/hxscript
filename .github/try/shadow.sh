#!/bin/sh
# shadow.sh <tree> <folder> : a copy of the backend of a tree whose batches go through Emitted
mkdir -p "$2/hxscript/cppia"
sed -e 's/^	static function assemble(inputs:Array<Unit>, external:Array<String>, statics:Array<String>, home:Null<Environment>, isApart:Bool):Result {$/	static function assemble(inputs:Array<Unit>, external:Array<String>, statics:Array<String>, home:Null<Environment>, isApart:Bool):Result {\n		return Emitted.answer(inputs, () -> assembled(inputs, external, statics, home, isApart));\n	}\n\n	static function assembled(inputs:Array<Unit>, external:Array<String>, statics:Array<String>, home:Null<Environment>, isApart:Bool):Result {/' "$1/src/hxscript/cppia/Backend.hx" > "$2/hxscript/cppia/Backend.hx"
grep -c 'Emitted.answer' "$2/hxscript/cppia/Backend.hx"
