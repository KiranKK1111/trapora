"""Composes the music. Every song has three layers of equal timing, which the game mixes while playing:

calm   pads, bass and the melody. Always audible.
drive  drums and a running figure. Joins when things get lively.
peak   high strings and a second voice. Joins in the last lap, during combos and while invincible.

Usage: .toolchain/python/Scripts/python tools/audio/compose_music.py [song ...]     Needs numpy and ffmpeg.
The output is the same on every run.
"""
import subprocess
import sys
import tempfile
import wave
from pathlib import Path

import numpy as np

RATE = 32000
OUT = Path(__file__).resolve().parents[2] / "assets" / "audio" / "music"
TAU = 2 * np.pi
STEPS = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}


def pitch(name):
    step = STEPS[name[0]] + name.count("#") - name[1:].count("b")
    return 440.0 * 2 ** ((step - 9) / 12 + int(name[-1]) - 4)


# --- Instruments. Each returns mono samples for one note. ---

def _time(seconds):
    return np.arange(int(seconds * RATE)) / RATE


def _fade(sound, attack, release):
    count = len(sound)
    a, r = max(int(attack * RATE), 1), max(int(release * RATE), 1)
    shape = np.ones(count)
    shape[:a] = np.linspace(0, 1, a)[:count]
    shape[-r:] *= np.linspace(1, 0, r)[-count:]
    return sound * shape


def kalimba(freq, length):
    t = _time(1.6)
    body = sum(a * np.sin(TAU * freq * n * t) * np.exp(-t * d) for n, a, d in ((1, 1.0, 3.4), (2, .18, 5), (3.98, .2, 11), (9.1, .05, 26)))
    return _fade(body, .002, .05)


def glass(freq, length):
    t = _time(2.6)
    return _fade(np.sin(TAU * freq * t + 1.4 * np.exp(-t * 5) * np.sin(TAU * freq * 3.5 * t)) * np.exp(-t * 2.1), .003, .1)


def pluck(freq, length):
    t = _time(.9)
    wave_ = sum(np.sin(TAU * freq * n * t) / n * np.exp(-t * (3 + 2.4 * n)) for n in range(1, 9))
    return _fade(wave_, .002, .05)


def flute(freq, length):
    t = _time(length + .18)
    vibrato = .006 * np.sin(TAU * 5.2 * t) * np.clip(t * 3 - .5, 0, 1)
    phase = TAU * freq * (t + np.cumsum(vibrato) / RATE)
    return _fade(np.sin(phase) + .22 * np.sin(2 * phase) + .07 * np.sin(3 * phase), .05, .16)


def synth(freq, length):
    t = _time(length + .12)
    wave_ = sum(np.sin(TAU * freq * n * t * d) / n * np.exp(-t * n * .7) for n in range(1, 10, 2) for d in (.997, 1.003))
    return _fade(wave_ * .6, .008, .1)


def musicbox(freq, length):
    t = _time(1.3)
    return _fade((np.sin(TAU * freq * t) + .5 * np.sin(TAU * freq * 4.02 * t) * np.exp(-t * 9)) * np.exp(-t * 4.4), .001, .05)


def pad(freq, length):
    t = _time(length + 1.3)
    wave_ = np.zeros_like(t)
    for detune in (.996, 1.0, 1.0045):
        wave_ += sum(np.sin(TAU * freq * n * detune * t + n * detune * 40) / n ** 1.7 for n in range(1, 7))
    return _fade(wave_ * (1 + .12 * np.sin(TAU * .23 * t)), .9, 1.2)


def strings(freq, length):
    t = _time(length + .5)
    wave_ = np.zeros_like(t)
    for detune in (.995, .999, 1.004):
        phase = TAU * freq * detune * t + .02 * np.sin(TAU * 5.4 * t + detune * 90) * freq / 60
        wave_ += sum(np.sin(phase * n) / n ** 1.35 for n in range(1, 8))
    return _fade(wave_ * .6, .22, .45)


def bass(freq, length):
    t = _time(length)
    return _fade(np.tanh(1.7 * (np.sin(TAU * freq * t) + .34 * np.sin(TAU * 2 * freq * t) * np.exp(-t * 4)) * np.exp(-t * 1.1)), .006, .07)


