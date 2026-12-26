"""Synthesises every sound effect in the game, so all audio is original. The music comes from compose_music.py.

Usage: python tools/audio/generate_audio.py [name ...]     Needs ffmpeg with libvorbis on the PATH.
The output is the same on every run. Listen before committing a change.
"""
import array
import math
import random
import subprocess
import sys
import tempfile
import wave
from pathlib import Path

RATE = 32000
OUT = Path(__file__).resolve().parents[2] / "assets" / "audio"
TAU = math.tau


def silence(seconds):
    return [0.0] * int(seconds * RATE)


def add(track, start, samples, gain=1.0, wrap=False):
    """Mixes samples into track. With wrap, a tail continues at the beginning, which makes loops seamless."""
    offset, size = int(start * RATE), len(track)
    for i, value in enumerate(samples):
        j = offset + i
        if j >= size:
            if not wrap:
                break
            j %= size
        track[j] += value * gain


def tone(freq, seconds, decay, partials=((1, 1.0),), attack=0.004, slide=1.0):
    """A decaying pitched sound. slide multiplies the pitch over its length."""
    out, phase = [], 0.0
    count = int(seconds * RATE)
    for i in range(count):
        t = i / RATE
        phase += freq * slide ** (i / count) / RATE
        envelope = min(t / attack, 1.0) * math.exp(-t * decay) * min((count - i) / (0.01 * RATE), 1.0)
        out.append(envelope * sum(a * math.sin(TAU * phase * n) * math.exp(-t * decay * (n - 1) * 0.6) for n, a in partials))
    return out


def noise(seconds, decay, smooth, seed, attack=0.002):
    """Filtered noise. smooth near 1 is dull, near 0 is bright."""
    rng, out, low = random.Random(seed), [], 0.0
    for i in range(int(seconds * RATE)):
        t = i / RATE
        low += (rng.uniform(-1, 1) - low) * (1 - smooth)
        out.append(low * min(t / attack, 1.0) * math.exp(-t * decay))
    return out


def echo(track, delay, feedback, mix, wrap=False):
    size, step = len(track), int(delay * RATE)
    wet = track[:]
    for _ in range(2 if wrap else 1):  # A second pass lets the tail settle across the loop point.
        for i in range(size):
            j = i - step
            if j >= 0 or wrap:
                wet[i] = track[i] + wet[j] * feedback
    return [dry + (w - dry) * mix for dry, w in zip(track, wet)]


def save(name, track, peak):
    loudest = max(abs(v) for v in track)
    data = array.array("h", (int(v / loudest * peak * 32767) for v in track))
    target = OUT / f"{name}.ogg"
    target.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as folder:
        source = Path(folder) / "sound.wav"
        with wave.open(str(source), "wb") as file:
            file.setparams((1, 2, RATE, 0, "NONE", ""))
            file.writeframes(data.tobytes())
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(source), "-map_metadata", "-1", "-fflags", "+bitexact",
                        "-flags:a", "+bitexact", "-c:a", "libvorbis", "-q:a", "4", str(target)], check=True)
    print(f"{name}: {len(track) / RATE:.2f} s")


WOOD = ((1, 1.0), (4, 0.22), (9.2, 0.05))  # Kalimba-like
SOFT = ((1, 1.0), (2, 0.25), (3, 0.08))


def jump():
    track = silence(0.22)
    add(track, 0, tone(330, 0.2, 16, SOFT, slide=1.9))
    add(track, 0, noise(0.08, 50, 0.6, 1), 0.3)
    save("sfx/jump", track, 0.5)


def land():
    for index in range(1, 4):
        track = silence(0.18)
        add(track, 0, tone(120 + index * 9, 0.16, 32, SOFT, slide=0.6))
        add(track, 0, noise(0.12, 45, 0.8, 10 + index), 1.2)
        save(f"sfx/land_{index}", track, 0.4)


def step():
    for index in range(1, 5):
        track = silence(0.07)
        add(track, 0, noise(0.06, 80, 0.72, 20 + index))
        add(track, 0, tone(190 + 14 * index, 0.05, 90), 0.25)
        save(f"sfx/step_{index}", track, 0.22)


