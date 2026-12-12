#!/usr/bin/env bash
set -uo pipefail

root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
tmux_up="$root/bin/tmux-up"
config="$root/config/layouts.toml"

"$tmux_up" --config "$config" show missing-layout >/dev/null 2>&1
status=$?
if [ "$status" -ne 2 ]; then
    printf 'expected exit 2 for unknown layout, got %d\n' "$status" >&2
    exit 1
fi

err=$("$tmux_up" --config "$config" show missing-layout 2>&1 >/dev/null)
case $err in
    *"unknown layout: missing-layout"*) ;;
    *)
        printf 'unexpected message: %s\n' "$err" >&2
        exit 1
        ;;
esac

printf 'error path checks passed\n'
