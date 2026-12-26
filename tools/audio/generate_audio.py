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


def power_up():
    """Rising steps that land on a bright chord."""
    track = silence(1.1)
    for index, freq in enumerate((392.0, 523.25, 659.26, 783.99, 1046.5)):
        add(track, index * 0.065, tone(freq, 0.22, 12, WOOD), 0.8)
    for freq in (1046.5, 1318.51, 1567.98):
        add(track, 0.36, tone(freq, 0.6, 6, WOOD), 0.5)
    save("sfx/power_up", echo(track, 0.13, 0.3, 0.3), 0.55)


def spark():
    track = silence(0.25)
    add(track, 0, tone(780, 0.16, 18, SOFT, slide=2.2))
    add(track, 0, noise(0.1, 40, 0.3, 170), 0.6)
    save("sfx/spark", track, 0.32)


def thunder():
    track = silence(0.7)
    add(track, 0, tone(96, 0.5, 8, SOFT, slide=0.5), 1.5)
    add(track, 0, noise(0.45, 10, 0.55, 180), 1.3)
    add(track, 0.02, tone(1800, 0.14, 26, SOFT, slide=0.4), 0.4)
    save("sfx/thunder", track, 0.6)


def rush():
    """The star rush begins."""
    track = silence(1.4)
    for index in range(14):
        add(track, index * 0.045, tone(523.25 * 2 ** (index * 2 / 12), 0.25, 13, WOOD), 0.6)
    add(track, 0.62, noise(0.5, 7, 0.4, 190, attack=0.05), 0.8)
    for freq in (1046.5, 1318.51, 1567.98, 2093.0):
        add(track, 0.62, tone(freq, 0.7, 5, WOOD), 0.45)
    save("sfx/rush", echo(track, 0.1, 0.35, 0.35), 0.6)


def swirl():
    track = silence(0.7)
    for index in range(8):
        add(track, index * 0.06, tone(420 + 160 * (index % 3) + index * 24, 0.2, 14, SOFT, slide=1.3), 0.5)
    add(track, 0, noise(0.6, 6, 0.75, 200, attack=0.15), 1.2)
    save("sfx/swirl", track, 0.35)


def glide(points, partials=SOFT, wobble=0.0, rate=6.0):
    """A sung or whistled line through (time, pitch, loudness) points."""
    out, phase = [], 0.0
    for i in range(int(points[-1][0] * RATE)):
        t = i / RATE
        k = next(n for n in range(len(points) - 1) if t < points[n + 1][0])
        (t0, f0, a0), (t1, f1, a1) = points[k], points[k + 1]
        share = (t - t0) / (t1 - t0)
        freq = f0 * (f1 / f0) ** share * (1 + wobble * math.sin(TAU * rate * t))
        phase += freq / RATE
        out.append((a0 + (a1 - a0) * share) * sum(a * math.sin(TAU * phase * n) for n, a in partials))
    return out


VOICE = ((1, 1.0), (2, 0.7), (3, 0.45), (4, 0.22), (5, 0.12))
REED = ((1, 1.0), (3, 0.5), (5, 0.28), (7, 0.14))


def punch():
    """A spring, a blow, and the spring again."""
    track = silence(0.8)
    add(track, 0, glide(((0, 180, 0.7), (0.06, 620, 0.8), (0.09, 640, 0))))
    add(track, 0.08, tone(92, 0.3, 14, SOFT, slide=0.5), 1.6)
    add(track, 0.08, noise(0.12, 40, 0.5, 210), 1.5)
    add(track, 0.14, glide(((0, 420, 0.5), (0.6, 300, 0)), SOFT, 0.22, 13), 0.7)
    save("sfx/punch", track, 0.62)


def inhale():
    """Aah... aaah... AAAH..."""
    track = silence(0.95)
    for index, (start, length, pitch) in enumerate(((0, 0.24, 330), (0.3, 0.24, 392), (0.6, 0.32, 494))):
        add(track, start, glide(((0, pitch, 0), (0.05, pitch * 1.08, 0.7), (length, pitch * 1.22, 0)), VOICE, 0.02, 9), 0.6 + index * 0.2)
        add(track, start, noise(length, 4, 0.45, 220 + index, attack=0.1), 0.5)
    save("sfx/inhale", track, 0.4)


