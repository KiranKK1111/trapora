"""The themes of TRAPORA, written by hand, and who plays them. The notation is explained in arranger.py."""
from arranger import Song

SONGS = {
    # Warm and inviting: somebody opens a book of fairy tales.
    "title": Song("F", "major", 92, {
        "A": "F | C/E | Dm7 | Bb | F/A | Gm7 | C7sus4 | C7", "A2": "C7sus4 C7 | F",
        "B": "Bb | C/Bb | Am7 | Dm7 | Gm7 | A7 | Bb | C7sus4 C7"}, {
        "A": "c4 f8 g a2 | g4 c,8 e g2 | f4 a8 c d4. c8 | bb4 a8 g f4 d | c4 f8 a c4. a8 | bb4 a8 g d'4 bb | c2 g4 a | g2. r4", "A2": "a'4 g8 f g4 e | f2. r4",
        "B": "d'4. c8 bb4 d | e4. d8 c4 g | c4. bb8 a4 g | f4 a8 d f2 | d4 bb8 c d4. bb8 | c#4 a8 b c#4 e | f4. e8 d4 bb | c2 g4 r"},
        ["flute", "violin", "oboe", "violins+flute"], figure=["piano: 0 2 4 5 6 5 4 2", "piano: 0 2 4 5 6 5 4 2 & harp: . . . . 5 6 7 8"], bass="basses: 0 - - - - - 5 -",
        ostinato=["pizzicato: 0 . 2 . 3 . 2 .", "pizzicato: 0 2 . 3 . 2 4 ."], groove="gentle", hall=2.8),
    # A curious walk between tall trees.
    "forest": Song("D", "minor", 96, {
        "A": "Dm | C/E | F | Bb | Gm7 | Dm/A | A7sus4 | A7", "A2": "A7 | Dm", "B": "F | C | Gm | Dm | Bb | F/A | Gm7 | A7"}, {
        "A": "d4 a'8 g f4 e8 d | e4. f8 g4 c, | f4 c'8 bb a4 g8 f | d4. e8 f4 bb | a4 g8 f g4. d8 | f4 e8 d a'2 | d4. c#8 d4 e | c#2. r4", "A2": "c#'4 a8 b c#4 e | d2. r4",
        "B": "a'4. bb8 c4 f, | g4. a8 g4 e | bb'4 a8 g d'4 bb | a2 f4 d | d4 f8 g bb4 a8 g | a4 c8 d c4 a | bb4 d8 c bb4 g | a4 c#8 d e4 r"},
        ["clarinet", "flute", "oboe", "violins+flute"], figure=["harp: 0 2 3 4 5 4 3 2"], bass="basses_pizzicato: 0 . . . 5 . . .", ostinato=["pizzicato: 0 . 3 2 . 3 2 .", "pizzicato: 0 3 2 3 4 3 2 3"], groove="forest"),
    # Snow light, still and wide.
    "frost": Song("G", "lydian", 84, {
        "A": "G | A/G | G | A/G | Em7 | A | CM7 | D", "A2": "CM7 D | G", "B": "Em9 | Bm7 | CM7 | G/B | Am7 | Bm7 | C | Dsus4 D"}, {
        "A": "d'2 b4 g | c#2 a4 e | d'4 b8 c# d4 g | e2 c#4 a | b4 g8 a b4 d | c#4. b8 a4 e | g4 b8 c e4 d | a2. r4", "A2": "g'4 b a f# | g2. r4",
        "B": "g''4. f#8 e4 b | d4. c#8 b4 f# | g4 b8 d e4. d8 | d2 b4 g | c4. d8 e4 a | b4. a8 f#4 d | e4 g8 a g4 e | d2 a4 r"},
        ["celesta", "violin", "flute", "violins+celesta"], figure=["soft_piano: 0 2 4 3 5 4 3 2", "harp: 0 2 4 5 6 5 4 2"], bass="basses: 0 - - - - - - -", ostinato=["pizzicato: 0 . . 3 . . 4 .", "pizzicato: 0 . 3 2 . 4 3 ."],
        top="choir", groove="chimes", hall=3.4),
    # Something drips, something hums, and nobody can say what.
    "cavern": Song("A", "harmonic", 96, {
        "A": "Am | Am/G | FM7 | E7 | Am | Dm7 | Bm7b5 E7 | Am", "B": "F | G | Em | Am | Dm | G7 | CM7 | E7"}, {
        "A": "e4 a8 b c4 b8 a | g4. a8 e4 c | f4 a8 c e4 c | b4 g#8 a b2 | c4 b8 a e4 a | d4. c8 a4 f | a4 f8 d e4 g# | a2. r4",
        "B": "c'4. a8 f4 a | b4. g8 d4 g | g4 b8 d e4 b | c2 a4 e | f4 a8 d f4 d | b4 d8 f e4 d | e4. d8 c4 g | g#4 b8 d e4 r"},
        ["vibraphone", "clarinet", "flute", "violins+clarinet"], figure=["pizzicato: 0 . 2 3 . 2 4 ."], bass="basses_pizzicato: 0 . . 0 5 . a .", ostinato=["marimba: 0 . 2 3 . 2 3 .", "marimba: 0 3 2 3 4 3 2 3"],
        counter="bassoon", top="voices", groove="ticking", hall=3.2),
    # The mountain is awake.
    "ember": Song("G", "harmonic", 112, {
        "A": "Gm | Eb | F | D7 | Gm | Cm | D7sus4 | D7", "A2": "D7 | Gm", "B": "Eb | Bb | F | Cm | Eb | Bb/D | Cm | D7"}, {
        "A": "g'4 d8 g bb4. a8 | g4 eb8 g bb4 eb | c4. a8 f4 a | f#4 a8 c d4 c | bb4 g8 bb d4. c8 | eb4 c8 d eb4 g | g4. f8 d4 c | d2. r4", "A2": "a'4 f#8 g a4 f# | g2. r4",
        "B": "g'4. f8 eb4 g | f4. d8 bb4 d | c4 f8 g a4 f | g2 eb4 c | bb'4. a8 g4 bb | d4. c8 bb4 f | g4 c8 d eb4 c | d4 c8 a f#4 r"},
        ["horns", "violins", "trumpet", "violins+trumpet"], pad="horns", figure=["pizzicato_low: 0 . 2 3 0 . 3 2"], bass="basses: 0 - . 0 0 - 5 - & basses_pizzicato: 0 . . 0 0 . 5 .",
        ostinato=["violas_fast: 0 . 2 3 0 . 2 3", "violas_fast: 0 2 3 2 4 2 3 2 & celli_fast: 0 0 . 0 0 . 0 0"], counter="trombone", groove="taiko", hall=2.8),
    # Nothing above but light.
    "sky": Song("C", "major", 120, {
        "A": "C | G/B | Am7 | F | C/E | Dm7 | G7sus4 | G7", "A2": "F G7 | C", "A4": "F G7 | C", "B": "F | G | Em7 | Am | F | G | C/E | Dm7 G7"}, {
        "A": "g'4 c8 d e4. d8 | d4 b8 c d4 g, | c4 e8 g e4 c8 d | c2 a4 r | g4 c8 d e4 g | f4 e8 d a4 d | c4. d8 e4 f | d2. r4", "A2": "a'4 c b d | c2. r4", "A4": "a'4 c b d | c2. r4",
        "B": "a'4 c8 d c4 a | b4 d8 e d4 b | g4. a8 b4 e | c2 a4 r | a4 c8 f e4 d | d4 b8 d g4 f | e4. d8 c4 g | f4 a g b"},
        ["flute", "oboe", "violins", "flute+glockenspiel", "horns", "violins+flute"], form="AABABA", figure=["harp: 0 2 3 4 5 4 3 2"], bass="basses_pizzicato: 0 . . . 5 . . . & basses: 0 - - - - - - -",
        ostinato=["pizzicato: 0 . 3 . 2 . 3 .", "pizzicato: 0 2 . 3 . 2 4 . & violas_fast: 0 0 2 0 3 0 2 0"], counter="cello", groove="march", hall=2.4),
    # A sweet shop in which everything dances.
    "candy": Song("F", "major", 126, {
        "A": "F | Dm7 | Gm7 | C7 | F | D7 | Gm7 C7 | F", "B": "Bb | Bbm | F/A | D7 | G7 | C7 | Am7 D7 | G7 C7"}, {
        "A": "c'8 a f a c4 a8 c | d4 c8 a f4 r | d8 g bb a g4 bb | bb8 g e g c4 bb | a8 c f e c4 a | f#8 a d c a4 f# | g8 bb d bb c g e g | f4 c'8 f, f4 r",
        "B": "d'4 f8 d bb4 d | db4 f8 db bb4 r | c4 a8 c f4 c | c4 a8 f# d4 r | b'8 d f d b4 g | bb8 c e c bb4 g | a8 c e c f#, a c a | g b d b c e g r"},
        ["celesta", "clarinet", "xylophone", "flute+celesta", "clarinet", "piccolo+celesta"], form="AABABA", figure=["pizzicato: . 2 . 3 . 2 . 3"], bass="basses_pizzicato: 0 . . . 5 . . .",
        ostinato=["marimba: 0 . 3 . 2 . 3 .", "marimba: 0 2 3 2 4 2 3 2"], counter="bassoon", top="voices", groove="bounce", hall=1.8, levels={"pad": -2}),
    # Small wheels turning large ones.
    "clockwork": Song("E", "harmonic", 112, {
        "A": "Em | Am | D7 | GM7 | CM7 | F#m7b5 | B7 | Em", "B": "G | D/F# | Em | Bm/D | C | G/B | Am7 | B7"}, {
        "A": "b'8 g e g b4 e8 b | c4 b8 a e4 a | a8 f# d f# a4 d8 a | b4 a8 g d4 g | g8 e c e g4 c8 g | a4 g8 f# c4 e | d#8 f# a f# b4 a | g8 f# e4 r2",
        "B": "d'4 g8 f# g4 d | a4 d8 c# d4 a | g4 e8 g b4 e | d4 f#8 d b4 r | e4 g8 e c4 e | d4 g8 d b4 d | c4 e8 c a4 c | b4 d#8 f# a4 r"},
        ["harpsichord", "clarinet", "violin", "oboe+harpsichord", "violins+flute"], form="AABAB", figure=["pizzicato: 0 2 3 2 4 2 3 2"], bass="basses_pizzicato: 0 . 3 . 5 . a .",
        ostinato=["xylophone: 0 . 3 . 2 . 3 .", "xylophone: 0 3 2 3 4 3 2 3"], counter="cello", groove="ticking", hall=1.9),
    # Alone between the stars, and not afraid.
    "cosmic": Song("F#", "minor", 96, {
        "A": "F#m9 | DM7 | A | E | F#m7 | DM7 | Bm7 | C#7sus4 C#7", "B": "DM7 | E | C#m7 | F#m | DM7 | E | A | C#7"}, {
        "A": "c#4 f#8 a c#2 | a4. f#8 d4 a' | e'4. d8 c#4 a | b2 g#4 e | f#4 a8 c# e4. c#8 | d4 c#8 a f#2 | b4 d8 f# d4 b | c#2 b4 g#",
        "B": "f#'2 d4 a | g#4 b8 e g#2 | e4. b8 c#4 g# | a2 c#4 f# | f#4 d8 f# a4 f# | g#4 e8 b e4 g# | e4. c#8 a4 e' | c#2 g#4 r"},
        ["electric_piano", "cello", "celesta", "violin+celesta"], pad="electric", figure=["fm_piano: 0 2 4 5 6 5 4 2"], bass="fretless: 0 - - - . . 0 5", ostinato=["crystal: 0 . 3 . 4 . 3 .", "crystal: 0 3 5 3 4 3 5 3"],
        counter="viola", top="choir", groove="slow_wave", hall=4.0),
    # A caravan and its long shadows.
    "desert": Song("D", "phrygian_dominant", 100, {
        "A": "D | Eb | D | Cm | Gm | Cm | Eb | D", "B": "Gm | D/F# | Eb | D | Cm | Gm/Bb | Eb | D7"}, {
        "A": "a'4 bb8 a g f#4 eb8 | g4. a8 bb4 g | f#4 g8 a d,4 f# | eb4. d8 c2 | d4 g8 a bb4 a8 g | c4 bb8 a g4 eb' | d4 c8 bb g4 bb | a2. r4",
        "B": "d'4. c8 bb4 g | a4. bb8 a4 f# | g4 bb8 eb d4 bb | a2 f#4 d | eb'4. d8 c4 eb | d4. c8 bb4 g | g4 a8 bb eb4 bb | a4 f#8 g a4 r"},
        ["english_horn", "sitar", "violin", "violins+english_horn"], figure=["guitar: 0 3 4 3 5 3 4 3"], bass="basses_pizzicato: 0 . 0 . 5 . 0 .", ostinato=["dulcimer: 0 . 3 2 . 3 2 .", "dulcimer: 0 3 2 3 4 3 2 3"], groove="desert"),
    # Weightless, with sunbeams.
    "reef": Song("F", "lydian", 88, {
        "A": "FM7 | G/F | FM7 | Em7 | Dm7 | Am7 | G | Csus4 C", "B": "Am | Em | F | C/E | Dm7 | Am7 | BbM7 | G7sus4 G7"}, {
        "A": "a'4 c8 e c4 a | b4. g8 d4 g | a4 c8 e g4 e | d2 b4 g | f4 a8 c a4 f | e4 g8 a c4 a | b4. c8 d4 b | c2 g4 r",
        "B": "c'4 e8 d c4 a | b4 g8 a b4 e | c4. a8 f4 c' | e,4 g8 c e4 c | f4. d8 a4 d | c4 a8 c e4 g | f4. d8 a4 f | g4 c d b"},
        ["vibraphone", "flute", "oboe", "flute+vibraphone"], pad="mixed", figure=["harp: 0 2 4 5 6 5 4 2"], bass="fretless: 0 - - - - - 5 -", ostinato=["kalimba: 0 . 3 . . 2 4 .", "kalimba: 0 3 2 4 3 2 5 3"], top="choir", groove="ballad", hall=3.2),
    # Petals on a slow river.
    "blossom": Song("A", "minor", 80, {
        "A": "Am7 | F | G | Am | F | C/E | Dm7 | Em7", "A2": "Em7 | Am", "B": "F | G | Em7 | Am7 | Dm7 | Em7 | FM7 | G"}, {
        "A": "e4 g8 a c4. a8 | a4 g8 e d4 c | d4 e8 g a4 g | e2. r4 | c'4 a8 g a4 e | g4. e8 d4 c | d4 e8 g a4 c | g4 e8 d e2", "A2": "a'4 g8 e d4 g | a2. r4",
        "B": "a'4. g8 a4 c | b4. a8 g4 d | e4 g8 a b4 g | a2 e4 c | d4 f8 a c4 a | b4 g8 e g4 b | c4. b8 a4 e | d4 e8 g b4 r"},
        ["shakuhachi", "koto", "violin", "violins+shakuhachi"], figure=["harp: 0 . 2 3 . 5 4 ."], bass="basses: 0 - - - - - - -", ostinato=["pizzicato: 0 . . 3 . . 2 .", "koto: 0 2 3 5 4 3 2 3"], top="choir", groove="chimes", hall=3.2),
    # Banners in the morning wind.
    "castle": Song("D", "major", 108, {
        "A": "D | A/C# | Bm | G | D/F# | Em7 | Asus4 | A", "A2": "Em7 A7 | D", "B": "Bm | F#m | G | D | Em | Bm | G | A7"}, {
        "A": "d4. e8 f#4 a | a4. g8 e4 c# | d4 f#8 g b4. a8 | g4 b8 a g4 d | a'4. g8 f#4 d' | b4 a8 g e4 g | a4. b8 a4 d | c#2. r4", "A2": "g'4 f#8 g a4 c# | d2. r4",
        "B": "b'4 d8 c# b4 f# | a4. b8 c#4 a | b4 g8 b d4 b | a2 f#4 d | g4 b8 a g4 e | f#4 b8 c# d4 f# | e4. d8 b4 g | a4 c#8 d e4 r"},
        ["trumpet", "horns", "oboe", "violins+trumpet"], figure=["harpsichord: 0 3 2 3 4 3 2 3", "harp: 0 2 3 4 5 4 3 2"], bass="basses: 0 . 0 . 5 . 0 .", ostinato=["violas_fast: 0 . 2 3 0 . 2 3", "violas_fast: 0 0 2 0 3 0 2 0"],
        counter="trombone", groove="march", hall=2.9),
    # Round and round, with lights on.
    "fair": Song("G", "major", 168, {
        "A": "G | G | D7 | D7 | D7 | D7 | G | G | G | G7 | C | Cm | G/D | D7 | G | D7", "B": "C | C | G | G | D7 | D7 | G | G7 | C | C#dim7 | G/D | E7 | A7 | D7 | G | D7"}, {
        "A": "d4 g b | d2 b4 | c2 a4 | f#2. | d4 f# a | c2 a4 | b2 g4 | d2. | d4 g b | d2 f4 | e2 c4 | eb2. | d4 b g | a4 c f#, | g2. | r4 a c",
        "B": "e'2 c4 | g4 a g | d'2 b4 | g2. | a4 b c | d4 c a | b4 d g | f2. | e4 d c | e4 c# g | b4 d g | e4 b g# | a4 c# e | d4 c f#, | g2. | r4 a c"},
        ["accordion", "clarinet", "piccolo", "violins+accordion"], beats=3, figure=["guitar: . [234] [234]"], bass="tuba: 0 . . | 5 . . & basses_pizzicato: 0 . . | 5 . .", ostinato=["xylophone: 0 . 3 . 3 .", "xylophone: 0 2 3 4 3 2"],
        counter="cello", groove="waltz", hall=1.8, levels={"pad": -2}),
    # Sailors know this one by heart.
    "harbor": Song("E", "dorian", 150, {
        "A": "Em | Em | D | D | G | D | Em | Bm | Em | Em | D | D | G | D | Em | Em", "B": "G | G | D/F# | D | Em | Em | Bm | Bm | C | G/B | Am7 | D | G | Bm | Em | Em"}, {
        "A": "b'8 a g e4 g8 | b4 e8 d4 b8 | a8 b a f#4 a8 | d,4. f#4. | g8 a b d4 b8 | a4 f#8 d4 f#8 | e4 g8 b4 a8 | f#4. b,4. | b'8 a g e4 g8 | b4 e8 g4 e8 | d8 c# d a4 d8 | f#4. d4. | g4 d8 b4 d8 | a4 b8 a4 f#8 | e2. | _4. r4.",
        "B": "d'4 d8 g4 d8 | b4 d8 g,4. | a4 a8 d4 a8 | f#4 a8 d,4. | e4 g8 b4 e8 | g8 f# e b4. | d4 c#8 b4 f#8 | b4. r4. | e4 g8 e4 c8 | d4 b8 g4 b8 | c4 b8 a4 e'8 | d4. a4. | b4 d8 g4 f#8 | f#8 e d b4 d8 | e2. | _4. r4."},
        ["fiddle", "accordion", "whistle", "fiddle+flute"], beats=3, figure=["steel_guitar: 0 . [345] 1 . [345]"], bass="bass: 0 - . 5 - .", ostinato=["mandolin: 0 . 3 2 . 3", "mandolin: 0 2 3 4 3 2"], groove="jig", hall=1.8, levels={"pad": -1}),
    # Rain on glass, light on rain.
    "neon": Song("F", "harmonic", 110, {
        "A": "Fm9 | DbM7 | Ab | Eb | Fm7 | DbM7 | Bbm7 | C7sus4 C7", "B": "Db | Eb | Cm7 | Fm | Db | Eb | Ab | C7"}, {
        "A": "c'4. ab8 f4 g8 ab | ab4. f8 c4 r | eb4 ab8 bb c4 eb | bb2. r4 | c4. ab8 f4 ab8 c | eb4 db8 c ab4 f | f4 ab8 bb db4 c | c2 bb4 g",
        "B": "f'4. eb8 db4 ab | g4 bb8 eb g4 eb | eb4. db8 c4 g | ab2 c4 f | f4 db8 f ab4 f | g4. eb8 bb4 eb | c4 eb8 ab g4 eb | e4 c8 g c4 r"},
        ["electric_piano", "soprano_sax", "violin", "soprano_sax+electric_piano"], pad="electric", figure=["fm_piano: . [234] . . [234] . [234] ."], bass="synth_bass: 0 . 0 0 . 0 5 0", ostinato=["crystal: 0 . 3 . 4 . 3 .", "electric_piano: 0 2 4 3 5 3 4 2"],
        counter="viola", top="synth_strings", groove="electric", hall=2.4, bright=1.2),
    # Leaves, letters and warm tea.
    "autumn": Song("G", "dorian", 92, {
        "A": "Gm | C/G | Bb | F/A | Gm7 | Dm | C | Dm", "A2": "Dm7 | Gm", "B": "Eb | Bb/D | Cm7 | Gm | Eb | F | Gm | D7"}, {
        "A": "d'4 bb8 a g4 d | e4 g8 a c4. bb8 | bb4 a8 bb d4 f | c2 a4 f | g4 bb8 c d4 bb | a4. g8 f4 d | e4 g8 a c4 g | a2. r4", "A2": "a'4 g8 f d4 f | g2. r4",
        "B": "bb'4. g8 eb'4 bb | d4. c8 bb4 f | g4 c8 d eb4 c | d2 bb4 g | g4 bb8 eb d4 bb | c4 a8 c f4 c | bb4. a8 g4 d' | a4 f#8 a c4 r"},
        ["guitar", "violin", "clarinet", "violin+clarinet"], figure=["soft_piano: 0 3 4 3 5 3 4 3"], bass="bass: 0 - . . 5 - . a", ostinato=["pizzicato: 0 . 3 . 2 . 3 .", "guitar: 0 3 2 3 4 3 2 3"], groove="brushes", swing=.56, hall=2.0),
    # Every leaf has a drum.
    "jungle": Song("C", "harmonic", 108, {
        "A": "Cm | Bb | Cm | Fm | Ab | Bb | Cm | G", "B": "Ab | Eb/G | Fm | Cm | Ab | Bb | G7/B | G7"}, {
        "A": "g'4 eb8 f r g4 c,8 | f4 d8 eb r f4 bb,8 | c4 eb8 g r c4 bb8 | ab4. g8 f4 ab | c4 ab8 bb r c4 eb8 | d4 bb8 c r d4 f8 | eb4. d8 c4 g | b4 d8 c b4 g",
        "B": "c'4. bb8 ab4 eb | g4. ab8 bb4 g | ab4 c8 ab f4 ab | g2 eb4 c | eb4 ab8 bb c4 eb | d4 bb8 d f4 d | b4. d8 g4 f | d4 c8 b g4 r"},
        ["marimba", "pan_flute", "flute", "pan_flute+marimba"], pad="voices", figure=["kalimba: 0 . 3 2 . 3 4 ."], bass="bass: 0 . . 0 . 5 0 .", ostinato=["marimba: 0 . 3 . 2 4 . 3", "marimba: 0 3 2 4 3 2 5 3"], groove="tribal", hall=2.0),
    # The toy box marches at night.
    "toys": Song("C", "major", 132, {
        "A": "C | G7/B | C | F | C/E | Dm7 G7 | C | G7", "B": "Am | E7 | Am | D7 | G | C | D7 | G7"}, {
        "A": "e4 g8 e c4 g' | f4 d8 f b,4 d | e8 g c b g4 e | a2 f4 r | g8 c e d c4 g | a8 f d f g b d b | c4 g8 e c4 e | d4 g8 a b4 r",
        "B": "c'4 a8 c e4 c | b4 g#8 b e4 r | c4 a8 b c4 e | d4 c8 a f#4 r | b8 d g d b4 g | c8 e g e c4 g | a8 c f# e d4 c | b4 d8 f g4 r"},
        ["glockenspiel", "bassoon", "piccolo", "clarinet+glockenspiel", "xylophone", "violins+piccolo"], form="AABABA", figure=["pizzicato: . 2 . 3 . 2 . 4"], bass="basses_pizzicato: 0 . . . 5 . . .", ostinato=["music_box: 0 . 3 . 2 . 3 .", "music_box: 0 2 3 4 3 2 4 3"],
        counter="clarinet", top="violins", groove="bounce", hall=1.7, levels={"pad": -2}),
    # Wind between green stems.
    "bamboo": Song("E", "minor", 76, {
        "A": "Em | D | C | G | Am7 | Em | CM7 | D", "A2": "D | Em", "B": "G | D/F# | Em | Bm | C | G/B | Am7 | Bm7"}, {
        "A": "b'4. a8 g4 e | a4. g8 a4 d | e4. d8 b4 g | b2 d4 r | a4 g8 e g4 a | b4. d8 b4 g | e4 g8 a b4 g | a2. r4", "A2": "a'4 g8 a b4 d, | e2. r4",
        "B": "d'4. b8 g4 b | a4 d8 e d4 a | b4. g8 e4 g | f#4 b8 d b4 f# | g4 b8 d e4 g | d4. b8 g4 d' | c4 a8 c e4 g | f#4. e8 d4 b"},
        ["shakuhachi", "koto", "flute", "violins+shakuhachi"], figure=["koto: 0 . 3 . 4 5 . .", "harp: 0 2 3 5 . 4 3 ."], bass="basses: 0 - - - - - - -", ostinato=["pizzicato: 0 . . 3 . . 4 .", "koto: 0 . 3 2 4 . 3 2"], groove="chimes", hall=3.2),
    # Bees after work, in good company.
    "honey": Song("Bb", "major", 120, {
        "A": "Bb6 | G7 | Cm7 | F7 | Dm7 | G7 | Cm7 F7 | Bb6", "B": "Eb | Edim7 | Bb/F | G7 | C7 | C7 | F7 | F7"}, {
        "A": "d4 f8 g bb4. g8 | b4 g8 f d4 r | eb4 g8 bb c4. bb8 | a4 f8 eb c4 r | f4 a8 c d4 c8 a | b4 d8 c b4 g | c4 eb8 c a4 f | bb4 f8 d bb4 r",
        "B": "g'4. bb8 eb4 d8 bb | g4 bb8 db e4 r | d4. bb8 f4 g | b4 d8 b g4 f | e4 g8 bb c4 e | d4 c8 bb g4 e | f4 a8 c eb4 d8 c | a4 c8 a f4 r"},
        ["clarinet", "vibraphone", "flute", "clarinet+vibraphone", "trumpet", "violins+clarinet"], form="AABABA", figure=["jazz_guitar: . [1234] . [1234]"], bass="bass: 0 3 5 a", ostinato=["piano: . [345] . . [345] . . .", "piano: . [345] . . [345] . . [456]"],
        counter="trombone", groove="brushes", swing=.64, hall=1.5, levels={"pad": -3, "bass": 1}),
    # The ghosts are polite, but they do dance.
    "haunted": Song("C", "harmonic", 132, {
        "A": "Cm | Cm | Fm | Fm | G7 | G7 | Cm | G7 | Cm | C7 | Fm | Dm7b5 | Cm/G | G7 | Cm | G7", "B": "Ab | Ab | Eb/G | Eb | Fm | Fm | Cm | Cm | Dm7b5 | Dm7b5 | Cm/Eb | Cm | F#dim7 | F#dim7 | G7 | G7"}, {
        "A": "g'4 c, eb | g2 f8 eb | f4 c ab' | f2. | d4 g, b | d2 f4 | eb4 d c | g'2. | g4 c eb | e2 bb4 | ab4 c f | d2 ab4 | g4 c eb | d4 b g | c2. | r4 b d",
        "B": "c'2 eb4 | ab,2 c4 | bb2 g4 | eb2. | ab4 c f | c4 ab f | g4 eb c | g'2. | f4 ab d | c4 ab f | g4 c eb | d4 c g | a4 c eb | f#4 eb c | d4 b g | d2 r4"},
        ["violin", "celesta", "clarinet", "violins+celesta"], beats=3, figure=["harpsichord: 0 2 3 4 3 2", "pizzicato: . [234] [234]"], bass="basses_pizzicato: 0 . . & basses: 0 - -", ostinato=["harpsichord: 0 . 3 . 2 .", "harpsichord: 0 2 3 4 3 2"],
        counter="bassoon", top="choir", groove="dark_waltz", hall=3.0),
    # White light, taken apart.
    "prism": Song("Eb", "lydian", 88, {
        "A": "EbM7 | F | Dm7 | Gm7 | EbM7 | F | Bb | Bb/D", "B": "Cm7 | Dm7 | EbM7 | F | Cm7 | Gm | Ab | F7sus4 F"}, {
        "A": "d'4 bb8 g d'2 | c4. a8 f4 a | d,4 f8 a c4 d | bb2 g4 r | g4 bb8 d g4. f8 | f4 c8 d c4 a | bb4 d8 f d4 bb | f2. r4",
        "B": "eb'4. d8 c4 g | f4 a8 c d4 a | g4 bb8 d eb4 d | c2 a4 f | eb'4 g8 f eb4 c | d4 bb8 d g4 d | c4. eb8 ab4 eb | f4 c a c"},
        ["vibraphone", "flute", "cello", "violins+celesta"], figure=["harp: 0 2 4 6 5 4 3 2"], bass="basses: 0 - - - - - - -", ostinato=["crystal: 0 . 3 . 4 . 3 .", "celesta: 0 2 3 4 5 4 3 2"], counter="viola", top="choir", groove="chimes", hall=3.8),
    # The sun comes up over everything at once.
    "savanna": Song("G", "major", 104, {
        "A": "G | C/G | G | D | Em | C | Am7 | D", "A2": "Am7 D | G", "B": "C | D | Bm7 | Em | C | D | Em7 | D"}, {
        "A": "d4 g8 a b4. a8 | c4 b8 g e4 g | d4 g8 a b4 d | a2. r4 | b4 a8 g e4 g | c4. b8 g4 e | a4 g8 a c4 e | d2. r4", "A2": "c'4 e d f#, | g2. r4",
        "B": "e'4. d8 c4 g | f#4 a8 d f#4 d | d4. b8 a4 f# | g2 b4 e | e4 g8 e c4 e | d4 f#8 a f#4 d | g4. f#8 e4 b | a4 d f# r"},
        ["kalimba", "flute", "voices", "violins+flute"], pad="mixed", figure=["marimba: 0 . 2 . 3 2 . 4"], bass="bass: 0 - . 0 . . 5 .", ostinato=["kalimba: 0 . 3 2 . 4 3 .", "kalimba: 0 2 4 3 5 3 4 2"], groove="tribal", hall=2.3),
    # A hundred wishes go up into the night.
    "lanterns": Song("D", "major", 84, {
        "A": "D | Bm7 | G | A | F#m7 | Bm | Em7 | A7sus4 A7", "A2": "Em7 A7 | D", "B": "G | A | F#m7 | Bm | G | A | D/F# | Em7 A7"}, {
        "A": "f#4. e8 d4 a' | b4 a8 f# d4 f# | g4 b8 a g4 d | e2. r4 | a4. b8 c#4 a | f#4 b8 c# d4 f# | e4. d8 b4 g | a4 d c# e", "A2": "g'4 b a c# | d2. r4",
        "B": "b'4. a8 b4 d | c#4. b8 a4 e | a4 c#8 e c#4 a | b2 f#4 d | b'4 d8 e d4 b | c#4 e8 a e4 c# | d4. a8 f#4 a | g4 b a c#"},
        ["violin", "dulcimer", "flute", "violins+flute"], figure=["harp: 0 3 4 5 4 3 5 4", "piano: 0 2 4 5 6 5 4 2"], bass="basses: 0 - - - 5 - - -", ostinato=["pizzicato: 0 . 3 . 2 . 3 .", "koto: 0 2 3 4 3 2 4 3"], groove="gentle", hall=2.8),
    # An old game console joins an orchestra.
    "pixels": Song("C", "major", 128, {
        "A": "C | G | Am | Em | F | C/E | Dm7 | G", "A2": "Dm7 G | C", "A4": "Dm7 G | C", "B": "F | G | Em | Am | F | G | E7/G# | F G"}, {
        "A": "c8 e g c b4 g | b8 d b g d4 g | a8 c e c a4 c | b2 g4 r | a8 c f e c4 a | g8 c e d c4 g | f8 a d c a4 d | b4 d8 b g4 r", "A2": "f8 a d c b g a b | c2. r4", "A4": "f8 a d c b g a b | c2. r4",
        "B": "a'4 c8 a f4 a | b4 d8 b g4 b | g4 b8 e d4 b | c2 a4 e | a8 c f c a4 f' | b,8 d g d b4 g' | g#4 e8 d b4 e | f4 a, b d"},
        ["square", "piano", "flute", "violins+square", "clarinet", "violins+square"], form="AABABA", figure=["piano: . [234] . [234] . [234] . [234]"], bass="bass: 0 . 0 . 5 . 0 .", ostinato=["pizzicato: 0 . 3 . 2 . 3 .", "pizzicato: 0 2 3 2 4 2 3 2"],
        counter="cello", groove="bright", hall=1.7, bright=1.2),
    # Warm mud, slow boat, somebody chuckles.
    "swamp": Song("G", "dorian", 90, {
        "A": "Gm | Gm | C7 | C7 | Gm | Eb | D7 | Gm D7", "B": "Eb | Bb/D | Cm | Gm | Eb | F7 | D7 | D7"}, {
        "A": "g'4 bb8 g d4 g | f4 d8 f g4 r | g4 bb8 c e4 c | bb4 g8 e c4 r | d4 g8 bb d4 c8 bb | g4. f8 eb4 g | f#4 a8 c a4 f# | g4 d8 g f#4 a",
        "B": "eb'4. d8 bb4 g | f4 bb8 c d4 bb | c4. bb8 g4 eb | d4 g8 a bb4 g | g4 bb8 eb d4 bb | a4 c8 f eb4 c | d4. c8 a4 f# | a4 c8 a f#4 r"},
        ["bassoon", "harmonica", "clarinet", "harmonica+clarinet"], figure=["steel_guitar: 0 . [345] . 0 . [345] 3"], bass="bass: 0 . . 3 5 . a .", ostinato=["banjo: 0 . 3 . 2 . 3 .", "banjo: 0 3 2 4 3 2 3 4"], counter="trombone", groove="brushes", swing=.6, hall=1.6, levels={"pad": -2}),
    # Step right up, mind the elephant.
    "circus": Song("Bb", "major", 138, {
        "A": "Bb | Bb | F7 | F7 | F7 | F7 | F7 | Bb", "B": "Eb | Eb | Bb/D | G7 | Cm | F7 | Bb/F | F7"}, {
        "A": "f8 e f g f4 d | bb4 d8 f bb4 r | a8 g# a bb a4 f | c4 f8 a c4 r | eb8 d eb f eb4 c | a4 c8 a f4 r | f8 g a bb c4 d8 eb | d4 bb bb r",
        "B": "g'4 g8 ab g4 eb | bb'4 g8 bb eb4 r | d4 d8 eb d4 bb | b4 d8 b g4 r | c4 eb8 d c4 g | a4 c8 bb a4 f | bb8 d f d bb4 d | c4 a8 c f,4 r"},
        ["trumpet", "clarinet", "trombone", "trumpet+piccolo", "accordion", "violins+trumpet"], form="AABABA", figure=["accordion: . [234] . [234]"], bass="tuba: 0 . 5 . & basses_pizzicato: 0 . 5 .", ostinato=["xylophone: 0 . 3 . 2 . 3 .", "xylophone: 0 2 3 4 3 2 4 3"],
        counter="horns", groove="march", hall=1.7, levels={"pad": -3}),
    # Dust in the afternoon light, and a grand piano.
    "library": Song("Eb", "major", 76, {
        "A": "Eb | Bb/D | Cm7 | Gm7 | Ab | Eb/G | Fm7 | Bb7sus4 Bb7", "A2": "Fm7 Bb7 | Eb", "B": "Cm | Gm/Bb | Ab | Eb/G | Fm7 | Cm | Ab | Bb7"}, {
        "A": "g'4. f8 g4 bb | bb4. ab8 f4 d | eb4 g8 bb d4. c8 | bb2 g4 r | c4 ab8 bb c4 eb | bb4. ab8 g4 eb | f4 ab8 c eb4 c | bb2 ab4 f", "A2": "ab'4 c bb d, | eb2. r4",
        "B": "eb'4. d8 c4 g | bb4. ab8 g4 d | eb4 ab8 bb c4 ab | bb2 g4 eb | ab4 c8 eb f4 eb8 c | eb4. d8 c4 g | ab4. bb8 c4 eb | d4 f, ab r"},
        ["piano", "cello", "flute", "violins+piano"], figure=["soft_piano: 0 2 4 5 4 2 5 4"], bass="basses: 0 - - - - - - -", ostinato=["pizzicato: 0 . . 3 . . 2 .", "harp: 0 2 3 4 5 4 3 2"], counter="viola", groove="gentle", hall=2.6),
    # Hold on to your hat.
    "storm": Song("C", "harmonic", 116, {
        "A": "Cm | Cm/Bb | Ab | G | Cm | Fm | Dm7b5 G7 | Cm", "B": "Ab | Bb | Gm | Cm | Fm | Bb | Eb | G7"}, {
        "A": "g'4. ab8 g4 c, | g'4. f8 eb4 g | c4 bb8 ab eb4 ab | g4 b8 c d4 b | c4 eb8 d c4 g | ab4 c8 f eb4 c | d4 ab g b | c2. r4",
        "B": "eb'4. c8 ab4 c | d4. bb8 f4 bb | d4 bb8 g d4 g | eb2 g4 c | c4 ab8 c f4 eb | d4 bb8 d f4 ab | g4. f8 eb4 bb | b4 d8 g f4 r"},
        ["horns", "violins", "trumpet", "violins+horns"], pad="horns", figure=["piano: 0 3 2 3 4 3 2 3"], bass="basses: 0 - . 0 0 - . 0", ostinato=["celli_fast: 0 . 0 2 0 . 0 2", "celli_fast: 0 0 2 0 3 0 2 0 & violas_fast: 0 2 3 2 4 2 3 2"], counter="trombone", top="choir", groove="storm", hall=2.8),
    # Water, rainbows, and a deep breath.
    "falls": Song("A", "major", 96, {
        "A": "A | E/G# | F#m7 | D | A/C# | Bm7 | D | E7sus4 E", "A2": "E7 | A", "B": "F#m | C#m | D | A/C# | Bm7 | F#m | D | E"}, {
        "A": "e4 a8 b c#4. b8 | b4 g#8 a b4 e | c#4 a8 f# e'4 c# | a2 f#4 d | e4 a8 b c#4 e | d4. c#8 b4 f# | a4 d8 e f#4 d | e2 b4 g#", "A2": "b'4 g#8 a b4 g# | a2. r4",
        "B": "c#'4 f#8 e c#4 a | e'4. c#8 g#4 c# | d4 a8 d f#4 a | e2 c#4 a | b4 d8 f# a4 f# | c#4. b8 a4 f# | a4 d8 f# e4 d | b4 e8 g# b4 r"},
        ["flute", "piano", "oboe", "violins+flute"], figure=["harp: 0 2 4 5 7 5 4 2"], bass="basses: 0 - - - - - 5 -", ostinato=["pizzicato: 0 . 3 . 2 . 3 .", "piano: 0 2 3 4 5 4 3 2"], groove="gentle", hall=3.0),
    # --- Behind the rifts. These four are not meant to be comfortable. ---
    # Something is coming, and it is very large.
    "hollow": Song("D", "harmonic", 144, {
        "A": "Dm | Dm | Bb | A7 | Dm | Gm | Em7b5 A7 | Dm", "B": "Bb | C | F | Dm | Gm | Dm/F | Em7b5 | A7"}, {
        "A": "d4 a'8 g a4 d, | f8 e d4 a'2 | bb4 f8 g bb4 a8 g | a4 c#,8 e g4 e | f4 a8 d c4 bb8 a | g4 bb8 d bb4 g | g8 bb e, g a4 c# | d2. r4",
        "B": "d'4. c8 bb4 f | e'4. d8 c4 g | a4 c8 f e4 c | d2 a4 f | bb4 g8 bb d4 bb | a4 f8 a d4 a | g4 bb8 e d4 bb | c#4 a8 g e4 r"},
        ["violins", "horns", "trumpet", "violins+horns"], pad="horns", figure=["pizzicato_low: 0 . 2 3 0 . 3 2"], bass="basses: 0 0 . 0 0 0 5 0", ostinato=["celli_fast: 0 . 0 2 0 . 0 2 & violas_fast: 0 2 3 2 0 2 3 2", "celli_fast: 0 0 2 0 3 0 2 0 & violas_fast: 0 2 3 2 4 2 3 2"],
        counter="trombone", top="choir", groove="taiko", hall=3.0),
    # Breathing fire, in and out.
    "furnace": Song("C", "phrygian_dominant", 128, {
        "A": "C | Db | C | Bbm | C | Fm | Db | C", "B": "Fm | Db | Ab | C | Fm | Bbm | Db | C7"}, {
        "A": "c4 e8 f g4 e | ab4 g8 f e4 db | c4 g'8 f e4 g | bb,4 db8 f db2 | e4 g8 ab bb4 g | ab4 f8 ab c4 ab | f4 ab8 g f4 db | c2. r4",
        "B": "c'4. ab8 f4 ab | f4 ab8 db c4 ab | eb'4. c8 ab4 c | g2 e4 c | c'4 ab8 f c'4 ab | db4. bb8 f4 bb | ab4 f8 ab db4 ab | g4 e8 g bb4 r"},
        ["horns", "english_horn", "violins", "violins+trumpet"], pad="horns", figure=["dulcimer: 0 . 3 2 0 . 3 2"], bass="basses: 0 - 0 . 0 - 5 0", ostinato=["celli_fast: 0 . 0 2 0 . 0 2", "celli_fast: 0 0 2 0 3 0 2 0 & violas_fast: 0 2 3 2 4 2 3 2"],
        counter="trombone", top="voices", groove="tribal", hall=2.6),
    # A machine with only one purpose.
    "grinder": Song("E", "harmonic", 140, {
        "A": "Em | C | Am | B7 | Em | G | F#dim7 B7 | Em", "B": "C | D | Bm | Em | Am | D | G | B7"}, {
        "A": "e8 g b g e4 b' | c8 e, g c b4 g | a8 c e c a4 e | d#8 f# a f# b4 a | g8 b e b g4 e | b'8 d, g b d4 b | c8 a f# a b4 d# | e2. r4",
        "B": "e'4. d8 c4 g | f#4 a8 d c4 a | b4 d8 f# d4 b | g2 e4 b | c4 e8 a c4 a | a4 f#8 a d4 c | b4. a8 g4 d | d#4 f#8 a b4 r"},
        ["xylophone", "violins", "trumpet", "violins+trumpet"], figure=["harpsichord: 0 2 3 2 4 2 3 2"], bass="basses_pizzicato: 0 . 0 5 . 0 a .", ostinato=["celli_fast: 0 . 0 2 0 . 0 2", "celli_fast: 0 0 2 0 3 0 2 0 & violas_fast: 0 2 3 2 4 2 3 2"],
        counter="trombone", groove="storm", hall=2.1),
    # His Majesty is in a mood.
    "throne": Song("F", "harmonic", 126, {
        "A": "Fm | Fm | Db | C7 | Fm | Bbm | Gm7b5 C7 | Fm", "B": "Ab | Eb | Bbm | Fm | Db | Ab/C | Gm7b5 | C7"}, {
        "A": "f4. f8 ab4 f | c'4 b8 c ab4 f | db'4. c8 bb4 ab | g4 e8 g c4 bb | ab4. ab8 c4 f | db4 bb8 c db4 f | bb,8 db g, bb c4 e, | f2. r4",
        "B": "eb'4. db8 c4 ab | bb4 eb8 d eb4 bb | db4 bb8 f bb4 db | c2 ab4 f | f'4. eb8 db4 ab | c4 eb8 c ab4 c | bb4 g8 bb db4 bb | c4 g8 bb e4 r"},
        ["trombone", "trumpet", "horns", "violins+trumpet"], pad="horns", figure=["pizzicato_low: 0 . 2 3 0 . 3 2"], bass="tuba: 0 . 5 . 0 . 5 . & basses: 0 - . 0 0 - . 0", ostinato=["violas_fast: 0 . 2 3 0 . 2 3", "violas_fast: 0 2 3 2 4 2 3 2 & celli_fast: 0 0 . 0 0 . 0 0"],
        counter="bassoon", top="choir", groove="march", hall=2.7),
    # Something walks behind the trees.
    "old_wood": Song("E", "harmonic", 138, {
        "A": "Em | Em | C | B7 | Em | Am | F#m7b5 B7 | Em", "B": "G | D | Am | Em | C | G/B | F#m7b5 | B7"}, {
        "A": "e4 b'8 a g4 e | f#8 g a4 g8 f# e4 | c'4 b8 g e4 g | b4 a8 f# d#4 f# | e4 g8 b e4 d | c4 a8 b c4 e | c8 a f#4 b8 a f# d# | e2. r4",
        "B": "b'4. a8 g4 d | f#4 a8 g f#4 d | c'4 e8 d c4 a | b2 g4 e | g4. a8 c4 g | b4 d8 b g4 d | f#4 a8 c e4 c | b4 a8 f# d#4 r"},
        ["bassoon", "english_horn", "violins", "violins+horns"], pad="mixed", figure=["marimba: 0 . 2 3 0 . 3 2"], bass="basses: 0 . 0 . 5 . 0 .", ostinato=["celli_fast: 0 . 0 2 0 . 3 2 & violas_fast: 0 2 3 2 0 2 3 2", "celli_fast: 0 0 2 0 3 0 2 0 & violas_fast: 0 2 3 2 4 2 3 2"],
        counter="trombone", top="choir", groove="tribal", hall=2.8),
    # Cold water, and one small light.
    "sunken": Song("A", "harmonic", 118, {
        "A": "Am | F | Dm | E7 | Am | C | Bm7b5 E7 | Am", "B": "F | G | Em | Am | Dm | Am/C | Bm7b5 | E7"}, {
        "A": "a4 e'8 d c4 b | a8 c f4 e8 d c4 | d4 f8 e d4 a | b4 g#8 b e4 d | c4 e8 a g4 e | g4 e8 c d4 e | d8 b f4 e8 g# b d | c2. r4",
        "B": "c'4. a8 f4 a | b4 d8 b g4 b | e4. d8 b4 g | c2 a4 e | f4 a8 d c4 a | e4 a8 c e4 c | d4 b8 f a4 b | g#4 b8 d e4 r"},
        ["cello", "vibraphone", "violins", "violins+horns"], pad="horns", figure=["harp: 0 2 3 4 5 4 3 2"], bass="basses: 0 - 0 . 0 - 5 0", ostinato=["celli_fast: 0 . 0 2 0 . 0 2", "celli_fast: 0 0 2 0 3 0 2 0 & violas_fast: 0 2 3 2 4 2 3 2"],
        counter="viola", top="voices", groove="taiko", hall=3.6),
}
