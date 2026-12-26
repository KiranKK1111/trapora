"""Plays parts with recorded instruments and mixes them like a small orchestra in a hall.

The instruments come from MuseScore_General.sf2 (MIT licence), played by FluidSynth. tools/setup_music.ps1 fetches both.
"""
import struct
import subprocess
import tempfile
from dataclasses import dataclass, field
from functools import lru_cache
from pathlib import Path

import numpy as np

RATE = 44100
TAIL = 7.0
HOME = Path(__file__).resolve().parents[2] / ".toolchain" / "music"
FONT = HOME / "soundfont" / "MuseScore_General.sf2"
TICKS = 960


@dataclass
class Instrument:
    bank: int
    program: int
    low: int
    high: int
    center: int  # Where melodies sound best.
    pan: float = 0.0
    held: bool = False  # Bowed, blown or sung: follows an expression curve.
    room: float = .3
    eq: dict = field(default_factory=dict)


def _held(bank, program, low, high, center, pan, room=.35, **eq):
    return Instrument(bank, program, low, high, center, pan, True, room, {int(k[1:]): v for k, v in eq.items()})


def _struck(bank, program, low, high, center, pan, room=.28, **eq):
    return Instrument(bank, program, low, high, center, pan, False, room, {int(k[1:]): v for k, v in eq.items()})