def _noise(seconds, seed):
    return np.random.default_rng(seed).uniform(-1, 1, int(seconds * RATE))


def _bright(sound, amount=1):
    for _ in range(amount):
        sound = np.diff(sound, prepend=0)
    return sound


def drum(kind, seed):
    if kind == "k":
        t = _time(.32)
        return np.sin(TAU * (46 * t + 9 * (1 - np.exp(-t * 26)))) * np.exp(-t * 11) * 1.15
    if kind == "s":
        t = _time(.24)
        return .5 * _bright(_noise(.24, seed)) * np.exp(-t * 19) + .5 * np.sin(TAU * 192 * t) * np.exp(-t * 26)
    if kind == "c":
        t = _time(.2)
        return .55 * _bright(_noise(.2, seed)) * (np.exp(-t * 26) + .7 * np.exp(-np.abs(t - .014) * 300) + .6 * np.exp(-np.abs(t - .027) * 300))
    if kind == "h":
        t = _time(.06)
        return .26 * _bright(_noise(.06, seed), 2) * np.exp(-t * 75)
    if kind == "o":
        t = _time(.3)
        return .2 * _bright(_noise(.3, seed), 2) * np.exp(-t * 13)
    if kind == "t":
        t = _time(.34)
        return .85 * np.sin(TAU * (92 * t + 5 * (1 - np.exp(-t * 18)))) * np.exp(-t * 10)
    if kind == "w":  # A wooden tick.
        t = _time(.06)
        return .55 * np.sin(TAU * 1250 * t) * np.exp(-t * 90)
    raise ValueError(kind)


# --- Arranging. ---

class Layer:
    """Stereo. Everything that rings past the end continues at the beginning, so the loop has no seam."""

    def __init__(self, seconds):
        self.size = int(round(seconds * RATE))
        self.dry, self.wet = np.zeros((2, self.size)), np.zeros((2, self.size))

    def add(self, start, sound, gain, pan=0.0, room=.25):
        where = (int(start * RATE) + np.arange(len(sound))) % self.size
        for side, share in enumerate((np.cos((pan + 1) * np.pi / 4), np.sin((pan + 1) * np.pi / 4))):
            np.add.at(self.dry[side], where, sound * gain * share * 1.41)
            np.add.at(self.wet[side], where, sound * gain * share * 1.41 * room)

    def render(self, room_seconds):
        """Adds the room as a circular convolution, which keeps the loop seamless."""
        t = np.arange(min(int(room_seconds * RATE), self.size)) / RATE
        out = np.empty_like(self.dry)
        for side in range(2):
            tail = np.random.default_rng(5 + side).normal(size=len(t)) * np.exp(-t * 6.9 / room_seconds)
            tail = np.convolve(tail, np.ones(5) / 5, "same") * np.clip(t / .012, 0, 1)
            tail /= np.sqrt(np.sum(tail ** 2))
            out[side] = self.dry[side] + np.fft.irfft(np.fft.rfft(self.wet[side]) * np.fft.rfft(tail, self.size), self.size)
        return out


def find_clashes(chords, melody):
    """Long melody notes that rub against the chord below them. Nobody may be there to hear them, so they are counted."""
    clashes = []
    for bar, (chord, line) in enumerate(zip(chords, melody), 1):
        tones = [round(12 * np.log2(pitch(n) / 440)) % 12 for n in chord.split(":")[1].split()]
        events = [event.split(":") for event in line.split()]
        for index, event in enumerate(events):
            at, until = float(event[1]), float(events[index + 1][1]) if index + 1 < len(events) else 4.0
            assert 0 <= at < until <= 4, (bar, line)
            tone = round(12 * np.log2(pitch(event[0]) / 440)) % 12
            if until - at >= 1.5 and tone not in tones and any((tone - other) % 12 in (1, 11) for other in tones):
                clashes.append(f"bar {bar} {event[0]} over {chord}")
    return clashes


