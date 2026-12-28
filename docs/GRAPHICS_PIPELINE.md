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

**The look is described in `REDESIGN.md`:** the hero carries the only warm light through dim, misty worlds. This document says how it is made.

Colour carries meaning, so a level can be read at a glance:

| Colour | Meaning |
|---|---|
| Warm gold (`WorldLight.GOLD`) | The goal, lanterns, rewards |
| Ember red (`WorldLight.EMBER`) | Danger. Nothing harmless may have it |
| A pale edge of light | Ground to stand on, and the outline of things against the sky |
| True colours | Whatever is within reach of the lantern |

Decoration must never look like a thorn or a door. Lifeless things have no cartoon faces: a stone block has a carved face, and trees are trees.

## Light and grade

Nothing in the game is lit by the engine. Two small files decide the light of everything, and `WorldLight` sets the values they read:

- `shaders/include/light.gdshaderinc` is for the playing plane: ground, pieces, creatures, plants on the ground, particles. A thing shows its own colours
  within reach of the lantern (`Wisp`), and the dim, greyed colours of the dusk outside it. Edges that face the sky get a line of light. What is
  bright and saturated counts as shining and stays as it is, which is how thorns, fire and gold remain readable.
- `shaders/include/grade.gdshaderinc` is for the scenery: sky, mist, layers, water. All colours are pulled towards two tones of the world, middle tones
  towards the dark one, and each layer fades into the air by its distance. `SceneryLayer` knows its distance from how slowly it moves.
- `WorldStage._grade()` reads the two tones, the air and the dusk from the sky of the world. A new world needs no values of its own.
- Heroes are lit from where the wisp floats (`hero.gdshader`), so the light on them moves when they turn.

**A new view** needs nothing: `PieceView` gives it the shared paint. Something that is drawn outside a `PieceView` sets `material = WorldLight.get_paint()`.
A picture with a paint of its own includes `light.gdshaderinc` and calls `light_play`.

## Where art comes from

All pictures are made in the project, so they are sharp at every resolution, small, and need no licences. Two things come from outside:
the two fonts, and the instruments the music and many sounds are played with (credits in `assets/audio/music/LICENSE.md`).

| Kind | Made with |
|---|---|
| Trees, plants, corals, fish, stones, clouds, mountains, ground | Pictures of 3D models, see below |
| Creatures, rulers, traps, buildings, things on the ground | The sculpting studio, see below |
| Sky, mist, water, doorway light, transition | Shaders in `shaders/` |
| Heroes, simple things, everything in the pixel world | Code, using the shapes in `OrganicShape` |
| Icons | SVG in `assets/ui` and `assets/icons` |
| Launcher icon | The sculpting studio (`icon_front`, `icon_back`), then `tools/generate_icons.gd` for the plain icon |
| Start of the app | No picture. The screen stays dark until the title is ready, and the title opens out of the dark (`Main._welcome`). |
| Sounds of the body, the lantern and rewards; the air of the worlds | `tools/audio/design_sounds.py`: recorded instruments and shaped noise |
| Sounds of single traps and creatures | `tools/audio/generate_audio.py`, needs ffmpeg |
| Channels and loudness of all sounds | `tools/audio/level_cues.py` writes them into `resources/audio`, by measurement |
| Music | `tools/audio/compose_music.py`, needs numpy, ffmpeg and what `tools/setup_music.ps1` downloads. The notes are in `songs.py`, the rhythms in `grooves.py`; `arranger.py` gives them to instruments and `orchestra.py` records them with FluidSynth. Three files of equal length per song. |
| Fonts | Cinzel for names and headings, Inter for everything else, both SIL Open Font License (`assets/fonts`) |

## Natural things

`tools/art/bake.gd` builds plants, animals and stones as 3D models in code, lights them once and saves them as pictures in `assets/art`
(33 sheets, 11 MB). The game never draws 3D.

- Most sheets hold light and shade, not colours: `sprite_tint.gdshader` gives them the colours of the world. One sheet of oaks is green
  in one world, orange in the next and pink in a third. Fish and some others hold their real colours.
- `SpriteBatch` draws all pictures of a layer in one call and lets them sway in the wind.
- **Changing or adding one:** edit the models in `tools/art`, run the tool with the name of the picture (its first lines say how),
  import the project. `fits` in the plan makes a model smaller that would be cut off at the edge of its picture.

## The sculpting studio

`tools/art/sculpt.gd` models what `bake.gd` cannot: skin, fur, bark, wet stone, scales and teeth. The models are distance fields in
`tools/art/sculpt/*.gdshaderinc`, lit by a sun, the sky and light that wanders through the skin, and rendered on the graphics card. The plan in
`tools/art/sculpt/plan.gd` names every picture, its size and its poses. The game loads only the finished pictures.

- `Godot --path . --script tools/art/sculpt.gd -- beasts draft` makes one quickly to look at, the same without `draft` the final one. Then import the project.
- `Sculpture` holds the pictures of creatures and traps, about 45 MB. It loads them in the background when the app starts. Pictures of
  scenery go with their world.
