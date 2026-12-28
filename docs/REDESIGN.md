# The redesign

On 2026-12-27 the owner rejected the look, the animation, the effects, the sound and the art direction of the build that would
have become 0.3.0, and asked for a complete professional redesign. The endless trap platformer itself stays. This document holds the
audit, the new direction and the plan. `status.md` records what is finished and verified.

## 1. Audit of the build before (2026-12-27)

Pictures of it are in `docs/images/before`.

| Area | Finding |
|---|---|
| Values | The level and the scenery behind it had the same brightness, so nothing stood out. The hero, 100 units tall, was lost. |
| Colour | Every world used many saturated colours at once. No world had a mood, and no two pictures of the game looked related. |
| Light | Everything was painted with its light baked in. Nothing reacted to anything, and there were no shadows. |
| Style | Three styles side by side: heroes from flat shapes, creatures and props as lit 3D pictures, ground as a repeating texture. |
| Animation | Poses followed the velocity, but without anticipation, weight shift, landing impact or follow-through. No states for stumbling, sliding or dying. |
| Effects | Fourteen small particle bursts. Most events had none; traps did not announce themselves. |
| Camera | Follows and looks ahead, shakes on impact. No reveals, no framing of events, no transitions of its own. |
| Sound | One bus for everything. Sounds made from sine waves and noise. No ambience, no ducking, no variation in most cues. |
| Music | Three layers per song, recorded with sampled instruments. Cheerful arrangements that do not fit a tense game. |
| Interface | Rounded pills in bright colours, one playful font: the look of a casual mobile game. |
| Levels | 680 kinds of tricks and a route check for every lap. Pacing inside a lap was random: no build-up, no rest. |
| Speed | Good on the PC (2 ms a frame). The scenery has many large transparent layers; phones were never measured. |

## 2. The new direction: the lantern

**You carry the only warm light through beautiful, dangerous worlds.**

1. **Three planes of value.** The level, where the game is played, is the darkest: nearly a silhouette, with an edge of light from the sky.
   The scenery behind it gets lighter and mistier with the distance. In front, black shapes frame the picture.
2. **Each world has two tones and an air of its own.** The whole scenery is graded to them, so a picture has one mood: a teal
   morning at the bay, a violet dusk in the sugar hills, an amber evening in the autumn wood.
3. **The hero carries a lantern.** Within its reach, things show their true colours and their detail. A creature steps out of the
   dusk into the light. This is where the eye is, and it is always where the player is.
4. **Three colours carry meaning everywhere:** warm gold is safety and reward, ember red is danger, and the pale light of the sky
   lies on what can be stood on. Nothing else may use ember red.
5. **Quiet interface.** Thin lines, one elegant typeface, no pills and no gradients. It leaves the picture alone.
6. **Everything is real.** The owner added this while the work was under way: the hero's death, what creatures do to the hero, traps,
   obstacles, water and every world must look real and move with weight. Heroes have the proportions of people, bodies fall and stay
   where they fall, and nothing pops, blinks or vanishes in a puff.
7. **Sound follows the picture:** the air of each world, footsteps on its ground, weight in every impact, and music that holds its
   breath until something happens.

References named by the owner (Limbo, Inside, Little Nightmares, Dead Cells) guided the principles: silhouettes, mist, restraint, weight.
Nothing of theirs is copied. The lantern, the two tones per world and the meaning of colours are TRAPORA's own.

## 3. How it is built

| Part | Where |
|---|---|
| Lantern and dusk on the playing plane | `shaders/include/light.gdshaderinc`, used by `play.gdshader`, `sprite_tint.gdshader`, `creature.gdshader`, `hero.gdshader` |
| Grade and air of the scenery | `shaders/include/grade.gdshaderinc`, used by the sky, mist, scenery, water and picture shaders |
| The values they read | Global shader values, set by `WorldLight` (`scripts/world/world_light.gd`) |
| Mood of a world | `WorldStage._grade()` reads it from the sky of the world |
| The light the hero carries | `Wisp` (`scripts/player/wisp.gd`): follows late, shows power as small lights, dims when the hero is lost |
| The hero's body and movement | `HeroPose` (proportions), `HeroRig`, `HeroAnimator` (layers of poses) |
| Falling and lying | `FlingScene`, `CrushScene` and the other scenes in `scripts/stage/catches` |
| Effects | `EffectPlayer` with data in `resources/effects`; the lantern lights particles too |
| Camera | `PlayfieldCamera`: a damped spring, a swinging shake, a dip, a slow move closer |
| Sound | `SoundSystem` and `default_bus_layout.tres`; `tools/audio/design_sounds.py` and `level_cues.py` |
| Interface | `resources/ui/trapora_theme.tres`, fonts Cinzel and Inter |