def compose(name, tempo, chords, melody, lead, second=strings, arp=pluck, drums="k...h...s...h...", fill="k...h...s.s.hsss",
            figure=(0, 1, 2, 3, 2, 1, 2, 1), room=2.2, bass_line="0..0..1.", lead_gain=.34, pad_gain=.05):
    """chords: one "bass: notes" per bar. melody: "note:beat:length" events per bar, the length is optional."""
    assert len(chords) == len(melody)
    for clash in find_clashes(chords, melody):
        print(f"{name}: {clash}")
    beat = 60 / tempo
    seconds = len(chords) * 4 * beat
    calm, drive, peak = Layer(seconds), Layer(seconds), Layer(seconds)
    rng = np.random.default_rng(sum(map(ord, name)))
    for bar, (chord, line) in enumerate(zip(chords, melody)):
        start = bar * 4 * beat
        root, notes = chord.split(":")
        notes = notes.split()
        for index, note in enumerate(notes):
            calm.add(start, pad(pitch(note), 4 * beat), pad_gain, (index - 1) * .5, .5)
        for index, mark in enumerate(bass_line):
            if mark != ".":
                freq = pitch(root) * (2 if mark == "1" else 1.5 if mark == "5" else 1)
                calm.add(start + index * beat / 2, bass(freq, beat * .9), .3, 0, .06)
        events = [event.split(":") for event in line.split()]
        for index, event in enumerate(events):
            at = float(event[1])
            until = float(events[index + 1][1]) if index + 1 < len(events) else 4.0
            length = float(event[2]) if len(event) > 2 else until - at
            calm.add(start + at * beat + rng.uniform(0, .008), lead(pitch(event[0]), length * beat), lead_gain * rng.uniform(.85, 1.05), -.12, .4)
            if at == int(at):  # The second voice doubles the main notes an octave higher.
                peak.add(start + at * beat, glass(pitch(event[0]) * 2, 1), .1, .35, .7)
        # The running figure climbs through the chord in eighths.
        ladder = [pitch(n) * 2 for n in notes] + [pitch(notes[0]) * 4]
        for index in range(8):
            drive.add(start + index * beat / 2, arp(ladder[figure[index] % len(ladder)], beat / 2), .13 * (1.15 if index % 4 == 0 else .9),
                      .5 if index % 2 else -.5, .3)
        pattern = fill if bar % 8 == 7 else drums
        for index, kind in enumerate(pattern):
            if kind != ".":
                swing = .012 if index % 2 else 0
                drive.add(start + index * beat / 4 + swing, drum(kind, index * 7 + bar % 4), .5 * rng.uniform(.88, 1.0), .25 if kind in "how" else 0, .12)
        # Long high strings on the third and the fifth of the chord.
        peak.add(start, second(pitch(notes[1 % len(notes)]) * 2, 4 * beat), .085, .45, .6)
        peak.add(start, second(pitch(notes[-1]) * 2, 2 * beat), .07, -.45, .6)
        peak.add(start + 2 * beat, second(pitch(notes[0]) * 4, 2 * beat), .06, -.45, .6)
    layers = [layer.render(room) * share for layer, share in ((calm, 1.0), (drive, 2.3), (peak, 1.55))]
    # One gain for all layers, so that together they never clip.
    gain = .8 / np.quantile(np.abs(sum(layers)), .9999)
    for label, sound in zip(("calm", "drive", "peak"), layers):
        save(f"{name}_{label}", np.tanh(sound * gain))
    loud = [20 * np.log10(np.sqrt(np.mean((layer * gain) ** 2))) for layer in layers]
    print(f"{name}: {seconds:.1f} s, loudness calm {loud[0]:.1f} drive {loud[1]:.1f} peak {loud[2]:.1f} dB")


def save(name, sound):
    data = (np.clip(sound, -1, 1).T * 32767).astype("<i2")
    OUT.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as folder:
        source = Path(folder) / "music.wav"
        with wave.open(str(source), "wb") as file:
            file.setparams((2, 2, RATE, 0, "NONE", ""))
            file.writeframes(data.tobytes())
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(source), "-map_metadata", "-1", "-fflags", "+bitexact",
                        "-flags:a", "+bitexact", "-c:a", "libvorbis", "-q:a", "1", str(OUT / f"{name}.ogg")], check=True)


