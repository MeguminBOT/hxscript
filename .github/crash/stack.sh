#!/bin/sh
# stack.sh : runs the program several times and says how each of them ended
set +e
cd bin_test/crash
for i in 1 2 3 4 5 6; do
	./crash.exe 400 > said.txt 2> err.txt
	echo "run $i ended with $?, last said: $(tail -1 err.txt)"
done
