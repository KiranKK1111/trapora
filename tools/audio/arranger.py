"""Turns a written theme with chords into an arrangement for a small orchestra.

Melodies use a short form of LilyPond's relative notation: "d4 f8 e d2 | ..." Every note lies as close as possible to
the one before, ' and , move it by an octave. "#" and "b" follow the letter, "r" is a rest, "_" holds the last note on,
and lengths (4 is a beat, 8 half a beat, "." half as long again, "t" a third of the next longer) stay until changed.
"""
import itertools
import re
from dataclasses import dataclass, field

import numpy as np

import grooves
from orchestra import INSTRUMENTS, Part, fit

LETTERS = {"c": 0, "d": 2, "e": 4, "f": 5, "g": 7, "a": 9, "b": 11}
MODES = {
    "major": (0, 2, 4, 5, 7, 9, 11), "minor": (0, 2, 3, 5, 7, 8, 10), "harmonic": (0, 2, 3, 5, 7, 8, 11), "dorian": (0, 2, 3, 5, 7, 9, 10),
    "lydian": (0, 2, 4, 6, 7, 9, 11), "mixolydian": (0, 2, 4, 5, 7, 9, 10), "phrygian_dominant": (0, 1, 4, 5, 7, 8, 10),
}
QUALITIES = {
    "": (0, 4, 7), "m": (0, 3, 7), "7": (0, 4, 7, 10), "M7": (0, 4, 7, 11), "m7": (0, 3, 7, 10), "6": (0, 4, 7, 9), "m6": (0, 3, 7, 9),
    "dim": (0, 3, 6), "dim7": (0, 3, 6, 9), "m7b5": (0, 3, 6, 10), "aug": (0, 4, 8), "sus4": (0, 5, 7), "sus2": (0, 2, 7), "7sus4": (0, 5, 7, 10),
    "add9": (0, 2, 4, 7), "madd9": (0, 2, 3, 7), "9": (0, 2, 4, 10), "M9": (0, 2, 4, 11), "m9": (0, 2, 3, 10), "7b9": (0, 1, 4, 10), "5": (0, 7),
}


@dataclass
class Chord:
    name: str
    start: float
    length: float
    root: int
    tones: tuple
    bass: int

    @property
    def classes(self):
        return {(self.root + tone) % 12 for tone in self.tones}


@dataclass
class Note:
    start: float
    length: float
    pitch: int


@dataclass
class Song:
    """A theme and who plays it. Sections are named by letters; `form` puts them in order."""
    key: str
    mode: str
    tempo: float
    chords: dict  # Section letter: "Dm | Bb F/A | ..."
    melody: dict  # Section letter: notes. A section with "2" added ("A2") is its second ending: only the last bars.
    leads: list  # One per section of the form: "flute" or "flute+violins".
    pad: str = "strings"
    figure: list = field(default_factory=list)  # Per section: "harp: 0 2 4 5 ..." or "". The last one repeats.
    bass: str = "basses: 0 . . . . . . ."
    ostinato: list = field(default_factory=list)
    counter: str = "cello"
    top: str = "violins"
    groove: str = "march"
    form: str = "AABA"
    beats: int = 4
    swing: float = .5  # Where the second eighth falls within a beat.
    hall: float = 2.4
    bright: float = 1.0
    levels: dict = field(default_factory=dict)  # Changes to the balance, in decibels.


BALANCE = {"lead": -19.5, "lead2": -23.5, "pad": -27.5, "figure": -25.0, "bass": -24.0, "ostinato": -24.5, "drums": -21.5, "counter": -23.5, "harmony": -23.0, "top": -26.0, "color": -29.0}
PADS = {  # Who plays which of the four voices, from low to high.
    "strings": ("celli", "violas", "violins2", "violins2"), "warm": ("warm_pad",) * 4, "choir": ("choir",) * 4, "voices": ("voices",) * 4,
    "horns": ("horns", "horns", "violas", "violins2"), "synth": ("synth_strings",) * 4, "woods": ("bassoon", "clarinet", "clarinet", "oboe"),
    "accordion": ("accordion",) * 4, "mixed": ("celli", "violas", "choir", "choir"), "electric": ("warm_pad", "warm_pad", "synth_strings", "synth_strings"),
}