# --- Songs. The form is A A' B A, with eight bars each. ---

def title():
    """F major. A lullaby that remembers an adventure."""
    a = ["F2: A3 C4 F4", "C2: G3 C4 E4", "D2: A3 D4 F4", "Bb1: Bb3 D4 F4", "F2: A3 C4 F4", "A1: A3 C#4 E4", "Bb1: Bb3 D4 F4", "C2: Bb3 C4 E4"]
    b = ["Bb1: Bb3 D4 F4", "C2: G3 C4 E4", "A1: A3 C4 E4", "D2: A3 D4 F4", "G2: Bb3 D4 G4", "C2: G3 Bb3 E4", "F2: A3 C4 F4", "C2: G3 Bb3 E4"]
    m1 = ["C5:0 F5:1 A5:2.5", "G5:0 E5:1.5 C5:3", "A5:0 F5:1 D5:2.5", "F5:0 D5:1.5", "C5:0 F5:1 C6:2.5", "A5:0 E5:1.5 A5:3", "Bb5:0 A5:1 F5:2", "G5:0 E5:2"]
    m2 = ["A5:0 G5:0.5 F5:1 C5:2.5", "E5:0 G5:1.5 C6:2.5", "D6:0 A5:1.5 F5:3", "D5:0.5 F5:1.5 Bb5:2.5", "A5:0 C6:1 F6:2.5", "E6:0 C#6:1.5 A5:3", "Bb5:0 D6:1 C6:2 Bb5:3", "A5:0 G5:1 E5:2"]
    m3 = ["D6:0 C6:1 Bb5:2 F5:3", "E5:0 G5:1.5 C6:2.5", "C6:0 A5:1 E5:2.5", "F5:0 A5:1.5 D6:2.5", "Bb5:0 G5:1 D5:2 G5:3", "E5:0 G5:1 Bb5:2.5", "A5:0 F5:1.5 C5:3", "G5:0 C5:2"]
    compose("title", 96, a + a + b + a, m1 + m2 + m3 + m1, musicbox, flute, kalimba, "k...h...t...h.h.", "k...h...t.t.hhtt", room=3.0, lead_gain=.36, pad_gain=.06)


def forest():
    """D minor. Warm, a little wistful, with a spring in its step."""
    a = ["D2: A3 D4 F4", "Bb1: Bb3 D4 F4", "F2: A3 C4 F4", "C2: G3 C4 E4", "D2: A3 D4 F4", "Bb1: Bb3 D4 F4", "G2: Bb3 D4 G4", "A1: A3 C#4 E4"]
    b = ["F2: A3 C4 F4", "C2: G3 C4 E4", "D2: A3 D4 F4", "A1: A3 C4 E4", "Bb1: Bb3 D4 F4", "F2: A3 C4 F4", "G2: Bb3 D4 G4", "A1: A3 C#4 E4"]
    m1 = ["D5:0 A5:1.5 F5:2.5", "D5:0 F5:1 Bb4:2.5", "C5:0 A5:1.5 G5:3", "E5:0.5 G5:2", "A5:0 D6:1.5 C6:2.5 A5:3.5", "Bb5:0 A5:1 F5:2", "G5:0 Bb4:1.5 D5:2.5", "E5:0 C#5:1.5 A4:2.5"]
    m2 = ["D5:0 F5:0.5 A5:1.5 D6:3", "F6:0 D6:1 Bb5:2.5", "A5:0 C6:1.5 F5:3", "G5:0 E5:1.5 C5:3", "D6:0 A5:1 F5:2 D5:3", "F5:0.5 Bb5:2", "D6:0 Bb5:1 G5:2.5", "E5:0 A5:2"]
    m3 = ["C6:0 A5:0.5 F5:1 A5:2.5", "G5:0 C6:1.5 E6:2.5", "F6:0 E6:0.5 D6:1 A5:2.5", "C6:0 A5:1.5 E5:3", "D6:0 C6:0.5 Bb5:1 F5:2.5", "A5:0 C6:1 F6:2", "D6:0 Bb5:1 G5:2 Bb5:3", "A5:0 C#6:1 E6:2"]
    compose("forest", 100, a + a + b + a, m1 + m2 + m3 + m1, kalimba, strings, pluck, "k..hh.k.s..hh.h.", "k..hh.k.s.s.sstt")


