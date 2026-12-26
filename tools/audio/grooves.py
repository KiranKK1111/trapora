"""Percussion for every kind of song. Each line is one bar for one drum; digits are how hard it is hit."""
from orchestra import KITS

DRUMS = {
    "kick": 36, "stick": 37, "snare": 38, "clap": 39, "low_tom": 43, "mid_tom": 47, "high_tom": 50, "hat": 42, "foot": 44, "open": 46, "crash": 49, "ride": 51,
    "tambourine": 54, "splash": 55, "cowbell": 56, "crash2": 57, "bongo_high": 60, "bongo_low": 61, "conga_slap": 62, "conga": 63, "conga_low": 64,
    "cabasa": 69, "maracas": 70, "guiro": 73, "claves": 75, "block_high": 76, "block_low": 77, "triangle_mute": 80, "triangle": 81, "shaker": 82, "sleigh": 83, "bell_tree": 84, "castanets": 85,
}
# Small instruments are recorded much louder than hats and drums.
STRENGTH = {"hat": 1.35, "foot": 1.3, "shaker": .7, "maracas": .7, "cabasa": .7, "tambourine": .72, "triangle": .7, "claves": .7, "block_high": .72, "block_low": .72, "castanets": .7}
# kit, a light bar for the first section, a full one for the others, the fill at the end of eight bars, and whether cymbals swell.
GROOVES = {
    "march": ("orchestra", {"kick": "6.......5.......", "snare": "..2.3.2...2.3.22", "triangle": "....3.......3..."},
              {"kick": "7.....3.6.......", "snare": "3.225.223.225.33", "tambourine": "..4...4...4...4.", "triangle": "4..............."}, {"snare": "5.335.3355355555", "kick": "7.......7...7..."}, True),
    "forest": ("room", {"shaker": "4.2.5.2.4.2.5.23", "kick": "6.........4....."},
               {"shaker": "4.2.6.2.4.2.6.23", "kick": "7.....4...5.....", "stick": "....5.......5...", "tambourine": "............3..."}, {"high_tom": "........5.5.....", "mid_tom": "..........5.55..", "low_tom": "..............66", "kick": "7......."}, True),
    "gentle": ("brush", {"shaker": "3.2.4.2.3.2.4.2.", "kick": "5..............."},
               {"shaker": "4.2.5.2.4.2.5.2.", "kick": "6.......4.4.....", "stick": "....4.......4..."}, {"triangle": "5...4...3...4...", "kick": "6......."}, True),
    "pop": ("room", {"hat": "4.2.4.2.4.2.4.2.", "kick": "7.......6.......", "stick": "....6.......6..."},
            {"hat": "5.3.5.3.5.3.5.3.", "kick": "8.....5.7.4.....", "snare": "....7..2.2..7...", "tambourine": "..3...3...3...3."}, {"snare": "....7...5.5.5566", "kick": "8.......7......."}, True),
    "bright": ("standard", {"hat": "4.3.4.3.4.3.4.3.", "kick": "7.......7.......", "snare": "....5.......5...", "tambourine": "..3...3...3...3."},
               {"hat": "5.4.5.4.5.4.5.4.", "kick": "8...5...7.5.....", "snare": "....7.......7..2", "tambourine": "3.5.3.5.3.5.3.5."}, {"snare": "7...5.557.557777", "kick": "8.......8......."}, True),
    "bounce": ("room", {"block_high": "..4...4...4...4.", "kick": "6.......6.......", "tambourine": "....4.......4..."},
               {"block_high": "..5...5...5..55.", "kick": "7.......7.......", "snare": "....5..2....5...", "tambourine": "..3.4.3...3.4.3."}, {"block_high": "5.5.5...5.5.5...", "block_low": "......5.......5.", "snare": "............5555"}, False),
    "brushes": ("brush", {"ride": "5...5.3.5...5.3.", "foot": "....5.......5...", "kick": "4.......4......."},
                {"ride": "6...6.4.6...6.4.", "foot": "....6.......6...", "kick": "5..3....5.......", "snare": "....5.2...2.5.2."}, {"snare": "4.3.4.3.5.4.5.6.", "kick": "6......."}, False),
    "ballad": ("room", {"shaker": "3.2.3.2.3.2.3.2.", "kick": "6..............."},
               {"hat": "4.2.4.2.4.2.4.2.", "kick": "7.........5.....", "stick": "........6.......", "triangle": "3..............."}, {"kick": "7.......", "mid_tom": "........4...5...", "low_tom": "..........5...6."}, True),
    "electric": ("electronic", {"hat": "4.2.4.2.4.2.4.23", "kick": "7.......7.......", "stick": "....5.......5..."},
                 {"hat": "4.355.354.355.35", "kick": "8.....5...7.....", "snare": "....7.......7...", "clap": "....4.......4...", "open": "..............4."}, {"snare": "....7...7..77.77", "kick": "8.......8......."}, True),
    "slow_wave": ("electronic", {"hat": "3.2.3.2.3.2.3.2.", "kick": "7..............."},
                  {"hat": "4.2.4.234.2.4.23", "kick": "8.......5.8.....", "stick": "........6.......", "shaker": "2.3.2.3.2.3.2.3."}, {"low_tom": "........5...5...", "mid_tom": "..........5...55", "kick": "8......."}, True),
    "tribal": ("room", {"conga": "5..3..5...3.5...", "conga_low": "....4.......4.5.", "shaker": "4.2.4.2.4.2.4.2."},
               {"conga": "6..3..6...3.6...", "conga_low": "....5.......5.6.", "conga_slap": "..3.....5.....3.", "shaker": "4.255.254.255.25", "kick": "8.....4.7......."}, {"conga": "6.6.....6.6.....", "conga_low": "....6.6.....6666", "kick": "8.......8......."}, True),
    "latin": ("room", {"claves": "5.....5.....5...", "maracas": "4.2.4.2.4.2.4.2.", "kick": "6.....4.6.....4."},
              {"claves": "6..6...6....6.6.", "maracas": "5.355.355.355.35", "conga": "..5...5...5...55", "conga_low": "....5.......5...", "kick": "7.....5.7.....5."}, {"bongo_high": "6.6.6...6.6.....", "bongo_low": "......6.....6666", "kick": "7......."}, False),
    "desert": ("room", {"tambourine": "5.2.4.2.5.2.4.2.", "bongo_low": "6.....4...5.....", "bongo_high": "...3....3...3..."},
               {"tambourine": "6.3.5.3.6.3.5.35", "bongo_low": "7.....5...6.....", "bongo_high": "...45..4.4..5.44", "kick": "8.......6......."}, {"bongo_high": "6.55....6.55....", "bongo_low": "....6.6.....6666", "kick": "8......."}, True),
    "taiko": ("orchestra", {"kick": "7.....5...6.....", "low_tom": "................"},
              {"kick": "8..5..6...7...5.", "snare": "..3...3...3.4.33", "tambourine": "....5.......5..."}, {"kick": "8.8.8...8.8.8888", "snare": "....5.55....5555"}, True),
    "storm": ("orchestra", {"kick": "7.....5.....5...", "snare": "......2.......22"},
              {"kick": "8.....6...6.....", "snare": "3.2.5.2.3.2.5.33", "tambourine": "....4.......4..."}, {"kick": "8.......8...8...", "snare": "3333444455556677"}, True),
    "ticking": ("room", {"block_high": "5...4...5...4...", "block_low": "..3...3...3...3.", "kick": "6.......5......."},
                {"block_high": "5...4...5...4...", "block_low": "..4...4...4...4.", "kick": "7.....4.6.......", "snare": "....5.......5..2", "triangle": "........4.......", "hat": "3.3.3.3.3.3.3.3."}, {"block_high": "5.5.5.5.5555....", "block_low": "............5555", "kick": "7......."}, True),
    "waltz": ("brush", {"kick": "6...........", "hat": "....4...4...", "triangle": "4..........."},
              {"kick": "7...........", "snare": "....4...4..2", "hat": "....5...5...", "tambourine": "....3...3..."}, {"kick": "7...........", "snare": "4...5.5.5555"}, True),
    "jig": ("room", {"kick": "7.....5.....", "tambourine": "..3.5...3.5.", "shaker": "4.2.4.2.4.2."},
            {"kick": "8.....6.....", "tambourine": "..4.6...4.6.", "shaker": "5.3.5.3.5.3.", "snare": "......5....."}, {"kick": "8.....8.....", "snare": "5.5.5.5.5555"}, False),
    "dark_waltz": ("orchestra", {"kick": "6...........", "triangle": "....3......."},
                   {"kick": "7...........", "snare": "....3...3..2", "triangle": "....4...4...", "castanets": "......3.3..."}, {"kick": "7...........", "snare": "3...4.4.4555"}, True),
    "chimes": ("orchestra", {"triangle": "4.......3......."}, {"triangle": "5...2...4...2...", "kick": "6.........4.....", "shaker": "2.2.3.2.2.2.3.2."}, {"kick": "6.......", "triangle": "5...4...3...5..."}, True),
}