def _pitch_class(text):
    return (LETTERS[text[0].lower()] + text.count("#") - text[1:].count("b")) % 12


def parse_chords(text, start, beats):
    found = []
    for index, bar in enumerate(text.split("|")):
        names = bar.split()
        for place, name in enumerate(names):
            match = re.fullmatch(r"([A-G][#b]?)([^/]*)(?:/([A-G][#b]?))?", name)
            assert match and match[2] in QUALITIES, f"unknown chord {name}"
            length = beats / len(names) if beats != 3 or len(names) != 2 else (2, 1)[place]
            offset = place * beats / len(names) if beats != 3 or len(names) != 2 else (0, 2)[place]
            root = _pitch_class(match[1])
            found.append(Chord(name, start + index * beats + offset, length, root, QUALITIES[match[2]], _pitch_class(match[3]) if match[3] else root))
    return found


def parse_melody(text, start, beats):
    notes, last, length = [], (0, 5), 1.0  # The first note lies close to the C above middle C.
    at = start
    for index, bar in enumerate(text.split("|")):
        for word in bar.split():
            match = re.fullmatch(r"([a-g][#b]?|r|_)([',]*)(\d+t?\.?)?", word)
            assert match, f"cannot read {word!r}"
            if match[3]:
                digits = re.match(r"\d+", match[3])[0]
                length = 4 / int(digits) * (1.5 if match[3].endswith(".") else 1) * (2 / 3 if "t" in match[3] else 1)
            if match[1] == "_":
                notes[-1].length += length
            elif match[1] != "r":
                letter = "cdefgab".index(match[1][0])
                octave = min(range(last[1] - 1, last[1] + 2), key=lambda o: abs(o * 7 + letter - last[1] * 7 - last[0]))
                octave += match[2].count("'") - match[2].count(",")
                last = (letter, octave)
                notes.append(Note(at, length, 12 * (octave + 1) + LETTERS[match[1][0]] + match[1].count("#") - match[1][1:].count("b")))
            at += length
        wanted = start + (index + 1) * beats
        assert abs(at - wanted) < 1e-6, f"bar {index + 1} has {at - wanted + beats:g} beats: {bar}"
        at = wanted
    return notes


def _best_path(options, cost, step):
    """The cheapest way through a list of choices, one per place (Viterbi)."""
    totals, back = [np.array([cost(0, item) for item in options[0]])], []
    for place in range(1, len(options)):
        moves = np.array([[step(old, new, place) for old in options[place - 1]] for new in options[place]])
        sums = moves + totals[-1]
        back.append(np.argmin(sums, axis=1))
        totals.append(np.min(sums, axis=1) + np.array([cost(place, item) for item in options[place]]))
    at = int(np.argmin(totals[-1]))
    path = [at]
    for links in reversed(back):
        path.append(int(links[path[-1]]))
    return [options[place][index] for place, index in enumerate(reversed(path))]


def _during(notes, start, length):
    return [note for note in notes if note.start < start + length - 1e-6 and note.start + note.length > start + 1e-6]