def frost():
    """G major with a raised fourth. Glass bells over deep snow."""
    a = ["G2: B3 D4 G4", "D2: A3 D4 F#4", "E2: B3 E4 G4", "C2: C4 E4 G4", "G2: B3 D4 G4", "B1: B3 D4 F#4", "A1: A3 C#4 E4", "D2: A3 D4 F#4"]
    b = ["C2: C4 E4 G4", "D2: A3 D4 F#4", "B1: B3 D4 F#4", "E2: B3 E4 G4", "C2: C4 E4 G4", "G2: B3 D4 G4", "A1: A3 C#4 E4", "D2: A3 D4 F#4"]
    m1 = ["B4:0 D5:1 G5:2.5", "A4:0 F#5:1.5", "G4:0 B4:1 E5:2", "E5:0 D5:1.5 G4:3", "D5:0 B4:1.5 G4:2.5", "F#5:0 D5:2", "C#5:0 E5:1 A4:2.5", "A4:1 D5:3"]
    m2 = ["G5:0 D5:0.5 B4:1.5 D5:3", "F#5:0.5 A5:2", "E5:0 G5:1.5 B5:3", "C6:0 B5:1 G5:2", "B5:0 G5:1.5 F#5:2.5", "D5:0 F#5:1 B5:2.5", "A5:0 E5:1.5 C#5:3", "D5:0.5 F#5:2.5"]
    m3 = ["E5:0 G5:0.5 C6:1.5 B5:3", "A5:0 F#5:1 D5:2", "D6:0 B5:1.5 F#5:3", "G5:0 E5:1 B4:2.5", "C6:0 E6:1 D6:2 C6:3", "B5:0 G5:1.5 D5:3", "E5:0 A5:1 C#6:2", "D6:0 A5:1 F#5:2"]
    compose("frost", 92, a + a + b + a, m1 + m2 + m3 + m1, glass, flute, musicbox, "k...h.h.c...h.h.", "k...h.h.c.c.hhhh", room=3.4, bass_line="0.....1.", lead_gain=.3, pad_gain=.06)


def cavern():
    """A minor with a flat second. Curious steps in the dark."""
    a = ["A1: A3 C4 E4", "A1: Bb3 D4 F4", "F2: A3 C4 F4", "G2: B3 D4 G4", "A1: A3 C4 E4", "D2: A3 D4 F4", "E2: B3 E4 G#4", "A1: A3 C4 E4"]
    b = ["F2: A3 C4 F4", "G2: B3 D4 G4", "E2: B3 E4 G4", "A1: A3 C4 E4", "D2: A3 D4 F4", "Bb1: Bb3 D4 F4", "E2: B3 E4 G#4", "E2: B3 D4 G#4"]
    m1 = ["E5:0 A5:0.5 C6:1", "Bb5:0 F5:1.5", "A5:0.5 C6:1 F5:1.5", "D5:0 B4:2", "E5:0 C5:0.5 A4:1", "F5:0 A5:1 D5:2", "G#4:0 B4:0.5 E5:1", "A4:0 E4:2"]
    m2 = ["C5:0 E5:0.5 A5:1 E5:3", "F5:0 D5:1.5 Bb4:3", "C6:0 A5:0.5 F5:1 C5:2.5", "B4:0 D5:1 G5:2", "E5:0 A5:1.5 C6:2.5", "D6:0 F5:0.5 A5:2", "B5:0 G#5:1.5 E5:2.5", "A5:0 E5:2"]
    m3 = ["A5:0 C6:1 A5:1.5 F5:2.5", "B5:0 G5:1 D5:2.5", "G5:0 B5:1 E6:2", "C6:0 A5:1.5 E5:3", "F5:0 A5:0.5 D6:1.5 A5:3", "Bb5:0 F5:1 D5:2", "E5:0 G#5:1 B5:2", "D6:0 B5:1 G#5:2"]
    compose("cavern", 104, a + a + b + a, m1 + m2 + m3 + m1, kalimba, flute, glass, "k..w..t.k.w.t.w.", "k..w..t.ttw.tttt", (0, 2, 1, 3, 0, 2, 3, 1), 3.6, "0..5..1.")


