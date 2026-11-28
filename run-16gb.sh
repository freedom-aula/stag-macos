#!/bin/bash
# Run the game on a 16 GB MacBook Air (M5).
#
# The m5air switch set (tools/macos/sets/m5air.txt) holds the memory rules
# and the measured speed switches; this script only adds the window size,
# quiet logging and the executable. Controls and what to expect are in
# docs/playing.md; the short version prints below.
#
#   ./run-16gb.sh [path to the game's executable]
#   AUTO_KEYS=1 ./run-16gb.sh [path]     also taps Enter (A) once a second
#                                        for the first 15 minutes, to pass
#                                        every "press a button" screen and
#                                        menu while the Mac is slow
set -e
cd "$(dirname "$0")"

EXEC="${1:-}"
if [ -z "$EXEC" ]; then
    # The game's own folder, as victory.toml's game_dir points at it.
    EXEC="$(ls /Volumes/Wiring/VIctory-data/xbox_build/*.exe 2>/dev/null | head -n 1 || true)"
fi
if [ -z "$EXEC" ] || [ ! -f "$EXEC" ]; then
    echo "usage: $0 [path to the game's executable]" >&2
    echo "  (looked for it under /Volumes/Wiring/VIctory-data/xbox_build/ too)" >&2
    exit 1
fi

export VICTORY_SET=m5air
export VICTORY_OUTPUT=1280x720
export VICTORY_PRESENT_MAX=1280x720
# Keep the terminal quiet but let warnings through (the silent-audio one,
# for one). VICTORY_LOG would override this.
export RUST_LOG="${RUST_LOG:-warn}"

if [ "${AUTO_KEYS:-0}" = 1 ]; then
    # Enter is A on the keyboard's stand-in pad; a 0.2 s tap every second
    # passes the title's "press a button" screen and the menus. Short taps
    # only: holding A through the opening cinematic empties the picture
    # (#28). Stop using it once you want to play yourself.
    export VICTORY_KEYS='2-900/1:Enter'
fi

echo "controls (keyboard drives a stand-in gamepad while no controller is"
echo "connected; click the game window once, keys are ignored without focus):"
echo "  move W/A/S/D   camera I/J/K/L   triggers Z and C   Enter=A  Backspace=B"
echo "  X and Y the face buttons   Q/E shoulders   arrows d-pad   Esc=Menu  Tab=View"
exec tools/macos/victory.sh run --execute "$EXEC"