def voice_chords(chords, melody, count=4, low=50, high=74, middle=62):
    """Close voicings in which every voice moves as little as possible."""
    options = []
    for chord in chords:
        sung = [note.pitch for note in _during(melody, chord.start, chord.length) if note.length >= 1]
        found = []
        pool = [pitch for pitch in range(low, high + 1) if pitch % 12 in chord.classes]
        for voicing in itertools.combinations(pool, count):
            gaps = np.diff(voicing)
            if gaps.max() > 9 or gaps.min() < 1 or (voicing[0] < 57 and gaps[0] < 3):
                continue
            has = {pitch % 12 for pitch in voicing}
            missing = [tone for tone in chord.tones if (chord.root + tone) % 12 not in has]
            strain = sum(.8 if tone == 7 else 1.5 if tone == 0 else 6 for tone in missing)
            strain += .25 * abs(np.mean(voicing) - middle) + 1.5 * np.sum(gaps == 1) + .5 * np.sum(gaps == 2)
            third = [pitch for pitch in voicing if (pitch - chord.root) % 12 in (3, 4)]
            strain += 2.5 * max(len(third) - 1, 0)
            strain += 2.5 * sum(abs(pitch - other) in (1, 13) for pitch in voicing for other in sung)
            found.append((strain, voicing))
        assert found, f"no voicing for {chord.name}"
        options.append([(voicing, strain) for strain, voicing in sorted(found)[:36]])

    def step(old, new, _):
        a, b = np.array(old[0]), np.array(new[0])
        moves = b - a
        hollow = sum(1 for i in range(count) for j in range(i) if moves[i] == moves[j] != 0 and (a[i] - a[j]) % 12 in (0, 7))
        return .45 * np.sum(np.abs(moves)) + .5 * np.max(np.abs(moves)) + 1.2 * hollow

    return [item[0] for item in _best_path(options, lambda _, item: item[1], step)]


def write_counter(chords, melody, scale, center, beats):
    """A calm second melody: it moves by step from chord to chord and stays out of the way of the first."""
    places = []
    for chord in chords:
        half = beats / 2 if beats == 4 and chord.length > 2 else chord.length
        places += [(chord, chord.start + half * i, half) for i in range(int(round(chord.length / half)))]
    options = [[pitch for pitch in range(center - 9, center + 10) if pitch % 12 in chord.classes] for chord, _, _ in places]
    sung = [_during(melody, start, length) for _, start, length in places]

    def cost(place, pitch):
        chord, _, _ = places[place]
        color = .0 if (pitch - chord.root) % 12 in (3, 4, 10, 11) else .5
        clash = sum(note.length * (3 if abs(pitch - note.pitch) in (1, 13) else .8 if (pitch - note.pitch) % 12 == 0 else 0) for note in sung[place])
        return color + clash + .12 * abs(pitch - center)

    def step(old, new, place):
        leap = abs(new - old)
        walk = 1.0 if leap == 0 else 0 if leap <= 2 else .8 if leap <= 4 else 2 if leap <= 7 else 6
        if sung[place] and sung[place - 1]:
            theirs = sung[place][0].pitch - sung[place - 1][0].pitch
            walk += .5 if theirs * (new - old) > 0 else 0
        return walk

    line = _best_path(options, cost, step)
    notes = []
    for index, ((chord, start, length), pitch) in enumerate(zip(places, line)):
        if notes and notes[-1].pitch == pitch and notes[-1].length < beats * 2 - .1:
            notes[-1].length += length
            continue
        notes.append(Note(start, length, pitch))
        following = line[index + 1] if index + 1 < len(line) else pitch
        between = [p for p in range(min(pitch, following) + 1, max(pitch, following)) if p % 12 in scale]
        if length >= 2 and 3 <= abs(following - pitch) <= 4 and between:  # Walk over the gap.
            passing = min(between, key=lambda p: abs(p - (pitch + following) / 2))
            notes[-1].length -= length / 4
            notes.append(Note(start + length * .75, length / 4, passing))
    return notes


def harmonize(notes, chords, scale):
    """A second voice below the melody, mostly in thirds and sixths."""
    options, facts = [], []
    for note in notes:
        chord = chord_at(chords, note.start)
        found = [pitch for pitch in range(note.pitch - 9, note.pitch - 2) if pitch % 12 in scale | chord.classes]
        options.append(found or [note.pitch - 12])
        facts.append((note, chord))

    def cost(place, pitch):
        note, chord = facts[place]
        apart = note.pitch - pitch
        strain = {3: 0, 4: 0, 8: .3, 9: .3, 5: 1.0, 7: 1.3, 6: 1.8}.get(apart, 3)
        if pitch % 12 not in chord.classes:
            strain += 3.5 if note.length >= 1 else .8
            strain += 1.2 if (pitch - 1) % 12 in chord.classes else 0
        return strain

    def step(old, new, place):
        mine, theirs = new - old, notes[place].pitch - notes[place - 1].pitch
        return .18 * abs(mine) + .1 * abs(mine - theirs)

    return [Note(note.start, note.length, pitch) for note, pitch in zip(notes, _best_path(options, cost, step))]