def death():
    track = silence(0.6)
    for index, freq in enumerate((587, 466, 349)):  # A small falling shrug, not a punishment.
        add(track, index * 0.075, tone(freq, 0.3, 13, WOOD, slide=0.85))
    add(track, 0, noise(0.2, 24, 0.5, 30), 0.8)
    save("sfx/death", echo(track, 0.09, 0.3, 0.3), 0.6)


def respawn():
    track = silence(0.3)
    add(track, 0, tone(440, 0.25, 14, WOOD, slide=1.5))
    save("sfx/respawn", track, 0.3)


def victory():
    track = silence(1.7)
    for index, freq in enumerate((587.33, 698.46, 880.0, 1174.66)):
        add(track, index * 0.09, tone(freq, 1.1, 4.5, WOOD))
    for freq in (293.66, 440.0):
        add(track, 0.36, tone(freq, 1.2, 3.5, SOFT), 0.5)
    save("sfx/victory", echo(track, 0.17, 0.35, 0.35), 0.6)


def collect():
    for index, base in enumerate((1174.66, 1318.51, 1567.98), 1):
        track = silence(0.32)
        add(track, 0, tone(base, 0.14, 24, WOOD))
        add(track, 0.05, tone(base * 1.5, 0.26, 15, WOOD), 0.9)
        save(f"sfx/collect_{index}", track, 0.28)


def lantern():
    track = silence(1.3)
    for index, freq in enumerate((440.0, 554.37, 659.26, 880.0)):
        add(track, index * 0.06, tone(freq, 1.0, 4, WOOD))
    add(track, 0, noise(0.35, 9, 0.85, 40, attack=0.08), 0.8)
    save("sfx/lantern", echo(track, 0.15, 0.35, 0.35), 0.5)


def bounce():
    track = silence(0.42)
    add(track, 0, tone(150, 0.4, 8, SOFT, slide=3.2))
    add(track, 0, tone(95, 0.12, 26, SOFT), 0.9)
    save("sfx/bounce", track, 0.55)


def stomp():
    track = silence(0.25)
    add(track, 0, tone(260, 0.2, 22, SOFT, slide=0.35))
    add(track, 0, noise(0.12, 42, 0.45, 41), 1.4)
    save("sfx/stomp", track, 0.5)


def crumble():
    track, rng = silence(0.55), random.Random(42)
    for index in range(9):
        add(track, index * 0.05 + rng.uniform(0, 0.02), noise(0.09, 45, 0.7, 50 + index), rng.uniform(0.5, 1.0))
        add(track, index * 0.05, tone(rng.uniform(140, 240), 0.06, 60), 0.25)
    save("sfx/crumble", track, 0.4)


def stir():
    track = silence(0.3)
    for index in range(4):
        add(track, index * 0.06, noise(0.06, 40, 0.35, 60 + index, attack=0.01), 0.7)
    save("sfx/stir", track, 0.3)


def ambush():
    track = silence(0.3)
    add(track, 0, noise(0.22, 20, 0.15, 70, attack=0.006))
    add(track, 0, tone(520, 0.18, 20, SOFT, slide=2.2), 0.5)
    save("sfx/ambush", track, 0.45)


def burst():
    track = silence(0.35)
    add(track, 0, tone(180, 0.2, 24, SOFT, slide=0.5))
    add(track, 0, noise(0.3, 20, 0.5, 80), 1.6)
    save("sfx/burst", track, 0.5)


def click():
    track = silence(0.09)
    add(track, 0, tone(720, 0.08, 55, WOOD))
    save("sfx/click", track, 0.35)


def trick():
    """The logo letter falling off."""
    track = silence(0.5)
    add(track, 0, tone(620, 0.32, 5, SOFT, slide=0.35))
    add(track, 0.32, tone(150, 0.15, 30, SOFT, slide=0.7), 1.3)
    save("sfx/trick", track, 0.4)


