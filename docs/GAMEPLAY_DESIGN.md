# Gameplay design

## Owner's decision of 2026-12-23

The specification describes single-screen levels with a fixed camera. After trying the game, the owner replaced that:
long scrolling levels in the spirit of classic platformers, without an end to the series, each beautiful, each taking a
few minutes, and a defeat leads back to the last lap instead of the start. The movement was approved and must not change.
Where this document and `Trapora.md` differ, this document applies.

The same day the owner added: every next step should be a surprise, nobody should know what comes; worlds with their own
colours, creatures to defeat, food and points; 3 to 5 minutes per level for a normal player; music that changes with the
play; full screen with a beautiful title.

On 2026-12-26, after playing version 0.1.0 on a phone, the owner approved the length and the music and asked for tricks as
surprising as in the best trap games, 25 to 30 worlds with their own music, 10 to 20 beautiful heroes to choose from who
really walk, run and jump, 3 to 5 powers that food builds up, a star in every level that gives 10 to 15 seconds of fast
running without obstacles, and an even smoother game.

Later that day, after seeing the next build, the owner asked for professional and elegant music, 20 heroes with an even more beautiful
design, and tricks that are more unexpected, funnier and trickier.

Then the owner decided: the player never chooses a level, the next one follows by itself after a victory. Wheels that grow, long jumps
from springs, hidden treasures, somebody who swaps places, and something that sends the player back a lap. Suddenly another world, unique
and a fight for life. The whole game should feel like an impossible mission, with unlimited chances.

After the next build the owner found fish, mushrooms and above all the water unreal. Heroes should swim in the water and walk or run on land.
Other worlds should look more real as well. There should be more sudden changes of world, and a world full of trees with unexpected
traps that is tough to survive.

Then the owner asked whether the game would feel regular by level 100. A simulation said yes: 38 kinds of tricks, all known by level 20, each met about 45 times. The
owner decided to change that before publishing: surprises spread out, tricks that grow up, special missions, worlds with their own tricks,
a memory between levels, big moments, and a number of tricks that keeps growing with every set of levels.

## Heroes

Twenty heroes can be chosen from the title: Pip, Luna, Rowan, Mika, Ember, Kaito, Rosalie, Finn, Nova, Hazel, Bo, Elara,
Bram, Zip, Poppy, Zuri, Marina, Amir, Yuki and Drago. They differ in looks only. All run and jump exactly alike, so no choice is a disadvantage.
Four more are secrets: Stella (mission 25), Kuro (75), Aurelius (100) and Vesper (150). Until then only their shadows can be seen.

## A level

- One screen tall and about 520 to 1,230 cells wide, divided into 5 to 7 laps.
- A flawless run takes about 2 to 4 minutes with the visits to other worlds, and 1.5 to 2.5 minutes in special missions. A normal player should need 3 to 5 minutes. The owner found this length right.
- Every lap starts at a lantern on safe ground. Passing it, even in the air, lights it.
- Death costs the way back to the last lantern. Time, deaths and collected glimmers stay.
- Reaching the ground at or beyond the door finishes the level. "Restart level" in the pause menu starts from the beginning.
- After a victory the next level starts by itself after 4.5 s. A touch or a jump makes it start sooner. There is no level selection and no
  replay button.
- Tries are unlimited and counted: "Try 7".
- The last steps before the exit are one of eight endings: calm, thorns, falling stones, a pit, three doors, a boulder, a door that punches, or a victory card that is a lie. In
  some levels the exit runs away three times before it gives up.
- Level, lap, time, deaths, points, glimmers, hero and power are saved at every lap and whenever the app is left.

## What can happen

| Piece | Rule | Fairness |
|---|---|---|
| Thorns | Deadly | Always visible |
| Raft | Glides sideways or up and down, and carries the player | Regular rhythm |
| Loose stones | Fall 0.5 s after someone steps on them, return after 2.4 s | Visible cracks, shaking |
| Mushroom | Throws the player up about 5 cells | Harmless |
| Hidden thorns | Shoot up when someone comes near | Visible buds, 0.42 s of stirring |
| Pod | Falls when someone walks below | Hangs in view, 0.35 s of trembling |