def chord_at(chords, beat):
    return next(chord for chord in reversed(chords) if chord.start <= beat + 1e-6)


def _pattern(text):
    """Bars of steps, such as "0 2 [135] - ." A dash holds the last tone, a dot is silence, a trailing ! an accent."""
    return [bar.split() for bar in text.split("|")]


def _spread(chord, base, top):
    """All tones of a chord from a base upwards, to climb on."""
    return [pitch for pitch in range(base, top + 1) if pitch % 12 in chord.classes]


def play_pattern(part, text, chords, start, bars, beats, base, force):
    lines = _pattern(text)
    top = INSTRUMENTS[part.sound].high
    for bar in range(bars):
        steps = lines[bar % len(lines)]
        size = beats / len(steps)
        for index, word in enumerate(steps):
            if word in ".-":
                continue
            held = size
            for later in steps[index + 1:]:
                if later != "-":
                    break
                held += size
            at = start + bar * beats + index * size
            ladder = _spread(chord_at(chords, at), base, top)
            accent = .09 if word.endswith("!") else 0
            place = index * size
            beat = .07 if place == 0 else .02 if place % 1 == 0 else -.05
            rungs = [int(digit) for digit in re.sub(r"[^0-9]", "", word)]
            for order, rung in enumerate(rungs):
                pitch = ladder[min(rung, len(ladder) - 1)]
                part.add(at + order * .012, held * (.98 if held > size else .92), pitch, force + accent + beat - .03 * (len(rungs) > 1))


def play_bass(part, text, chords, start, bars, beats, force):
    """0 is the bass of the chord, 1 its root, 5 the fifth, 8 the octave, 3 the third, a a step towards the next chord."""
    lines = _pattern(text)
    low = max(INSTRUMENTS[part.sound].low, 28)
    for bar in range(bars):
        steps = lines[bar % len(lines)]
        size = beats / len(steps)
        for index, word in enumerate(steps):
            if word in ".-":
                continue
            held = size
            for later in steps[index + 1:]:
                if later != "-":
                    break
                held += size
            at = start + bar * beats + index * size
            chord = chord_at(chords, at)
            home = low + (chord.bass - low) % 12
            if home > low + 13:
                home -= 12
            word = word.rstrip("!")
            if word == "a":
                after = next((c for c in chords if c.start > at + 1e-6), chords[0])
                goal = low + (after.bass - low) % 12
                pitch = goal - 1 if (goal - 1) % 12 in chord.classes or goal > home else goal + 2
            elif word == "8":
                pitch = home + 12
            elif word in "35":
                wanted = next((tone for tone in chord.tones if tone in ((3, 4, 5, 2) if word == "3" else (7, 6, 8))), 0)
                pitch = low + (chord.root + wanted - low) % 12
                pitch += 12 if pitch < home and home - pitch > 6 else 0
            else:
                pitch = home
            part.add(at, held * .94, pitch, force + (.08 if index == 0 else 0))


def _shape(note, start, bars, beats, force):
    """How loud a melody is while it is sung: phrases of four bars rise and fall, high and long notes bloom."""
    phrase = ((note.start - start) / beats % 4) / 4
    arch = np.sin(np.pi * min(phrase * 1.15 + .08, 1))
    return force * (.74 + .2 * arch) + .004 * (note.pitch - 76)


def play_melody(part, notes, start, bars, beats, force):
    player = INSTRUMENTS[part.sound]
    shift = _octave(notes, player)
    for index, note in enumerate(notes):
        loud = float(np.clip(_shape(note, start, bars, beats, force), .3, 1))
        following = notes[index + 1] if index + 1 < len(notes) else None
        joined = following is not None and abs(following.start - note.start - note.length) < .01
        length = note.length * .93
        if joined and following.pitch != note.pitch:
            length = note.length + (.03 if player.held else .15)
        on_beat = .05 if note.start % 1 == 0 else 0
        part.add(note.start, length, note.pitch + shift, loud + on_beat - .04)
        if player.held:
            part.expression.append((note.start, loud))
            if note.length >= 1.5:  # Long notes swell and then give way.
                part.expression += [(note.start + note.length * step / 8, loud * (1 + .16 * np.sin(np.pi * min(step / 5.5, 1)) - .12 * max(step - 5, 0) / 3)) for step in range(1, 8)]