- The place of a mouth, a joint or an eye in a model is also a constant in its view. Change both together.

## Being caught

Whatever defeats the hero does it in its own way: the great wheel rolls over it, jaws snap shut and chew, a shark shakes its catch, a toad reels it
in with its tongue, a stare turns it to stone. `CatchScenes` chooses a `CatchScene` for whoever did it, `LevelRuntime` plays it, and `Prey`
tells the figure on screen where it is. The rules have ended by then: a scene is a picture only.

- Between 0.6 and 2.2 s long. A tap ends it at once, so nobody has to wait for the next try.
- No blood. What happens can be seen, but the hero comes back in one piece.
- One thing only hunts from behind: the crushing wheel of a factory engine (`DoomView`), a flywheel of cast iron with teeth of hardened steel, three
  to four times as tall as the hero. It rolls on the ground from `LevelAssembler._find_ground()`, sparks fly where its teeth strike, and it leaves
  the hero lying flat. The owner had the python, the shark and the walking oak removed on 2026-12-28: they did not look real enough.
- Evenly spaced pictures matter more than many. The rules take 60 steps a second and the engine draws between them. `FramePacer` watches
  whether the device keeps up with a screen faster than 75 Hz, and holds half its rate if not. `SpeedMeter` shows what happens on a device.
- What follows the hero on screen every drawn frame, such as the light, reads the place where the hero is drawn
  (`PlayerView._get_drawn_place`), between two steps of the rules. The place of the rules trembles on screens faster than 60 Hz.
- The great wheel rests on the highest ground under its rim (`DoomView.get_rest`). Do not move heavy things along a straight line over uneven ground.
- Nothing spins that would not spin in nature: a hero who turns round is mirrored at once, the way into another world is a hole that breaks open
  in the ground (`VortexView`), and the light in lifts and exits breathes but does not turn.
- A body that is knocked down falls onto the ground that is really below it (`Prey.get_floor`), or into the pit if there is none.
- What can be touched (`light_play`) keeps more light and colour in the dusk than ground and scenery, so that no danger hides in it.
- Animals are modelled after real ones. Teeth are small and lie behind the lips when a mouth is shut; fins have many fine rays and no stripes of
  their own; skins have the pattern of the species (a moray is dark with pale spots), never cobblestones.
- Pictures are never drawn larger than their pixels allow at 1080p with the camera's zoom of 1.2. A script that walks every backdrop found 32
  sheets drawn 1.15 to 2 times too large; they were rendered again at that size. Check new scenery the same way.
- What a scene draws itself (branches, dust) has the paint of the level, so the lantern lights it.
- A scene moves the catcher with `lunge`, `tilt`, `growth`, `opening`, `pull` and `is_turned` of its `PieceView`. `release()` undoes all of it.

## Water

`WaterBody` draws a lake or sea in two parts: `water_back.gdshader` behind everything (depth, light from above, rocks) and
`water_front.gdshader`, a thin veil with the waves in front. Swarms of fish and bubbles are one call each and are moved by their shaders. `SeaLayer` is the
open sea up to the horizon. Each world names its water colours in its theme, and `is_salty` decides
between life of the sea and of lakes. Heroes and creatures stay easy to see: the veil is
weak.

## Sound

`SoundSystem` plays everything, on the buses of `default_bus_layout.tres`:

| Bus | What | Special |
|---|---|---|
| Music | Three layers of a song | Is muffled after a defeat and in the pause; steps back while something plays on Cinematic |
| Ambience | The air of a world: one of ten loops, chosen by `WorldTheme.load_air()` | Fades over when the world changes |
| Movement | Steps for four kinds of ground (`WorldTheme.get_surface()`), jumping, landing, water | Varies in pitch and loudness |
| Traps | Everything a piece does | Heard from its place: quieter when far, and from its side. A little room |
| Interface | Buttons, things collected, powers | - |
| Cinematic | Defeat, new start, lantern, victory, rifts, rulers | A hall around it |

All but the music run into "Effects", which the sound setting controls. A limiter guards the output.

## Heroes

A hero is a `HeroDefinition` in `resources/heroes`: colours, hair, clothes, headgear and extras such as a cape, a tail or
wings. They have the proportions of people (`HeroPose`, `HeroRig`). `HeroAnimator` computes the pose from the real velocity, in layers: standing, stepping,
flying and swimming are blended, and on top come what a body adds by itself: leaning into a start, braking with the heels, pushing off, sinking into a
landing, flinching, getting up. Feet stay on the ground while they carry weight, and hair and cloth swing behind. Nothing is scaled to show movement. Poses are not keyed in an `AnimationPlayer` as the specification suggests,
because steps would then slide. `HeroRig` joins everything to one mesh, so a hero costs one draw call. Each point of the mesh knows which way its
surface leans, and `hero.gdshader` lights it with the light of the world.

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
