#!/usr/bin/env bash
# The sounds are made from sound/ by Payada Sound Engine and committed. They must be sane, and match
# their recipes (checked where the engine is installed).
set -uo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
payada="${PAYADA:-$HOME/src/payada-sound-engine/bin/payada.mjs}"
node26="$(ls -d "$HOME"/.nvm/versions/node/v26*/bin/node 2>/dev/null | tail -1)"
fail=0
check() { if eval "$2"; then echo "ok   $1"; else echo "FAIL $1: $2" >&2; fail=1; fi; }

if [ -f "$payada" ] && [ -x "$node26" ]; then
  copy="$(mktemp -d)"
  trap 'rm -rf "$copy"' EXIT
  cp -R "$root/sound" "$copy/sound"
  "$node26" "$payada" build "$copy" > /dev/null
  check test_the_sounds_match_their_recipes '(cd "$copy/src/sound" && for f in *; do cmp -s "$f" "$root/src/sound/$f" || { echo "differs: $f"; exit 1; }; done)'
  check test_the_credits_match 'cmp -s "$copy/sound/CREDITS.md" "$root/sound/CREDITS.md"'
else
  echo "skip test_the_sounds_match_their_recipes: Payada Sound Engine or Node 26 is not here"
fi

names="nest undo hint win $(printf 'mark_%d ' 1 2 3 4 5 6) $(printf 'scream_%d ' 1 2 3) $(printf 'chirp_%d ' 1 2 3 4 5 6 7 8 9 10)"
report="$(node -e '
const fs = require("fs");
const dir = process.argv[1];
for (const name of process.argv[2].trim().split(/\s+/)) {
  const f = `${dir}/${name}.wav`;
  if (!fs.existsSync(f)) { console.log(`${name} missing`); continue; }
  const b = fs.readFileSync(f);
  const channels = b.readUInt16LE(22), n = b.readUInt32LE(40) / 2, rate = b.readUInt32LE(24);
  let peak = 0;
  for (let i = 0; i < n; i++) peak = Math.max(peak, Math.abs(b.readInt16LE(44 + 2 * i)) / 32768);
  console.log(name, (n / channels / rate).toFixed(2), peak.toFixed(3), b.readInt16LE(44), b.readInt16LE(44 + 2 * (n - 1)));
}' "$root/src/sound" "$names")"
echo "$report" | sed 's/^/     /'
check test_all_exist '! echo "$report" | grep -q missing && [ -f "$root/src/sound/milonga.ogg" ]'
check test_effects_are_short 'echo "$report" | awk '\''$2 > ($1 == "win" ? 2.7 : 1.5) { bad = 1 } END { exit bad }'\'''
check test_peaks_leave_room 'echo "$report" | awk '\''$3 > 0.9 { bad = 1 } END { exit bad }'\'''
check test_effects_start_and_end_silent 'echo "$report" | awk '\''$4 != 0 || $5 != 0 { bad = 1 } END { exit bad }'\'''
exit "$fail"
