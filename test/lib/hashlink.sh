# Sourced by the checks that run a program of their own on HashLink's virtual machine.

HL=${HLPATH:-/c/hashlink/hashlink-1.16.0-win}

have() {
	command -v "$1" >/dev/null 2>&1
}

# The virtual machine, the one on the path before that of HLPATH.
hl_vm() {
	if have hl; then
		echo hl
	else
		echo "$HL/hl.exe"
	fi
}

# Builds a program for it with the library and runs that, in the folder this is called in.
#
#   $1  the main class    $2...  what haxe is told besides
on_hashlink() {
	main=$1
	shift
	haxe -cp . -D hxscript_no_banner "$@" -main "$main" -hl "$main.hl" && "$(hl_vm)" "$main.hl"
}
