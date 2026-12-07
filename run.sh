#!/bin/sh
# Checks jvmup against every example.
#
# For each examples/<name>/ it compares what `jvmup export` reads with
# examples/<name>/expected.txt, then runs `jvmup check` and fails on lookup
# errors or dependencies missing from their repositories.
#
# Usage: ./run.sh [--all] [--update] [name...]
#   --all     also run examples newer than the installed jvmup ("# since")
#   --update  rewrite expected.txt from the current output (review the diff!)
#   JVMUP     the binary to test (default: jvmup on PATH)
set -eu

JVMUP=${JVMUP:-jvmup}
all=false
update=false
while [ $# -gt 0 ]; do
	case $1 in
	--all) all=true ;;
	--update) update=true ;;
	--) shift; break ;;
	-*) echo "unknown option $1" >&2; exit 2 ;;
	*) break ;;
	esac
	shift
done

cd "$(dirname "$0")"
if [ $# -eq 0 ]; then
	set -- $(ls examples)
fi

installed=$("$JVMUP" version | awk '{print $2}')
echo "Testing $("$JVMUP" version)"

# newer A B: true when version A is newer than version B.
newer() {
	[ "$1" != "$2" ] && [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | tail -n 1)" = "$1" ]
}

# One line per declared dependency: module, coordinate and how it is checked.
declared() {
	"$JVMUP" export "$1" | jq -r '
		.modules[] as $m |
		(($m.dependencies[] | [$m.name, .]),
		 ($m.crossBuilds[]? as $c | $c.dependencies[] | ["\($m.name) (Scala \($c.scalaVersion))", .]))
		| .[0] as $name | .[1] |
		[$name, "\(.group):\(.artifact):\(.version)",
		 (if (.uncheckedReason // .unchecked) then "unchecked" elif .managedBy then "managed" else (.kind // "library") end)]
		| join("  ")' | LC_ALL=C sort
}

# The expected lines for the jvmup under test: a line ending in
# "  since X.Y.Z" counts only from that release (always with --all); a line
# ending in "  until X.Y.Z" counts only before it (never with --all).
wanted() {
	grep -v '^#' "$1" | while IFS= read -r line; do
		case $line in
		*"  since "*)
			if $all || ! newer "${line##*  since }" "$installed"; then
				printf '%s\n' "${line%  since *}"
			fi
			;;
		*"  until "*)
			if ! $all && newer "${line##*  until }" "$installed"; then
				printf '%s\n' "${line%  until *}"
			fi
			;;
		*) printf '%s\n' "$line" ;;
		esac
	done
}

failed=""
ran=0
for name in "$@"; do
	dir=examples/$name
	expected=$dir/expected.txt
	since=$(sed -n 's/^# since //p' "$expected" 2>/dev/null | head -n 1)
	if ! $all && ! $update && [ -n "$since" ] && newer "$since" "$installed"; then
		echo "-- $name: skipped (needs jvmup $since)"
		continue
	fi
	ran=$((ran + 1))
	echo "-- $name"
	actual=$(mktemp)
	if ! declared "$dir" > "$actual"; then
		echo "   export failed"
		failed="$failed $name"
		rm -f "$actual"
		continue
	fi
	if $update; then
		{ [ -n "$since" ] && echo "# since $since"; cat "$actual"; } > "$expected"
	elif ! wanted "$expected" | diff -u - "$actual"; then
		echo "   export differs from $expected"
		failed="$failed $name"
		rm -f "$actual"
		continue
	fi
	rm -f "$actual"
	report=$("$JVMUP" check "$dir" --format json --no-color) || [ $? -eq 1 ]
	problems=$(printf '%s' "$report" | jq -r '.errors[], (.results[] | select(.status == "missing") | "missing: \(.dependency.group):\(.dependency.artifact):\(.dependency.version)")')
	# Everything not marked unchecked in expected.txt must have been checked.
	planned=$(wanted "$expected" | awk -F'  ' '$3 == "unchecked" {print $1 "  " $2}' | LC_ALL=C sort -u)
	found=$(printf '%s' "$report" | jq -r '.results[] | select(.status == "unchecked") | "\(.module)  \(.dependency.group):\(.dependency.artifact):\(.dependency.version)"' | LC_ALL=C sort -u)
	extra=""
	if [ -n "$found" ]; then
		patterns=$(mktemp)
		printf '%s\n' "$planned" | sed '/^$/d' > "$patterns"
		if [ -s "$patterns" ]; then
			extra=$(printf '%s\n' "$found" | grep -v -x -F -f "$patterns" || true)
		else
			extra=$found
		fi
		rm -f "$patterns"
	fi
	if [ -n "$extra" ]; then
		problems="$problems
$(printf '%s\n' "$extra" | sed 's/^/unchecked: /')"
	fi
	problems=$(printf '%s' "$problems" | sed '/^$/d')
	if [ -n "$problems" ]; then
		printf '%s\n' "$problems" | sed 's/^/   /'
		failed="$failed $name"
		continue
	fi
	printf '%s' "$report" | jq -r '"   \(.summary.outdated) outdated, \(.summary.current) current, \(.summary.unchecked) unchecked, \(.summary.missing // 0) missing, \(.summary.managed) managed"'
done

if [ -n "$failed" ]; then
	echo "FAILED:$failed"
	exit 1
fi
echo "OK: $ran examples"