## Water

Three worlds are seas (Coral Court, Saltwind Bay, Rainbow Falls), thirteen have lakes, the others are dry. `Main.waters` decides.

- A hero who is deep enough swims. Holding jump rises, each press is a strong stroke, letting go sinks slowly.
- On the bottom the hero walks, at 72% of the running speed. At the surface jump leaps out, high enough for every shore. A press up to 0.45 s before
  reaching the surface counts too, so nobody has to find the right moment.
- Nobody runs out of air. Running and jumping on land are exactly as before.
- The first dive of a game shows "Tap jump to swim up!".
- Seas have corals, clownfish and sharks. Lakes have weeds, stones, trout, perch, carp and pikes.
- Behind the water, small fish and plants are decoration. Whatever is dangerous is larger, in front, and moves differently.

| In the water | What it does | Fairness |
|---|---|---|
| Jellyfish | Rises and sinks | Regular rhythm |
| Puffer fish | Swells to three times its size when somebody comes near | 0.42 s to turn away |
| Shark, in lakes a pike | Takes aim outside the picture, then dashes, again and again | 0.75 s of warning; follows more slowly than anybody swims |
| Eel | Looks out of its den, then bites | 0.5 s |
| Giant clam | Holds a pearl worth points, and snaps shut | 0.34 s |
| Current | Pushes down onto thorns, or back | Visible streaks |

### Creatures

All are squashed from above and deadly from any other side.

| Creature | Behaviour |
|---|---|
| Beetle | Patrols its ground |
| Seed frog | Rests, then hops high enough to walk below |
| Moth | Flies in waves |
| Spitting plant | Spits a seed in a steady rhythm |
| Mimic | Looks like food, grows legs and gives chase |

### Tricks

Their first appearance may well catch the player. That is the joke, and the last lantern is close. Each one looks harmless or
like something known.

**Knowing a trick does not help twice.** Many tricks have two versions. Whoever dies in a lap meets the second one: the
thorns wait one step earlier, the floor that fell stays, the one beside it falls. After that the lap stays as it is, so it
can be learnt. Both versions are proven to be passable.

| Trick | What happens |
|---|---|
| Shifting ground | Falls or slides away when stepped on, approached or jumped over. Some only looks suspicious. |
| Sneaky thorns | Chase the player, or hide in fear |
| Sudden wall | Rises out of the ground |
| Crusher | A sleeping stone that slams down. Some keep sleeping, some stop just above the head and stick out their tongue. |
| Invisible block | Appears when a head hits it |
| Spring ground | Throws whoever steps on it |
| Fake exit, false lantern | Laughs and disappears |
| Boulder | Drops from the sky and gives chase, or comes from the front |
| Kind pit | Closes in time, but only once |
| Vanishing landing | The place to land disappears during the jump, or the one before it does |
| Dizzy mist | Left is right as long as the player is inside. The mist is clearly visible. |
| Moody wind | Carries whoever jumps, and blows the other way the next time |
| Glimmer bait | The glimmers show the way, not always the right one |
| Rising steps | Grow under the feet, or sink |
| Runaway exit | The real one, but shy. Some hop back over the player's head. |
| Glove door | Opens and punches, or waits until the player has walked past |
| Sneezer | Breathes in for 0.85 s, then sneezes the player across the pit, or straight up |
| Banana peel | Slips the player forward, or back |
| Sleeping giant | Looks like ground, wakes up and carries the player across a pit. Lazy ones sink on the way. |
| Grumpy cloud | Follows, crackles for 0.55 s, strikes straight down. Some only make rainbows. |
| Signs | Give advice. It is not always true. |
| Chasing wheel | Drops in small and cute, grows four times, and stays at the player's heels. Standing still is deadly. |
| Wheel from the front | Grows just before it arrives and has to be jumped, or leaps and has to be run under |
| Spring plate | Throws the player across a pit nobody could jump. The second time it takes a moment to think. |
| Two plates | One throws back, one up to a hidden road |
| Magician | Waves for 0.55 s, then trades places with the player. That is the only way across, or the way back. |
| Alarm clock | Rings for 0.5 s, then runs at the player. Whoever it touches is sent back one lap, once per level. |
| Hidden treasure | Shows itself to somebody who jumps at the right place. Some have legs, leap away six times, and dig themselves in. |
| Falling tree | Looks like every other tree, creaks for 0.6 s and falls. It is the bridge across a pit, or the next one falls towards the player. |
| Swinging log | Swings on a vine across the way, full of spikes |
| False victory | A result card in the middle of the level |
| Gift box | Something good, or thorns after 0.34 s of shaking |
| Strange door | Leads somewhere else in the level, not always forward |
| Belt, ice | Carries along, turns around in the middle, or does not let go |
| Shadow | Does what the player did 1.3 s ago. Standing still is deadly. |
| Balloon, quicksand | Carries up until it bursts; swallows whoever lingers |
| Birthday cake | Burns for almost a second, then explodes, or it is a real party |
| Falling piano | A shadow follows the player, stops for 0.42 s, and something heavy lands |
| Stone face | Wakes slowly. Nobody may move while its eyes are open. |
| Shy ghost | Comes closer only behind the player's back |
| Lightning | The ground glows for 0.75 s before it strikes |
| Unseen bridge | Appears under the feet of those who dare |