INSTRUMENTS = {
    # Keys and mallets.
    "piano": _struck(0, 0, 28, 100, 72, -.05, .26, f250=-2, f6000=1),
    "soft_piano": _struck(8, 0, 28, 100, 72, -.05, .32, f250=-2),
    "harpsichord": _struck(0, 6, 36, 88, 74, -.2, .3, f5000=-2),
    "celesta": _struck(0, 8, 60, 103, 84, .25, .4),
    "glockenspiel": _struck(0, 9, 72, 103, 86, .3, .4, f7000=-3),
    "music_box": _struck(0, 10, 60, 100, 82, .1, .4),
    "vibraphone": _struck(0, 11, 53, 91, 74, .2, .38),
    "marimba": _struck(0, 12, 45, 91, 72, -.25, .28),
    "xylophone": _struck(0, 13, 65, 98, 80, .3, .3),
    "dulcimer": _struck(0, 15, 50, 90, 74, -.2, .34),
    "electric_piano": _struck(8, 4, 36, 96, 72, 0, .3),
    "fm_piano": _struck(8, 5, 36, 96, 72, 0, .34),
    "kalimba": _struck(0, 108, 53, 91, 74, -.15, .34),
    "steel_drums": _struck(0, 114, 55, 88, 74, .15, .34),
    "crystal": _struck(0, 98, 50, 96, 80, .1, .45),
    # Plucked.
    "harp": _struck(0, 46, 36, 98, 76, .35, .4),
    "guitar": _struck(0, 24, 40, 84, 67, -.25, .26),
    "steel_guitar": _struck(0, 25, 40, 84, 67, .25, .24),
    "jazz_guitar": _struck(0, 26, 40, 82, 67, -.25, .24),
    "ukulele": _struck(8, 24, 55, 84, 69, .25, .24),
    "mandolin": _struck(16, 25, 55, 88, 74, .25, .28),
    "koto": _struck(0, 107, 48, 88, 72, -.25, .36),
    "sitar": _struck(0, 104, 48, 84, 67, -.2, .32),
    "banjo": _struck(0, 105, 48, 84, 69, .3, .2),
    "pizzicato": _struck(20, 45, 55, 96, 74, -.35, .38),
    "pizzicato_low": _struck(40, 45, 36, 72, 52, .3, .34),
    # Basses.
    "bass": _struck(0, 32, 26, 60, 40, 0, .1, f80=1),
    "fretless": _struck(0, 35, 26, 60, 40, 0, .1),
    "synth_bass": _struck(0, 38, 26, 60, 38, 0, .05),
    "basses": _held(51, 49, 26, 55, 38, .3, .3),
    "basses_pizzicato": _struck(50, 45, 26, 55, 38, .25, .28),
    # Strings.
    "violin": _held(18, 40, 55, 96, 78, -.2, .42, f3000=-1),
    "viola": _held(17, 41, 48, 84, 67, .1, .4),
    "cello": _held(17, 42, 36, 72, 57, .2, .4),
    "fiddle": _held(17, 110, 55, 91, 74, -.15, .3),
    "violins": _held(21, 49, 55, 98, 79, -.45, .45),
    "violins2": _held(26, 49, 55, 91, 72, -.2, .45),
    "violas": _held(31, 49, 48, 84, 65, .15, .45),
    "celli": _held(41, 49, 36, 72, 55, .4, .42),
    "violins_fast": _held(21, 48, 55, 98, 76, -.45, .35),
    "violas_fast": _held(31, 48, 48, 84, 65, .15, .35),
    "celli_fast": _held(41, 48, 36, 72, 52, .4, .35),
    # Woodwinds.
    "flute": _held(17, 73, 60, 96, 79, .1, .42),
    "piccolo": _held(17, 72, 74, 103, 88, .2, .4, f5000=-2),
    "recorder": _held(17, 74, 60, 91, 79, .15, .4),
    "pan_flute": _held(17, 75, 60, 91, 76, .15, .42),
    "shakuhachi": _held(17, 77, 55, 86, 73, .12, .46),
    "whistle": _held(17, 78, 67, 98, 84, .15, .4),
    "ocarina": _held(17, 79, 60, 91, 77, .1, .42),
    "oboe": _held(17, 68, 58, 89, 75, .12, .4),
    "english_horn": _held(17, 69, 52, 81, 67, .15, .4),
    "clarinet": _held(17, 71, 50, 91, 71, .2, .36),
    "bassoon": _held(17, 70, 34, 72, 55, .25, .34),
    "soprano_sax": _held(17, 64, 56, 88, 73, .05, .36, f2500=-2),
    # Brass.
    "horns": _held(17, 60, 41, 77, 63, .3, .5),
    "trumpet": _held(17, 56, 55, 84, 72, .2, .42, f3500=-2),
    "trombone": _held(17, 57, 36, 70, 53, .35, .42),
    "tuba": _held(17, 58, 26, 55, 38, .3, .32),
    # Voices, reeds and pads.
    "choir": _held(17, 52, 48, 84, 67, 0, .55),
    "voices": _held(17, 53, 48, 84, 69, 0, .5),
    "accordion": _held(18, 21, 48, 89, 72, -.15, .28, f3000=-2),
    "bandoneon": _held(17, 23, 45, 86, 70, -.15, .32, f3000=-2),
    "harmonica": _held(17, 22, 55, 89, 73, -.1, .34, f3000=-2),
    "square": _held(17, 80, 48, 96, 78, .05, .22, f4000=-5),
    "warm_pad": _held(17, 89, 40, 84, 62, 0, .4),
    "synth_strings": _held(18, 50, 40, 88, 66, 0, .4, f5000=-2),
    # Percussion that plays pitches.
    "timpani": _struck(0, 47, 36, 57, 45, .1, .4),
    "taiko": _struck(0, 116, 36, 64, 48, 0, .34),
    "concert_drum": _struck(8, 116, 30, 60, 40, 0, .36),
    "bells": _struck(0, 14, 60, 80, 70, .2, .5),
}
# Seconds a bow or a breath needs until the note is really there. These players start that much sooner.
EARLY = {"violin": .13, "viola": .11, "cello": .12, "violins": .08, "violins2": .08, "violas": .08, "celli": .12, "violins_fast": .06, "violas_fast": .04, "celli_fast": .04,
         "fiddle": .08, "basses": .16, "warm_pad": .2, "synth_strings": .06, "choir": .05}