def sneeze():
    track = silence(0.75)
    add(track, 0, noise(0.09, 25, 0.1, 230), 1.0)
    add(track, 0.06, glide(((0, 520, 0.9), (0.08, 640, 1.0), (0.45, 210, 0)), VOICE, 0.03, 22), 0.7)
    add(track, 0.06, noise(0.5, 7, 0.4, 231, attack=0.01), 2.2)
    save("sfx/sneeze", track, 0.6)


def slip():
    """A slide whistle, up and down."""
    track = silence(0.75)
    add(track, 0, glide(((0, 520, 0.6), (0.2, 1500, 1.0), (0.62, 420, 0.4), (0.7, 400, 0)), ((1, 1.0), (2, 0.12)), 0.012, 11))
    add(track, 0, noise(0.1, 30, 0.6, 240), 0.6)
    save("sfx/slip", track, 0.42)


def yawn():
    """A giant wakes up."""
    track = silence(1.1)
    add(track, 0, glide(((0, 92, 0), (0.25, 150, 0.9), (0.55, 138, 1.0), (1.05, 70, 0)), VOICE, 0.025, 6))
    add(track, 0, noise(0.9, 3, 0.86, 250, attack=0.25), 1.6)
    add(track, 0, noise(0.3, 12, 0.7, 251), 0.9)
    save("sfx/yawn", echo(track, 0.12, 0.25, 0.25), 0.55)


def snore():
    track = silence(1.2)
    for index in range(16):  # A low rattle
        add(track, index * 0.034, noise(0.05, 60, 0.8, 260 + index), 0.5 + index * 0.05)
    add(track, 0, glide(((0, 78, 0.2), (0.5, 104, 0.8), (0.56, 104, 0)), VOICE), 0.5)
    add(track, 0.62, glide(((0, 640, 0), (0.1, 700, 0.4), (0.5, 420, 0)), ((1, 1.0),), 0.01, 7), 0.5)
    save("sfx/snore", track, 0.45)


def giant_step():
    track = silence(0.4)
    add(track, 0, tone(62, 0.35, 12, SOFT, slide=0.6), 1.5)
    add(track, 0, noise(0.16, 28, 0.86, 280), 1.6)
    save("sfx/giant_step", track, 0.5)


def grumble():
    track = silence(0.8)
    for index in range(5):
        add(track, index * 0.12, noise(0.24, 14, 0.93, 290 + index, attack=0.02), 2.4 - 0.3 * index)
    add(track, 0, glide(((0, 120, 0.2), (0.2, 150, 0.7), (0.7, 88, 0)), REED, 0.09, 17), 0.35)
    save("sfx/grumble", track, 0.5)


def crackle():
    track, rng = silence(0.55), random.Random(300)
    for index in range(15):
        add(track, index * 0.035, noise(0.03, 120, 0.08, 301 + index), rng.uniform(0.3, 0.5) + index * 0.05)
    add(track, 0, glide(((0, 700, 0), (0.5, 1500, 0.35), (0.54, 1500, 0)), REED, 0.05, 40), 0.35)
    save("sfx/crackle", track, 0.35)


def zap():
    track = silence(0.6)
    add(track, 0, noise(0.09, 28, 0.03, 320), 1.3)
    add(track, 0, glide(((0, 1900, 0.8), (0.12, 260, 0.6), (0.24, 90, 0)), REED, 0.14, 55), 0.7)
    add(track, 0.03, noise(0.5, 9, 0.72, 321), 2.0)
    add(track, 0.03, tone(70, 0.4, 10, SOFT, slide=0.6), 1.0)
    save("sfx/zap", track, 0.62)


def boo():
    track = silence(0.5)
    add(track, 0, noise(0.03, 90, 0.6, 330), 0.7)
    add(track, 0.01, glide(((0, 210, 0.3), (0.07, 330, 1.0), (0.42, 235, 0)), VOICE, 0.03, 8))
    save("sfx/boo", track, 0.55)