def _octave(notes, player):
    if not notes:
        return 0
    pitches = [note.pitch for note in notes]

    def strain(shift):
        outside = sum(max(player.low - p - shift, 0) + max(p + shift - player.high, 0) for p in pitches)
        return 10 * outside + abs(np.mean(pitches) + shift - player.center)

    return min((-24, -12, 0, 12, 24), key=strain)


def play_pad(parts, sounds, voicings, chords, sections, beats, force):
    """Held chords. A voice that stays on its note keeps sounding, and everyone breathes together."""
    total = chords[-1].start + chords[-1].length
    borders = {start for _, start, _ in sections}
    for voice in range(4):
        part = parts(sounds[voice])
        notes = []
        for chord, voicing in zip(chords, voicings):
            if notes and notes[-1].pitch == voicing[voice] and chord.start not in borders and notes[-1].length < beats * 2:
                notes[-1].length += chord.length
            else:
                notes.append(Note(chord.start, chord.length, voicing[voice]))
        for note in notes:
            part.add(note.start, note.length + .05, note.pitch, .62)
    for sound in set(sounds):
        part = parts(sound)
        if not part.expression:
            for step in range(int(total * 2)):
                beat = step / 2
                index = max(i for i, (_, start, _) in enumerate(sections) if start <= beat)
                wave = np.sin(np.pi * ((beat / beats) % 4) / 4)
                part.expression.append((beat, force * (.6 + .06 * index + .2 * wave)))