PREROLL = .3
KITS = {"standard": 0, "room": 8, "electronic": 24, "tr808": 25, "jazz": 32, "brush": 40, "orchestra": 48}


@dataclass
class Part:
    """One player or section. Times are in beats, velocities and expression run from 0 to 1."""
    sound: str
    layer: str
    level: float  # Loudness in the mix, in LUFS before the master.
    notes: list = field(default_factory=list)  # (start, length, pitch, velocity)
    expression: list = field(default_factory=list)  # (beat, value)
    pan: float | None = None

    def add(self, start, length, pitch, velocity=.7):
        self.notes.append((start, length, int(pitch), velocity))


def fit(seconds):
    """The nearest length whose number of samples has only small factors. Transforms of such lengths are quick."""
    size, best = seconds * RATE, 0
    for a in range(6):
        for b in range(5):
            for c in range(3):
                odd = 3 ** a * 5 ** b * 7 ** c
                even = 2 ** max(round(np.log2(size / odd)), 0) * odd
                best = min(best, even, key=lambda length: abs(length - size))
    return best / RATE


def _number(value):
    out = [value & 127]
    while value := value >> 7:
        out.append(value & 127 | 128)
    return bytes(reversed(out))


def _midi(part, tempo, rng):
    is_drum = part.sound in KITS
    channel = 9 if is_drum else 0
    bank, program = (0, KITS[part.sound]) if is_drum else (INSTRUMENTS[part.sound].bank, INSTRUMENTS[part.sound].program)
    events = [(0, 0, bytes([0xB0 | channel, 0, bank])), (0, 1, bytes([0xC0 | channel, program]))]
    for beat, value in part.expression:
        level = int(np.clip(value, .05, 1) * 127)
        events.append((int(beat * TICKS + PREROLL * tempo / 60 * TICKS), 2, bytes([0xB0 | channel, 2, level])))
    if not is_drum and INSTRUMENTS[part.sound].held and not part.expression:
        events.append((0, 2, bytes([0xB0 | channel, 2, 90])))
    loose = tempo / 60 * TICKS  # Ticks per second.
    shift = (PREROLL - EARLY.get(part.sound, 0)) * loose
    for start, length, pitch, velocity in part.notes:
        begin = max(int(start * TICKS + shift + rng.normal(0, .0045) * loose), 0)
        end = max(begin + int(length * TICKS), begin + 40)
        hit = int(np.clip(velocity + rng.normal(0, .025), .08, 1) * 127)
        events.append((begin, 4, bytes([0x90 | channel, pitch, hit])))
        events.append((end, 3, bytes([0x80 | channel, pitch, 0])))
    events.sort(key=lambda event: event[:2])
    track, last = bytearray(b"\0\xff\x51\x03" + int(60e6 / tempo).to_bytes(3, "big")), 0
    for at, _, data in events:
        track += _number(at - last) + data
        last = at
    track += b"\0\xff\x2f\0"
    return b"MThd" + struct.pack(">IHHH", 6, 0, 1, TICKS) + b"MTrk" + struct.pack(">I", len(track)) + bytes(track)


