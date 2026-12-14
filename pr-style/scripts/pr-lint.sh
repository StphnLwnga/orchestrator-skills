#!/usr/bin/env bash
# Usage: pr-lint.sh <body-file>. Prints each problem; exit 1 if any.
f="${1:?body file}"; bad=0
say(){ echo "LINT: $1"; bad=1; }
for h in Summary "Test plan" Docs Checklist; do
  grep -qiE "^#+ +$h" "$f" || say "missing heading: $h"
done
LC_ALL=C grep -q $'\xe2\x80[\x93\x94]' "$f" && say "em or en dash found"
grep -qiE 'Co-Authored-By|Generated with|claude\.ai' "$f" && say "trailer or footer found"
grep -qE 'raw\.githubusercontent' "$f" && say "raw.githubusercontent image link (404s in private repos)"
n=$(grep -oE '`[^`]*[/(][^`]*`' "$f" | wc -l); [ "$n" -gt 1 ] && say "backticked paths or function names ($n); one command at most"
grep -nE '\b[A-Z]{1,4}-?[0-9]{1,3}[a-z]?\b' "$f" | grep -vE 'ASD-STE100|UTF|HTTP|^[0-9]+:#' | head -3 | sed 's/^/LINT: plan or issue code? /' | grep . && bad=1
awk '{gsub(/[#*|`>-]/," ")} 1' "$f" | tr '.!?' '\n\n\n' | awk 'NF>25{print "LINT: sentence over 25 words: " substr($0,1,70) "..."; b=1} END{exit b}' >/tmp/.prl.$$ ; cat /tmp/.prl.$$; [ -s /tmp/.prl.$$ ] && bad=1; rm -f /tmp/.prl.$$
exit $bad