def ember():
    """G minor at a determined pace. Drums from below."""
    a = ["G1: Bb3 D4 G4", "G1: Bb3 D4 G4", "Eb2: Bb3 Eb4 G4", "F2: A3 C4 F4", "G1: Bb3 D4 G4", "C2: C4 Eb4 G4", "D2: A3 D4 F#4", "D2: C4 D4 F#4"]
    b = ["Eb2: Bb3 Eb4 G4", "F2: A3 C4 F4", "Bb1: Bb3 D4 F4", "G1: Bb3 D4 G4", "Eb2: Bb3 Eb4 G4", "C2: C4 Eb4 G4", "D2: A3 D4 F#4", "D2: C4 D4 F#4"]
    m1 = ["G4:0 D5:1 G5:1.5 Bb5:2.5", "A5:0 G5:0.5 D5:2", "Bb5:0 G5:1 Eb5:2", "F5:0 A5:1 C6:2 A5:3", "D6:0 Bb5:1 G5:1.5", "C6:0 Eb6:1.5 C6:3", "A5:0 F#5:1 D5:2", "F#5:0 A5:1 C6:2"]
    m2 = ["G5:0 D5:1 Bb4:2 D5:3", "G5:0.5 F5:1.5 D5:2.5", "Eb6:0 Bb5:1 G5:2", "A5:0 C6:0.5 F6:1.5", "D6:0 G5:1 Bb5:2 D6:2.5", "Eb6:0 C6:1 G5:2", "F#5:0 A5:0.5 D6:1.5", "C6:0 A5:1 F#5:2"]
    m3 = ["G5:0 Bb5:0.5 Eb6:1 D6:2.5", "C6:0 A5:1 F5:2", "D6:0 F6:0.5 D6:1.5 Bb5:3", "A5:0 G5:0.5 D5:1.5", "Bb5:0 Eb6:1 G6:2", "F6:0 Eb6:0.5 C6:1.5 G5:3", "A5:0 D6:1 F#6:2", "A5:0 C6:0.5 D6:1 F#5:2"]
    compose("ember", 120, a + a + b + a, m1 + m2 + m3 + m1, synth, strings, pluck, "k.t.k.t.s.t.k.tt", "k.t.k.t.s.tss.ss", (0, 0, 1, 0, 2, 0, 3, 2), 2.0, "0.000.01", lead_gain=.2)


def sky():
    """C major. Quick, light and glad to be up here."""
    a = ["C2: G3 C4 E4", "G1: G3 B3 D4", "A1: A3 C4 E4", "F2: A3 C4 F4", "C2: G3 C4 E4", "E2: G3 B3 E4", "F2: A3 C4 F4", "G1: G3 B3 D4"]
    b = ["F2: A3 C4 F4", "G1: G3 B3 D4", "E2: G3 B3 E4", "A1: A3 C4 E4", "D2: A3 D4 F4", "G1: G3 B3 D4", "C2: G3 C4 E4", "G1: G3 B3 F4"]
    m1 = ["G5:0 C6:0.5 E6:1.5 D6:2.5", "B5:0 D6:1 G5:2", "C6:0 E6:0.5 A5:1.5", "G5:0 F5:1 C5:2", "E5:0 G5:1 C6:2 D6:3", "E6:0 B5:1.5", "A5:0 C6:0.5 F6:1.5 E6:2.5", "D6:0 G5:1.5 B5:2.5"]
    m2 = ["C6:0 E6:0.5 G6:1 C6:2", "B5:0 G5:1 D5:2", "E5:0 A5:1 G5:2 E5:3", "F5:0 A5:1.5 G5:2.5", "G5:0 E5:0.5 C5:1.5 E5:3", "G5:0 B5:1 E6:2", "F6:0 E6:1 C6:2 A5:3", "D6:0 B5:1 G5:2"]
    m3 = ["A5:0 C6:0.5 F6:1 E6:2 C6:3", "D6:0 B5:0.5 G5:1.5 D5:3", "E5:0 G5:0.5 B5:1 E6:2", "C6:0 A5:1.5 E5:3", "D6:0 F6:0.5 D6:1 A5:2", "B5:0 D6:0.5 G6:1.5", "E6:0 C6:0.5 G5:1 E5:2", "D5:0 G5:0.5 B5:1 F6:2"]
    compose("sky", 126, a + a + b + a, m1 + m2 + m3 + m1, flute, strings, kalimba, "k.h.s.hkk.h.s.h.", "k.h.s.hkk.s.ssss", (0, 1, 2, 1, 3, 2, 1, 2), 1.9, "0.1.0.5.", lead_gain=.2)


