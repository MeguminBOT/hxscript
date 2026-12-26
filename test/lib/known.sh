# Read by the test scripts, not run: what test/known-failing.txt says about something that is not one of a
# suite's own checks.

# Whether the list names a case of a column.
#
#   $1  the column    $2  the case
excused() {
	grep -v '^#' "$HERE/known-failing.txt" | awk -F'|' -v column="$1" -v name="$2" '
		$2 == name { n = split($1, names, ","); for (i = 1; i <= n; i++) if (names[i] == column) found = 1 }
		END { exit !found }'
}
