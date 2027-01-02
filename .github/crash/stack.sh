#!/bin/sh
# stack.sh : runs the program until it ends by itself, then under debuggers that leave the addresses as they are
set +e
cd bin_test/crash
echo "image base $(objdump -p crash.exe | awk '/ImageBase/{print $2}'), $(objdump -p crash.exe | grep -i "DllCharacteristics" | head -1)"
objdump -p crash.exe | grep -i "HIGH_ENTROPY\|DYNAMIC_BASE\|NX_COMPAT\|StackReserve\|StackCommit"
for i in 1 2; do
	echo "######## $i"
	./crash.exe 400 > said.txt 2> err.txt
	echo "ended with $?"
	head -40 err.txt
done
echo "######## gdb"
cat > cmds.gdb <<'END'
set pagination off
set disable-randomization off
show disable-randomization
run 400
bt 12
info registers
x/30i $pc-90
END
gdb -q -batch -x cmds.gdb ./crash.exe > gdb.txt 2>&1
grep -v "^.New\|^.Thread" gdb.txt | tail -70 | cut -c1-200
echo "######## cdb"
cdb="/c/Program Files (x86)/Windows Kits/10/Debuggers/x64/cdb.exe"
ls -la "$cdb"
[ -f "$cdb" ] && "$cdb" -g -G -c ".lastevent; r; kb 20; u @rip-40 L30; !address @rsp; q" ./crash.exe 400 > cdb.txt 2>&1 && tail -90 cdb.txt | cut -c1-200
