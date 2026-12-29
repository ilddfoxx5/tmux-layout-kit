# tmux-layout-kit

tmux layouts that live in the repo instead of in someone's head. One TOML
file describes a session; `bin/tmux-up` turns it into panes.

## What it does

- reads `config/layouts.toml`, or `$TMUX_UP_CONFIG` when set
- `list` prints layout names, `show` prints panes and commands
- `up` creates the session, splits panes, sends each pane command
- `--dry-run` prints the tmux calls instead of running them

## Layout file

    [layouts.review]
    description = "review logs beside a shell"
    windows = "logs:tail -f run.log,shell:"

`windows` is a comma separated list of `name:command` entries. The first
entry becomes the initial window, the rest are horizontal splits. An empty
command leaves a plain shell. Values are trimmed, and `#` starts a comment,
so commands cannot contain one.

## Usage

    bin/tmux-up list
    bin/tmux-up show review
    bin/tmux-up up review eval-review
    bin/tmux-up --dry-run up review eval-review

`--dry-run` output for the review layout:

    tmux new-session -d -s eval-review -n logs
    tmux send-keys -t eval-review tail -f run.log C-m
    tmux split-window -t eval-review -h
    tmux select-pane -t eval-review -T shell
    tmux select-layout -t eval-review tiled

## Edge cases

- unreadable config exits 2 and prints the path it tried
- unknown layout exits 2; `list` is the way out
- an existing session is attached, never rebuilt
- `up` needs a live tmux server, `--dry-run` does not

## Config lookup

`--config` wins, then `$TMUX_UP_CONFIG`, then `~/.config/tmux-up/layouts.toml`.

## Tests

    ./tests/run-tests.sh

No tmux server required: the tests drive `--dry-run` and source the loader.