class Arrangement:
    def __init__(self, song):
        self.song = song
        self.parts = {}
        beats = song.beats
        self.chords, self.notes, self.sections = [], [], []
        at, seen = 0, {}
        for letter in song.form:
            chords = parse_chords(song.chords[letter], at, beats)
            melody = parse_melody(song.melody[letter], at, beats)
            seen[letter] = seen.get(letter, 0) + 1
            ending = song.melody.get(f"{letter}{seen[letter]}")
            bars = len(song.chords[letter].split("|"))
            assert len(song.melody[letter].split("|")) == bars, f"section {letter}: chords and melody differ in length"
            if ending:
                count = len(ending.split("|"))
                cut = at + (bars - count) * beats
                melody = [note for note in melody if note.start < cut - 1e-6] + parse_melody(ending, cut, beats)
                changed = song.chords.get(f"{letter}{seen[letter]}")
                if changed:
                    chords = [chord for chord in chords if chord.start < cut - 1e-6] + parse_chords(changed, cut, beats)
            self.sections.append((letter, at, bars))
            self.chords += chords
            self.notes.append(melody)
            at += bars * beats
        self.beats = at
        self.seconds = fit(at * 60 / song.tempo)
        self.tempo = at * 60 / self.seconds
        tonic = _pitch_class(song.key)
        self.scale = {(tonic + tone) % 12 for tone in MODES[song.mode]}

    def part(self, sound, layer, role):
        key = (sound, layer, role)
        if key not in self.parts:
            level = BALANCE[role] + self.song.levels.get(role, 0)
            self.parts[key] = Part(sound, layer, level)
        return self.parts[key]

    def arrange(self):
        song = self.song
        melody = [note for section in self.notes for note in section]
        voicings = voice_chords(self.chords, melody)
        if song.pad:
            play_pad(lambda sound: self.part(sound, "calm", "pad"), PADS[song.pad], voicings, self.chords, self.sections, song.beats, .85)
        counter = write_counter(self.chords, melody, self.scale, INSTRUMENTS[song.counter].center, song.beats)
        top = write_counter(self.chords, melody, self.scale, 81, song.beats) if song.top else []
        last = len(self.sections) - 1
        for index, ((letter, start, bars), notes) in enumerate(zip(self.sections, self.notes)):
            force = (.72, .78, .84, .9, .8, .9)[min(index, 5)] if index < last else .9
            end = start + bars * song.beats
            for place, lead in enumerate(song.leads[index].split("+")):
                play_melody(self.part(lead, "calm", "lead" if place == 0 else "lead2"), notes, start, bars, song.beats, force)
            for figure in _choose(song.figure, index).split("&"):
                if figure.strip():
                    sound, text = figure.strip().split(":")
                    play_pattern(self.part(sound, "calm", "figure"), text, self.chords, start, bars, song.beats, _base(sound), force - .2)
            for figure in _choose(song.ostinato, index).split("&"):
                if figure.strip():
                    sound, text = figure.strip().split(":")
                    play_pattern(self.part(sound, "drive", "ostinato"), text, self.chords, start, bars, song.beats, _base(sound), force - .12)
            for line in song.bass.split("&"):
                sound, text = line.strip().split(":")
                play_bass(self.part(sound, "calm", "bass"), text, self.chords, start, bars, song.beats, force - .08)
            grooves.play(lambda kit, layer="drive": self.part(kit, layer, "drums"), song.groove, start, bars, song.beats, index, index == last)
            mine = [Note(note.start, note.length, note.pitch) for note in counter if start <= note.start < end]
            play_melody(self.part(song.counter, "peak", "counter"), mine, start, bars, song.beats, .82)
            second = harmonize(notes, self.chords, self.scale)
            sound = song.leads[index].split("+")[-1]
            if index % 2 == 1 or index == last:
                self._sing_below(sound, second, notes, start, bars)
            if song.top:
                high = [Note(note.start, note.length, note.pitch) for note in top if start <= note.start < end]
                play_melody(self.part(song.top, "peak", "top"), high, start, bars, song.beats, .7)
        for (sound, _, _), part in self.parts.items():
            if song.swing != .5 or sound in grooves.KITS:
                part.notes = [(_swing(start, song.swing), length, pitch, loud) for start, length, pitch, loud in part.notes]
            part.expression.sort()
        return list(self.parts.values())

    def _sing_below(self, sound, second, notes, start, bars):
        part = self.part(sound, "peak", "harmony")
        shift = _octave(notes, INSTRUMENTS[sound])
        moved = [Note(note.start, note.length, note.pitch + shift) for note in second]
        for note in moved:
            if note.pitch >= INSTRUMENTS[sound].low:
                part.add(note.start, note.length * .96, note.pitch, _shape(note, start, bars, self.song.beats, .8))
                part.expression.append((note.start, _shape(note, start, bars, self.song.beats, .8)))

    def find_clashes(self):
        """Long melody notes that do not belong to their chord, to be looked at."""
        found = []
        for section, (letter, start, _) in zip(self.notes, self.sections):
            for note in section:
                for chord in self.chords:
                    shared = min(note.start + note.length, chord.start + chord.length) - max(note.start, chord.start)
                    if shared >= 1 and note.pitch % 12 not in chord.classes:
                        above = (note.pitch - chord.root) % 12
                        harsh = (note.pitch - 1) % 12 in chord.classes or note.pitch % 12 not in self.scale
                        mild = above in (2, 9, 10, 11) and (note.pitch - 1) % 12 not in chord.classes
                        found.append((letter, int((max(note.start, chord.start) - start) / self.song.beats) + 1, chord.name, above, "HARSH" if harsh else "" if mild else "?"))
        return sorted(set(found))


def _choose(texts, index):
    return texts[min(index, len(texts) - 1)] if texts else ""


def _base(sound):
    """Where accompaniment starts to climb: an octave below the best place for melodies."""
    player = INSTRUMENTS[sound]
    return max(player.low, player.center - (24 if player.center - 24 >= 48 else 17 if player.center >= 66 else 9))


def _swing(beat, ratio):
    whole, part = divmod(beat, 1)
    return whole + (part / .5 * ratio if part < .5 else ratio + (part - .5) / .5 * (1 - ratio))
