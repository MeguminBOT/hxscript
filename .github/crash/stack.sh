#!/bin/sh
# stack.sh : runs the program until it ends by itself, and names the places the handler noted
set +e
cd bin_test/crash
base=$(objdump -p crash.exe | awk '/ImageBase/{print $2}')
echo "image base $base"
for i in 1 2; do
	echo "######## $i"
	./crash.exe 400 > said.txt 2> err.txt
	echo "ended with $?, $(tail -1 said.txt)"
	cat err.txt | head -40
done
at=$(awk '/VIOLATION/{print $NF; exit}' err.txt)
echo "-------- the places"
for off in $at $(awk '/^STACK/{print $3}' err.txt); do
	addr2line -f -e crash.exe $(printf '0x%x' $((0x$base + 0x$off))) | tr '\n' ' '; echo " ($off)"
done
echo "-------- the code"
from=$(printf '0x%x' $((0x$base + 0x$at - 200))); to=$(printf '0x%x' $((0x$base + 0x$at + 40)))
objdump -d -l --start-address=$from --stop-address=$to crash.exe | tail -n +5 | cut -c1-160
line=$(addr2line -e crash.exe $(printf '0x%x' $((0x$base + 0x$at))) | sed 's/.*:\([0-9]*\).*/\1/')
file=$(addr2line -e crash.exe $(printf '0x%x' $((0x$base + 0x$at))) | sed 's/:[0-9]*.*$//')
echo "-------- $file line $line"
[ -f "$file" ] && awk -v l="$line" 'NR>=l-40 && NR<=l+5{print NR": "$0}' "$file" | cut -c1-200
