"""Designs the sounds of the redesign: steps on every kind of ground, the weight of the body, the lantern, the
rewards, and the air of every world. Made from the recorded instruments that also play the music, and from shaped
noise, so everything is original and nothing is licensed. generate_audio.py still makes the sounds of single traps.

Usage: .toolchain/python/Scripts/python tools/audio/design_sounds.py [name ...]     Needs ffmpeg and tools/setup_music.ps1.
The output is the same on every run. Somebody has to listen before a change is kept.
"""
import subprocess
import sys
import tempfile
import zlib
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

import orchestra
from orchestra import RATE, Part

ROOT = Path(__file__).resolve().parents[2] / "assets" / "audio"
TEMPO = 120  # Two beats a second, so a beat is half a second.


def seed_of(name):
    return np.random.default_rng(zlib.crc32(name.encode()))


def shot(sound, notes, seconds, rng):
    """Recorded notes that are not a loop. notes: (start in seconds, length, pitch, velocity)."""
    part = Part(sound, "calm", 0.0)
    for start, length, pitch, velocity in notes:
        part.add(start * 2, length * 2, pitch, velocity)
    with tempfile.TemporaryDirectory() as folder:
        score, raw = Path(folder) / "part.mid", Path(folder) / "part.raw"
        score.write_bytes(orchestra._midi(part, TEMPO, rng))
        player = next(orchestra.HOME.glob("fluidsynth/*/bin/fluidsynth.exe"))
        subprocess.run([str(player), "-ni", "-q", "-R", "0", "-C", "0", "-g", "0.5", "-r", str(RATE), "-O", "float", "-T", "raw", "-F", str(raw), str(orchestra.FONT), str(score)],
                       check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        data = np.fromfile(raw, "<f4").reshape(-1, 2).T.astype(np.float64)
    begin = int((orchestra.PREROLL - orchestra.EARLY.get(sound, 0)) * RATE)
    out = np.zeros((2, int(seconds * RATE)))
    piece = data[:, begin:begin + out.shape[1]]
    out[:, :piece.shape[1]] = piece
    return out


def noise(seconds, curve, rng, wide=0.5):
    """Noise with the given loudness for each pitch, as {hertz: decibels}. It is a loop: its end leads into its start."""
    size = int(seconds * RATE)
    response = orchestra._curve(size, curve)
    both = [np.fft.irfft(np.fft.rfft(rng.normal(size=size)) * response, size) for _ in range(2)]
    middle = (both[0] + both[1]) * 0.5
    out = np.stack([middle + (both[0] - middle) * wide, middle + (both[1] - middle) * wide])
    return out / (np.sqrt(np.mean(out ** 2)) + 1e-12)


def swell(size, attack, decay, hold=0.0):
    """Rises in `attack` seconds, holds, and dies away with the time constant `decay`."""
    t = np.arange(size) / RATE
    return np.clip(t / max(attack, 1e-4), 0, 1) * np.exp(-np.maximum(t - attack - hold, 0) / decay)


def ring(freq, seconds, decay, slide=1.0):
    """A body that rings when struck, such as wood or a drop of water."""
    size = int(seconds * RATE)
    t = np.arange(size) / RATE
    phase = np.cumsum(freq * slide ** (t / seconds)) / RATE
    return np.tile(np.sin(2 * np.pi * phase) * np.exp(-t / decay), (2, 1))


def put(track, sound, at, gain=1.0, pan=0.0, wrap=False):
    """Adds a sound to a track at a time in seconds. With wrap, what passes the end continues at the start."""
    begin, size = int(at * RATE), track.shape[1]
    sides = np.array([[np.cos((pan + 1) * np.pi / 4)], [np.sin((pan + 1) * np.pi / 4)]]) * 1.414 * gain
    piece = sound * sides
    if wrap:
        index = (begin + np.arange(piece.shape[1])) % size
        np.add.at(track, (slice(None), index), piece)
    else:
        piece = piece[:, :max(size - begin, 0)]
        track[:, begin:begin + piece.shape[1]] += piece
    return track


def room(sound, seconds, share, wrap=False):
    """Puts a sound into a hall. With wrap the echo of the end is heard at the start, for loops."""
    size = sound.shape[1]
    total = size if wrap else size + int(seconds * 1.2 * RATE)
    hall = orchestra.make_hall(seconds, min(total, int(seconds * 1.5 * RATE)))
    wet = np.fft.irfft(np.fft.rfft(sound, total) * np.fft.rfft(hall, total), total)
    out = np.zeros((2, total))
    out[:, :size] = sound
    return out + wet * share


def finish(sound, level, tail=0.03, longest=None):
    """Trims silence, closes the end softly, and brings the loudest third of a second to `level` decibels."""
    loud = np.max(np.abs(sound), axis=0)
    heard = np.nonzero(loud > loud.max() * 0.0015)[0]
    sound = sound[:, :heard[-1] + int(tail * RATE)] if len(heard) else sound
    if longest is not None:
        sound = sound[:, :int(longest * RATE)]
    fade = min(int(tail * RATE), sound.shape[1])
    sound[:, -fade:] *= np.linspace(1, 0, fade)
    window = min(int(0.3 * RATE), sound.shape[1])
    total = np.concatenate([[0.0], np.cumsum(np.mean(sound ** 2, axis=0))])
    power = (total[window:] - total[:-window]).max() / window
    sound = sound * 10 ** (level / 20) / (np.sqrt(power) + 1e-12)
    peak = np.abs(sound).max()
    return sound * min(1.0, 0.89 / peak)


def write(folder, name, sound, quality=4):
    path = ROOT / folder / f"{name}.ogg"
    path.parent.mkdir(parents=True, exist_ok=True)
    data = np.clip(np.round(sound.T * 32767), -32768, 32767).astype("<i2").tobytes()
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(RATE), "-ac", "2", "-i", "-", "-c:a", "libvorbis", "-q:a", str(quality),
                    "-fflags", "+bitexact", "-flags:a", "+bitexact", str(path)], input=data, check=True)
    return f"{folder}/{name}: {sound.shape[1] / RATE:.2f} s, peak {np.abs(sound).max():.2f}"


