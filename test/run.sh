#!/bin/sh
# test/run.sh - the runtime files under vim (and nvim, if there is one).
# INFERNODE=/path/to/infernode also loads every Limbo, mk and Inferno
# shell file of that tree and checks that none ends inside an open region,
# and runs :make on a file with the tree's native limbo.
here=$(cd "$(dirname "$0")" && pwd)
top=$(dirname "$here")
status=0
for v in vim nvim; do
	command -v $v >/dev/null 2>&1 || { echo "SKIP: no $v"; continue; }
	out=$(mktemp)
	TOP="$top" $v -N -u NONE -i NONE -n -Es \
		-c "set rtp^=$top | filetype plugin indent on | syntax on" \
		-S "$here/test.vim" >/dev/null 2>&1 </dev/null
	if [ -f "$here/result" ]; then
		cat "$here/result"; grep -q '^FAIL' "$here/result" && status=1
		rm -f "$here/result"
	else
		echo "FAIL: $v did not finish"; status=1
	fi
	rm -f "$out"
done
exit $status