def fake_win():
    """The fanfare begins, and somebody scratches the record."""
    track = silence(1.95)
    for index, freq in enumerate((587.33, 698.46, 880.0, 1174.66)):
        add(track, index * 0.09, tone(freq, 0.75, 4.5, WOOD))
    for freq in (293.66, 440.0, 739.99):
        add(track, 0.36, tone(freq, 0.68, 3.0, SOFT), 0.5)
    for i in range(int(1.03 * RATE), len(track)):
        track[i] = 0.0
    add(track, 1.02, glide(((0, 900, 0.9), (0.09, 240, 0.8), (0.17, 1100, 0.7), (0.27, 160, 0)), REED, 0.1, 60), 0.5)
    add(track, 1.02, noise(0.26, 9, 0.25, 340), 1.0)
    for index, freq in enumerate((311.13, 293.66, 277.18, 261.63)):  # Wah, wah, wah, waaah
        length = 0.32 if index == 3 else 0.13
        add(track, 1.32 + index * 0.1, glide(((0, freq, 0), (0.02, freq * 1.03, 0.8), (length, freq * 0.94, 0)), REED, 0.03, 8), 0.6)
    save("sfx/fake_win", track, 0.55)


def whirl():
    """The picture turns over."""
    track = silence(0.7)
    add(track, 0, noise(0.6, 5, 0.6, 350, attack=0.18), 1.6)
    add(track, 0, glide(((0, 260, 0.2), (0.3, 760, 0.8), (0.65, 330, 0)), SOFT, 0.05, 9), 0.6)
    save("sfx/whirl", track, 0.42)


def lights_out():
    track = silence(0.75)
    add(track, 0, noise(0.02, 160, 0.3, 360), 1.6)
    add(track, 0, tone(1300, 0.04, 90))
    add(track, 0.08, glide(((0, 240, 0.7), (0.6, 52, 0)), SOFT, 0.01, 5), 0.9)
    save("sfx/lights_out", track, 0.45)


def shrink():
    track = silence(0.6)
    for index in range(6):
        add(track, index * 0.075, glide(((0, 420 * 1.22 ** index, 0.8), (0.07, 520 * 1.22 ** index, 0)), WOOD))
    save("sfx/shrink", track, 0.4)


def grow():
    track = silence(0.75)
    for index in range(6):
        pitch = 420 * 0.8 ** index
        add(track, index * 0.09, glide(((0, pitch, 0.9), (0.1, pitch * 1.25, 0.6), (0.14, pitch * 1.3, 0)), VOICE), 0.8 + index * 0.1)
    save("sfx/grow", track, 0.45)


def clatter():
    """The score falls down and bounces."""
    track = silence(1.4)
    add(track, 0, glide(((0, 900, 0.5), (0.5, 320, 0.4), (0.53, 320, 0)), ((1, 1.0), (2, 0.15)), 0.01, 10), 0.7)
    for index, start in enumerate((0.58, 0.83, 0.99, 1.09, 1.16)):
        for freq in (980, 1530, 2310):
            add(track, start, tone(freq * (1 + 0.04 * index), 0.2, 26, ((1, 1.0), (2.76, 0.4))), 0.6 * 0.72 ** index)
        add(track, start, noise(0.05, 70, 0.5, 370 + index), 1.2 * 0.72 ** index)
    save("sfx/clatter", track, 0.45)


def roll_in():
    """A small wheel arrives, very pleased with itself."""
    track = silence(0.6)
    for index in range(5):
        add(track, index * 0.09, tone(620 * 1.09 ** index, 0.1, 26, WOOD), 0.6)
    add(track, 0, noise(0.5, 7, 0.85, 400, attack=0.1), 1.0)
    save("sfx/roll_in", track, 0.38)


def puff_up():
    """It grows, with a creak and a growl."""
    track = silence(0.55)
    add(track, 0, glide(((0, 95, 0.4), (0.2, 210, 1.0), (0.45, 160, 0)), REED, 0.08, 32))
    add(track, 0.05, tone(1240, 0.3, 14, ((1, 1.0), (2.76, 0.5), (5.4, 0.2))), 0.35)
    add(track, 0, noise(0.35, 11, 0.6, 410, attack=0.04), 1.0)
    save("sfx/puff_up", track, 0.5)


def load():
    track = silence(0.22)
    for index in range(4):
        add(track, index * 0.035, tone(310 + index * 60, 0.07, 45, ((1, 1.0), (2.76, 0.5))), 0.8)
    save("sfx/load", track, 0.35)


