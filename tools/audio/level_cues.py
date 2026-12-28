"""Puts every sound cue on its channel and levels it by measurement.

For each cue the loudest third of a second of its recordings is measured. The cue then gets the volume that brings
it to the loudness its channel should have. Sounds from design_sounds.py were made at their final loudness and stay.

Usage: .toolchain/python/Scripts/python tools/audio/level_cues.py     Needs ffmpeg. Run it after sounds have changed.
"""
import re
import subprocess
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[2]
RATE = 44100
CHANNELS = {"movement": 0, "traps": 1, "interface": 2, "cinematic": 3}
# Decibels of the loudest third of a second, before the bus.
TARGETS = {"movement": -24.0, "traps": -21.0, "interface": -23.0, "cinematic": -18.0}
MOVEMENT = {"jump", "land", "step", "step_stone", "step_wood", "step_sand", "thud", "splash", "leave_water", "stroke", "slip", "bubble"}
INTERFACE = {"click", "collect", "power_up", "shield", "eat", "gift", "bounty", "bounty_show", "twinkle", "reveal", "trick"}
CINEMATIC = {"death", "respawn", "victory", "lantern", "rift", "escape", "doom", "thunder", "quake", "risen", "rush", "boss_crash", "boss_down", "boss_hurt",
             "boss_snort", "portal", "lights_out", "fake_win", "rewind", "explosion", "piano_crash", "alarm", "party", "caught"}
# Made at their final loudness.
DESIGNED = {"jump": 0.07, "land": 0.06, "step": 0.08, "step_stone": 0.08, "step_wood": 0.08, "step_sand": 0.08, "thud": 0.05, "death": 0.02, "respawn": 0.02,
            "lantern": 0.02, "collect": 0.02, "power_up": 0.02, "shield": 0.03, "victory": 0.0, "rift": 0.02, "click": 0.04, "rush": 0.02}
# Cues that are new, and their recordings.
NEW = {"step": [f"step_soft_{n}" for n in (1, 2, 3, 4)], "step_stone": [f"step_stone_{n}" for n in (1, 2, 3, 4)], "step_wood": [f"step_wood_{n}" for n in (1, 2, 3, 4)],
       "step_sand": [f"step_sand_{n}" for n in (1, 2, 3, 4)], "thud": ["thud"]}


def loudest(path):
    raw = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", str(path), "-f", "f32le", "-ac", "1", "-ar", str(RATE), "-"], capture_output=True, check=True).stdout
    sound = np.frombuffer(raw, "<f4").astype(np.float64)
    window = min(int(0.3 * RATE), len(sound))
    total = np.concatenate([[0.0], np.cumsum(sound ** 2)])
    return 10 * np.log10((total[window:] - total[:-window]).max() / window + 1e-12)


def channel_of(name):
    return "movement" if name in MOVEMENT else "interface" if name in INTERFACE else "cinematic" if name in CINEMATIC else "traps"


def write(name, files, volume, pitch):
    channel = channel_of(name)
    lines = ['[gd_resource type="Resource" script_class="SoundCue" format=3]', "", '[ext_resource type="Script" path="res://scripts/audio/sound_cue.gd" id="1"]']
    lines += [f'[ext_resource type="AudioStream" path="res://assets/audio/sfx/{file}.ogg" id="s{index}"]' for index, file in enumerate(files)]
    streams = ", ".join(f'ExtResource("s{index}")' for index in range(len(files)))
    lines += ["", "[resource]", 'script = ExtResource("1")', f"variations = Array[AudioStream]([{streams}])", f"channel = {CHANNELS[channel]}", f"volume_db = {volume:.1f}",
              f"pitch_variation = {pitch}", f"volume_variation = {3.0 if name.startswith('step') else 1.5 if channel == 'movement' else 0.0}", ""]
    (ROOT / "resources" / "audio" / f"{name}.tres").write_text("\n".join(lines), encoding="utf-8", newline="\n")


def main():
    names = sorted({path.stem for path in (ROOT / "resources" / "audio").glob("*.tres")} | set(NEW))
    for name in names:
        path = ROOT / "resources" / "audio" / f"{name}.tres"
        text = path.read_text(encoding="utf-8") if path.exists() else ""
        files = NEW.get(name) or re.findall(r"sfx/([a-z0-9_]+)\.ogg", text)
        pitch = float((re.search(r"pitch_variation = ([0-9.]+)", text) or [0, "0.05"])[1])
        level = max(loudest(ROOT / "assets" / "audio" / "sfx" / f"{file}.ogg") for file in files)
        if name in DESIGNED:
            volume, pitch = 0.0, DESIGNED[name]
        else:
            volume = float(np.clip(TARGETS[channel_of(name)] - level, -20.0, 6.0))
        write(name, files, volume, pitch)
        print(f"{name:14} {channel_of(name):10} measured {level:6.1f} dB  volume {volume:+5.1f} dB")


if __name__ == "__main__":
    main()
