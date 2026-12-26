# Graphics and audio

## Direction

Thirty worlds take turns, in this order:

| | | | | |
|---|---|---|---|---|
| Lanternwood | Sugarmelt | Sunscar Dunes | Coral Court | Frosthollow |
| Petalgrove | Crownhold | Glowcap Caverns | Skylark Fair | Saltwind Bay |
| Voltville | Amberleaf | Cloudreach | Vinewild | Tumbletoy |
| Emberdeep | Bamboo Hush | Honeydrip | Hollowmoor | Prismvale |
| Goldmane Plains | Gearhaven | Thousand Lights | Pixelwick | Mirebloom |
| Moonring Circus | Inkwell Library | Thunderpeak | Rainbow Falls | Starfall Rift |

Six more lie behind the rifts: The Hollow Below, Furnace Heart, The Grinding Works, The Grump's Throne, The Old Wood and The Sunken Deep. Their themes are in
`resources/worlds/rifts`, and only the one that the current level leads to is in memory.

Colour carries meaning, so a level can be read at a glance:

| Colour | Meaning |
|---|---|
| Gold glow | The goal |
| Hot pink, red or violet, whichever stands out in that world | Danger |
| Bright edge | Ground to stand on |
| Dark outline and a face | The hero, creatures and tricks that are awake |

Decoration must never look like a thorn or a door.

## Where art comes from

All pictures are made in the project, so they are sharp at every resolution, small, and need no licences. Two things come from outside:
the font, and the instruments the music is played with (credits in `assets/audio/music/LICENSE.md`).

| Kind | Made with |
|---|---|
| Trees, plants, mushrooms, corals, fish, stones, clouds, mountains, ground | Pictures of 3D models, see below |
| Sky, mist, water, doorway light, transition | Shaders in `shaders/` |
| Landmarks, thorns, door, most creatures, heroes | Code, using the shapes in `OrganicShape` |
| Icons | SVG in `assets/ui` and `assets/icons` |
| Launcher icon | `tools/generate_icons.gd`, from the SVG files |
| Start picture | `tools/generate_splash.gd`, a picture of the title's world. It fills the screen until the title appears. |
| Sounds | `tools/audio/generate_audio.py`, needs ffmpeg |
| Music | `tools/audio/compose_music.py`, needs numpy, ffmpeg and what `tools/setup_music.ps1` downloads. The notes are in `songs.py`, the rhythms in `grooves.py`; `arranger.py` gives them to instruments and `orchestra.py` records them with FluidSynth. Three files of equal length per song. |
| Font | Fredoka, SIL Open Font License |

## Natural things

`tools/art/bake.gd` builds plants, animals and stones as 3D models in code, lights them once and saves them as pictures in `assets/art`
(33 sheets, 11 MB). The game never draws 3D.

- Most sheets hold light and shade, not colours: `sprite_tint.gdshader` gives them the colours of the world. One sheet of oaks is green
  in one world, orange in the next and pink in a third. Fish and some others hold their real colours.
- `SpriteBatch` draws all pictures of a layer in one call and lets them sway in the wind.
- **Changing or adding one:** edit the models in `tools/art`, run the tool with the name of the picture (its first lines say how),
  import the project. `fits` in the plan makes a model smaller that would be cut off at the edge of its picture.

## Water

`WaterBody` draws a lake or sea in two parts: `water_back.gdshader` behind everything (depth, light from above, rocks) and
`water_front.gdshader`, a thin veil with the waves in front. Swarms of fish and bubbles are one call each and are moved by their shaders. `SeaLayer` is the
open sea up to the horizon. Each world names its water colours in its theme, and `is_salty` decides
between life of the sea and of lakes. Heroes and creatures stay easy to see: the veil is
weak.

## Heroes

A hero is a `HeroDefinition` in `resources/heroes`: colours, hair, clothes, headgear and extras such as a cape, a tail or
wings. `HeroAnimator` computes the pose from the real velocity: feet stay on the ground while they carry weight, knees
and elbows bend, and hair and cloth swing behind. Poses are not keyed in an `AnimationPlayer` as the specification suggests,
because steps would then slide. `HeroRig` joins everything to one mesh, so a hero costs one draw call.

**Adding a hero:** copy a resource, change it, and add it to `heroes` in `main.tscn`. New clothes are shapes in `HeroWardrobe`.

## Adding a world

1. Add a recipe to `tools/worlds/generate_worlds.py`: colours, sky, ground, frame, and layers of scenery. Run it with the name
   of the world. It writes the theme and the backdrop. The first eight worlds were made by hand; the tool leaves them alone.
2. Add a song to `tools/audio/songs.py`, run `compose_music.py` with its name, and create its `MusicTrack`. The three
   music files need `loop=true` in the import.
3. Import the project and add the path to `worlds` in `main.tscn`.

Existing layers draw trees, pines, the open sea, dunes, hills, mountains, spires, giant mushrooms, clouds, islands, 15 kinds of landmarks (from
pyramids to a circus tent), 8 kinds of growth (from coral to bamboo) and 5 things that float. Small plants and things on the
ground come from `DecorPainter`, one kind per world. A world may also choose ground made of bricks, planks, honeycomb or pixels.

## Rules for speed

- Scenery is drawn once, in one call per layer, and then reused. Add shapes to a `PolygonBatch` instead of drawing each.
- Only the hero and the pieces near the camera redraw each frame.
- The ground of a level is painted one block at a time, a screen before it is needed, never all at the start.
- `WorldLibrary` keeps only the current world and the next one in memory, and loads the next one in the background.
- Light shafts and the darker edges share one full-screen shader, `finish.gdshader`. Do not add a second full-screen pass.
- Lamps and doors glow with a soft additive picture. Full-screen glow, light shafts and foreground plants are extra: the setting
  "Beautiful light effects" turns them off, and `FrameWatch` does so when play stays below 48 frames per second for 10 s.
- One light per exit casts shadows. The backdrop ignores lights.
- Particle emitters are created and drawn once when the game starts, then reused.
- Edges are smoothed four times with light effects, twice without.
- The backdrop has several large transparent layers. This is the first thing to measure on a weak phone.

## Checking a change

Run `tools/capture_screens.gd` (see `TESTING.md`), also with `--rendering-method gl_compatibility`, and look at the
pictures. OpenGL has no 2D edge smoothing, so edges are slightly rougher there.
