#!/usr/bin/env bash
# Loader for the small TOML subset used by tmux-up.
# Handles [tables], quoted strings and # comments. Nothing else.

layouts_default_path() {
    printf '%s\n' "${TMUX_UP_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/tmux-up/layouts.toml}"
}

layouts_die() {
    printf 'tmux-up: %s\n' "$*" >&2
    exit 2
}

layouts_strip_comment() {
    printf '%s' "${1%%#*}"
}

layouts_trim() {
    local value
    value=$(layouts_strip_comment "$1")
    value=${value#"${value%%[![:space:]]*}"}
    value=${value%"${value##*[![:space:]]}"}
    printf '%s' "$value"
}

layouts_unquote() {
    local value=$1
    value=${value#\"}
    value=${value%\"}
    value=${value#\'}
    value=${value%\'}
    printf '%s' "$value"
}

# Print the raw value of key inside [section], without quotes or comments.
layouts_value() {
    local file=$1 section=$2 key=$3
    [ -r "$file" ] || return 1
    awk -v want="[$section]" -v key="$key" '
        /^[[:space:]]*\[/ {
            header = $0
            gsub(/[[:space:]]/, "", header)
            inside = (header == want)
            next
        }
        !inside { next }
        {
            split($0, pair, "=")
            name = pair[1]
            gsub(/[[:space:]]/, "", name)
            if (name != key) next
            sub(/^[^=]*=[[:space:]]*/, "", $0)
            print
            exit
        }
    ' "$file"
}

layouts_names() {
    local file=$1
    [ -r "$file" ] || return 1
    awk '
        /^[[:space:]]*\[layouts\./ {
            line = $0
            sub(/^[[:space:]]*\[layouts\./, "", line)
            sub(/\][[:space:]]*$/, "", line)
            if (line ~ /^[A-Za-z0-9_-]+$/) print line
        }
    ' "$file" | sort -u
}

layouts_exists() {
    local file=$1 name=$2
    layouts_names "$file" | grep -qx -- "$name"
}

layouts_windows() {
    local file=$1 name=$2 raw
    raw=$(layouts_value "$file" "layouts.$name" "windows") || return 1
    raw=$(layouts_unquote "$(layouts_trim "$raw")")
    [ -n "$raw" ] || return 1
    printf '%s' "$raw"
}

layouts_description() {
    local file=$1 name=$2 raw
    raw=$(layouts_value "$file" "layouts.$name" "description") || return 1
    layouts_unquote "$(layouts_trim "$raw")"
}

layouts_default() {
    local file=$1 key=$2 fallback=$3 raw
    raw=$(layouts_value "$file" "defaults" "$key")
    raw=$(layouts_unquote "$(layouts_trim "$raw")")
    [ -n "$raw" ] || raw=$fallback
    printf '%s' "$raw"
}

# One "pane<TAB>command" line per entry of a windows spec.
layouts_panes() {
    local spec=$1 item IFS=,
    for item in $spec; do
        item=${item#"${item%%[![:space:]]*}"}
        item=${item%"${item##*[![:space:]]}"}
        [ -n "$item" ] || continue
        printf '%s\t%s\n' "${item%%:*}" "${item#*:}"
    done
}
