import time
import sys
import os
import msvcrt
from pathlib import Path


def check_python_version():
    """
    Refuses to run on interpreters older than Python 3.13.

    Called before the third-party imports below, so an old interpreter gets a
    clear message instead of an ImportError. Newer releases are supported: the
    audio dependency is pygame-ce (the maintained pygame fork), which ships
    wheels for current CPython versions, unlike upstream pygame.
    """
    if sys.version_info >= (3, 13):
        return
    print("Error: countdown-cli requires Python 3.13 or newer, but this is "
          + ".".join(map(str, sys.version_info[:3])) + ".")
    print("Install the latest Python, then run restore.bat to install dependencies.")
    sys.exit(1)


check_python_version()

from tqdm import tqdm
import pygame


def sound_path():
    """Locate xylophone.mp3 next to this module, falling back to the cwd."""
    candidate = Path(__file__).resolve().with_name("xylophone.mp3")
    return candidate if candidate.exists() else Path("xylophone.mp3")


class CountdownTimer:
    def __init__(self, minutes, info = ""):
        self.seconds = int(minutes * 60)
        self.paused = False
        self.stopped = False
        self.pbar = None
        self.info = info

    def pause(self):
        if not self.paused:
            self.paused = True
            self.pbar.write("Paused. Press 'c' to continue.")

    def continue_timer(self):
        if self.paused:
            self.paused = False
            self.pbar.write("Continuing...")

    def confirm_stop(self):
        self.pbar.write("Are you sure you want to stop? (y/n)")
        while True:
            if msvcrt.kbhit():
                key = msvcrt.getch().decode('utf-8', errors='ignore').lower()
                if key in ('y', '\r', '\n'):
                    return True
                if key in ('n', '\x1b'):
                    self.pbar.write("Continuing countdown...")
                    return False

    def stop(self, confirm=True):
        if confirm and not self.confirm_stop():
            return False
        self.stopped = True
        self.pbar.write("Stopping...")
        try:
            pygame.mixer.music.stop()
        except pygame.error:
            # Mixer never started (no audio device): nothing to silence.
            pass
        sys.exit(0)

    def run(self):
        with tqdm(total=self.seconds, initial=self.seconds) as self.pbar:
            self.pbar.set_description("Countdown " + self.info)
            while self.pbar.n > 0 and not self.stopped:
                if msvcrt.kbhit():
                    key = msvcrt.getch().decode('utf-8', errors='ignore').lower()
                    if key == 'p':
                        self.pause()
                    elif key == 'c':
                        self.continue_timer()
                    elif key == 'x':
                        self.stop()

                if not self.paused:
                    self.pbar.update(-1)
                    time.sleep(1)
                else:
                    time.sleep(0.1)

        if not self.stopped:
            try:
                pygame.mixer.music.load(str(sound_path()))
                pygame.mixer.music.play(loops=-1)
            except pygame.error as exc:
                # No audio device, or a broken MP3: keep the timer usable.
                self.pbar.write("Could not play the alarm sound: " + str(exc))
            self.pbar.write("Countdown finished. Press 'x' to stop the sound and exit.")
            while True:
                if msvcrt.kbhit():
                    key = msvcrt.getch().decode('utf-8', errors='ignore').lower()
                    if key == 'x':
                        self.stop(confirm=False)
                time.sleep(0.1)


def countdown(minutes, info):
    """
    Starts a countdown timer for the specified number of minutes.

    Args:
        minutes: The number of minutes to count down from.
    """
    timer = CountdownTimer(minutes, info)
    timer.run()

def main():
    pygame.init()
    os.system('cls' if os.name == 'nt' else 'clear')
    if len(sys.argv) < 2:
        print("Usage: python countdown.py <minutes> [info]")
        sys.exit(1)

    try:
        minutes = float(sys.argv[1])
        info = sys.argv[2] if len(sys.argv) > 2 else ""
        if minutes <= 0:
            raise ValueError
    except ValueError:
        print("Invalid input. Please enter a positive number of minutes.")
        sys.exit(1)

    print("Press 'p' to pause, 'c' to continue, and 'x' to stop.")
    countdown(minutes, info)


if __name__ == "__main__":
    main()
