"""Automated smoke test for countdown.py (Windows only).

Runs a short countdown with msvcrt stubbed out, so the interactive finish
loop exits on its own instead of waiting for a keypress.

Usage (from the project root, with the project environment active):

    python tests\\smoke_test.py
    python tests\\smoke_test.py --audio

Exit code 0 means pass; any failed assertion prints a traceback and exits 1.
"""
import argparse
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import countdown as c  # noqa: E402  (path set up first)


class FakeKeyboard:
    """Returns 'x' after a few polls, mimicking a user pressing it."""

    def __init__(self, key=b"x", after=2):
        self.key = key
        self.after = after
        self.polls = 0

    def kbhit(self):
        self.polls += 1
        return self.polls >= self.after

    def getch(self):
        return self.key


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--audio",
        action="store_true",
        help="also load and play the alarm MP3 (needs an audio device)",
    )
    args = parser.parse_args()

    print("interpreter:", sys.version.split()[0])
    assert sys.version_info >= (3, 13), "requires Python 3.13 or newer"
    print("pygame    :", c.pygame.version.ver)

    sound = c.sound_path()
    print("sound file:", sound)
    assert sound.exists(), "xylophone.mp3 not found"

    if args.audio:
        c.pygame.init()
        c.pygame.mixer.music.load(str(sound))
        c.pygame.mixer.music.play()
        time.sleep(0.2)
        c.pygame.mixer.music.stop()
        print("audio     : MP3 loaded and played")
    else:
        print("audio     : skipped (pass --audio to test playback)")

    c.msvcrt = FakeKeyboard()
    timer = c.CountdownTimer(0.03, "smoke")  # int(1.8) -> 1 second
    start = time.monotonic()
    try:
        timer.run()
    except SystemExit as exc:
        elapsed = time.monotonic() - start
        assert exc.code == 0, "exited with %r" % (exc.code,)
        assert elapsed >= 0.8, "countdown finished too early"
        print("countdown : ran %.1fs and exited with 'x'" % elapsed)
    else:
        raise AssertionError("timer never reached the finish loop")

    print("PASS")


if __name__ == "__main__":
    main()
