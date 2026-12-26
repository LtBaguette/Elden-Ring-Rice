#!/usr/bin/env python3
"""Listen to what the speakers are playing and print its frequencies, 50 times a second.

Used by Wave.qml (Media tab), which starts and stops it. Each line is BANDS numbers from
0 to 1000: how loud each slice of the sound is, bass first, treble last.

pw-record with stream.capture.sink records the *output* (what you hear), never the
microphone, and nothing is saved: the sound is only measured and thrown away.
Needs: pipewire (pw-record), python-numpy.
"""
import os
import signal
import subprocess
import sys

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")   # no pool of idle threads
import numpy as np

RATE = 44100
FPS = 50
HOP = RATE // FPS          # new samples per printed line
BANDS = 40
LOW, HIGH = 45, 12000      # Hz, left and right end of the wave
LONG, SHORT = 4096, 1536   # samples looked at: long = precise bass, short = quick treble
SPLIT = 400                # Hz, where one takes over from the other
TILT = 0.55                # treble is naturally weaker; lift it by (f / LOW) ** TILT
CURVE = 0.75               # below 1 lifts the quiet parts
FLOOR = 0.004              # sound quieter than this isn't amplified up to full height
RELEASE = 0.5 ** (1 / (FPS * 5))   # the automatic volume halves in 5 s after a loud part

edges = np.geomspace(LOW, HIGH, BANDS + 1)
centres = np.sqrt(edges[:-1] * edges[1:])


class Spectrum:
    def __init__(self):
        self.samples = np.zeros(LONG, np.float32)
        self.ref = FLOOR

    @staticmethod
    def bands(samples):
        n = len(samples)
        window = np.hanning(n)
        mag = np.abs(np.fft.rfft(samples * window)) * 2 / window.sum()
        freqs = np.arange(len(mag)) * RATE / n
        # loudest of five points inside each band (bass bands are narrower than one FFT step)
        points = np.geomspace(edges[:-1], edges[1:], 5)
        return np.interp(points, freqs, mag).max(axis=0)

    def feed(self, new):
        self.samples = np.concatenate((self.samples[len(new):], new))
        level = np.where(centres < SPLIT, self.bands(self.samples),
                         self.bands(self.samples[-SHORT:]))
        level = level * (centres / LOW) ** TILT
        # automatic volume: quiet and loud songs both use the full height
        self.ref = max(level.max(), self.ref * RELEASE, FLOOR)
        return (level / self.ref) ** CURVE


def main():
    rec = subprocess.Popen(
        ["pw-record", "-P", "{ stream.capture.sink=true node.name=elden-wave }", "--raw",
         "--rate", str(RATE), "--channels", "1", "--format", "s16", "--latency", "20ms", "-"],
        stdout=subprocess.PIPE)
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))
    spectrum = Spectrum()
    try:
        while len(data := rec.stdout.read(HOP * 2)) == HOP * 2:
            new = np.frombuffer(data, "<i2").astype(np.float32) / 32768
            print(*(spectrum.feed(new) * 1000).astype(int), flush=True)
    except (BrokenPipeError, KeyboardInterrupt):
        sys.stdout = None      # the reader is gone: leave quietly
    finally:
        rec.kill()


if __name__ == "__main__":
    main()