def eat():
    track = silence(0.5)
    for index in range(2):
        add(track, index * 0.09, noise(0.06, 55, 0.35, 100 + index), 1.1)
    for index, freq in enumerate((659.26, 880.0, 1108.73)):
        add(track, 0.1 + index * 0.05, tone(freq, 0.3, 12, WOOD), 0.7)
    save("sfx/eat", track, 0.5)


def gift():
    track = silence(0.9)
    add(track, 0, tone(180, 0.1, 40, SOFT, slide=1.6))
    for index, freq in enumerate((523.25, 659.26, 783.99, 1046.5, 1318.51)):
        add(track, 0.05 + index * 0.055, tone(freq, 0.5, 8, WOOD), 0.7)
    save("sfx/gift", echo(track, 0.11, 0.3, 0.3), 0.5)


def reveal():
    track = silence(0.4)
    add(track, 0, tone(210, 0.12, 30, SOFT, slide=1.4))
    for index, freq in enumerate((392.0, 311.13)):  # "Got you!"
        add(track, 0.08 + index * 0.1, tone(freq, 0.2, 14, WOOD), 0.8)
    save("sfx/reveal", track, 0.5)


def spring():
    track = silence(0.7)
    for index in range(7):
        add(track, index * 0.045, tone(170 + index * 60, 0.12, 20, SOFT, slide=1.7), 1 - index * 0.11)
    save("sfx/spring", track, 0.55)


def shift():
    track = silence(0.4)
    add(track, 0, noise(0.35, 11, 0.82, 110, attack=0.01), 2.2)
    add(track, 0, tone(130, 0.3, 12, SOFT, slide=0.5))
    save("sfx/shift", track, 0.5)


def rustle():
    track = silence(0.35)
    for index in range(6):
        add(track, index * 0.04, noise(0.05, 45, 0.25, 120 + index, attack=0.008), 0.8 - index * 0.1)
    save("sfx/rustle", track, 0.35)


def slam():
    track = silence(0.6)
    add(track, 0, tone(74, 0.5, 9, SOFT, slide=0.6), 1.4)
    add(track, 0, noise(0.3, 18, 0.7, 130), 1.6)
    save("sfx/slam", track, 0.7)


def spit():
    track = silence(0.2)
    add(track, 0, tone(520, 0.12, 24, SOFT, slide=0.4))
    add(track, 0, noise(0.06, 60, 0.4, 140), 0.8)
    save("sfx/spit", track, 0.35)


def tease():
    """A cheeky giggle."""
    track = silence(0.75)
    for index, freq in enumerate((620, 560, 640, 540, 480)):
        add(track, index * 0.105, tone(freq, 0.095, 16, ((1, 1.0), (2, 0.6), (3, 0.35)), attack=0.01, slide=0.8))
    save("sfx/tease", track, 0.4)


def vanish():
    track = silence(0.6)
    for index in range(6):
        add(track, index * 0.05, tone(1400 - index * 170, 0.2, 14, WOOD), 0.6)
    add(track, 0, noise(0.3, 12, 0.5, 150, attack=0.05), 0.6)
    save("sfx/vanish", track, 0.4)


def run_away():
    track = silence(0.5)
    add(track, 0, tone(300, 0.3, 7, SOFT, slide=2.6))
    for index in range(4):
        add(track, 0.12 + index * 0.07, tone(480 + index % 2 * 90, 0.05, 50, WOOD), 0.6)
    save("sfx/run_away", track, 0.45)


def shield():
    """The shield breaks."""
    track = silence(0.6)
    for index, freq in enumerate((1567.98, 1174.66, 932.33)):
        add(track, index * 0.03, tone(freq, 0.4, 11, ((1, 1.0), (2.76, 0.4), (5.4, 0.2))))
    add(track, 0, noise(0.15, 30, 0.2, 160), 0.7)
    save("sfx/shield", track, 0.5)


SOUNDS = {f.__name__: f for f in (jump, land, step, death, respawn, victory, collect, lantern, bounce, stomp, crumble, stir,
                                 ambush, burst, click, trick, eat, gift, reveal, spring, shift, rustle, slam, spit, tease,
                                 vanish, run_away, shield)}

if __name__ == "__main__":
    for chosen in sys.argv[1:] or SOUNDS:
        SOUNDS[chosen]()