def play(find_part, name, start, bars, beats, index, is_last):
    kit, light, full, fill, has_swells = GROOVES[name]
    part = find_part(kit)
    for bar in range(bars):
        at = start + bar * beats
        lines = light if index == 0 else full
        if bar == bars - 1 and index > 0:  # The fill replaces the snare and the drums; the rest carries on.
            lines = {drum: line for drum, line in lines.items() if drum not in ("kick", "snare", "stick", "clap", "conga", "conga_low", "conga_slap", "bongo_high", "bongo_low", "block_high", "block_low")} | fill
        for drum, line in lines.items():
            size = beats / (len(line) if len(line) > 8 or beats == 3 else 16)
            for step, hit in enumerate(line):
                if hit != ".":
                    loud = int(hit) / 9 * STRENGTH.get(drum, 1)
                    if bar % 2 == 1 and int(hit) <= 3 and step % 4 == 2:
                        loud *= .7
                    part.add(at + step * size, .2 if drum not in ("open", "triangle", "ride") else 1.5, DRUMS[drum], loud)
    cymbal = DRUMS["crash2" if kit == "orchestra" else "crash"]
    if index > 0:
        part.add(start, 4, cymbal, .42 if index == 1 else .55)
    if has_swells:  # A cymbal roll leads into the next section.
        end = start + bars * beats
        for step in range(16):
            part.add(end - 2 + step / 8, .3, cymbal, .06 + .3 * (step / 15) ** 1.6)
