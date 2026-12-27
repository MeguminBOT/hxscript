#!/bin/sh
# How large a small program is that can run scripts, with the standard library kept for them and without.
set -e
mkdir -p bin_test/size
cat > bin_test/size/Small.hx <<'HX'
class Small {
	static function main():Void {
		var script:hxscript.Script = new hxscript.Script('return 1 + 2;');
		trace(script.start());
	}
}
HX
for mode in interpreted compiled; do
	more=""
	[ $mode = compiled ] && more="-D scriptable -D hxscript_cppia -dce no"
	for library in short whole; do
		short=""
		[ $library = short ] && short="-D hxscript_short_library"
		haxe -cp src extraParams.hxml -cp bin_test/size $more $short -main Small -cpp bin_test/size/$mode-$library > bin_test/size/$mode-$library.log 2>&1 || tail -5 bin_test/size/$mode-$library.log
		echo "$mode, $library library: $(ls -l bin_test/size/$mode-$library/Small | tr -s ' ' | cut -d' ' -f5) bytes, says $(bin_test/size/$mode-$library/Small | tail -1)"
	done
done