def launch():
    """A spring lets go, and somebody flies far."""
    track = silence(1.0)
    add(track, 0, noise(0.12, 32, 0.4, 420), 1.6)
    add(track, 0, glide(((0, 130, 1.0), (0.12, 420, 0.8), (0.3, 300, 0)), REED, 0.12, 38), 0.8)
    add(track, 0.05, glide(((0, 420, 0), (0.06, 520, 0.8), (0.6, 1650, 0.45), (0.85, 1900, 0)), SOFT, 0.015, 9), 0.6)
    save("sfx/launch", track, 0.5)


def bounty_show():
    track = silence(0.6)
    add(track, 0, noise(0.1, 40, 0.7, 430), 1.2)
    for index, freq in enumerate((880, 1108.7, 1318.5)):
        add(track, 0.06 + index * 0.06, tone(freq, 0.4, 9, WOOD), 0.7)
    save("sfx/bounty_show", track, 0.42)


def bounty():
    """Coins rain into a chest."""
    track = silence(1.5)
    for index, freq in enumerate((523.25, 659.25, 783.99, 1046.5, 1318.5)):
        add(track, index * 0.07, tone(freq, 0.8, 5, ((1, 1.0), (2, 0.35), (3, 0.12))), 0.7)
    for index in range(14):
        add(track, 0.3 + index * 0.055, tone(2100 + (index * 7 % 5) * 260, 0.16, 28, ((1, 1.0), (2.76, 0.4))), 0.28)
    save("sfx/bounty", echo(track, 0.11, 0.25, 0.3), 0.5)


