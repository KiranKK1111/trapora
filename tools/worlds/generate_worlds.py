"""Writes the theme and the backdrop of every world that is described by a recipe below.

Usage: python tools/worlds/generate_worlds.py [world ...]
Then import the project once. The first eight worlds were made by hand and are not touched.
Songs come from tools/audio/compose_music.py. The worlds behind the rifts are in a folder of their own.
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
EARTH, BRICKS, PLANKS, COMBS, PIXELS = range(5)
LEAVES, SPIKES, DRIPS, GEARS, FLAGS = range(5)
DECOR = {name: index for index, name in enumerate(
    "forest snow meadow cave ember candy clockwork cosmic desert reef blossom royal fair harbor neon autumn "
    "jungle toys bamboo honey haunted prism savanna lanterns pixels swamp circus library storm falls".split())}
LANDMARKS = {name: index for index, name in enumerate(
    "pyramids pagodas houses towers ruins castles windmills blocks books ships falls crystals hives tents pixels".split())}
GROWTH = {name: index for index, name in enumerate("coral kelp palms willows acacias bamboo blossoms cacti deadwood".split())}
FLOATERS = {name: index for index, name in enumerate("balloons jellyfish lanterns kites fish".split())}
# Near the surface and far below, for worlds without water of their own colour.
WATER = ("3f9fb4", "0a2c4c")
TREES = {"treeline": 0, "grove": 1, "trunks": 2}


def color(text, alpha=1.0):
    if "/" in text:
        text, share = text.split("/")
        alpha = float(share)
    parts = [round(int(text[i:i + 2], 16) / 255, 3) for i in (0, 2, 4)]
    return "Color(%s, %s, %s, %s)" % (*parts, round(alpha, 3))


# --- Layers. Each gives (script, properties). Colours are "rrggbb" or "rrggbb/alpha". ---

def landmark(kind, tint, haze, glow, second, tallest=460, spacing=420):
    return "landmark", dict(kind=LANDMARKS[kind], color=tint, haze=haze, glow=glow, second=second, tallest=float(tallest), spacing=float(spacing))


def growth(kind, tint, haze, leaf, tallest=460, spacing=320):
    return "growth", dict(kind=GROWTH[kind], color=tint, haze=haze, leaf=leaf, tallest=float(tallest), spacing=float(spacing))


def floater(kind, tint, haze, second, highest=230, lowest=560, size=90, spacing=420):
    return "floater", dict(kind=FLOATERS[kind], color=tint, haze=haze, second=second, highest=float(highest), lowest=float(lowest), size=float(size), spacing=float(spacing))


def sea(tint, haze, glint="ffffff", top=700):
    return "sea", dict(color=tint, haze=haze, glint=glint, top_y=float(top))


def dunes(tint, haze, top=620, height=160):
    return "ridge", dict(color=tint, haze=haze, top_y=float(top), height=float(height), is_sandy=True)


def hills(tint, haze, top=620, height=160):
    return "ridge", dict(color=tint, haze=haze, top_y=float(top), height=float(height))


def mountains(tint, haze, top=430, height=170, cap=None):
    look = dict(color=tint, haze=haze, top_y=float(top), height=float(height), is_mountainous=True)
    return "ridge", look | (dict(cap=cap) if cap else {})


def clouds(tint, haze, highest=230, lowest=430, size=130, spacing=560):
    return "cloud", dict(color=tint, haze=haze, highest=float(highest), lowest=float(lowest), size=float(size), spacing=float(spacing))


def trees(kind, tint, haze, light, leaf=None):
    return "tree", dict(kind=TREES[kind], color=tint, haze=haze, light=light) | (dict(leaf=leaf) if leaf else {})


def spires(tint, haze, glow="ffffff/0", tallest=520, spacing=300, ceiling=False):
    return "spire", dict(color=tint, haze=haze, glow=glow, tallest=float(tallest), spacing=float(spacing), has_ceiling=ceiling)


def islands(tint, haze, grass, highest=300, lowest=560, size=190, spacing=680):
    return "island", dict(color=tint, haze=haze, grass=grass, highest=float(highest), lowest=float(lowest), size=float(size), spacing=float(spacing))


def planets(tint, haze, glow, second):
    return "cosmic", dict(kind=0, color=tint, haze=haze, glow=glow, second=second)


# --- What drifts through the air: texture, amount, lifetime, direction, speed, size, spin, additive. ---

AIR = {
    "glow": ("dot", 32, 9, (1, -.2), (8, 26), (.07, .17), 0, True),
    "dust": ("dot", 34, 9, (1, -.1), (20, 60), (.04, .1), 0, False),
    "petals": ("petal", 42, 11, (-.8, 1), (40, 85), (.14, .3), 120, False),
    "bubbles": ("bubble", 34, 10, (.05, -1), (35, 85), (.12, .42), 0, False),
    "rain": ("rain", 90, 1.6, (-.16, 1), (700, 900), (.4, .9), 0, False),
    "squares": ("square", 26, 9, (.2, -1), (18, 45), (.08, .2), 0, False),
    "confetti": ("square", 40, 10, (-.2, 1), (30, 70), (.09, .17), 160, False),
}

# --- The worlds. ---

WORLDS = {
    "sunscar_dunes": dict(
        title="Sunscar Dunes", song="desert", decor="desert", ground=BRICKS, frame=FLAGS, bright=True,
        sky=("2f6fb4", "f2a65e", "ffe2a0", "fff3c4", (1240, 330), 88), sky_more=dict(halo=.55, crater_depth=0),
        layers=[(.05, dunes("e9a56b", "f9d59a", 560, 110)), (.12, landmark("pyramids", "d98a4e", "f5cb8d", "fff0b8", "c97a45", 430, 760)),
                (.24, dunes("cf7d43", "eab273", 640, 130)), (.38, growth("cacti", "4c8a5c", "c98d5a", "ff7f8e", 330, 520)), (.5, dunes("b4622f", "d98f52", 720, 110))],
        air=("dust", "ffe9b8/.8"), mist="ffd9a0", depths="7a3a20",
        accent="ffb23e", light="ffd890/.6", body=("c67b45", "6d3524"), stone="e3a566", cover=("e2a64c", "ffdf8f"), roots="8a4a2c",
        thorn=("4a0f3a", "b0268a"), mushroom="2fb6a8", door=("6b3a22", "f0b85c", "fffbe8", "ff8f3a")),
    "coral_court": dict(
        title="Coral Court", song="reef", decor="harbor", ground=EARTH, frame=LEAVES, bright=True, salty=True, water=("35b8c4", "083a68"),
        sky=("1c7fd0", "6fd0ea", "e6fbea", "fffbe0", (1180, 330), 70), sky_more=dict(halo=.6, crater_depth=0),
        layers=[(.04, clouds("ffffff/.95", "cdeefa/.85", 240, 420, 130), -5), (.08, hills("5fb596", "a8e2dc", 600, 40)), (.12, sea("12a0b8", "7fe6e0")),
                (.3, growth("palms", "8a6a4a", "7fd8c8", "3fa860", 430, 520)), (.48, growth("palms", "6f5038", "4fb8b0", "2f8f4c", 620, 980))],
        air=("dust", "ffffff/.7"), mist="e6fff8", depths="0a3558",
        accent="ff7fa8", light="b8fff2/.75", body=("a8845c", "4a3a3c"), stone="d8c098", cover=("e7c98d", "fff0c2"), roots="7a5a3e",
        thorn=("3a0b3f", "8c1d63"), mushroom="ff9a4d", door=("24456b", "7fd8d2", "ffffff", "ffcf5c")),
    "petalgrove": dict(
        title="Petalgrove", song="blossom", decor="blossom", ground=EARTH, frame=LEAVES, bright=True,
        sky=("6d8fd6", "f3b6cf", "ffe9d6", "fff6ea", (560, 330), 70), sky_more=dict(halo=.35, crater_depth=0),
        layers=[(.05, mountains("b7a5d8", "f3cfdc", 420, 190, "ffffff/.9")), (.14, landmark("pagodas", "b8616f", "f2bfca", "fff0b0", "7c4a77", 520, 900)),
                (.22, hills("d391b0", "f4c5d0", 640, 120)), (.34, growth("blossoms", "8a5563", "eab0c4", "ff9dbf", 470, 430)), (.52, hills("8fae7e", "c5cfa0", 730, 100))],
        air=("petals", "ffb8d2/.95"), mist="ffe0ea", depths="6b4a63",
        accent="ff8fb8", light="ffe6e0/.5", body=("8a5d62", "472c42"), stone="b78a88", cover=("6fae62", "c9e88a"), roots="6b4048",
        thorn=("301048", "7a2bb8"), mushroom="f0506e", door=("7a2f38", "f2b36a", "fffdf2", "ff9ab0")),
    "crownhold": dict(
        title="Crownhold", song="castle", decor="royal", ground=BRICKS, frame=FLAGS, bright=True,
        sky=("3b78d0", "9bd0f5", "fdf0cf", "fff6d8", (1450, 320), 60), sky_more=dict(halo=.4, crater_depth=0),
        layers=[(.04, clouds("ffffff/.95", "d8e9f8/.85"), -6), (.08, mountains("8fb0d8", "d5e4ea", 470, 150, "ffffff/.8")), (.16, landmark("castles", "a9a6c8", "dfe4e6", "ffe07a", "5d73c4", 560, 1050)),
                (.26, trees("treeline", "6fae86", "b5d8a8", "ffffff")), (.42, hills("57a062", "a4d38a", 690, 130))],
        air=("dust", "ffffff/.7"), mist="ffffff", depths="3d5a74",
        accent="ffce4a", light="fff2c0/.55", body=("8b88a0", "3f3d5c"), stone="b9b6c9", cover=("4f9f55", "b3e070"), roots="5c5674",
        thorn=("4a0a1c", "d0203f"), mushroom="d8405a", door=("5a4a78", "ffd05e", "ffffff", "ffb43e")),
    "skylark_fair": dict(
        title="Skylark Fair", song="fair", decor="fair", ground=EARTH, frame=FLAGS, bright=True,
        sky=("4aa3e8", "b5e3f7", "fff4d2", "fffbe6", (430, 330), 64), sky_more=dict(halo=.4, crater_depth=0),
        layers=[(.04, clouds("ffffff/.95", "dcf0fb/.85", 240, 420, 120), -5), (.1, floater("balloons", "ff7d6b", "fff4d8", "ffc24a", 280, 500, 78, 560), -8),
                (.18, hills("a5d6a0", "d9eebd", 600, 110)), (.26, landmark("windmills", "f1e3cd", "e3efc4", "fffaf0", "d9674f", 430, 780)), (.36, floater("kites", "6a8dff", "ffffff", "ff8fc0", 300, 480, 52, 1200), 6),
                (.48, hills("74bd68", "bfe28c", 700, 120))],
        air=("petals", "fff3a8/.8"), mist="ffffff", depths="3f7d68",
        accent="ff6f8e", light="fff4c8/.55", body=("a8704a", "5c3a35"), stone="cf9c6c", cover=("58b04e", "c7ee72"), roots="7a4e38",
        thorn=("2c0f52", "7034c8"), mushroom="ff8a3c", door=("7a4632", "ffd36a", "ffffff", "ff9a4a")),
    "saltwind_bay": dict(
        title="Saltwind Bay", song="harbor", decor="harbor", ground=PLANKS, frame=FLAGS, bright=True, salty=True, water=("2fb8c8", "083c66"),
        sky=("1f7fb8", "7fd3dd", "ffe8b8", "fff2c8", (1330, 360), 80), sky_more=dict(halo=.5, crater_depth=0),
        layers=[(.04, clouds("fffaf0/.95", "ffe6c4/.85", 250, 420, 130), -6), (.09, islands("9a8fa8", "9fd8d4", "7fc49a", 560, 620, 230, 900)), (.18, landmark("ships", "8a5a44", "8fd6d2", "ff6a5a", "fff3dd", 560, 1150)),
                (.14, sea("2f98ac", "a8e8dc", "fff4d0", 690)), (.4, growth("palms", "8a6446", "8fd0b4", "3f9f6a", 520, 640))],
        air=("dust", "ffffff/.8"), mist="e8fff8", depths="0f4a66",
        accent="ffcb4a", light="fff0b8/.5", body=("9a6a45", "4a2f2f"), stone="c08c5c", cover=("e4c07a", "fff0bc"), roots="6e4730",
        thorn=("2f0f45", "8a2a9c"), mushroom="ff6250", door=("5a3a2a", "f0c060", "ffffff", "4ad0d8")),
    "voltville": dict(
        title="Voltville", song="neon", decor="neon", ground=BRICKS, frame=GEARS,
        sky=("0b0a2a", "3a1a66", "e0407f", "ffc2f0", (1250, 330), 92), sky_more=dict(halo=.45, star_light=.5),
        layers=[(.06, landmark("towers", "3b2268", "a83a80", "ffb0e0", "62e4ff", 640, 170)), (.15, landmark("towers", "271a55", "7a2f78", "62f0ff", "ff62c0", 560, 260)), (.26, clouds("5a2a7c/.6", "a83a80/.4", 560, 680, 150, 420), -9),
                (.38, landmark("towers", "150f38", "4a2166", "ffe07a", "ff4fa8", 470, 420))],
        air=("rain", "9fe8ff/.35"), mist="ff6fb8", depths="0c0826",
        accent="4fe8ff", light="ff7fd0/.4", body=("2b2350", "0d0b22"), stone="4a3f80", cover=("1f9fc0", "7ff4ff"), roots="221b45",
        thorn=("52061f", "ff3b52"), mushroom="ff4fc0", door=("1c1640", "8a6cff", "ffffff", "5cf0ff")),
    "amberleaf": dict(
        title="Amberleaf", song="autumn", decor="autumn", ground=EARTH, frame=LEAVES, water=("5a9aa0", "1c3450"),
        sky=("56689c", "f0a56a", "ffe0a0", "fff0c8", (1180, 380), 84), sky_more=dict(halo=.5, crater_depth=0),
        layers=[(.05, mountains("a8829a", "f0b98a", 440, 170)), (.12, trees("treeline", "d98a4a", "f7c27f", "ffffff")), (.2, landmark("windmills", "8a5a4c", "eeb276", "fff0d0", "a8433a", 420, 1300)),
                (.32, trees("grove", "b8502f", "e09a5a", "ffd06a")), (.5, trees("trunks", "4a2a30", "a8603f", "ffb85a"))],
        air=("petals", "ff9a3c/.95"), mist="ffd9a0", depths="43222a",
        accent="ffab3d", light="ffcf80/.6", body=("6f4438", "31202a"), stone="9c6a4e", cover=("b5762c", "ffc95a"), roots="523028",
        thorn=("2a0d44", "8a35d0"), mushroom="d8432f", door=("4a2a22", "e8a048", "fffbe6", "ffb43a")),
    "vinewild": dict(
        title="Vinewild", song="jungle", decor="jungle", ground=BRICKS, frame=LEAVES, water=("3fb89a", "0c3f48"),
        sky=("0f5a5c", "4fae84", "e4f2a0", "fffbd0", (900, 330), 70), sky_more=dict(halo=.55, crater_depth=0),
        layers=[(.06, trees("treeline", "4f9f7c", "a8d490", "ffffff")), (.13, landmark("falls", "4a7a68", "a0d090", "d8fbf4", "5fae5a", 560, 1050)), (.24, landmark("ruins", "6f8a6c", "88c088", "fff0a0", "3f8a4a", 520, 920)),
                (.3, trees("grove", "3f5a40", "5fa070", "d8ff9a", "3f9a52")), (.4, growth("palms", "4f4a34", "4f9060", "2f8a48", 560, 620)), (.54, trees("trunks", "2a3f30", "2f6a50", "9fe06a", "5f9a3a"))],
        air=("glow", "e8ff9a/.9"), mist="d0f5b0", depths="0a2a26",
        accent="ffd23f", light="e8ffa0/.7", body=("5a6a52", "1f2f2c"), stone="86987a", cover=("1f8a4a", "8fe05a"), roots="37493a",
        thorn=("4a0a30", "ff3f7a"), mushroom="ff7a3c", door=("37402f", "c0b060", "fffff0", "ffd23f")),
    "tumbletoy": dict(
        title="Tumbletoy", song="toys", decor="toys", ground=PLANKS, frame=FLAGS, bright=True,
        sky=("66b8f0", "ffd0dc", "fff2cc", "fff8dc", (1420, 340), 72), sky_more=dict(halo=.3, crater_depth=0),
        layers=[(.05, clouds("ffffff/.95", "ffe6ee/.85", 240, 420, 130), -5), (.12, landmark("blocks", "ff8a80", "ffe6d2", "ffd45e", "74b8ff", 420, 420)), (.22, floater("balloons", "8f7bff", "ffffff", "ff7fae", 300, 480, 60, 900), -6),
                (.34, landmark("blocks", "e8607a", "f8c0b8", "ffb83c", "4a9ae0", 480, 640)), (.5, hills("7cc8b8", "c0e8cc", 730, 90))],
        air=("confetti", "ffe27a/.9"), mist="ffffff", depths="4a5a9a",
        accent="ffc83c", light="fff4d8/.4", body=("d98f5c", "7d4a4c"), stone="f0b77c", cover=("ef5f6c", "ffb3a8"), roots="a86848",
        thorn=("14235c", "2f4fd8"), mushroom="4aa8f0", door=("3f5aa8", "ffd45e", "ffffff", "ff7fae")),
    "bamboo_hush": dict(
        title="Bamboo Hush", song="bamboo", decor="bamboo", ground=EARTH, frame=LEAVES,
        sky=("3f8f86", "a6d8b0", "f6f5cc", "fffef0", (1050, 340), 96), sky_more=dict(halo=.4, crater_depth=.3),
        layers=[(.05, mountains("7fb8a8", "cfe8c0", 380, 230)), (.13, landmark("pagodas", "6a8a7c", "c0e0b4", "fff2b0", "48685f", 480, 1300)), (.2, growth("bamboo", "8fc48a", "cfe8b4", "c8e89a", 460, 230)),
                (.34, growth("bamboo", "56985f", "9fce94", "86c46a", 520, 330)), (.52, growth("bamboo", "27594a", "5f9a78", "3f8a5a", 620, 620))],
        air=("glow", "f2ffb8/.8"), mist="f0ffe0", depths="173f38",
        accent="ffb04a", light="f4ffc0/.65", body=("6a6048", "2c3530"), stone="98906c", cover=("4a9a48", "b8e86a"), roots="4a4838",
        thorn=("4a0a28", "e02f60"), mushroom="e85a48", door=("5a3028", "d8a050", "fffff0", "ff9f4a")),
    "honeydrip": dict(
        title="Honeydrip", song="honey", decor="honey", ground=COMBS, frame=DRIPS,
        sky=("d9822a", "ffc65a", "fff2ae", "fffbd8", (560, 340), 90), sky_more=dict(halo=.4, crater_depth=0),
        layers=[(.05, hills("f0a93f", "ffd982", 540, 140)), (.13, landmark("hives", "e0912f", "ffd070", "fff0a0", "c47424", 470, 560)), (.25, trees("treeline", "b8a03a", "f0c858", "ffffff")), (.38, landmark("hives", "a8601f", "e0a040", "ffd95a", "8a4a1c", 560, 900)),
                (.52, hills("8a6a24", "d0983a", 740, 90))],
        air=("glow", "fff0a0/.8"), mist="ffe9a0", depths="5a2f12",
        accent="ffc72e", light="ffe890/.6", body=("b06a26", "552a14"), stone="d8923a", cover=("f2a01e", "ffe27a"), roots="7a451c",
        thorn=("2a1052", "6a30c0"), mushroom="ff7a5a", door=("6a3a18", "ffc94a", "fffff0", "ff9c2e")),
    "hollowmoor": dict(
        title="Hollowmoor", song="haunted", decor="haunted", ground=EARTH, frame=SPIKES,
        sky=("140f33", "4a2a6e", "e8743c", "ffe6a8", (1180, 350), 120), sky_more=dict(halo=.45, star_light=.6),
        layers=[(.05, hills("6a3a72", "c0604a", 570, 130)), (.11, clouds("3a2258/.7", "7a3a66/.4", 330, 520, 110, 620), -10), (.18, landmark("houses", "3a2354", "8f4a58", "ffd25a", "251640", 480, 430)),
                (.32, growth("willows", "2a1a3f", "6a3a58", "3f2f5a", 470, 760)), (.48, landmark("houses", "1a1130", "4a2848", "ff9a3c", "100a22", 440, 980))],
        air=("glow", "b8ff9a/.8"), mist="b07fe0", depths="0d0820",
        accent="ff9a2e", light="ff9f5a/.4", body=("352a4a", "120e20"), stone="5a4d72", cover=("5a4a9c", "a58af0"), roots="2a213c",
        thorn=("0f3a1c", "5cf07a"), mushroom="9af05a", door=("241a38", "a06fe0", "fffbe0", "ff9a2e")),
    "prismvale": dict(
        title="Prismvale", song="prism", decor="prism", ground=EARTH, frame=SPIKES, bright=False,
        sky=("2b2a78", "8f7be0", "ffd0f0", "ffffff", (760, 330), 60), sky_more=dict(halo=.6, crater_depth=0, star_light=.4, aurora="7fe8ff/.7"),
        layers=[(.06, mountains("7f78d0", "e0b8ec", 420, 200, "ffffff/.6")), (.15, landmark("crystals", "9fc4ff", "e8c0ee", "ffffff", "f0a0e8", 480, 420)), (.28, islands("7a70c0", "b8a0e0", "c8b0ff", 340, 560, 140, 900)),
                (.4, landmark("crystals", "5a78d8", "b088dc", "c8f8ff", "b060d0", 560, 700)), (.54, hills("5a4aa8", "9878d0", 750, 80))],
        air=("glow", "ffffff/.9"), mist="f0c8ff", depths="231a58",
        accent="7ff0ff", light="e8c8ff/.6", body=("5a4a9a", "221a50"), stone="8a7ad0", cover=("7a90f0", "d8f0ff"), roots="463a80",
        thorn=("520a30", "ff3f70"), mushroom="ff8fe0", door=("3a2f78", "b8a8ff", "ffffff", "ffb0f0")),
    "goldmane_plains": dict(
        title="Goldmane Plains", song="savanna", decor="savanna", ground=EARTH, frame=LEAVES,
        sky=("8a3f62", "f28a45", "ffd874", "fff0b0", (960, 480), 190), sky_more=dict(halo=.5, crater_depth=0),
        layers=[(.05, mountains("c0665a", "f8b060", 560, 100)), (.12, hills("d88048", "fcc068", 660, 70)), (.22, growth("acacias", "7a3f38", "eaa052", "a8683a", 400, 780)), (.36, hills("a8582f", "dc9444", 740, 60)), (.46, growth("acacias", "3f2030", "a85c34", "5a3a30", 600, 1250))],
        air=("dust", "ffe8a0/.8"), mist="ffd080", depths="4a2028",
        accent="ffd04a", light="ffca70/.65", body=("9a5636", "48242a"), stone="c98450", cover=("c9962e", "ffe07a"), roots="6e3a2c",
        thorn=("1c1048", "5a3ad0"), mushroom="f05a3c", door=("4a2824", "f0b050", "fffbe0", "ffce4a")),
    "thousand_lights": dict(
        title="Thousand Lights", song="lanterns", decor="lanterns", ground=PLANKS, frame=FLAGS,
        sky=("0a1238", "2a2f72", "c0607a", "fff0d8", (1350, 330), 74), sky_more=dict(halo=.35, star_light=.9),
        layers=[(.05, mountains("3a3a78", "8f5078", 440, 180)), (.1, floater("lanterns", "ff9a4a", "ffffff", "ffcf6a", 230, 560, 34, 210), 4), (.18, landmark("pagodas", "3a2a58", "8a4a6c", "ffd97a", "5a2f52", 540, 640)),
                (.28, floater("lanterns", "ff7a3c", "ffffff", "ffb84a", 240, 520, 56, 420), 7), (.4, landmark("houses", "1f1a42", "5a3460", "ffd060", "34204a", 420, 560)), (.54, floater("lanterns", "ff8a3c", "ffffff", "ff5f5a", 260, 460, 78, 1100), 9)],
        air=("glow", "ffc060/.95"), mist="d080a0", depths="0c0a28",
        accent="ffb340", light="ffb060/.4", body=("4a3050", "1a1230"), stone="7a5068", cover=("a83a4a", "ff8a70"), roots="38233f",
        thorn=("0a3a4a", "3fe0f0"), mushroom="ffd25a", door=("3a1c30", "f0a848", "fffbe8", "ffc24a")),
    "pixelwick": dict(
        title="Pixelwick", song="pixels", decor="pixels", ground=PIXELS, frame=GEARS, bright=True,
        sky=("3f6fe8", "7fc0ff", "d8f4ff", "fff6a0", (380, 330), 0), sky_more=dict(halo=0, crater_depth=0),
        layers=[(.08, landmark("pixels", "8fc8f0", "c8ecfa", "ffffff", "b8e0ff", 380, 520)), (.22, landmark("pixels", "58b878", "a8e4b0", "ffd83c", "8fe07a", 330, 620)), (.42, landmark("pixels", "2f8a5a", "6fc48a", "ffb020", "58c060", 300, 820))],
        air=("squares", "ffffff/.8"), mist=None, depths="2a4a8a",
        accent="ffcf2e", light="ffffff/0", body=("b8683c", "6a3430"), stone="e09a58", cover=("38a848", "96e858"), roots="8a4c34",
        thorn=("2a1450", "6a2fd0"), mushroom="f04a4a", door=("4a3a88", "ffd83c", "ffffff", "5ce0ff")),
    "mirebloom": dict(
        title="Mirebloom", song="swamp", decor="swamp", ground=EARTH, frame=LEAVES,
        sky=("12323a", "3a6a5a", "b8c87a", "f0ffc8", (1300, 340), 82), sky_more=dict(halo=.4, star_light=.3),
        layers=[(.06, trees("treeline", "3f6f60", "88a878", "ffffff")), (.15, growth("willows", "2f5048", "6f9070", "5a8a58", 520, 520)), (.28, landmark("houses", "2a4440", "5a7a62", "ffe07a", "24382f", 380, 1500)), (.36, growth("willows", "1c3630", "44685a", "35604a", 600, 780)), (.54, trees("trunks", "0f2422", "2a4a40", "a8e07a"))],
        air=("glow", "c8ff7a/.95"), mist="b8e0a0", depths="081a1a",
        accent="d0f04a", light="d8ff9a/.4", body=("3c4438", "141c1c"), stone="66705a", cover=("4a7a3a", "a8d058"), roots="2c342c",
        thorn=("4a0a3c", "f04fa0"), mushroom="c86af0", door=("28302a", "98a85a", "fbffe0", "d8f05a")),
    "moonring_circus": dict(
        title="Moonring Circus", song="circus", decor="circus", ground=PLANKS, frame=FLAGS,
        sky=("1a1450", "6a3a9c", "ff9a8a", "fff4d0", (900, 340), 100), sky_more=dict(halo=.45, star_light=.8),
        layers=[(.05, hills("6a4aa0", "d88098", 600, 110)), (.12, landmark("tents", "d85a80", "e08a90", "ffe07a", "ffe8dc", 440, 760)), (.2, floater("balloons", "ff6f7a", "fff0d8", "7a8cff", 280, 440, 50, 1000), -6), (.34, landmark("tents", "8a2f6a", "b05a7c", "ffd05a", "e0b0c0", 560, 1150)),
                (.52, hills("4a2a68", "8a4a78", 750, 70))],
        air=("confetti", "ffd05a/.9"), mist="ffa8b0", depths="1c1040",
        accent="ffd04a", light="ffc0d8/.4", body=("8a4a50", "3a1f3a"), stone="b8705c", cover=("7a3ab0", "d490ff"), roots="5c3040",
        thorn=("0a3a40", "30dcc8"), mushroom="ff5a78", door=("4a2050", "ffd05a", "ffffff", "ff8fb0")),
    "inkwell_library": dict(
        title="Inkwell Library", song="library", decor="library", ground=PLANKS, frame=DRIPS,
        sky=("2a1a2c", "6a3f3c", "e8a860", "ffe8b0", (1150, 370), 0), sky_more=dict(halo=.5, crater_depth=0),
        layers=[(.06, landmark("books", "7a4a44", "c88858", "ffd88a", "5a5a6c", 620, 300)), (.17, landmark("books", "5c3038", "a86a4c", "ffd070", "2f4a58", 520, 420)), (.28, floater("lanterns", "ffc05a", "ffffff", "ffe09a", 260, 460, 40, 640), 0), (.42, landmark("books", "33202c", "6a4038", "e8b050", "1f3038", 460, 900))],
        air=("glow", "ffe0a0/.9"), mist="ffcf90", depths="20121c",
        accent="ffcf5a", light="ffcf80/.5", body=("7a4c34", "35201f"), stone="a86f48", cover=("2f7a6c", "8ed8b0"), roots="55362a",
        thorn=("4a0a2a", "ff4f6a"), mushroom="5a8af0", door=("40261e", "d8a04a", "fffbe6", "ffc04a")),
    "thunderpeak": dict(
        title="Thunderpeak", song="storm", decor="storm", ground=BRICKS, frame=SPIKES,
        sky=("0e1530", "2f4066", "8a9ab8", "dff0ff", (640, 330), 50), sky_more=dict(halo=.55),
        layers=[(.05, mountains("4a5a80", "8292b0", 380, 230, "dcecff/.5")), (.1, clouds("3a4668/.95", "6a7898/.8", 220, 400, 190, 420), -16), (.2, spires("33405f", "6a7a9a", "8fd8ff/.8", 560, 420)), (.33, clouds("5c6e8f/.5", "8fa1bf/.6", 480, 600, 170, 430), -22), (.48, spires("18203a", "44527a", "b8a0ff/.8", 480, 620))],
        air=("rain", "c8e0ff/.5"), mist="a8b8d8", depths="0a1024",
        accent="8fe4ff", light="b0d0ff/.4", body=("414a66", "161a2c"), stone="69748f", cover=("3f6f8a", "a0d8e8"), roots="2c3348",
        thorn=("520a1c", "ff4a4a"), mushroom="ffd23f", door=("232a44", "8fa8e0", "ffffff", "8fe4ff")),
    "rainbow_falls": dict(
        title="Rainbow Falls", song="falls", decor="falls", ground=EARTH, frame=LEAVES, bright=True, rainbow=True, salty=True, water=("4ac8e0", "164a8a"),
        sky=("2f8fe0", "a0e0f0", "fff0dc", "fffbe0", (380, 320), 58), sky_more=dict(halo=.4, crater_depth=0),
        layers=[(.05, clouds("ffffff/.95", "d8f0fa/.85", 240, 400, 130), -5), (.12, landmark("falls", "7a9ac0", "d0ece8", "c8f4ff", "7ac890", 600, 860)), (.24, islands("8a90b0", "a8d8d8", "88d898", 330, 540, 170, 800)), (.34, landmark("falls", "4f8a90", "a0dcc8", "b0f0ff", "58b868", 440, 1100)),
                (.5, hills("4aa878", "a0dca0", 740, 90))],
        air=("bubbles", "ffffff/.55"), mist="ffffff", depths="1f5a7a",
        accent="ff7fc0", light="fff8d0/.55", body=("7a6a80", "38304f"), stone="a890a4", cover=("34b070", "a8f088"), roots="564a60",
        thorn=("4a0a28", "e02a5c"), mushroom="ff9a3c", door=("4a4070", "a8c8ff", "ffffff", "ff9fd8")),
    # --- Behind the rifts. ---
    "hollow_below": dict(
        title="The Hollow Below", song="hollow", decor="haunted", ground=EARTH, frame=SPIKES, rift=True,
        sky=("05030f", "1a0b38", "4a1460", "c8ff9a", (1300, 260), 44), sky_more=dict(halo=.6, star_light=.25, aurora="5cff9a/.35"),
        layers=[(.05, spires("2a1650", "5a2070", "8affb0/.5", 620, 300, True)), (.12, landmark("ruins", "24123f", "4a1a5c", "9affc0", "170a2c", 520, 620)), (.22, clouds("2a1450/.7", "5a2470/.4", 420, 640, 170, 460), -14),
                (.34, growth("willows", "160a2a", "3a1650", "2a5a48", 560, 620)), (.5, spires("0c0518", "2a1040", "6affa0/.6", 560, 420, True))],
        air=("glow", "8affb0/.9"), mist="7a3ab0", depths="04020a",
        accent="7affa8", light="8affc0/.3", body=("2c1c48", "0a0616"), stone="4c3a6c", cover=("2f8f6a", "9affc4"), roots="1c1230",
        thorn=("4a0626", "ff3f7a"), mushroom="7af0c0", door=("1a1030", "7affa8", "ffffff", "9affc4")),
    "furnace_heart": dict(
        title="Furnace Heart", song="furnace", decor="ember", ground=BRICKS, frame=DRIPS, rift=True,
        sky=("140408", "5a1010", "ff6a1a", "ffe0a0", (1500, 380), 130), sky_more=dict(halo=.8, crater_depth=0),
        layers=[(.05, mountains("5a1a1a", "c04a1c", 420, 220)), (.12, spires("3a1016", "a03a1c", "ffb04a/.8", 600, 320, True)), (.22, landmark("falls", "4a141a", "b04420", "ffd05a", "ff7a2a", 600, 900)), (.36, spires("240a10", "7a2418", "ff8a3a/.7", 520, 460)),
                (.52, hills("1a070c", "5a1a14", 740, 80))],
        air=("glow", "ffb04a/1"), mist="ff7a3a", depths="1c0506",
        accent="ffb03a", light="ff9a4a/.5", body=("4a3038", "1c0f14"), stone="7a5a5c", cover=("8a8490", "e0d8dc"), roots="33191c",
        thorn=("7a1604", "ff7a12"), mushroom="4fc8e0", door=("2a1216", "ffc25a", "ffffff", "ffd87a")),
    "grinding_works": dict(
        title="The Grinding Works", song="grinder", decor="clockwork", ground=PLANKS, frame=GEARS, rift=True,
        sky=("08141c", "123a44", "3f8a7a", "ffd88a", (420, 300), 70), sky_more=dict(halo=.4, crater_depth=0),
        layers=[(.05, landmark("towers", "1c4048", "3f7a72", "ffc85a", "122a34", 660, 200)), (.14, landmark("windmills", "163840", "356a66", "ffd88a", "c8743a", 560, 640)), (.24, clouds("2a5a5c/.8", "4a8a80/.5", 420, 660, 160, 420), -20),
                (.36, landmark("towers", "0e2830", "285450", "ff9a4a", "0a1c24", 520, 420)), (.52, landmark("blocks", "08181e", "1c3e40", "ffc85a", "c8743a", 380, 700))],
        air=("dust", "ffd88a/.7"), mist="6ab8a8", depths="040c10",
        accent="ffc85a", light="a0f0d8/.3", body=("5a4a3c", "221c18"), stone="8a7a64", cover=("b8743a", "ffc27a"), roots="3c3028",
        thorn=("5a0a2a", "ff4a8a"), mushroom="5ad8c0", door=("2c2420", "ffc85a", "ffffff", "8affe0")),
    "grumps_throne": dict(
        title="The Grump's Throne", song="throne", decor="royal", ground=BRICKS, frame=FLAGS, rift=True,
        sky=("12061e", "4a1038", "d8405a", "ffe8b0", (1430, 330), 150), sky_more=dict(halo=.6, star_light=.3),
        layers=[(.05, mountains("4a1a48", "a83a5a", 440, 180)), (.12, landmark("castles", "381438", "8a2c50", "ffd25a", "5a1a4a", 640, 900)), (.22, clouds("4a1c44/.7", "a03c58/.4", 380, 600, 160, 520), -12),
                (.36, landmark("ruins", "24102a", "5c1f3e", "ffb04a", "180a1e", 460, 640)), (.52, landmark("castles", "150818", "3a1430", "ffd25a", "2a0f24", 420, 1100))],
        air=("confetti", "ffc85a/.8"), mist="e0507a", depths="0c0412",
        accent="ffc84a", light="ffb0a0/.4", body=("5a3048", "20101e"), stone="84566c", cover=("b8294f", "ff7f9a"), roots="3a1c30",
        thorn=("0a4a5a", "3af0ff"), mushroom="6ae0a0", door=("2a1024", "ffd05a", "ffffff", "ffb43e")),
    "old_wood": dict(
        title="The Old Wood", song="old_wood", decor="forest", ground=EARTH, frame=LEAVES, rift=True,
        sky=("050c12", "10302c", "4a7a4a", "f0ffd0", (1380, 330), 62), sky_more=dict(halo=.7, star_light=.2),
        layers=[(.05, trees("treeline", "3a5a48", "5f8a5c", "ffffff", "2f5a44")), (.14, trees("grove", "35382c", "4a7450", "ffffff", "2c5a3a")), (.24, trees("trunks", "3a3a2e", "3f6448", "ffc85a", "4f7a34")),
                (.36, growth("deadwood", "2a2620", "2f4a38", "2a2620", 620, 760)), (.54, trees("trunks", "1c1f1a", "1f3a2c", "ffb040", "35521f"))],
        air=("glow", "d8ff7a/.95"), mist="8ac08a", depths="050c0a",
        accent="ffb43a", light="d0ffa0/.45", body=("4a3a2c", "14110f"), stone="7a6a58", cover=("23582e", "7ab84a"), roots="33281e",
        thorn=("3a0616", "e8305a"), mushroom="e0483a", door=("33281e", "ffb43a", "fffbe0", "9aff6a")),
    "sunken_deep": dict(
        title="The Sunken Deep", song="sunken", decor="reef", ground=EARTH, frame=DRIPS, rift=True, salty=True, water=("1f7f9a", "020c22"),
        sky=("01060f", "04203a", "0c4a64", "d0ffff", (1300, 260), 10), sky_more=dict(halo=.4),
        layers=[(.05, spires("0a3048", "0f5068", "5affe0/.4", 620, 300, True)), (.3, spires("061c30", "0a3a50", "5affe0/.3", 520, 460, True))],
        air=("bubbles", "c8fff8/.6"), mist="2a8aa0", depths="010610",
        accent="7affe8", light="8af0ff/.3", body=("2c4a5a", "071420"), stone="5a8a90", cover=("8a9a80", "d8e0b0"), roots="1c3644",
        thorn=("3a0633", "ff4aa0"), mushroom="ff9a5a", door=("12303f", "7affe8", "ffffff", "ffe07a")),
}

SCRIPTS = dict(sea="sea_layer", landmark="landmark_layer", growth="growth_layer", floater="floater_layer", ridge="ridge_layer", cloud="cloud_layer", tree="tree_layer",
               spire="spire_layer", island="island_layer", cosmic="cosmic_layer")
TEXTURES = dict(dot="res://resources/effects/soft_dot.tres", petal="res://assets/effects/petal.svg", bubble="res://assets/effects/bubble.svg",
                rain="res://assets/effects/rain.svg", square="res://assets/effects/square.svg")
COLORS = {"color", "glint", "haze", "glow", "second", "leaf", "light", "grass", "cap"}


def value(name, given):
    if name in COLORS:
        return color(given)
    return str(given).lower() if isinstance(given, bool) else str(given)


def frame(name, scroll, repeats=True, drift=0):
    lines = [f'[node name="{name}Frame" type="Parallax2D" parent="."]', f"scroll_scale = Vector2({scroll}, 1)"]
    if repeats:
        lines += ["repeat_size = Vector2(3840, 0)", "repeat_times = 3"]
    if drift:
        lines.append(f"autoscroll = Vector2({drift}, 0)")
    return "\n".join(lines) + "\n\n"


def backdrop(name, world):
    top, middle, horizon, moon, place, radius = world["sky"]
    more = dict(world["sky_more"])
    texture, amount, lifetime, way, speed, size, spin, additive = AIR[world["air"][0]]
    used = sorted({layer[1][0] for layer in world["layers"]})
    out = ['[gd_scene format=3]\n\n[ext_resource type="Shader" path="res://shaders/sky.gdshader" id="sky_shader"]\n'
           '[ext_resource type="Shader" path="res://shaders/mist.gdshader" id="mist_shader"]\n'
           f'[ext_resource type="Texture2D" path="{TEXTURES[texture]}" id="speck"]\n'
           '[ext_resource type="Texture2D" path="res://resources/worlds/mist_noise.tres" id="noise"]\n']
    out += [f'[ext_resource type="Script" path="res://scripts/world/{SCRIPTS[kind]}.gd" id="{kind}"]\n' for kind in used]
    sky = dict(top_color=color(top), middle_color=color(middle), horizon_color=color(horizon), moon_color=color(moon),
               moon_position="Vector2(%d, %d)" % place, moon_radius=float(max(radius, 1)), crater_depth=float(more.get("crater_depth", 1)),
               star_light=float(more.get("star_light", 0)), halo=float(more.get("halo", .3)))
    if "aurora" in more:
        sky["aurora_color"] = color(more["aurora"])
    if world.get("rainbow"):
        sky["rainbow"] = 0.34
    out.append('\n[sub_resource type="ShaderMaterial" id="sky"]\nshader = ExtResource("sky_shader")\n' + "".join(f"shader_parameter/{k} = {v}\n" for k, v in sky.items()))
    if world["mist"]:
        out.append('\n[sub_resource type="ShaderMaterial" id="mist"]\nshader = ExtResource("mist_shader")\n'
                   f'shader_parameter/mist_color = {color(world["mist"])}\nshader_parameter/noise = ExtResource("noise")\nshader_parameter/speed = 0.006\nshader_parameter/density = 0.45\n')
    out.append('\n[sub_resource type="Curve" id="blink"]\n_data = [Vector2(0, 0), 0.0, 0.0, 0, 0, Vector2(0.15, 1), 0.0, 0.0, 0, 0, Vector2(0.85, 1), 0.0, 0.0, 0, 0, Vector2(1, 0), 0.0, 0.0, 0, 0]\npoint_count = 4\n'
               '\n[sub_resource type="CurveTexture" id="blink_texture"]\ncurve = SubResource("blink")\n')
    flight = ["particle_flag_disable_z = true", "emission_shape = 3", "emission_box_extents = Vector3(1300, %d, 1)" % (500 if texture == "rain" else 420),
              f"direction = Vector3({way[0]}, {way[1]}, 0)", f"spread = {2.0 if texture == 'rain' else 24.0 if texture != 'dot' else 180.0}",
              f"initial_velocity_min = {float(speed[0])}", f"initial_velocity_max = {float(speed[1])}", "gravity = Vector3(0, 0, 0)",
              f"scale_min = {size[0]}", f"scale_max = {size[1]}", 'scale_curve = SubResource("blink_texture")']
    if spin:
        flight += ["angle_max = 360.0", f"angular_velocity_min = {-float(spin)}", f"angular_velocity_max = {float(spin)}"]
    if texture == "rain":
        flight += ["angle_min = 9.0", "angle_max = 9.0"]
    if texture in ("dot", "petal", "bubble"):
        flight += ["turbulence_enabled = true", "turbulence_noise_strength = 0.6", "turbulence_noise_scale = 3.0", "turbulence_influence_min = 0.03", "turbulence_influence_max = 0.08"]
    out.append('\n[sub_resource type="ParticleProcessMaterial" id="flight"]\n' + "\n".join(flight) + "\n")
    out.append(f'\n[sub_resource type="CanvasItemMaterial" id="light"]\nblend_mode = {int(additive)}\nlight_mode = 1\n')
    out.append(f'\n[node name="{name.title().replace("_", "")}Backdrop" type="Node2D"]\n\n')
    out.append(frame("Sky", 0, False) + '[node name="Sky" type="Polygon2D" parent="SkyFrame"]\nlight_mask = 0\nmaterial = SubResource("sky")\n'
               'polygon = PackedVector2Array(-600, -900, 4400, -900, 4400, 1980, -600, 1980)\n\n')
    middle_layer = len(world["layers"]) // 2
    for index, layer in enumerate(world["layers"]):
        scroll, (kind, look) = layer[0], layer[1]
        label = f"Layer{index + 1}"
        out.append(frame(label, scroll, drift=layer[2] if len(layer) > 2 else 0))
        out.append(f'[node name="{label}" type="Node2D" parent="{label}Frame"]\nlight_mask = 0\nscript = ExtResource("{kind}")\n'
                   + "".join(f"{k} = {value(k, v)}\n" for k, v in look.items()) + f"layer_seed = {index * 7 + 3}\n\n")
        if world["mist"] and index == middle_layer:
            out.append(frame("Mist", 0, False) + '[node name="Mist" type="ColorRect" parent="MistFrame"]\nlight_mask = 0\nmaterial = SubResource("mist")\n'
                       "offset_left = -600.0\noffset_top = 570.0\noffset_right = 4400.0\noffset_bottom = 940.0\nmouse_filter = 2\n\n")
    deep = color(world["depths"], 1)[6:-1].rsplit(",", 1)[0]
    out.append(frame("Depths", 0, False) + '[node name="Depths" type="Polygon2D" parent="DepthsFrame"]\nlight_mask = 0\n'
               "polygon = PackedVector2Array(-600, 815, 4400, 815, 4400, 1010, 4400, 1980, -600, 1980, -600, 1010)\n"
               "polygons = [PackedInt32Array(0, 1, 2, 5), PackedInt32Array(5, 2, 3, 4)]\n"
               f"vertex_colors = PackedColorArray({deep}, 0, {deep}, 0, {deep}, 1, {deep}, 1, {deep}, 1, {deep}, 1)\n\n")
    out.append(frame("Air", 0, False) + f'[node name="Air" type="GPUParticles2D" parent="AirFrame"]\nmodulate = {color(world["air"][1])}\nmaterial = SubResource("light")\n'
               f'position = Vector2(960, 520)\namount = {amount}\ntexture = ExtResource("speck")\nlifetime = {float(lifetime)}\npreprocess = {float(lifetime)}\n'
               'visibility_rect = Rect2(-1700, -1400, 3600, 2800)\nprocess_material = SubResource("flight")\n')
    return "".join(out)


def theme(name, world):
    looks = dict(accent=world["accent"], light=world["light"], body_top=world["body"][0], body_bottom=world["body"][1], stone=world["stone"], cover=world["cover"][0],
                 cover_highlight=world["cover"][1], roots=world["roots"], thorn_base=world["thorn"][0], thorn_tip=world["thorn"][1], mushroom=world["mushroom"], water=world.get("water", WATER)[0], water_deep=world.get("water", WATER)[1],
                 door_frame=world["door"][0], door_frame_edge=world["door"][1], door_core=world["door"][2], door_rim=world["door"][3])
    return ('[gd_resource type="Resource" script_class="WorldTheme" format=3]\n\n[ext_resource type="Script" path="res://scripts/world/world_theme.gd" id="1"]\n'
            f'[ext_resource type="PackedScene" path="res://scenes/worlds/{name}_backdrop.tscn" id="2"]\n[ext_resource type="Resource" path="res://resources/music/{world["song"]}.tres" id="3"]\n\n'
            f'[resource]\nscript = ExtResource("1")\nid = &"{name}"\ntitle = "{world["title"]}"\nbackdrop = ExtResource("2")\nmusic = ExtResource("3")\n'
            f'decor = {DECOR[world["decor"]]}\nframe = {world["frame"]}\nis_bright = {str(world.get("bright", False)).lower()}\nground = {world["ground"]}\n' + ("is_salty = true\n" if world.get("salty") else "")
            + "".join(f"{k} = {color(v)}\n" for k, v in looks.items()))


def write(path, text):
    (ROOT / path).write_text(text, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    for chosen in sys.argv[1:] or WORLDS:
        write(f"scenes/worlds/{chosen}_backdrop.tscn", backdrop(chosen, WORLDS[chosen]))
        write(f"resources/worlds/{'rifts/' if WORLDS[chosen].get('rift') else ''}{chosen}.tres", theme(chosen, WORLDS[chosen]))
    print(f"{len(sys.argv[1:] or WORLDS)} worlds written")
