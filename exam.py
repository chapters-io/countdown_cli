import time
import sys
from tqdm import tqdm
import os
import msvcrt
import winsound  # Using winsound for beeps instead of pygame

class CountdownTimer:
    def __init__(self, minutes, info=""):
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

    def stop(self):
        self.stopped = True
        self.pbar.write("Stopping...")
        sys.exit(0)

    def beep_alert(self):
        """Play a beep sequence to alert the user"""
        for _ in range(3):  # Beep 3 times
            winsound.Beep(1000, 500)  # Frequency 1000Hz, duration 500ms
            time.sleep(0.2)

    def run(self):
        with tqdm(total=self.seconds, initial=self.seconds) as self.pbar:
            self.pbar.set_description("Countdown " + self.info)
            while self.pbar.n > 0 and not self.stopped:
                if msvcrt.kbhit():
                    key = msvcrt.getch().decode('utf-8').lower()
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
            # Play beep alert instead of music
            self.beep_alert()
            self.pbar.write("Countdown finished! Beeping completed. Auto-exiting in 3 seconds...")


            sys.exit(0)


def countdown(minutes, info):
    """
    Starts a countdown timer for the specified number of minutes.

    Args:
        minutes: The number of minutes to count down from.
    """
    timer = CountdownTimer(minutes, info)
    timer.run()


if __name__ == "__main__":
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
