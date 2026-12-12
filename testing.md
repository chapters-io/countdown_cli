# Testing countdown-cli

Manual and automated checks for `countdown.py` (alarm variant), `exam.py`
(beep variant), and the two install/activation helpers.

The app is **Windows-only** (`msvcrt`, `winsound`, `cls`), so run everything
in a normal Windows terminal.

## Verified environment

| Component | Version |
| --- | --- |
| OS | Windows (cmd) |
| Python | 3.15.2 (`C:\Python315`) |
| pygame-ce | 2.5.8 (SDL 2.32.10) |
| tqdm | 4.70.1 |

Minimum supported version is 3.13; anything newer is expected to work as
long as `pygame-ce` publishes wheels for it.

## Setup

From the project root:

```bat
restore.bat
```

Expected: `Using interpreter: .venv\Scripts\python.exe`, dependencies install,
and the final import check prints the pygame-ce banner followed by
`Done. Run: countdown-timer <minutes> [info]`.

No activation is needed for the commands below; `restore.bat` installs into
`.venv`, and `python` resolves to it once it exists and is on `PATH`.

## Automated test

`tests/smoke_test.py` runs a 1-second countdown with the keyboard stubbed
out, so the interactive finish loop reacts to a fake `x` press instead of
hanging. Exit code 0 = pass.

```bat
python tests\smoke_test.py
python tests\smoke_test.py --audio
```

Expected output (values vary slightly):

```text
interpreter: 3.15.2
pygame    : 2.5.8
sound file: J:\OpenSource\countdown_cli\xylophone.mp3
audio     : skipped (pass --audio to test playback)
countdown : ran 1.3s and exited with 'x'
PASS
```

With `--audio` the audio line becomes `MP3 loaded and played` and you should
hear a short burst of the xylophone. On a machine with no audio device that
mode fails by design; plain mode still passes and the timer degrades to
`Could not play the alarm sound: mixer not initialized`.

Also worth running after any edit:

```bat
python -m py_compile countdown.py exam.py
```

## Manual checklist

Run each row and compare with expected. `0.1` minutes is 6 seconds.

| # | Command / action | Expected |
| --- | --- | --- |
| 1 | `python countdown.py 0.1 test` | Progress bar counts down from `0:06`; description `Countdown test` |
| 2 | Press `p`, wait, press `c` | `Paused. Press 'c' to continue.` then `Continuing...`; countdown stops while paused |
| 3 | Press `x`, then `n` | `Are you sure you want to stop? (y/n)`, timer resumes |
| 4 | Press `x`, then `y` | `Stopping...`, exit code 0 |
| 5 | Let a short timer reach zero | `Countdown finished. Press 'x' to stop the sound and exit.`; alarm loops |
| 6 | Press `x` during the alarm | Alarm stops, exit code 0 |
| 7 | `python countdown.py 0.1` (no info) | Same as #1 with an empty description; no `IndexError` |
| 8 | Press arrow / function keys during countdown | Nothing happens; no `UnicodeDecodeError` |
| 9 | `python countdown.py 0`, `python countdown.py abc`, `python countdown.py` | `Invalid input...` or usage text; exit code 1 |
| 10 | `cd /d %TEMP%` then `<project>\.venv\Scripts\countdown-timer.exe 0.1 focus` | Countdown runs and the alarm plays even though the cwd has no MP3 |
| 11 | `b.bat 0.1` | Countdown for the given minutes, then `todo.txt` is printed |
| 12 | `python exam.py 0.02 test` | 1-second bar, 3 beeps, `auto-exiting`, exit code 0 |
| 13 | `activate.bat` (via `call` in cmd) | `Active Python: 3.15 (env: ...\.venv)`; `python -V` matches |
| 14 | `restore.bat` a second time | Reuses the existing venv; finishes without recreating it |

Notes:

- `b.bat`, `r.bat` and `temp.bat` call bare `python`, so they inherit whatever
  interpreter is first on `PATH`. If they fail with
  `did not find executable at C:\Python313`, the shell is pointing at a stale
  venv — open a new terminal or run `restore.bat`.
- `exam.py` uses `winsound.Beep`; mute/volume does not silence system beeps on
  every machine, so check audibly.

## Upgrade regression checks

These specifically cover the 3.13 → 3.15 move.

| Check | How | Expected |
| --- | --- | --- |
| Version gate is open | `python -V` on 3.14/3.15, then run any command above | No "requires Python 3.13" error |
| Old gate still guards | Hard to test without an old interpreter; inspect `check_python_version()` | Rejects `< 3.13` with a clear message |
| Audio backend is pygame-ce | `python -c "import pygame; print(pygame.version.ver)"` | Prints a version; `pip list` shows `pygame-ce`, not `pygame` |
| No upstream pygame conflict | `python -m pip list \| findstr pygame` | Only `pygame-ce` / `pygame_ce` entries |
| Stale venv rebuild | Close other terminals, rename `.venv` to `.venv_broken`, run `restore.bat` | Rebuilds `.venv`; then delete `.venv_broken` |
| Sound path is module-relative | Row 10 above | Alarm plays from any cwd |
| Mixer failure tolerated | Temporarily disable the audio device (or run without one) and finish a timer | Warning printed, `x` still exits cleanly |

## Troubleshooting

| Symptom | Cause / fix |
| --- | --- |
| `did not find executable at 'C:\Python313\python.exe'` | Shell PATH points at a venv built on a removed interpreter. Run `restore.bat`; it detects the dead venv and rebuilds on the newest install |
| `No matching distribution found for pygame` | Upstream pygame has no wheels for 3.14+. Ensure `pyproject.toml` depends on `pygame-ce`, then `restore.bat` |
| `ModuleNotFoundError: No module named 'pygame'` | Environment not restored, or `pygame-ce` uninstalled. Run `restore.bat` |
| `mixer not initialized` | No audio output device. Timer still counts and exits; alarm is skipped |
| Alarm keeps looping after `x` | Press `x` once more; make sure the terminal window has focus |
| `py -0p` shows nothing useful | Install the latest Python from python.org with the `py` launcher, then rerun `restore.bat` |

## Result log

Copy this block into a PR or issue when reporting a test run:

```text
Date:
Branch/commit:
Python:
pygame-ce:
Automated: python tests\smoke_test.py        PASS/FAIL
Automated: python tests\smoke_test.py --audio PASS/FAIL/SKIPPED
Manual rows 1-14: PASS/FAIL (note row numbers that failed)
Notes:
```