The pause between two tricks varies, so there is no rhythm to learn.

### Always something new

A level plays about 13 to 20 tricks. `TrickBook` plans them for each player.

| Up to level | 1 | 5 | 10 | 25 | 50 | 100 | 200 | 500 |
|---|---|---|---|---|---|---|---|---|
| Kinds of tricks | 14 | 22 | 38 | 93 | 147 | 210 | 310 | 610 |

- **Spread out:** 60 tricks are written. The first level opens 14 of them, each level up to 10 two more, later ones one more.
- **Grown up:** after a trick was played three times, a grown version joins: it shows its other side first, and when it seems to be over, it is not.
- **Mixed:** from level 11 on, each level adds a pair that works together, for example a sleeping giant below a grumpy cloud.
- **Rest:** those that rested longest come first. By level 100 the most common trick was met about 15 times, and usually 13 levels lie between two visits.
- **Announced:** the first level of each set of five says how many new tricks are ahead.
- **The end:** at about level 570 all 680 are known. From then on only their order and the levels are new.

### A trick for each world

Each of the thirty worlds has one trick that exists nowhere else, such as ice in Frosthollow, quicksand in Sunscar Dunes or a flock of balloons over Skylark Fair. A
level shows it twice, the second time in its grown version.

From level 31 on the player comes back to worlds already seen. Then it is night there, with shy ghosts, or a storm with lightning.

### Special missions

Every fifth level has one idea that fills all of it, its own title and an order for the player.

| Mission | What it is |
|---|---|
| Lights Out | Dark except around the hero |
| The Great Escape | Something enormous chases the player through every lap |
| The Rising Fire | The whole level lies above a sea of fire that rises and sinks. Fire looks the same in every world, so nobody takes it for water. |
| Nothing Holds | The ground shakes, and most of it cannot be trusted |
| Your Own Shadow | A shadow follows nearly everywhere |
| Everybody Is Here | Creatures and characters only |
| The Last Door | Every 25th level: a ruler waits behind the exit |

### The rulers

They take turns, and are faster at each return. Three hits beat them, but only at the right moment. A defeat starts only the fight again.

| Ruler | When to jump on it |
|---|---|
| The Midnight Owl | After her dive, while her beak is stuck |
| Old Clank, a kettle | When he boils over and his lid pops open |
| The Grand Grump | While he is dizzy |
| The Trickster | When the real one of three shows himself |

The first victory in each of these missions is rewarded: secret heroes in 25, 75, 100 and 150, the sixth power in 50, and 25,000 points in all others. What was won stays, also
after starting over.

### Jokes of the game itself

On stretches where nothing can go wrong, the game plays with its own picture: upside down, dark except around the hero, a score that
falls off the screen, a tiny or a giant hero. They end with the stretch, or with a defeat. The buttons never change, and
neither do the rules. The hero's size is only for show.

