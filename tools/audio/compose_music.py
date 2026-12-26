"""Records the music. Every song has three layers of equal timing, which the game mixes while playing:

calm   melody, chords and bass. Always audible.
drive  percussion and a running figure. Joins when things get lively.
peak   a counter-melody, second voices and high strings. Joins in the last lap, during combos and while invincible.

songs.py holds the themes, arranger.py writes out the parts, orchestra.py plays and mixes them.

Usage: .toolchain/python/Scripts/python tools/audio/compose_music.py [--to folder] [song ...]
Needs numpy, ffmpeg and what tools/setup_music.ps1 fetches. The output is the same on every run.
"""
import subprocess
import sys
import zlib
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

import orchestra
from arranger import Arrangement
from songs import SONGS

OUT = Path(__file__).resolve().parents[2] / "assets" / "audio" / "music"
QUALITY = {"calm": 3, "drive": 1, "peak": 1}
BANDS = (30, 60, 120, 250, 500, 1000, 2000, 4000, 8000, 16000)


def write(path, sound, quality):
    dither = np.random.default_rng(3).random(sound.shape, np.float32) - .5
    data = np.clip(np.round(sound * 32767 + dither), -32768, 32767).astype("<i2").T.tobytes()
    command = ["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(orchestra.RATE), "-ac", "2", "-i", "-", "-c:a", "libvorbis", "-q:a", str(quality), "-fflags", "+bitexact", "-flags:a", "+bitexact", str(path)]
    subprocess.run(command, input=data, check=True)


def describe(name, layers, report, seconds):
    """What an engineer would read from the meters."""
    total = sum(layers.values())
    power = np.sum(np.abs(np.fft.rfft(total)) ** 2, axis=0)
    freqs = np.fft.rfftfreq(total.shape[1], 1 / orchestra.RATE)
    bands = [10 * np.log10(np.sum(power[(freqs >= low) & (freqs < high)]) / np.sum(power) + 1e-9) for low, high in zip(BANDS, BANDS[1:])]
    width = np.corrcoef(total)[0, 1]
    loud = "  ".join(f"{layer} {value:.1f}" for layer, value in report["layers"].items())
    return f"{name:10} {seconds:5.1f} s  {loud}  peak {np.abs(total).max():.2f}  limiter {report['limit']:.1f} dB  alike {width:.2f}  bands " + " ".join(f"{band:.0f}" for band in bands)


def record(name, folder):
    song = SONGS[name]
    arrangement = Arrangement(song)
    parts = arrangement.arrange()
    layers, report = orchestra.mix(parts, arrangement.tempo, arrangement.seconds, song.hall, seed=zlib.crc32(name.encode()), bright=song.bright)
    for layer, sound in layers.items():
        write(folder / f"{name}_{layer}.ogg", sound, QUALITY[layer])
    return describe(name, layers, report, arrangement.seconds)


def main():
    words = sys.argv[1:]
    folder = OUT
    if words[:1] == ["--to"]:
        folder = Path(words[1])
        words = words[2:]
    with ProcessPoolExecutor(3) as pool:
        for line in pool.map(record, words or SONGS, [folder] * len(words or SONGS)):
            print(line, flush=True)


if __name__ == "__main__":
    main()