def candy():
    """F major. A music box that ate too much sugar."""
    a = ["F2: A3 C4 F4", "D2: A3 D4 F4", "G2: Bb3 D4 G4", "C2: G3 C4 E4", "F2: A3 C4 F4", "D2: A3 D4 F4", "Bb1: Bb3 D4 F4", "C2: G3 Bb3 E4"]
    b = ["Bb1: Bb3 D4 F4", "Bb1: Bb3 Db4 F4", "F2: A3 C4 F4", "D2: A3 D4 F#4", "G2: Bb3 D4 G4", "C2: G3 Bb3 E4", "F2: A3 C4 F4", "C2: G3 Bb3 E4"]
    m1 = ["A5:0 C6:0.5 A5:1 F5:1.5 C5:2.5", "D5:0 F5:0.5 A5:1 D6:2", "Bb5:0 G5:0.5 D5:1 G5:2.5", "E5:0 G5:0.5 C6:1 E5:2.5", "F5:0 A5:0.5 C6:1 F6:2", "D6:0 A5:0.5 F5:1 A5:2.5", "Bb5:0 D6:0.5 F6:1 D6:2", "C6:0 Bb5:0.5 G5:1 E5:2"]
    m2 = ["F6:0 E6:0.5 C6:1 A5:2", "D6:0 C6:0.5 A5:1 F5:2", "G5:0 Bb5:0.5 D6:1 Bb5:2", "C6:0 G5:0.5 E5:1 G5:2.5", "A5:0 F5:0.5 A5:1 C6:1.5 F6:2.5", "D6:0 F6:0.5 D6:1 A5:2", "Bb5:0 A5:0.5 Bb5:1 D6:2", "E6:0 D6:0.5 C6:1 Bb5:2 G5:3"]
    m3 = ["D6:0 F6:1 D6:1.5 Bb5:2.5", "Db6:0 F6:1 Db6:1.5 Bb5:2.5", "C6:0 A5:1 F5:2", "F#5:0 A5:0.5 D6:1 C6:2", "Bb5:0 D6:0.5 G6:1 D6:2.5", "E6:0 C6:1 Bb5:2", "A5:0 F5:0.5 C5:1 F5:2", "E5:0 G5:0.5 Bb5:1 C6:2"]
    compose("candy", 132, a + a + b + a, m1 + m2 + m3 + m1, musicbox, flute, pluck, "k.h.c.h.k.k.c.h.", "k.h.c.h.kkc.cccc", (0, 2, 1, 2, 3, 2, 1, 2), 1.6, "0.5.1.5.", lead_gain=.34)


