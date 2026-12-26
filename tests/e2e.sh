#!/bin/sh
# End-to-end test: builds og-image, runs it like a user would and checks the files it writes.
# Uses only local files; no network. Set UPDATE=1 to rewrite the golden fixture.
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
fail=0

pass() { echo "ok   $1"; }
bad() { echo "FAIL $1"; fail=1; }

blood build og_image.main -o "$out/og-image" >/dev/null
bin="$out/og-image"

"$bin" --title "Ship faster with fewer meetings" --subtitle "How async standups saved us 6 hours a week" \
  --label "example.com/blog" --bg "#0f172a" --accent "#f97316" -o "$out/a.png" >/dev/null
"$bin" -t "Ship faster with more meetings" -s "How async standups saved us 6 hours a week" \
  -l "example.com/blog" -b "#0f172a" -a "#f97316" -o "$out/b.png" >/dev/null
"$bin" -t "The complete guide to writing landing page headlines that convert visitors into customers without sounding like every other SaaS homepage" \
  -b "#fde047" -o "$out/nested/dir/long.png" >/dev/null
"$bin" -t "Café crème — día 1" --align center -b "#fff" -c "#1e40af" -o "$out/c.png" >/dev/null

python3 tests/check_png.py "$out/a.png" "$out/b.png" "$out/nested/dir/long.png" "$out/c.png" || fail=1

if cmp -s "$out/a.png" "$out/b.png"; then bad "different titles give different images"; else pass "different titles give different images"; fi

"$bin" --title "Ship faster with fewer meetings" --subtitle "How async standups saved us 6 hours a week" \
  --label "example.com/blog" --bg "#0f172a" --accent "#f97316" -o "$out/a2.png" >/dev/null
if cmp -s "$out/a.png" "$out/a2.png"; then pass "same options give identical bytes"; else bad "same options give identical bytes"; fi

golden=tests/fixtures/launch-week.png
"$bin" -t "Launch week: five features in five days" -s "Day 1: a faster dashboard" -l "acme.dev" \
  -b "#1e40af" -a "#facc15" -o "$out/golden.png" >/dev/null
if [ "${UPDATE:-0}" = 1 ]; then
  mkdir -p tests/fixtures && cp "$out/golden.png" "$golden" && echo "updated $golden"
elif cmp -s "$out/golden.png" "$golden"; then
  pass "output matches $golden"
else
  bad "output matches $golden (run UPDATE=1 sh tests/e2e.sh after an intended change)"
fi

if "$bin" -t "x" -b "navy" -o "$out/x.png" 2>"$out/err.txt"; then bad "bad color exits non-zero"
elif grep -q -- "--bg" "$out/err.txt" && [ ! -e "$out/x.png" ]; then pass "bad color exits non-zero and writes nothing"
else bad "bad color names the flag"; fi

if "$bin" -o "$out/y.png" 2>/dev/null; then bad "missing --title exits non-zero"; else pass "missing --title exits non-zero"; fi

long=$(printf 'overflow %.0s' $(seq 1 120))
"$bin" -t "$long" -o "$out/cut.png" 2>"$out/warn.txt" >/dev/null
if grep -q "cut with an ellipsis" "$out/warn.txt"; then pass "truncation is reported, not silent"; else bad "truncation is reported, not silent"; fi

if [ "$fail" = 0 ]; then echo "e2e: all checks passed"; else echo "e2e: FAILED"; fi
exit "$fail"
