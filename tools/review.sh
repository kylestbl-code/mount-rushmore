#!/usr/bin/env bash
# Opens the game in the Rive preview window and replays one or more reactions
# on a loop, so an animation can be watched while it is being edited.
#
# Usage (from the project root, in Git Bash or any POSIX shell):
#   tools/review.sh roosevelt 1                 # Roosevelt's Brow Raise
#   tools/review.sh lincoln 2 roosevelt 2       # two at once (a pair)
#
# Reactions: 1 Brow Raise, 2 Side Eye, 3 Head Shake, 4 Eye Roll, 5 Whoa.
# Presidents: washington, jefferson, roosevelt, lincoln.
#
# To change what is looping without restarting, overwrite the play file:
#   echo "mountain/jefferson 3" > "$REVIEW_DIR/play"
# To stop the loop: echo stop > "$REVIEW_DIR/play", then close the window.
#
# The command file must live OUTSIDE the project folder: the preview rebuilds
# on any change inside it.
set -u
RIVE="${RIVE:-rive}"
command -v "$RIVE" >/dev/null 2>&1 || RIVE="$HOME/.rive/bin/rive"
REVIEW_DIR="${REVIEW_DIR:-${TMPDIR:-/tmp}/mount-rushmore-review}"
mkdir -p "$REVIEW_DIR"
CMDS="$REVIEW_DIR/commands.txt"
: > "$CMDS"

play=""
while [ $# -ge 2 ]; do play="$play mountain/$1 $2"; shift 2; done
[ -z "$play" ] && play=" mountain/lincoln 1"
echo "$play" > "$REVIEW_DIR/play"
echo "review dir: $REVIEW_DIR"

(
  sleep 3
  while true; do
    W=$(cat "$REVIEW_DIR/play")
    [ "$W" = "stop" ] && break
    # idleActing=false stops the eyes following the mouse and the landing
    # reactions. It has to be re-sent because every rebuild resets it.
    echo "data idleActing=false" >> "$CMDS"
    set -- $W
    while [ $# -ge 2 ]; do echo "data $1/reaction=$2" >> "$CMDS"; shift 2; done
    sleep 0.3
    set -- $W
    while [ $# -ge 2 ]; do echo "data $1/reaction=0" >> "$CMDS"; shift 2; done
    sleep 3.9
  done
) &

# The window reads commands from its standard input for as long as the pipe is open.
tail -f "$CMDS" | "$RIVE" game