Creatures and tricks also say something now and then, for example after a defeat. Whoever is kicked tumbles through the air.

## Other worlds

The ground opens and swallows the player: once in level 1, twice in every later level, in different laps, once in special missions, and never in The Great Escape and The Rising Fire. Nothing gives
it away. The six worlds take turns, beginning with the Old Wood. Each has a danger that exists nowhere else, its own scenery and its own song.

| World | Danger | Way out |
|---|---|---|
| The Hollow Below | The crushing wheel of a factory engine rolls from behind and never falls back far. The ground is such that it can roll: gaps of at most 3 cells, steps of at most 2 rows, nothing floating. | Run to the door, across gaps, steps and thorns |
| Furnace Heart | A sea of fire rises every 5 to 6 s. It boils for almost a second first. | From rock to rock |
| The Grinding Works | The same wheel, three to four times as tall as the hero, and small ones from the front | Run to the door |
| The Grump's Throne | The Grand Grump leaps and charges. Spikes guard his crown. | Jump on him three times while he is dizzy. He gets faster and angrier. |
| The Old Wood | A forest at night full of falling trees, swinging logs, plants that bite and ground that is not there. Nothing follows. | Run to the door |
| The Sunken Deep | A flooded cave under rock, full of jellyfish, eels, sharks and currents. Nothing follows. | Swim to the door |

A visit takes about 20 s. A defeat there starts only that world again. An escape is worth 1,000 points and one level of power, and leads
back to the very place where the ground had opened, with 1.6 s of safety. Glimmers from there give points but do not count for the stars.
All are proven by the route finder except the Grump, because the search cannot fight. A scripted fighter beats him in the tests.

## Food and powers

A berry, a cupcake or a honey pot raises the power by one level. They only differ in looks. Each lap has one. Every level
keeps the abilities of those below. Every 25 glimmers also raise the power. Other fruit gives points.

| Level | Power | Ability |
|---|---|---|
| 1 | Brave Heart | Survives a hit |
| 2 | Fire Sparks | Throws sparks at creatures ahead, by itself |
| 3 | Sky Wings | A second jump in the air |
| 4 | Thunder Landing | A hard landing defeats creatures nearby |
| 5 | Golden Legend | Creatures lose on contact, and glimmers come flying |
| 6 | Phoenix | Returns from a fall to the last safe ground, for one level of power. Has to be won in mission 50. |

A hit costs one level instead of a life, followed by 1.6 s of safety. A defeat costs one level. The rest stays, also
in the next level. Only the Phoenix helps against falling. No level needs a power: the route finder plays without food.

## Star rush

Every level has one star, in a lap that is neither the first nor the last. For 12 s the player runs 1.5 times as fast,
nothing can hurt, creatures lose on contact, a road of light covers every pit, and walls are run up. The rush never ends
above a pit, and 1.6 s of safety follow. The music plays in full and faster.

## Points

| For | Points |
|---|---|
| Glimmer | 10. Every 25 also raise the power. |
| Lap | 200 |
| Stomp | 100, doubled for each further one without landing, up to 3,200 |
| Food and finds | 30 to 100 |
| Hidden treasure | 500, and one level of power. 1,500 for one with legs |
| Escape from another world | 1,000, and one level of power |
| Finished level | 1,000, plus 1,000 without defeat, plus 500 for all glimmers |

A finished level gives one star, a second for 70% of the glimmers, a third for at most 3 defeats. Each piece pays once per level.

## Variety

A lap strings together passages, short stretches with one idea each. 84 are written, and 60 of them are tricks. Two ordinary passages of the same kind never follow each other. Difficulty rises quickly at first and
then levels off, in waves of five levels: introduce, practise, combine, challenge, recover. Thirty worlds take turns, each
with its own colours, scenery and song, and the scenery is arranged differently in every level.

## Music

Every world, also each of the six behind the rifts, has a song in three layers: calm, drums, and a high second voice. They are played with recorded instruments. The music grows from lap to lap, jumps up with
series of stomps, plays in full and faster with a star, and calms down after a defeat, while standing still and in the pause menu.