def chant():
    track = silence(0.7)
    for index in range(9):
        add(track, index * 0.06, tone(700 * 1.12246 ** (index * 2 % 7 + index // 3), 0.2, 16, WOOD), 0.4 + index * 0.05)
    add(track, 0, glide(((0, 200, 0), (0.3, 260, 0.4), (0.6, 420, 0)), VOICE, 0.04, 9), 0.6)
    save("sfx/chant", track, 0.38)


def swap():
    """Two places change their owners."""
    track = silence(0.6)
    add(track, 0, glide(((0, 1500, 0.8), (0.18, 300, 0.7), (0.24, 300, 0)), SOFT, 0.02, 20), 0.8)
    add(track, 0.1, glide(((0, 300, 0), (0.03, 300, 0.7), (0.24, 1500, 0.8), (0.32, 1600, 0)), SOFT, 0.02, 20), 0.8)
    add(track, 0.1, noise(0.3, 14, 0.5, 440, attack=0.02), 1.3)
    save("sfx/swap", track, 0.48)


def poof():
    track = silence(0.35)
    add(track, 0, noise(0.3, 13, 0.72, 450, attack=0.015), 1.8)
    save("sfx/poof", track, 0.32)


def alarm():
    """Two bells and a very bad mood."""
    track = silence(0.62)
    for index in range(12):
        add(track, index * 0.045, tone((1760, 2093)[index % 2], 0.12, 24, ((1, 1.0), (2.4, 0.5), (3.9, 0.25))), 0.8)
    save("sfx/alarm", track, 0.42)


def rewind():
    """Time runs backwards, faster and faster."""
    track = silence(1.1)
    at = 0.0
    for index in range(16):
        add(track, at, tone(1500 - index * 55, 0.04, 80, WOOD), 0.6)
        at += 0.095 * 0.93 ** index
    add(track, 0, glide(((0, 900, 0), (0.2, 850, 0.6), (0.9, 110, 0.8), (1.05, 90, 0)), REED, 0.05, 24), 0.5)
    save("sfx/rewind", track, 0.48)


def rift():
    """The ground opens. The rest is falling."""
    track = silence(1.7)
    add(track, 0, noise(1.4, 2.4, 0.9, 460, attack=0.12), 4.0)
    add(track, 0, tone(62, 1.5, 2.2, ((1, 1.0), (2, 0.4), (3, 0.2)), slide=0.55), 1.0)
    add(track, 0.08, glide(((0, 1250, 0), (0.08, 1200, 0.7), (1.3, 120, 0.5), (1.5, 100, 0)), SOFT, 0.05, 11), 0.6)
    save("sfx/rift", echo(track, 0.17, 0.35, 0.35), 0.6)


def escape():
    """Out again, against all odds."""
    track = silence(1.8)
    for start, chord in ((0, (392.0, 493.88, 587.33)), (0.16, (440.0, 554.37, 659.25)), (0.32, (493.88, 622.25, 739.99, 987.77))):
        for freq in chord:
            add(track, start, tone(freq, 1.2 if start > 0.3 else 0.16, 3.2 if start > 0.3 else 8, ((1, 1.0), (2, 0.4), (3, 0.2), (4, 0.08))), 0.55)
    add(track, 0.32, noise(0.9, 5, 0.12, 470), 0.5)
    save("sfx/escape", track, 0.55)


def doom():
    """Something very large has woken up."""
    track = silence(1.9)
    add(track, 0, glide(((0, 48, 0), (0.25, 70, 1.0), (0.9, 105, 0.9), (1.7, 42, 0)), REED, 0.09, 17))
    add(track, 0, glide(((0, 72, 0), (0.3, 108, 0.7), (0.9, 150, 0.6), (1.6, 60, 0)), REED, 0.11, 23), 0.6)
    add(track, 0, noise(1.6, 2, 0.85, 480, attack=0.3), 2.4)
    save("sfx/doom", track, 0.62)


def boil():
    track = silence(1.0)
    rng = random.Random(490)
    for index in range(16):
        pitch = rng.uniform(110, 330)
        add(track, index * 0.055, tone(pitch, 0.1, 26, slide=1.9), 0.4 + index * 0.03)
    save("sfx/boil", track, 0.4)


def surge():
    track = silence(1.2)
    add(track, 0, noise(1.1, 3, 0.8, 500, attack=0.2), 3.0)
    add(track, 0, glide(((0, 60, 0), (0.3, 130, 0.8), (1.0, 60, 0)), SOFT, 0.06, 8), 0.8)
    save("sfx/surge", track, 0.45)


def boss_snort():
    track = silence(0.65)
    for start in (0, 0.27):
        add(track, start, glide(((0, 90, 0.4), (0.08, 150, 1.0), (0.22, 75, 0)), REED, 0.14, 40), 0.8)
        add(track, start, noise(0.2, 13, 0.5, 510 + int(start * 10), attack=0.03), 1.3)
    save("sfx/boss_snort", track, 0.55)


def boss_crash():
    track = silence(0.95)
    add(track, 0, tone(78, 0.5, 7, ((1, 1.0), (2, 0.5)), slide=0.5), 1.4)
    add(track, 0, noise(0.4, 9, 0.6, 520), 2.0)
    for index in range(6):
        add(track, 0.25 + index * 0.09, tone((1568, 1760, 1976)[index % 3], 0.2, 16, WOOD), 0.35)
    save("sfx/boss_crash", track, 0.6)


def boss_hurt():
    """His crown rings, and so do his ears."""
    track = silence(0.9)
    add(track, 0, noise(0.08, 45, 0.5, 530), 1.8)
    add(track, 0, tone(980, 0.7, 6, ((1, 1.0), (2.76, 0.6), (5.4, 0.25))), 0.6)
    add(track, 0.04, glide(((0, 330, 0), (0.04, 380, 1.0), (0.3, 170, 0.8), (0.5, 120, 0)), VOICE, 0.07, 18), 0.9)
    save("sfx/boss_hurt", track, 0.58)


def boss_down():
    """He goes off like a balloon."""
    track = silence(1.9)
    add(track, 0, noise(0.1, 40, 0.4, 540), 2.0)
    add(track, 0.05, glide(((0, 520, 0.8), (0.5, 760, 0.8), (1.0, 340, 0.8), (1.4, 610, 0.6), (1.75, 120, 0)), REED, 0.13, 26), 0.8)
    add(track, 0.05, noise(1.6, 2, 0.35, 550, attack=0.05), 0.9)
    save("sfx/boss_down", track, 0.55)


def splash():
    """Somebody dives in. The low part is the water closing again."""
    track = silence(1.1)
    add(track, 0, noise(0.5, 9, 0.35, 600), 1.6)
    add(track, 0.05, noise(0.9, 5, 0.75, 601, attack=0.04), 2.2)
    rng = random.Random(602)
    for index in range(14):
        add(track, 0.12 + index * 0.045, tone(rng.uniform(420, 1100), 0.07, 45, slide=1.7), 0.35)
    save("sfx/splash", track, 0.5)


def leave_water():
    track = silence(0.9)
    add(track, 0, noise(0.4, 9, 0.45, 610, attack=0.03), 1.4)
    rng = random.Random(611)
    for index in range(12):
        add(track, 0.1 + index * 0.05, tone(rng.uniform(700, 1700), 0.05, 60, slide=1.5), 0.34 * 0.93 ** index)
    save("sfx/leave_water", track, 0.36)


def stroke():
    """One pull with both arms."""
    track = silence(0.42)
    add(track, 0, noise(0.4, 9, 0.82, 620, attack=0.07), 2.4)
    add(track, 0.08, tone(240, 0.12, 24, slide=1.8), 0.25)
    save("sfx/stroke", track, 0.22)


def bubble():
    track = silence(0.5)
    rng = random.Random(630)
    for index in range(6):
        add(track, index * 0.06, tone(rng.uniform(320, 760), 0.08, 38, slide=1.8), 0.5)
    save("sfx/bubble", track, 0.2)


def hunt():
    """Two low notes, closer and closer together."""
    track = silence(1.5)
    at = 0.0
    for index in range(7):
        add(track, at, tone(82.4 if index % 2 == 0 else 87.3, 0.3, 7, ((1, 1.0), (2, 0.7), (3, 0.4), (4, 0.25), (5, 0.12)), attack=0.02), 0.7 + index * 0.05)
        at += 0.32 * 0.84 ** index
    save("sfx/hunt", track, 0.62)


def bite():
    track = silence(0.4)
    add(track, 0, noise(0.1, 30, 0.6, 650, attack=0.02), 1.6)
    for start in (0.07, 0.1):
        add(track, start, noise(0.05, 80, 0.15, 651), 1.2)
        add(track, start, tone(190, 0.1, 40, WOOD, slide=0.6), 0.9)
    save("sfx/bite", track, 0.5)


def snap():
    """Two heavy shells."""
    track = silence(0.5)
    add(track, 0, noise(0.05, 70, 0.3, 660), 1.4)
    add(track, 0, tone(130, 0.3, 14, WOOD, slide=0.7), 1.3)
    add(track, 0.03, tone(410, 0.16, 26, WOOD), 0.5)
    save("sfx/snap", track, 0.5)


def creak():
    """Old wood under too much weight."""
    track = silence(0.75)
    rng = random.Random(670)
    at = 0.0
    for index in range(26):
        add(track, at, tone(rng.uniform(260, 330) + index * 7, 0.03, 110, WOOD), 0.5 + index * 0.015)
        at += 0.036 * 0.975 ** index
    save("sfx/creak", track, 0.45)


def timber():
    """The trunk breaks, and the crown rushes through the air."""
    track = silence(1.0)
    for start in (0, 0.05, 0.12):
        add(track, start, noise(0.07, 50, 0.2, 680 + int(start * 100)), 1.5)
        add(track, start, tone(160, 0.14, 26, WOOD, slide=0.6), 0.9)
    add(track, 0.1, noise(0.85, 1.4, 0.6, 685, attack=0.5), 1.7)
    save("sfx/timber", track, 0.5)


def swoosh():
    track = silence(0.5)
    add(track, 0, noise(0.48, 5, 0.72, 690, attack=0.16), 2.2)
    save("sfx/swoosh", track, 0.2)


def portal():
    """Two bells, and air that is pulled through a hole."""
    track = silence(0.8)
    add(track, 0, tone(300, 0.45, 6, SOFT, slide=3.2), 0.6)
    add(track, 0.05, noise(0.4, 6, 0.6, 700, attack=0.2), 0.9)
    for index, freq in enumerate((659.25, 987.77)):
        add(track, 0.3 + index * 0.12, tone(freq, 0.4, 9, WOOD), 0.8)
    save("sfx/portal", echo(track, 0.1, 0.35, 0.35), 0.45)


def belt_turn():
    track = silence(0.55)
    for index in range(5):
        add(track, index * 0.055, tone(210 - index * 14, 0.07, 60, WOOD), 0.9)
        add(track, index * 0.055, noise(0.03, 110, 0.3, 710 + index), 0.6)
    add(track, 0.26, tone(120, 0.26, 12, SOFT, slide=1.5))
    save("sfx/belt_turn", track, 0.4)


def echo_wake():
    """A small phrase, and the same phrase from somewhere else."""
    track = silence(1.3)
    for start, gain, pitch in ((0, 0.9, 1.0), (0.45, 0.6, 0.5), (0.8, 0.35, 0.5)):
        for index, freq in enumerate((622.25, 739.99, 587.33)):
            add(track, start + index * 0.09, tone(freq * pitch, 0.35, 9, SOFT), gain)
    save("sfx/echo_wake", echo(track, 0.14, 0.5, 0.45), 0.42)


def inflate():
    track = silence(0.6)
    add(track, 0, noise(0.5, 3, 0.35, 720, attack=0.1), 0.8)
    add(track, 0.05, tone(240, 0.5, 4, SOFT, slide=2.1), 0.7)
    save("sfx/inflate", track, 0.3)


def pop():
    track = silence(0.35)
    add(track, 0, noise(0.05, 90, 0.15, 725), 2.0)
    add(track, 0, tone(520, 0.1, 40, SOFT, slide=0.4), 1.2)
    add(track, 0.04, noise(0.28, 9, 0.5, 726, attack=0.02), 0.5)
    save("sfx/pop", track, 0.5)


def gulp():
    track = silence(0.75)
    for index, freq in enumerate((170, 130, 100)):
        add(track, index * 0.17, tone(freq, 0.18, 14, SOFT, attack=0.02, slide=1.7))
    add(track, 0, noise(0.7, 4, 0.9, 730, attack=0.1), 1.5)
    save("sfx/gulp", track, 0.42)


def fuse():
    track = silence(0.9)
    rng = random.Random(740)
    add(track, 0, noise(0.88, 1.2, 0.12, 741, attack=0.03), 0.5)
    for _ in range(34):
        add(track, rng.uniform(0, 0.84), noise(0.012, 200, 0.05, rng.randrange(9999)), rng.uniform(0.5, 1.4))
    save("sfx/fuse", track, 0.26)


def explosion():
    track = silence(1.3)
    add(track, 0, noise(0.06, 60, 0.1, 750), 1.6)
    add(track, 0, noise(1.2, 4.5, 0.93, 751), 5.0)
    add(track, 0, tone(92, 0.8, 6, SOFT, slide=0.4), 1.6)
    add(track, 0.12, noise(0.9, 6, 0.6, 752, attack=0.05), 0.5)
    save("sfx/explosion", track, 0.72)


def party():
    track = silence(1.2)
    add(track, 0, noise(0.05, 80, 0.2, 760), 1.0)
    for index, freq in enumerate((523.25, 659.25, 783.99, 1046.5)):
        add(track, 0.04 + index * 0.07, tone(freq, 0.6, 6, WOOD))
    for index in range(2):
        add(track, 0.4 + index * 0.16, tone(392 * (1 + index * 0.33), 0.2, 6, ((1, 1.0), (2, 0.7), (3, 0.5), (5, 0.25)), attack=0.02), 0.4)
    save("sfx/party", echo(track, 0.1, 0.3, 0.3), 0.5)


def whistle():
    track = silence(0.95)
    add(track, 0, tone(1900, 0.9, 0.6, ((1, 1.0), (2, 0.06)), attack=0.12, slide=0.42))
    save("sfx/whistle", track, 0.2)


def piano_crash():
    """All the keys at once, and then the strings."""
    track = silence(1.7)
    piano = ((1, 1.0), (2, 0.5), (3, 0.28), (4, 0.16), (6, 0.08))
    add(track, 0, noise(0.12, 30, 0.6, 770), 2.4)
    for index, freq in enumerate((65.41, 98.0, 138.59, 155.56, 233.08, 277.18, 369.99, 466.16)):
        add(track, 0.004 * index, tone(freq, 1.4, 3.2 + index * 0.5, piano), 0.5)
    for index, freq in enumerate((622.25, 554.37, 415.3)):
        add(track, 0.45 + index * 0.13, tone(freq, 0.5, 9, piano), 0.3)
    save("sfx/piano_crash", echo(track, 0.07, 0.3, 0.25), 0.62)


def gaze():
    """Stone grinds on stone, then a low chord."""
    track = silence(1.1)
    add(track, 0, noise(0.7, 3, 0.88, 780, attack=0.1), 3.0)
    for freq in (110.0, 116.54, 164.81):
        add(track, 0.35, tone(freq, 0.7, 4, ((1, 1.0), (2, 0.5), (3, 0.3)), attack=0.05), 0.6)
    save("sfx/gaze", track, 0.45)


def caught():
    track = silence(0.8)
    for freq in (466.16, 493.88, 698.46):
        add(track, 0, tone(freq, 0.7, 5, ((1, 1.0), (2, 0.6), (3, 0.4), (4, 0.2)), attack=0.003), 0.7)
    save("sfx/caught", echo(track, 0.09, 0.3, 0.3), 0.5)


def ghost():
    track = silence(1.2)
    phase = 0.0
    for i in range(len(track)):
        t = i / RATE
        phase += (430 + 160 * math.sin(math.pi * t / 1.2) + 14 * math.sin(TAU * 6 * t)) / RATE
        track[i] = math.sin(TAU * phase) * math.sin(math.pi * t / 1.2) ** 1.5
    save("sfx/ghost", echo(track, 0.13, 0.45, 0.4), 0.28)


def twinkle():
    track = silence(1.0)
    for index, freq in enumerate((1046.5, 1318.5, 1568.0, 2093.0, 2637.0)):
        add(track, index * 0.07, tone(freq, 0.6, 7, WOOD), 0.8 - index * 0.1)
    save("sfx/twinkle", echo(track, 0.12, 0.4, 0.4), 0.32)


def hoot():
    track = silence(1.0)
    for start, length, freq in ((0, 0.24, 330), (0.34, 0.55, 294)):
        add(track, start, tone(freq, length, 2.5, ((1, 1.0), (2, 0.15), (3, 0.05)), attack=0.06, slide=0.9))
        add(track, start, noise(length, 5, 0.8, 790, attack=0.05), 0.4)
    save("sfx/hoot", echo(track, 0.16, 0.4, 0.35), 0.5)


def clank():
    track = silence(1.0)
    metal = ((1, 1.0), (2.76, 0.7), (5.4, 0.45), (8.93, 0.25))
    add(track, 0, tone(196, 0.9, 5, metal), 1.0)
    add(track, 0, noise(0.08, 45, 0.7, 795), 2.6)
    add(track, 0.13, tone(247, 0.5, 9, metal), 0.35)
    save("sfx/clank", track, 0.58)


def quake():
    """Far below, something turns over."""
    track = silence(1.8)
    add(track, 0, noise(1.75, 1.6, 0.975, 800, attack=0.35), 9.0)
    rng = random.Random(801)
    for _ in range(12):
        add(track, rng.uniform(0.1, 1.3), tone(rng.uniform(60, 95), 0.2, 16, SOFT), rng.uniform(0.3, 0.8))
    save("sfx/quake", track, 0.5)


def risen():
    """Fire, wings, and a chord that opens."""
    track = silence(1.6)
    add(track, 0, noise(0.7, 4, 0.7, 810, attack=0.25), 1.6)
    for index in range(4):
        add(track, 0.1 + index * 0.13, noise(0.12, 25, 0.8, 811 + index, attack=0.03), 1.4)
    for index, freq in enumerate((392.0, 493.88, 587.33, 783.99, 1174.66)):
        add(track, 0.3 + index * 0.06, tone(freq, 1.2, 3.5, WOOD), 0.8)
    save("sfx/risen", echo(track, 0.12, 0.35, 0.35), 0.55)


SOUNDS = {f.__name__: f for f in (jump, land, step, death, respawn, victory, collect, lantern, bounce, stomp, crumble, stir,
                                 ambush, burst, click, trick, eat, gift, reveal, spring, shift, rustle, slam, spit, tease,
                                 vanish, run_away, shield, power_up, spark, thunder, rush, swirl, punch, inhale, sneeze, slip, yawn, snore, giant_step, grumble, crackle, zap, boo,
                                 fake_win, whirl, lights_out, shrink, grow, clatter,
                                 roll_in, puff_up, load, launch, bounty_show, bounty, chant, swap, poof, alarm, rewind, rift, escape, doom, boil,
                                 surge, boss_snort, boss_crash, boss_hurt, boss_down,
                                 splash, leave_water, stroke, bubble, hunt, bite, snap, creak, timber, swoosh,
                                 portal, belt_turn, echo_wake, inflate, pop, gulp, fuse, explosion, party, whistle, piano_crash, gaze, caught, ghost, twinkle, hoot, clank, quake, risen)}

if __name__ == "__main__":
    for chosen in sys.argv[1:] or SOUNDS:
        SOUNDS[chosen]()