def play(part, tempo, seconds, rng):
    """Stereo samples of a part. What rings past the end continues at the beginning, so the loop has no seam."""
    with tempfile.TemporaryDirectory() as folder:
        score, sound = Path(folder) / "part.mid", Path(folder) / "part.raw"
        score.write_bytes(_midi(part, tempo, rng))
        player = next(HOME.glob("fluidsynth/*/bin/fluidsynth.exe"))
        subprocess.run([str(player), "-ni", "-q", "-R", "0", "-C", "0", "-g", "0.4", "-r", str(RATE), "-O", "float", "-T", "raw", "-F", str(sound), str(FONT), str(score)],
                       check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        data = np.fromfile(sound, "<f4").reshape(-1, 2).T.copy()
    size = int(round(seconds * RATE))
    data = data[:, :size + int(TAIL * RATE)]
    fade = min(data.shape[1], RATE // 2)
    if data.shape[1] > size:
        data[:, -fade:] *= np.linspace(1, 0, fade, dtype=np.float32)
    out = np.zeros((2, size), np.float32)
    for begin in range(0, data.shape[1], size):
        piece = data[:, begin:begin + size]
        out[:, :piece.shape[1]] += piece
    return np.roll(out, -int(PREROLL * RATE), axis=1)


# --- Mixing. All filters work on the loop as a circle, so they leave no seam either. ---

@lru_cache(8)
def _octaves(size):
    return np.log2(np.maximum(np.fft.rfftfreq(size, 1 / RATE), 1))


def _curve(size, points):
    """Gains for every frequency of a transform, drawn smoothly through {hertz: decibels}."""
    marks = sorted(points.items())
    gains = np.interp(_octaves(size), np.log2([f for f, _ in marks]), [g for _, g in marks])
    return (10 ** (gains / 20)).astype(np.float32)


def _bells(size, points):
    """Broad bells for {hertz: decibels}, about two octaves wide."""
    total = sum((gain * np.exp(-(_octaves(size) - np.log2(at)) ** 2) for at, gain in points.items()), np.zeros(size // 2 + 1))
    return (10 ** (total / 20)).astype(np.float32)


def _filter(sound, response):
    spectrum = np.fft.rfft(sound)
    spectrum *= response
    return np.fft.irfft(spectrum, sound.shape[-1])


def loudness(sound):
    """Loudness in LUFS (BS.1770, with its gates), so parts of different brightness can be compared."""
    weighted = _filter(sound, _curve(sound.shape[-1], {1: -60, 20: -14, 38: -6, 80: -1.5, 200: 0, 800: .1, 1500: 2, 2500: 3.6, 4000: 4, 20000: 4}))
    block = int(.4 * RATE)
    power = np.array([np.sum(np.mean(weighted[:, i:i + block] ** 2, axis=1)) for i in range(0, weighted.shape[1] - block, block // 4)])
    levels = -.691 + 10 * np.log10(power + 1e-12)
    keep = levels > -70
    if not keep.any():
        return -120.0
    gate = -.691 + 10 * np.log10(np.mean(power[keep])) - 10
    keep &= levels > gate
    return -.691 + 10 * np.log10(np.mean(power[keep]))


def make_hall(seconds, size, bright=1.0):
    """The echo of a hall: a few early reflections, then a dense tail in which high notes die first."""
    rng = np.random.default_rng(11)
    count = int(min(seconds * 1.5, 6.0) * RATE)
    t = np.arange(count) / RATE
    out = np.zeros((2, count))
    centers = [125, 250, 500, 1000, 2000, 4000, 8000, 16000]
    decays = np.array([1.12, 1.1, 1.05, 1.0, .86, .62, .4, .24]) * seconds
    levels = np.array([-5, -3, -1, 0, -1.5, -5, -11, -20]) * 1.0
    levels[4:] += 3 * (bright - 1)
    freqs = np.maximum(np.fft.rfftfreq(count, 1 / RATE), 1)
    for side in range(2):
        noise = np.fft.rfft(rng.normal(size=count))
        for center, decay, level in zip(centers, decays, levels):
            band = np.exp(-(np.log2(freqs / center) / .62) ** 2)
            out[side] += np.fft.irfft(noise * band, count) * np.exp(-6.91 * t / decay) * 10 ** (level / 20)
        out[side] *= np.clip((t - .022) / .045, 0, 1) ** 1.2
        out[side] /= np.sqrt(np.sum(out[side] ** 2))
        for index in range(9):
            at = int((.011 + .0075 * index ** 1.25 + rng.uniform(0, .004)) * RATE)
            out[side, at] += rng.choice((-1, 1)) * .30 * .80 ** index
    return out[:, :size]


def _place(sound, pan):
    """Turns a stereo recording towards one side without losing the other channel."""
    left, right = float(np.cos((pan + 1) * np.pi / 4) * 1.414), float(np.sin((pan + 1) * np.pi / 4) * 1.414)
    middle, wide = (sound[0] + sound[1]) / 2, (sound[0] - sound[1]) / 2
    return np.stack([middle * left + wide * .8, middle * right - wide * .8])


def _limit(sounds, ceiling):
    """One gain curve for all layers, so that they still belong together and never clip."""
    peak = np.max(np.abs(sum(sounds)), axis=0)
    need = np.minimum(1, ceiling / np.maximum(peak, 1e-9))
    hop, size = 64, len(need)
    coarse = np.array([need[i:i + hop].min() for i in range(0, size, hop)])
    reach = int(.012 * RATE / hop)
    held = np.min([np.roll(coarse, shift) for shift in range(-reach, reach + 1)], axis=0)
    window = np.hanning(2 * reach + 3)[1:-1]
    window /= window.sum()
    smooth = np.fft.irfft(np.fft.rfft(held) * np.fft.rfft(np.roll(np.pad(window, (0, len(held) - len(window))), -(len(window) // 2))), len(held))
    curve = np.interp(np.arange(size) / hop, np.arange(len(smooth)) + .5, smooth, period=len(smooth)).astype(np.float32)
    return [sound * curve for sound in sounds], 20 * np.log10(curve.min())


def mix(parts, tempo, seconds, hall_seconds=2.4, target=-15.2, seed=1, bright=1.0):
    """The layers of a song, ready to be written, and a few numbers to judge the balance by."""
    size = int(round(seconds * RATE))
    rng = np.random.default_rng(seed)
    hall = make_hall(hall_seconds, size, bright)
    echo = np.fft.rfft(hall.astype(np.float32), size)
    layers, report = {}, {}
    for part in parts:
        if not part.notes:
            continue
        sound = play(part, tempo, seconds, rng)
        is_drum = part.sound in KITS
        player = None if is_drum else INSTRUMENTS[part.sound]
        eq = dict(player.eq) if player else {}
        response = _bells(size, eq)
        if player and player.center > 50:  # Only basses need the lowest octave. The rest makes room for them.
            lowest = max(min(note[2] for note in part.notes), 30)
            edge = 440 * 2 ** ((lowest - 69) / 12) * .75
            response = response * _curve(size, {1: -48, edge / 2: -14, edge: -1, edge * 1.6: 0, 20000: 0})
        sound = _filter(sound, response)
        now = loudness(sound)
        sound *= np.float32(10 ** ((part.level - now) / 20))
        if not is_drum:
            sound = _place(sound, player.pan if part.pan is None else part.pan)
        room = np.float32(.16 if is_drum else player.room)
        dry, wet = layers.setdefault(part.layer, (np.zeros((2, size), np.float32), np.zeros((2, size), np.float32)))
        dry += sound
        wet += sound * room
        report[f"{part.layer}/{part.sound}"] = now
    names = ["calm", "drive", "peak"]
    master = _curve(size, {1: -40, 28: -3, 45: 0, 90: .6, 300: -1.2, 900: 0, 3000: 1, 5500: 2.4, 9000: 4.5, 15000: 4.5, 20000: 2})
    mixed = []
    for name in names:
        dry, wet = layers[name]
        cleaned = _filter(wet, _curve(size, {1: -40, 150: -10, 300: -1, 500: 0, 7000: 0, 20000: -4}))
        mixed.append(_filter(dry + np.fft.irfft(np.fft.rfft(cleaned) * echo, size), master))
    gain = np.float32(10 ** ((target - loudness(sum(mixed))) / 20))
    mixed, deepest = _limit([sound * gain for sound in mixed], .84)
    return dict(zip(names, mixed)), {"limit": deepest, "layers": {name: loudness(sound) for name, sound in zip(names, mixed)}, "raw": report}
