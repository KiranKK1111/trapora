# Graphics and audio

## Direction

Eight worlds take turns: **Lanternwood** (forest at dusk), **Sugarmelt** (sweets), **Frosthollow** (snow and northern lights),
**Cloudreach** (bright sky with floating islands), **Glowcap Caverns** (giant glowing mushrooms), **Gearhaven** (a town of
clockwork), **Emberdeep** (volcanoes) and **Starfall** (crystals and planets).
Colour carries meaning, so a level can be read at a glance:

| Colour | Meaning |
|---|---|
| Gold glow | The goal |
| Hot pink or red, violet in Sugarmelt and Emberdeep | Danger |
| Bright edge | Ground to stand on |
| Ivory with a dark outline | Pip, the player |

Decoration must never look like a thorn or a door.

## Where art comes from

Everything is made in the project, so there are no licences to track, it is sharp at every resolution, and the files
are small.

| Kind | Made with |
|---|---|
| Sky, mist, wind, doorway light, transition | Shaders in `shaders/` |
| Trees, platforms, thorns, door, Pip | Code, using the shapes in `OrganicShape` |
| Icons | SVG in `assets/ui` and `assets/icons` |
| Launcher icon | `tools/generate_icons.gd`, from the SVG files |
| Start picture | `tools/generate_splash.gd`, a picture of the title's world. It fills the screen until the title appears. |
| Sounds | `tools/audio/generate_audio.py`, needs ffmpeg |
| Music | `tools/audio/compose_music.py`, needs numpy and ffmpeg. Three files of equal length per song. |
| Font | Fredoka, SIL Open Font License |

Pip's poses are computed from velocity, not keyed in an `AnimationPlayer` as the specification suggests. Steps, lean and
the sprout then always match the real movement. Fixed sequences, such as a cutscene, should use `AnimationPlayer`.

## Adding a world

1. Build a backdrop scene from `Parallax2D` nodes with a repeat width of 3840, each holding a `SceneryLayer`. Existing layers
   draw trees, pines, hills, mountains, spires, giant mushrooms, clouds and islands.
2. Create a `WorldTheme` resource with its colours, backdrop and `MusicTrack`. The three music files need `loop=true` in the import.
3. Add it to `worlds` in `main.tscn`.

No script outside the backdrop needs to change.

## Rules for speed

- Scenery is drawn once, in one call per layer, and then reused. Add shapes to a `PolygonBatch` instead of drawing each.
- Only Pip and the pieces near the camera redraw each frame.
- Lamps and doors glow with a soft additive picture. Full-screen glow, light shafts and foreground plants are extra: the setting
  "Beautiful light effects" turns them off, and `FrameWatch` does so when play stays below 48 frames per second for 10 s.
- One light per exit casts shadows. The backdrop ignores lights.
- Particle emitters are created when the game starts and reused.
- The backdrop has several large transparent layers. This is the first thing to measure on a weak phone.

## Checking a change

Run `tools/capture_screens.gd` (see `TESTING.md`), also with `--rendering-method gl_compatibility`, and look at the
pictures. OpenGL has no 2D edge smoothing, so edges are slightly rougher there.