def clockwork():
    """E minor. Everything ticks, nothing waits."""
    a = ["E2: B3 E4 G4", "E2: B3 E4 G4", "C2: C4 E4 G4", "D2: A3 D4 F#4", "E2: B3 E4 G4", "A1: A3 C4 E4", "B1: B3 D#4 F#4", "B1: A3 D#4 F#4"]
    b = ["G2: B3 D4 G4", "D2: A3 D4 F#4", "A1: A3 C4 E4", "E2: B3 E4 G4", "C2: C4 E4 G4", "G2: B3 D4 G4", "F#2: A3 C4 E4", "B1: A3 D#4 F#4"]
    m1 = ["E5:0 G5:0.5 B5:1 G5:1.5 E5:2 B4:3", "E5:0 F#5:0.5 G5:1 E5:2", "C6:0 B5:0.5 G5:1 E5:2", "D6:0 A5:0.5 F#5:1 D5:2", "B5:0 G5:0.5 E5:1 G5:2 B5:3", "C6:0 E6:0.5 C6:1 A5:2", "D#6:0 B5:0.5 F#5:1 B5:2", "A5:0 F#5:0.5 D#5:1 B4:2"]
    m2 = ["E6:0 B5:0.5 G5:1 B5:2", "E6:0 D6:0.5 B5:1 G5:2 E5:3", "G5:0 C6:0.5 E6:1 C6:2", "F#6:0 D6:0.5 A5:1 D6:2.5", "E6:0 B5:1 G5:2 B5:3", "A5:0 C6:0.5 E6:1 A5:2.5", "F#5:0 B5:0.5 D#6:1 F#6:2", "B5:0 A5:0.5 F#5:1 D#5:2"]
    m3 = ["G5:0 B5:1 D6:2 G6:3", "F#6:0 D6:1 A5:2", "E6:0 C6:1 A5:2 C6:3", "B5:0 G5:1 E5:2", "E6:0 G6:1 E6:2 C6:3", "D6:0 B5:1 G5:2", "A5:0 C6:0.5 E6:1.5 C6:3", "D#6:0 F#6:1 B5:2"]
    compose("clockwork", 116, a + a + b + a, m1 + m2 + m3 + m1, pluck, strings, musicbox, "k.w.w.w.s.w.w.wh", "k.w.w.w.s.s.sswh", (0, 3, 1, 3, 2, 3, 1, 3), 1.8, "0.0.1.0.", lead_gain=.3)


def cosmic():
    """F sharp minor. Slow light, fast stars."""
    a = ["F#1: A3 C#4 F#4", "D2: A3 D4 F#4", "A1: A3 C#4 E4", "E2: B3 E4 G#4", "F#1: A3 C#4 F#4", "D2: A3 D4 F#4", "B1: B3 D4 F#4", "C#2: B3 C#4 F4"]
    b = ["D2: A3 D4 F#4", "E2: B3 E4 G#4", "C#2: G#3 C#4 E4", "F#1: A3 C#4 F#4", "D2: A3 D4 F#4", "A1: A3 C#4 E4", "B1: B3 D4 F#4", "C#2: B3 C#4 F4"]
    m1 = ["C#5:0 F#5:1.5 A5:3", "F#5:0 D5:2", "E5:0 A5:1.5 C#6:3", "B5:0 G#5:2", "A5:0 C#6:1.5 F#6:3", "D6:0 A5:2", "B5:0 D6:1 F#5:2.5", "G#5:0 F5:2"]
    m2 = ["F#5:0 A5:0.5 C#6:1.5 A5:3", "D6:0 F#5:1.5 A5:2.5", "C#6:0 E6:1.5 A5:3", "G#5:0 B5:1 E6:2.5", "F#6:0 C#6:1.5 A5:3", "D6:0 F#6:1.5", "D6:0 B5:1 F#5:2 B5:3", "C#6:0 G#5:2"]
    m3 = ["A5:0 D6:1 F#6:2.5", "E6:0 B5:1.5 G#5:3", "G#5:0 C#6:1 E6:2.5", "C#6:0 A5:1.5 F#5:3", "D6:0 F#6:1 A6:2.5", "E6:0 C#6:1.5 A5:3", "D6:0 B5:1 F#5:2.5", "F5:0 G#5:1 C#6:2.5"]
    compose("cosmic", 108, a + a + b + a, m1 + m2 + m3 + m1, synth, strings, synth, "k...h.h.c..kh.h.", "k...h.h.c.cchhoo", (0, 1, 2, 3, 0, 1, 2, 3), 3.8, "0..0..0.", lead_gain=.17, pad_gain=.065)


SONGS = {song.__name__: song for song in (title, forest, frost, cavern, ember, sky, candy, clockwork, cosmic)}

if __name__ == "__main__":
    for chosen in sys.argv[1:] or SONGS:
        SONGS[chosen]()
