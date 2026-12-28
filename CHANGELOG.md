# Changelog

## Unreleased

### Fixed
- A beetle that turns round is mirrored at once. It was squeezed thin on the way, like a sheet of paper that turns, as the hero was before 0.3.1.

## 0.3.3 (2026-12-28)

### Changed
- Wherever the great wheel hunts, the ground is now such that a wheel can really roll over it: gaps it bridges, steps it rolls up, drops it
  falls down. Islands over a void and low ceilings are gone from those levels, so the wheel never hangs in the air or passes through rock.
  Levels differ from those of 0.3.2, so a saved level starts at its beginning.

- On a screen faster than the phone can draw for, such as one of 120 Hz, the game now draws every second picture of the screen, evenly.
  Before, the time between pictures changed all the time, which looked like stutter. A phone that keeps up still gets every picture.
- Edges are smoothed with two samples on phones instead of four, which is cheaper to draw and looks the same on their fine screens.

### Added
- Settings, "Show speed": a line at the top with pictures per second, the longest wait between two pictures, and what the screen can show.

### Fixed
- The wheel dipped into the ground on moving belts.

## 0.3.2 (2026-12-28)

### Changed
- The great wheel rolls on what is below it, as a wheel does: it dips into gaps, rolls up over the corners of steps, drops off edges with its
  weight, and sinks into pits that are wider than itself. Before, it moved along a straight line.
- A softer jump sound: a low, round push and a breath of air, with nothing that clicks or hisses.
- The moray lives in a crevice between rocks and its body sways. Before, it rose out of a flat oval like a stiff pole.
- The pause button stands farther from the corner of the screen.

### Fixed
- On screens that show more than 60 pictures a second, the hero's light trembled against the hero while running. It is now where the hero
  is drawn.
- A hero whose speed wavers, as at a wall, no longer flips from side to side.

## 0.3.1 (2026-12-28)

### Changed
- A hero who turns round is mirrored at once and no longer spins like a sheet of paper.
- A hero who is hit staggers, goes limp, falls onto the ground that is really below, bounces once and lies still. Over a pit the body falls
  into it. Nothing flashes white any more.
- The way into another world is a hole that breaks open in the ground, with cracks, falling stones and dust. The purple whirl is gone, and the
  lights in lifts and exits no longer turn.
- Traps, creatures and everything else that can be touched keep more light and colour in the dusk, and the hero's light reaches farther.
- Levels get harder more slowly: mission 10 is at about a third of full difficulty, mission 50 at three fifths. Levels differ from those of
  0.3.0, so a saved level starts at its beginning.

- Swinging spiked logs hang on shorter vines. They no longer sweep the ground, and for most of their swing there is room to run through below.

### Fixed
- A hero who was hit beside or above a pit no longer lies in the air over it.
- A swinging spiked log kills as far as its spikes can be seen. Before, only its middle did, and the outer spikes could be touched.

## 0.3.0 (2026-12-28)

A complete redesign of how the game looks, moves and sounds. See `docs/REDESIGN.md`.

### Added
- The hero carries a light. Near it everything shows its colours; beyond it lies the dusk of the world, with a pale light on every edge.
- Each world has a mood of its own: its scenery is graded to two tones and fades into mist with the distance.
- Whatever catches the hero does it in its own way: the great wheel rolls over it and leaves it lying, a shark shakes its catch, an eel drags it into its hole, a clam closes, toads and frogs use their tongues, an owl carries it off,
  a stare turns it to stone, fire burns, and wheels roll on over it. A tap ends the scene at once.
- Dust under running feet and in front of braking heels. The lantern lights dust and splinters too.
- The air of every world can be heard: wind, leaves, crickets, waves, a dripping cave, fire, machines, rain, deep water.
- Steps sound like the ground: earth, stone, wood, sand and snow.
- Laps with a plan: calm, building, a peak and letting go, with open ground and something to collect after the hardest part.

### Changed
- Heroes have the proportions of people, and move with weight: they lean into a run, dig in their heels to stop, push off, draw in their legs at the
  top of a jump, sink into a landing, flinch when hit, and get up from one knee after a new start. Nothing swells or blinks any more.