Rules:

- No pass over the whole screen was added. Light and grade happen where things are drawn anyway.
- Everything on the playing plane without a paint of its own gets `WorldLight.get_paint()`. A new view needs nothing else.
- What shines by itself is brighter than 0.86 and saturated. It stays bright in the dusk. Danger is `WorldLight.EMBER`, reward `WorldLight.GOLD`.
- The look is the same with and without "Beautiful light effects". That setting only removes glow, rays, the front shapes and half of the particles.
- Nothing swells, bounces or blinks. Movement is in the pose, and a body that falls stays where it fell.
- Animation never waits: a pose follows what the rules have already done.
- Sounds made by `design_sounds.py` have their final loudness. All others are levelled by `level_cues.py`, by measurement.

## 4. Phases

| # | Phase | State on 2026-12-27 |
|---|---|---|
| 1 | Audit | Done |
| 2 | Direction | Done, this document |
| 3 | Characters and environments | Light, grade, mist and ember thorns in all 36 worlds; heroes with the proportions of people. Not redone: the shapes of creatures and scenery, which the light now shows differently |
| 4 | Animation | New animator: weight shift, lean, braking, push-off, top of a jump, landing, flinch, getting up, limp body. No recorded stumble or slide on slopes: the game has no slopes |
| 5 | Effects and light | Wisp, lit particles, dust for steps and braking, calmer bursts, particle budget. Traps do not yet all announce themselves with an effect of their own |
| 6 | Sound and adaptive music | Six channels, ducking, placed sounds, muffling, ten airs, steps for four grounds, seventeen sounds from recorded instruments. Music: the same songs, mixed differently. **Nobody has listened yet** |
| 7 | Camera, interface, transitions | Camera with weight, soft closing dark, light that returns after a new try, new theme, logo, display, pause, result, settings |
| 8 | Levels and pacing | Every lap follows a `LapArc`: calm, building, a peak, letting go, then open ground and a reward. 48 fresh levels surveyed, none invalid |
| 9 | Performance | Measured on the PC: about a third more time per frame, 1.9 to 2.7 ms. Slow devices skip the edge light and half of the particles. **No phone measured** |
| 10 | QA and release check | 18 new tests, 322 in all, passing. Android builds and the emulator: see `status.md`. Not published |

## 5. What is still open

- **A person has to look and listen.** Everything was judged from single pictures and from measurements. Movement, timing and every sound are unheard and unseen in motion.
- **Only the wheel hunts.** The owner had the walking oak, the fish of the deep and the serpent redone twice on 2026-12-27, also as a real oak, a
  great white shark and a python, and had all three removed on 2026-12-28: none looked real enough. The Old Wood and The Sunken Deep are now
  dangerous by themselves, and the wheel, redesigned as the crushing wheel of a factory engine with steel teeth, also rolls through The Hollow Below.
- **Blurred backdrops.** 32 sheets of scenery were drawn up to twice as large as their pixels allowed. They are rendered again at the size at
  which they are shown; the textures of glows and mist are finer too.
- **The shapes of the other creatures and of the scenery** are those of the build before. The new light shows them as silhouettes with an edge of light, and in
  their own colours near the lantern. If a creature still looks wrong there, its model in `tools/art/sculpt` is the place to change.
- **The 87 sounds of single traps** still come from `generate_audio.py`. They are levelled and have room around them, but they are synthesised.
- **The songs** are those of 0.2.0. Only their place in the mix changed.
- **Traps that announce themselves:** embers where thorns shoot up are a beginning. Each kind of trap could have a sign of its own.
- **A real phone:** speed, memory, touch, loudness.
