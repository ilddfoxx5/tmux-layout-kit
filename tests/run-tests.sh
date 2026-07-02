#!/usr/bin/env bash
set -uo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
tmux_up="$root/bin/tmux-up"
config="$root/config/layouts.toml"
fails=0
checks=0

check() {
    local label=$1 expected=$2 actual=$3
    checks=$((checks + 1))
    if [ "$expected" = "$actual" ]; then
        return 0
    fi
    fails=$((fails + 1))
    printf 'FAIL %s\n  expected: %s\n  actual:   %s\n' "$label" "$expected" "$actual"
}

out=$("$tmux_up" --config "$config" list)
check "list names" "review
split" "$out"

out=$("$tmux_up" --config "$config" show review | head -n 1)
check "show header" "layout: review" "$out"

out=$("$tmux_up" --config "$config" show review | tail -n 1)
check "show pane" "  shell        <shell>" "$out"

out=$("$tmux_up" --config "$config" --dry-run up review eval-review | head -n 1)
check "dry run session" "tmux new-session -d -s eval-review -n logs" "$out"

out=$("$tmux_up" --config "$config" --dry-run up review eval-review | wc -l | tr -d ' ')
check "dry run lines" "5" "$out"

"$tmux_up" --config "$config" show nope >/dev/null 2>&1
check "unknown layout exit" "2" "$?"

"$tmux_up" --config "$root/missing.toml" list >/dev/null 2>&1
check "missing config exit" "2" "$?"

# shellcheck source=../lib/layouts.sh
. "$root/lib/layouts.sh"

out=$(layouts_panes "edit:,test:npm test" | cut -f1 | tr '\n' ',')
check "pane names" "edit,test," "$out"

out=$(layouts_default "$config" session_prefix fallback)
check "default prefix" "eval" "$out"

out=$(layouts_default "$config" missing_key fallback)
check "missing default" "fallback" "$out"

if [ "$fails" -ne 0 ]; then
    printf '%d of %d checks failed\n' "$fails" "$checks" >&2
    exit 1
fi
printf '%d checks passed\n' "$checks"
