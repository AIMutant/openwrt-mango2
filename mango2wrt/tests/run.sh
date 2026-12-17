#!/bin/sh
# Runs every test script in this directory.
cd "$(dirname "$0")" || exit 1
rc=0
for t in *.sh; do
	[ "$t" = run.sh ] && continue
	echo "== $t"; sh "./$t" || rc=1
done
exit $rc
