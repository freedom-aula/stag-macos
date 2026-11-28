# Playing on a 16 GB Mac

What a 16 GB MacBook Air (M5) needs to get from "one stuck scene" to a game
that loads, draws, listens and plays sound. The controls and the expectations
here apply to every Mac; the memory rules and the speed switches are collected
in the `m5air` switch set (`tools/macos/sets/m5air.txt`).

```sh
./run-16gb.sh <path to the game's executable>
```

## Controls

While no controller is connected the keyboard drives one stand-in gamepad,
and the game also sees the keyboard itself. **Keys are ignored while the
game window has no focus: click the game window once first**, and keep the
terminal and Activity Monitor behind it.

| Key | Pad | Key | Pad |
| --- | --- | --- | --- |
| W / A / S / D | left stick (move) | I / J / K / L | right stick (camera) |
| Z | left trigger | C | right trigger |
| Enter | A | Backspace | B |
| X | X | Y | Y |
| Q / E | shoulders | F / H | stick presses |
| arrows | d-pad | Esc | Menu |
| Tab | View | | |

A real controller is better: connect an Xbox pad by Bluetooth or USB and
Wine's XInput passes it through as host slot 0, displacing the stand-in pad
automatically.

The title's "press a button" screen and its menus want pad buttons. `Enter`
is A. For an unattended run, `AUTO_KEYS=1 ./run-16gb.sh` taps Enter once a
second for the first fifteen minutes, which passes them all on a slow Mac;
the run in docs/m1-max.md uses the same pattern for its benchmarks. Stop
using it once you want to steer yourself: the taps also confirm dialogs.

## What to expect, frame by frame

- The game's loading runs at 25 to 30 fps.
- The world runs at seconds per frame on every Mac so far (about 0.7 to 3 s,
  depending on the chip): a slow slideshow is the game working, not stuck.
  The title bar's draws-per-second count tells you it is still drawing.
- The first run after a build change compiles shaders cold: about ten
  minutes of very slow frames before the caches warm up. Measure or judge
  only the second run.
- A scene that never changes usually waits for input: the prologue's first
  prompt is "Move around / Move the camera", and it waits until a stick
  moves. Click the window, hold W, and wiggle I/J/K/L.

## Not stuck: the checklist

1. **Focus.** Click the game window. Keys do nothing without it.
2. **Prompts.** Pass "press a button" with Enter, or run with `AUTO_KEYS=1`.
3. **Cold shaders.** The first two world minutes can run at 10 s a frame
   while pipelines compile. Give a new build one warm-up run, or prewarm a
   recorded working set (below).
4. **Nothing else on the Mac.** A `cargo build` running beside the game, or
   iCloud Drive syncing a build folder, stalls the game's start-up
   (docs/m1-max.md). Close other big apps: on 16 GB the game needs most of
   it, and swapping shows in the frame time at once.
5. **The game on the internal disk.** A USB volume for the game's folder
   makes streaming wait on the disk. Copy it in if you can.
6. **Leftover processes.** The launcher ends a hung earlier run itself; if
   you ever start Wine by hand, `wineserver -k` first, or GPU memory from
   the old run freezes the new one.

## Audio

The game's mix leaves through the host's WASAPI, which Wine turns into
CoreAudio. If the run logs

```text
WARN ... the host has no active audio endpoint, so the title will play no sound
```

then Wine could not see your Mac's output device, and VIctory substituted a
silent one so the game's audio thread does not deadlock. Check System
Settings' sound output (are headphones selected that are not connected?),
then restart the run; `wineserver -k` clears audio clients earlier runs
leaked. `VICTORY_SILENT_AUDIO=1` forces the silent path on purpose, to tell
a host-audio problem from a game one. With host audio working, note that
voices that need the console audio chip's unemulated units still stay
silent; music and cutscenes are the ones that carry a run.

## Keeping caches warm

Two caches make the second run faster, and both are keyed to the build:

- VIctory's own (`victory.sh config` prints its path, by default under
  `%LOCALAPPDATA%\victory\cache`): translated shaders and pipelines.
- D3DMetal's, at `$(getconf DARWIN_USER_CACHE_DIR)d3dm/<exe name>/`: the
  compiled pipelines, about 500 MB. Its name is the executable's, so always
  run through the same launcher and name.

After pulling changes that touch the shader translator, move both aside once
(or delete them) so no stale pipeline stalls the new build. To move the
compile off the play session, record a working set by playing a scene once,
copy `<cache_dir>/pipelines/early-pipelines.txt` out of the cache, and

```sh
tools/macos/victory.sh translate --cache --pipeline-selection /path/to/working-set.txt
```

See [docs/macos.md](macos.md#prewarm-a-recorded-working-set) for the whole
flow. Do not prewarm the full pack on a 16 GB Mac: D3DMetal loads a large
part of a full-pack cache into native memory at device creation.

## If it still stalls

Take a diagnostics build and a stack dump before guessing:

```sh
VICTORY_DIAGNOSTICS=1 VICTORY_STACKS=60,120 tools/macos/victory.sh run --execute <exe>
```

`VICTORY_STREAM_WATCH=<seconds>` names what the game's streaming engine is
still waiting for. Report what you see in the issue that matches your Mac;
the numbers above all came from testers' reports.