# --- The body. ---

def step(kind, number):
    rng = seed_of(f"step {kind} {number}")
    size = int(0.22 * RATE)
    out = np.zeros((2, size))
    weight = rng.uniform(0.85, 1.15)
    if kind == "soft":  # Earth and grass: a dull tread, and blades that give way.
        put(out, noise(0.09, {40: -30, 90: 0, 220: -4, 500: -22, 3000: -60}, rng, 0.1) * swell(int(0.09 * RATE), 0.004, 0.022), 0.0, weight)
        put(out, noise(0.14, {400: -50, 2200: -6, 5000: 0, 9000: -8, 16000: -30}, rng) * swell(int(0.14 * RATE), 0.012, 0.035), 0.004, 0.16 * rng.uniform(0.7, 1.3))
    elif kind == "stone":  # A hard sole on stone: a short knock, and the place answers.
        put(out, noise(0.05, {200: -30, 900: -2, 2400: 0, 6000: -10, 14000: -40}, rng, 0.1) * swell(int(0.05 * RATE), 0.001, 0.008), 0.0, weight)
        put(out, noise(0.07, {40: -24, 110: 0, 260: -12, 800: -50}, rng, 0.1) * swell(int(0.07 * RATE), 0.003, 0.016), 0.0, 0.55)
        out = room(out, 0.5, 0.1)[:, :int(0.4 * RATE)]
    elif kind == "wood":  # Planks: the board itself rings.
        for freq, decay, gain in ((rng.uniform(150, 190), 0.03, 1.0), (rng.uniform(380, 470), 0.018, 0.5), (rng.uniform(820, 980), 0.01, 0.2)):
            put(out, ring(freq, 0.16, decay), 0.0, gain * weight)
        put(out, noise(0.03, {500: -20, 2500: 0, 7000: -12}, rng, 0.1) * swell(int(0.03 * RATE), 0.001, 0.005), 0.0, 0.5)
    elif kind == "sand":  # Sand and snow: grains that press together.
        grain = noise(0.16, {600: -40, 2500: -4, 5500: 0, 11000: -10}, rng)
        crush = np.repeat(rng.uniform(0.15, 1.0, grain.shape[1] // 220 + 1), 220)[:grain.shape[1]]
        put(out, grain * crush * swell(grain.shape[1], 0.015, 0.045), 0.0, weight)
        put(out, noise(0.07, {40: -24, 100: 0, 240: -10, 700: -50}, rng, 0.1) * swell(int(0.07 * RATE), 0.006, 0.02), 0.0, 0.35)
    return write("sfx", f"step_{kind}_{number}", finish(out, -25.0))


def jump(_number=0):
    # A soft push from the ground and a breath of air. Nothing clicks and nothing hisses: the owner found the
    # first version, cloth and a hard sole, neither smooth nor pleasant.
    rng = seed_of("jump")
    size = int(0.34 * RATE)
    out = np.zeros((2, size))
    # The push: a low, round thump that glides down, with a slow beginning.
    moments = np.arange(int(0.11 * RATE)) / RATE
    pitch = 70 + 95 * np.exp(-moments * 10)
    thump = np.sin(2 * np.pi * np.cumsum(pitch) / RATE) * swell(len(moments), 0.012, 0.032)
    put(out, np.stack([thump, thump]), 0.0, 1.0)
    # The air: four soft bands that open one after the other, none of them bright.
    for index, center in enumerate(np.geomspace(450, 1300, 4)):
        band = noise(0.26, {center / 3: -50, center: 0, center * 2.0: -44}, rng)
        put(out, band * swell(band.shape[1], 0.05 + index * 0.02, 0.055), 0.012 + index * 0.014, 0.42)
    return write("sfx", "jump", finish(out, -28.5))


def land(number):
    # The weight of a body: a deep knock, and the ground that takes it.
    rng = seed_of(f"land {number}")
    out = np.zeros((2, int(0.4 * RATE)))
    put(out, noise(0.16, {30: -20, 70: 0, 160: -3, 400: -24, 2000: -60}, rng, 0.1) * swell(int(0.16 * RATE), 0.004, 0.04), 0.0, 1.0)
    for freq in (rng.uniform(62, 74), rng.uniform(88, 104)):
        put(out, ring(freq, 0.2, 0.05, 0.8), 0.0, 0.7)
    put(out, noise(0.12, {500: -40, 2500: -4, 6000: 0, 12000: -14}, rng) * swell(int(0.12 * RATE), 0.008, 0.03), 0.006, 0.22)
    return write("sfx", f"land_{number}", finish(out, -21.0))


# --- The lantern and what it brings. ---

def death(_number=0):
    # The light goes out: one deep drum, low strings that sink, and air that leaves.
    rng = seed_of("death")
    out = np.zeros((2, int(2.2 * RATE)))
    put(out, shot("timpani", [(0.0, 1.6, 41, 0.92)], 2.0, rng), 0.0, 1.0)
    put(out, shot("taiko", [(0.0, 1.0, 40, 0.8)], 1.5, rng), 0.0, 0.7)
    low = shot("celli", [(0.02, 1.2, 38, 0.6), (0.02, 1.2, 37, 0.55)], 2.0, rng)
    put(out, low * swell(low.shape[1], 0.05, 0.5), 0.0, 0.55)
    breath = noise(1.0, {200: -30, 700: -4, 1600: 0, 5000: -16}, rng)
    put(out, breath * swell(breath.shape[1], 0.12, 0.3), 0.05, 0.1)
    return write("sfx", "death", finish(room(out, 2.6, 0.5), -17.0, 0.3, 1.9))


def thud(_number=0):
    # A body comes down and stays.
    rng = seed_of("thud")
    out = np.zeros((2, int(0.5 * RATE)))
    put(out, noise(0.22, {30: -16, 60: 0, 140: -2, 360: -20, 1500: -60}, rng, 0.1) * swell(int(0.22 * RATE), 0.005, 0.06), 0.0, 1.0)
    put(out, ring(58, 0.3, 0.08, 0.7), 0.0, 0.8)
    put(out, noise(0.2, {600: -40, 2400: -6, 5000: 0, 10000: -12}, rng) * swell(int(0.2 * RATE), 0.02, 0.05), 0.02, 0.18)
    return write("sfx", "thud", finish(out, -19.0))


def respawn(_number=0):
    # The light comes back: two notes of a harp that rise, and a breath of voices.
    rng = seed_of("respawn")
    out = np.zeros((2, int(1.6 * RATE)))
    put(out, shot("harp", [(0.0, 1.0, 62, 0.5), (0.11, 1.0, 69, 0.55), (0.22, 1.2, 74, 0.6)], 1.6, rng), 0.0, 1.0)
    voices = shot("voices", [(0.0, 0.9, 62, 0.4), (0.0, 0.9, 69, 0.4)], 1.5, rng)
    put(out, voices * swell(voices.shape[1], 0.25, 0.35), 0.0, 0.35)
    put(out, shot("celesta", [(0.3, 0.6, 86, 0.35)], 1.2, rng), 0.0, 0.5)
    return write("sfx", "respawn", finish(room(out, 2.2, 0.45), -22.0, 0.3, 1.8))


def lantern(_number=0):
    # A lantern takes fire: the flame catches, and a bell answers from far away.
    rng = seed_of("lantern")
    out = np.zeros((2, int(2.0 * RATE)))
    flame = noise(0.7, {120: -20, 400: -4, 1200: 0, 4000: -10, 12000: -30}, rng)
    flutter = 0.7 + 0.3 * np.sin(2 * np.pi * 23 * np.arange(flame.shape[1]) / RATE)
    put(out, flame * flutter * swell(flame.shape[1], 0.07, 0.16), 0.0, 0.5)
    put(out, shot("harp", [(0.08 + 0.07 * i, 1.4, pitch, 0.5 + 0.04 * i) for i, pitch in enumerate((50, 57, 62, 66, 69))], 2.0, rng), 0.0, 0.9)
    put(out, shot("bells", [(0.42, 1.5, 74, 0.5)], 2.0, rng), 0.0, 0.6)
    return write("sfx", "lantern", finish(room(out, 2.8, 0.5), -20.0, 0.4, 2.3))


def collect(number):
    # A mote of light: one clear note. Three of them make a rising figure when collected in a row.
    rng = seed_of(f"collect {number}")
    pitch = (81, 85, 88)[number - 1]
    out = np.zeros((2, int(0.9 * RATE)))
    put(out, shot("celesta", [(0.0, 0.5, pitch, 0.5)], 0.9, rng), 0.0, 1.0)
    put(out, shot("glockenspiel", [(0.0, 0.4, pitch + 12, 0.25)], 0.9, rng), 0.0, 0.35)
    return write("sfx", f"collect_{number}", finish(room(out, 1.1, 0.22), -22.0, 0.25, 0.8))


def power_up(_number=0):
    # Something to eat makes the light stronger: a run up the harp, and a warm chord below.
    rng = seed_of("power_up")
    out = np.zeros((2, int(1.8 * RATE)))
    scale = (57, 62, 64, 66, 69, 74, 76, 78, 81)
    put(out, shot("harp", [(0.035 * i, 1.0, pitch, 0.45 + 0.03 * i) for i, pitch in enumerate(scale)], 1.8, rng), 0.0, 1.0)
    warm = shot("horns", [(0.1, 0.9, 50, 0.45), (0.1, 0.9, 57, 0.45), (0.1, 0.9, 62, 0.4)], 1.6, rng)
    put(out, warm * swell(warm.shape[1], 0.18, 0.4), 0.0, 0.4)
    put(out, shot("celesta", [(0.34, 0.7, 86, 0.45)], 1.4, rng), 0.0, 0.6)
    return write("sfx", "power_up", finish(room(out, 2.4, 0.45), -20.0, 0.3, 2.0))


def shield(_number=0):
    # A hit that the hero survives: something breaks that was meant to break.
    rng = seed_of("shield")
    out = np.zeros((2, int(1.2 * RATE)))
    put(out, noise(0.1, {40: -20, 110: 0, 300: -8, 1200: -40}, rng, 0.1) * swell(int(0.1 * RATE), 0.003, 0.03), 0.0, 1.0)
    put(out, shot("crystal", [(0.0, 0.5, 79, 0.6), (0.07, 0.6, 74, 0.5), (0.15, 0.7, 67, 0.45)], 1.2, rng), 0.0, 0.8)
    put(out, shot("glockenspiel", [(0.0, 0.3, 91, 0.4)], 0.8, rng), 0.0, 0.3)
    return write("sfx", "shield", finish(room(out, 1.6, 0.35), -20.0, 0.15))


def victory(_number=0):
    # The door is reached: a chord that opens like light, a harp that runs up, and one soft drum to close it.
    rng = seed_of("victory")
    out = np.zeros((2, int(3.2 * RATE)))
    chord = [(0.0, 2.2, pitch, 0.55) for pitch in (50, 57, 62, 66)]
    for sound, gain, lift in (("violins", 0.7, 12), ("horns", 0.55, 0), ("celli", 0.5, -12)):
        body = shot(sound, [(start, length, pitch + lift, velocity) for start, length, pitch, velocity in chord], 3.0, rng)
        put(out, body * swell(body.shape[1], 0.35, 0.9, 0.6), 0.0, gain)
    run = (50, 54, 57, 62, 66, 69, 74, 78, 81, 86)
    put(out, shot("harp", [(0.25 + 0.05 * i, 1.4, pitch, 0.5 + 0.03 * i) for i, pitch in enumerate(run)], 3.0, rng), 0.0, 0.9)
    put(out, shot("timpani", [(0.0, 1.2, 38, 0.55)], 2.0, rng), 0.0, 0.5)
    put(out, shot("bells", [(0.8, 1.6, 74, 0.5)], 2.6, rng), 0.0, 0.5)
    return write("sfx", "victory", finish(room(out, 3.0, 0.5), -18.0, 0.5, 3.0))


def rift(_number=0):
    # The ground opens: drums that come nearer, a cymbal that runs backwards, and voices far below.
    rng = seed_of("rift")
    out = np.zeros((2, int(2.6 * RATE)))
    hits = np.cumsum(np.geomspace(0.26, 0.05, 16))
    put(out, shot("timpani", [(float(at), 0.3, 38, 0.35 + 0.035 * i) for i, at in enumerate(hits)], 2.6, rng), 0.0, 0.9)
    cymbal = shot("orchestra", [(0.0, 2.0, 57, 0.8)], 2.0, rng)[:, ::-1]
    put(out, cymbal, 0.0, 0.5)
    low = shot("voices", [(0.0, 2.2, 38, 0.6), (0.0, 2.2, 39, 0.5), (0.0, 2.2, 45, 0.5)], 2.6, rng)
    put(out, low * swell(low.shape[1], 1.4, 0.5), 0.0, 0.6)
    put(out, shot("taiko", [(2.0, 0.6, 36, 0.95)], 2.6, rng), 0.0, 1.0)
    return write("sfx", "rift", finish(room(out, 3.0, 0.5), -17.0, 0.4, 3.0))


def click(_number=0):
    # A button: a fingertip on wood.
    rng = seed_of("click")
    out = np.zeros((2, int(0.2 * RATE)))
    put(out, ring(620, 0.08, 0.012), 0.0, 1.0)
    put(out, ring(1380, 0.05, 0.006), 0.0, 0.4)
    put(out, noise(0.02, {800: -20, 3000: 0, 9000: -10}, rng, 0.1) * swell(int(0.02 * RATE), 0.0008, 0.004), 0.0, 0.5)
    return write("sfx", "click", finish(out, -27.0, 0.02))


def rush(_number=0):
    # The star: the light blazes up. A wind of strings, a harp across all strings, and voices.
    rng = seed_of("rush")
    out = np.zeros((2, int(2.4 * RATE)))
    run = list(range(50, 87, 2))
    put(out, shot("harp", [(0.02 * i, 1.0, pitch, 0.45 + 0.02 * i) for i, pitch in enumerate(run)], 2.4, rng), 0.0, 0.9)
    high = shot("violins", [(0.1, 1.8, 74, 0.6), (0.1, 1.8, 78, 0.6), (0.1, 1.8, 81, 0.6)], 2.4, rng)
    put(out, high * swell(high.shape[1], 0.4, 0.7, 0.4), 0.0, 0.6)
    voices = shot("choir", [(0.2, 1.6, 62, 0.6), (0.2, 1.6, 69, 0.6)], 2.4, rng)
    put(out, voices * swell(voices.shape[1], 0.5, 0.6, 0.3), 0.0, 0.45)
    return write("sfx", "rush", finish(room(out, 2.8, 0.5), -18.0, 0.4, 2.6))


# --- The air of the worlds. Twenty seconds each, and the end leads into the beginning. ---

LOOP = 20.0


def _breeze(rng, deep=1.0, bright=1.0):
    """Wind that comes and goes. Each band has gusts of its own."""
    size = int(LOOP * RATE)
    t = np.arange(size) / RATE
    out = np.zeros((2, size))
    for center, gain in ((180, 1.0 * deep), (420, 0.7), (1100, 0.32 * bright), (3200, 0.12 * bright)):
        band = noise(LOOP, {center / 2.6: -40, center: 0, center * 2.6: -40}, rng, 0.8)
        gusts = sum(rng.uniform(0.2, 0.5) * np.sin(2 * np.pi * cycles * t / LOOP + rng.uniform(0, 6.28)) for cycles in (2, 3, 5, 7))
        out += band * gain * np.clip(0.55 + gusts, 0.12, 2.0)
    return out


def air(name):
    rng = seed_of(f"air {name}")
    size = int(LOOP * RATE)
    t = np.arange(size) / RATE
    out = np.zeros((2, size))
    if name == "wind":  # High and open places.
        out = _breeze(rng, 1.0, 1.4)
    elif name == "forest":  # Leaves that move, and a distant creak now and then.
        out = _breeze(rng, 0.5, 0.6) * 0.6
        leaves = noise(LOOP, {900: -40, 2600: -4, 6000: 0, 12000: -8}, rng, 0.9)
        gusts = sum(0.3 * np.sin(2 * np.pi * cycles * t / LOOP + rng.uniform(0, 6.28)) for cycles in (3, 4, 7, 11))
        out += leaves * 0.3 * np.clip(0.4 + gusts, 0.05, 2.0)
        for at in (4.3, 13.6):
            put(out, ring(rng.uniform(90, 130), 0.9, 0.3, 1.25) * np.sin(np.arange(int(0.9 * RATE)) / RATE * 38) ** 2, at, 0.12, rng.uniform(-0.6, 0.6), True)
    elif name == "night":  # Crickets, each in its own place, and a little wind.
        out = _breeze(rng, 0.5, 0.3) * 0.35
        for cricket in range(7):
            pitch, pan, rest = rng.uniform(3900, 5200), rng.uniform(-0.9, 0.9), rng.uniform(0.55, 1.4)
            chirp = np.zeros((2, int(0.16 * RATE)))
            for pulse in range(rng.integers(2, 5)):
                put(chirp, ring(pitch, 0.022, 0.01) * np.hanning(int(0.022 * RATE)), pulse * 0.034)
            for at in np.arange(rng.uniform(0, rest), LOOP - 0.3, rest):
                put(out, chirp, float(at + rng.normal(0, 0.02)), rng.uniform(0.03, 0.08), pan, True)
    elif name == "sea":  # Waves that gather, break, and run back over the sand.
        out = _breeze(rng, 0.8, 0.5) * 0.3
        for wave in range(3):
            body = noise(LOOP / 3 + 1.5, {80: -16, 300: -2, 900: 0, 3000: -8, 9000: -22}, rng, 0.9)
            w = np.arange(body.shape[1]) / RATE
            shape = np.clip(w / 2.6, 0, 1) ** 2 * np.exp(-np.maximum(w - 2.6, 0) / 1.6)
            hiss = noise(LOOP / 3 + 1.5, {1500: -40, 5000: 0, 11000: -6}, rng, 0.9) * np.clip((w - 2.4) / 0.5, 0, 1) * np.exp(-np.maximum(w - 2.9, 0) / 1.9)
            put(out, body * shape + hiss * 0.35, wave * LOOP / 3 + rng.uniform(0, 0.6), 0.8, rng.uniform(-0.4, 0.4), True)
    elif name == "cave":  # A large dark room, and water that drips somewhere.
        out = noise(LOOP, {20: -10, 55: 0, 140: -8, 400: -34, 2000: -70}, rng, 0.9) * 0.55
        drips = np.zeros((2, size))
        for at in sorted(rng.uniform(0.3, LOOP - 1.5, 11)):
            put(drips, ring(rng.uniform(900, 2100), 0.12, rng.uniform(0.015, 0.03), 1.5), float(at), rng.uniform(0.2, 0.5), rng.uniform(-0.8, 0.8))
        out += room(drips, 3.2, 0.9, True) * 0.5
    elif name == "fire":  # Heat that roars low, and wood or stone that cracks in it.
        roar = noise(LOOP, {30: -12, 90: 0, 300: -6, 1200: -26, 6000: -50}, rng, 0.8)
        out = roar * (0.75 + 0.25 * np.sin(2 * np.pi * 5 * t / LOOP * 13) * np.sin(2 * np.pi * 3 * t / LOOP)) * 0.7
        for at in rng.uniform(0, LOOP - 0.1, 150):
            crack = noise(0.03, {1200: -20, 3500: 0, 9000: -6}, rng, 0.2) * swell(int(0.03 * RATE), 0.0006, rng.uniform(0.002, 0.008))
            put(out, crack, float(at), rng.uniform(0.05, 0.4) ** 1.5 * 3.0, rng.uniform(-0.8, 0.8), True)
    elif name == "machines":  # Engines that hum, steam, and something heavy that turns.
        hum = sum(np.sin(2 * np.pi * freq * t) * gain for freq, gain in ((48, 1.0), (96, 0.5), (144, 0.22), (240, 0.08)))
        out = np.tile(hum * (0.85 + 0.15 * np.sin(2 * np.pi * 6 * t / LOOP)), (2, 1)) * 0.5
        out += noise(LOOP, {200: -30, 1500: -8, 5000: 0, 12000: -10}, rng, 0.9) * 0.1 * (0.6 + 0.4 * np.sin(2 * np.pi * 4 * t / LOOP))
        clanks = np.zeros((2, size))
        for index in range(10):
            hit = sum(ring(freq, 0.5, decay) for freq, decay in ((rng.uniform(280, 340), 0.1), (rng.uniform(700, 900), 0.06), (rng.uniform(1700, 2300), 0.03)))
            put(clanks, hit, index * 2.0 + 0.4, rng.uniform(0.12, 0.3), rng.uniform(-0.7, 0.7))
        out += room(clanks, 2.4, 0.8, True) * 0.4
    elif name == "rain":  # Rain on leaves and stone, steady, with wind behind it.
        out = _breeze(rng, 0.9, 0.3) * 0.4
        out += noise(LOOP, {300: -30, 1500: -6, 4500: 0, 9000: -2, 15000: -12}, rng, 0.95) * 0.5 * (0.85 + 0.15 * np.sin(2 * np.pi * 3 * t / LOOP))
        for at in rng.uniform(0, LOOP - 0.05, 400):
            put(out, ring(rng.uniform(1800, 5200), 0.012, 0.003), float(at), rng.uniform(0.02, 0.12), rng.uniform(-1, 1), True)
    elif name == "deep":  # Under water: everything is far away and slow.
        out = noise(LOOP, {20: -8, 50: 0, 120: -6, 300: -24, 900: -50}, rng, 0.9) * (0.75 + 0.25 * np.sin(2 * np.pi * 2 * t / LOOP)) * 0.8
        for at in sorted(rng.uniform(0.5, LOOP - 1.0, 9)):
            for bubble in range(rng.integers(2, 6)):
                put(out, ring(rng.uniform(350, 900), 0.06, 0.02, 1.6), float(at + bubble * rng.uniform(0.05, 0.12)), rng.uniform(0.04, 0.1), rng.uniform(-0.7, 0.7))
    elif name == "void":  # No air at all: a low tone that is hardly there, and a faint shimmer.
        drone = sum(np.sin(2 * np.pi * freq * t + phase) * gain for freq, gain, phase in ((55.0, 1.0, 0), (55.2, 0.9, 1), (82.5, 0.5, 2), (110.3, 0.25, 3)))
        out = np.tile(drone, (2, 1)) * 0.35
        out += noise(LOOP, {3000: -40, 7000: -6, 12000: 0}, rng, 1.0) * 0.04 * (0.5 + 0.5 * np.sin(2 * np.pi * 2 * t / LOOP))
    sound = out * 10 ** (-27.0 / 20) / (np.sqrt(np.mean(out ** 2)) + 1e-12)
    return write("ambience", name, np.clip(sound, -0.89, 0.89), 3)


SOUNDS = {"jump": (jump, [0]), "land": (land, [1, 2, 3]), "death": (death, [0]), "thud": (thud, [0]), "respawn": (respawn, [0]), "lantern": (lantern, [0]),
          "collect": (collect, [1, 2, 3]), "power_up": (power_up, [0]), "shield": (shield, [0]), "victory": (victory, [0]), "rift": (rift, [0]), "click": (click, [0]),
          "rush": (rush, [0])}
STEPS = ("soft", "stone", "wood", "sand")
AIRS = ("wind", "forest", "night", "sea", "cave", "fire", "machines", "rain", "deep", "void")


def make(job):
    kind, name, number = job
    if kind == "step":
        return step(name, number)
    if kind == "air":
        return air(name)
    return SOUNDS[name][0](number)


def main():
    wanted = sys.argv[1:]
    jobs = [("sound", name, number) for name, (_, numbers) in SOUNDS.items() for number in numbers if not wanted or name in wanted]
    jobs += [("step", kind, number) for kind in STEPS for number in (1, 2, 3, 4) if not wanted or "step" in wanted or f"step_{kind}" in wanted]
    jobs += [("air", name, 0) for name in AIRS if not wanted or "air" in wanted or name in wanted]
    with ProcessPoolExecutor(4) as pool:
        for line in pool.map(make, jobs):
            print(line, flush=True)


if __name__ == "__main__":
    main()