- A hero who is hit is thrown back, falls and stays lying. Nothing bursts.
- Thorns have glowing tips in every world. Ember red means danger everywhere, warm gold means safety and reward.
- Powers are small lights that circle the hero's light, a star rush is a streak of gold, and remarks stand on small dark plates.
- The camera moves with weight: it gathers speed, swings after a blow, dips on a hard landing and moves closer when the hero is caught.
- After a new try the dark draws back from the hero. Changes of level close softly instead of with a hard circle.
- A new interface: thin lines, the typefaces Cinzel and Inter, a new title, display, pause, result and settings.
- Sounds for jumping, landing, falling, the new start, lanterns, collecting, powers, victory and rifts are made from recorded instruments.
- All sounds are levelled by measurement and spread over six channels. The music steps back for great moments and is muffled after a defeat.
- Every creature, trap, building and thing on the ground is newly sculpted, with bark, fur, scales, wet skin and carved stone.
- Sharks, pikes, eels, puffer fish, clams and jellyfish are newly modelled. Hunters open their jaws when they attack.
- Water creatures look like the animals they are: teeth are small and hide behind the lips of a closed mouth, the shark has a short lower jaw under
  its snout, the moray is dark brown with pale spots and a smooth fin, the pike has brown fins with dark blotches, the puffer fish many fine
  spines, and the giant clam a blue-green mantle. Small fish have fine fin rays and natural eyes. The owl has soft plumage.
- The giant wheel is the crushing wheel of a factory engine: a flywheel of cast iron with warning stripes and teeth of hardened steel. It is three
  to four times as tall as the hero, no longer taller than the screen, rolls on the ground it crosses, and throws sparks.
- Scenery is sharp: 32 sheets of background pictures that were drawn up to twice as large as their pixels allowed are rendered again at full size.
- During a chase the camera shows the wheel and the hero together.
- A new app icon: a golden star in a ring of thorny roots.
- Levels are different from those of 0.2.0. A saved level starts at its beginning; level number, points and stars stay.

### Removed
- The walking trees, the giant fish and the monster that came from behind. Only the wheel hunts now, also in The Hollow Below. The Old Wood and
  The Sunken Deep are dangerous enough by themselves.

### Fixed
- The app no longer shows a still picture before the title. The title opens out of the dark.
- Tapping Play in the very first moment no longer leaves the screen dark.
- The giant wheel no longer runs past a hero who still has powers. It stays close behind.

## 0.2.0 (2026-12-27)

### Added
- Tricks that never stop coming: a level starts with 14 kinds, and every five levels bring more, 210 by level 100. Known tricks grow up and
  behave differently, and pairs of tricks work together. The game remembers what was played and lets it rest.
- Twenty-four new written tricks, among them conveyor belts, a shadow that repeats every step, balloons, birthday cakes with a fuse, falling pianos,
  statues that see what moves, doors that lead somewhere else, and bridges nobody can see.
- One trick for each of the thirty worlds that is found nowhere else.
- Special missions at every fifth level: in the dark, one long chase, above a rising fire, on shaking ground, with a shadow at the heels, or full of creatures.
- Four rulers who take turns behind the exit of every twenty-fifth level: the Midnight Owl, Old Clank, the Grand Grump and the Trickster.
- Worlds that change when the player comes back after level 30: night with shy ghosts, or a storm with lightning.
- Rewards that stay for good: four secret heroes (missions 25, 75, 100 and 150), a sixth power, Phoenix (mission 50), and treasure afterwards.
- Twenty heroes to choose from, with detailed faces, hair and clothes, and walking, running, jumping, falling and cheering that follow the real movement.
- Five powers that food builds up: Brave Heart, Fire Sparks, Sky Wings, Thunder Landing and Golden Legend.
- A star in every level: 12 seconds of fast running over pits and through everything.
- Twenty-two more worlds, thirty in all, each with its own scenery and song.
- Eleven new kinds of level section, among them chasing boulders, dizzy mist, moody wind, vanishing landings and false lanterns.
- Ten more kinds of level section made to be funny: doors with boxing gloves, a creature that sneezes the player across a pit, banana
  peels, ground that is a sleeping giant, a small cloud with a bad temper, signs that lie, and a victory that is none.
- The game itself plays jokes: the picture turns upside down, the light goes out, the score falls off, the hero shrinks or grows.
- Creatures and tricks make remarks, and heroes tumble through the air when something kicks them.
- Real water. Heroes swim, dive, walk on the bottom and leap out onto the shore. Coral Court, Saltwind Bay and Rainbow Falls are seas,
  and thirteen more worlds have lakes.
- Life in the water: corals, clownfish and sharks in the sea, weeds, trout, perch and pikes in lakes, and everywhere puffer fish, eels, jellyfish, giant clams with pearls, currents and swarms of small fish.
- Trees that fall, as a bridge or on the hero, and heavy logs that swing from vines.
- Six other worlds that can suddenly swallow the hero, each with a danger of its own and its own music: a hungry monster, a sea of
  fire, a giant wheel, a king who has to be beaten, a forest of walking trees, and a deep sea with a hunter in it.
