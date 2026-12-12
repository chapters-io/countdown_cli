# Upgrade: making countdown-cli work on the latest Python

**Verdict: yes, done.** The project now runs on **Python 3.15.2** (the newest
interpreter on this machine) with no upper version cap. Verified end to end on
branch `feature/upgrade`. See `testing.md` for the automated and manual test
suite that goes with this change.

## What was blocking it

1. `countdown.py` had a hard gate: anything that was not exactly CPython 3.13
   exited with an error.
2. `pygame` (upstream) publishes **no wheels for Python 3.14+**. Verified on
   this machine: `pip download --only-binary=:all: pygame` on 3.15 fails with
   `No matching distribution found`. Installing it would require an sdist
   build with MSVC.
3. `pyproject.toml` pinned `requires-python = ">=3.13,<3.14"` and depended on
   `pygame`.
4. `.python-version` pinned `3.13`, which is no longer installed here
   (`C:\Python313` is gone), so the existing `.venv` was dead on arrival.
5. `activate.bat` and `restore.bat` hardcoded `py -3.13`, so they could not
   even create a virtual environment on a machine without 3.13.

## What changed

| File | Change |
| --- | --- |
| `countdown.py` | Version gate now accepts **3.13 and newer** instead of blocking everything else. Alarm sound is resolved **next to the module** instead of the current directory, so `countdown-timer` works from anywhere. Key decoding uses `errors="ignore"` so arrow/function keys cannot crash the loop. Mixer failures (no audio device) are reported and the timer still exits cleanly instead of raising `pygame.error`. Second CLI argument (`info`) is optional, as `exam.py` already treated it. |
| `pyproject.toml` | `requires-python = ">=3.13"` (no upper bound). Dependency `pygame` replaced by **`pygame-ce>=2.5.0`**. |
| `.python-version` | `3.15`. |
| `activate.bat` | No longer pinned to 3.13. Picks the newest interpreter the `py` launcher finds (`3.15`, `3.14`, `3.13`, then `py -3`), detects and rebuilds a `.venv` whose base interpreter disappeared, and prints the real version instead of a hardcoded `3.13`. |
| `restore.bat` | Same interpreter detection and stale-venv rebuild. Prefers an active CPython 3.13+ environment, otherwise builds `.venv` on the newest installed version. Clear error if nothing 3.13+ is found. |
| `exam.py` | **Unchanged.** It only uses stdlib `winsound` plus `tqdm`, so it already worked on 3.15; confirmed by running it. |

## Why pygame-ce

`pygame-ce` is the maintained community fork of pygame and is a drop-in
replacement (still imported as `pygame`). Unlike upstream `pygame`, it ships
wheels for current CPython releases — `pygame_ce-2.5.8-cp315-cp315-win_amd64.whl`
was downloaded and installed successfully here.

Do not install both: `pygame` and `pygame-ce` provide the same `pygame` module
and conflict. If upstream pygame is present, remove it first:

```bat
pip uninstall pygame
restore.bat
```

## Verification performed

Environment: Windows, Python 3.15.2, `pygame-ce` 2.5.8 (SDL 2.32.10),
`tqdm` 4.70.1.

| Check | Result |
| --- | --- |
| `py -0p` | Only `3.15` installed; old `.venv` pointed at removed `C:\Python313` |
| `pip download pygame` (3.15) | Fails: no matching distribution — confirms the original blocker |
| `restore.bat` from a broken `.venv` | Rebuilt `.venv` on 3.15 and installed `pygame-ce`, `tqdm`, `countdown-cli` |
| `activate.bat` | Reports `Active Python: 3.15`, imports `countdown, pygame, tqdm` |
| Smoke test from another directory | 1-second countdown runs, MP3 loads and plays, `x` exits with code 0 |
| Smoke test with no mixer | Prints `Could not play the alarm sound: mixer not initialized`, still exits 0 |
| `countdown-timer 0` | Usage error, exit code 1 |
| `exam.py 0.02` | Full countdown, beeps, exits 0 |

## Notes and limits

- The app is Windows-only by design (`msvcrt`, `winsound`, `cls`); that is
  unrelated to Python version support.
- Minimum stays at Python 3.13 because that is what the project's tooling and
  docs target; everything from 3.13 upward is now allowed. A future Python
  release will work as soon as `pygame-ce` publishes wheels for it — check with
  `python -m pip index versions pygame-ce`.
- `xylophone.mp3` is found next to `countdown.py` (editable install) or in the
  current directory. Non-editable wheel installs do not bundle the MP3.
- To reproduce: `restore.bat`, then `countdown-timer 0.1 focus`.

All changes are on branch `feature/upgrade`; `main` still has the 3.13-only
version, so `git switch main` is the rollback.