- Wheels that grow while they chase the hero, springs that throw far, high or back, a magician who swaps places, and an alarm clock that
  sends the hero back one lap.
- Hidden treasures in every level. Some have legs.
- Many tricks have a second version for players who already know the first. Eight different endings take turns.

### Changed
- Trees, plants, mushrooms, corals, fish, stones, clouds, mountains and the ground look natural now: they are modelled in 3D and lit.
  Water has waves, light and depth.
- Coral Court is a tropical lagoon instead of a drawn sea floor. Vinewild is full of trees.
- The ground can open from the first mission on, and twice in each later one.
- A shield and a second jump no longer come from single foods. They are steps of power now. The dandelion is gone.
- All music is newly arranged and recorded with the sounds of real instruments. The app is larger because of it.
- There is nothing to choose after a level: the next one starts by itself. A touch makes it start sooner.
- Levels are called missions, they get difficult sooner, and every new try is counted. The number of tries is unlimited.
- The view is closer to the hero and rises with high climbs.
- Levels are different from those of 0.1.0. A saved level starts at its beginning; level number, points and stars stay.
- Smoother play: the ground is painted ahead bit by bit, only two worlds stay in memory, levels are created several times
  faster, and saving at a lap no longer stops the picture.

### Fixed
- The hero stopped once in the first minutes, although the button was still held.
- A long section could push the food or the treasure out of a lap.

## 0.1.0 (2026-12-26)

### Added
- Godot 4.8 project with enforced static typing, tests, toolchain scripts and an Android debug preset.
- Player movement with variable jump height, coyote time and jump buffering.
- Touch controls: fixed buttons or floating stick, multi-touch, left-handed layout, size and position settings.
- Single-screen levels loaded from data files, with structural checks before play.
- Exit door, spikes, falling, instant retry, level advance and pause.
- Three practice levels without traps.
- Lanternwood, the first world: animated sky, mist, forest, fireflies, mossy platforms, thorns and a glowing exit.
- Pip, the player character, with movement-driven animation.
- Original music and sound effects, synthesised by `tools/audio/generate_audio.py`.
- Title screen, result card, pause menu, screen transitions, app icon and splash screen.
- Scripts for installing the Android SDK and building APKs for phones and the emulator.

- Sixteen new kinds of level section: ground that falls or slides away, thorns that chase or flee, crushers, invisible
  blocks, spring ground, mimics, fake exits, and an exit that runs away.
- Creatures to stomp: beetles, hopping seed frogs, moths and spitting plants.
- Food: a berry shields from one hit, a star makes invincible, a dandelion gives a second jump. Gift boxes, some of them nasty.
- Points, series of stomps, up to three stars per level, and a shield for every 25 glimmers.
- Three more worlds: Sugarmelt, Gearhaven and Starfall.
- A song of its own for every world and the title. Drums and a second voice join as a level gets more exciting.
- Settings: volumes, vibration, screen shake, light effects, stick or buttons, left-handed layout, button size and
  visibility, starting over.
- New animated title with a living logo, and a start picture that fills the screen.
- Light shafts, glow, foreground plants and detailed ground. Devices that are too slow for them turn them off by themselves.

- Every change on GitHub is tested, and every change to `main` is published as a new version.

### Changed
- Levels have 5 to 7 laps. A saved level from an earlier version starts at its beginning.
- Decoration keeps away from thorns, and the top bar is readable on a bright sky.
- Levels are now long, scroll sideways and never run out. They replace the single-screen levels, as the owner decided.
- A defeat leads back to the last lap lantern. Progress is saved and continues after closing the game.
- Four more worlds with their own scenery and music: Frosthollow, Cloudreach, Glowcap Caverns and Emberdeep.
- Rafts, loose stones, mushrooms, beetles, hidden thorns, falling pods and collectible glimmers.
- Every generated lap is played by a route finder before a player sees it.
- The game runs on its own simulation instead of the physics server.

### Fixed
- Beetles could step slightly beyond their ground.
- Every new player would have got the same levels, because the random seed overflowed.
- Jumping over the exit door left the player stuck behind it.
- A respawned player could die a second time, or finish the next level at once, by touching its old surroundings.
- The back gesture paused and resumed at once on Android 16, which reports one press twice.
- The opening screen transition swallowed the first touches of a level.
