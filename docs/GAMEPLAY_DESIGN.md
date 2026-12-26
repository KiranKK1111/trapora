# Gameplay design

## Owner's decision of 2026-12-23

The specification describes single-screen levels with a fixed camera. After trying the game, the owner replaced that:
long scrolling levels in the spirit of classic platformers, without an end to the series, each beautiful, each taking a
few minutes, and a defeat leads back to the last lap instead of the start. The movement was approved and must not change.
Where this document and `Trapora.md` differ, this document applies.

The same day the owner added: every next step should be a surprise, nobody should know what comes; worlds with their own
colours, creatures to defeat, food and points; 3 to 5 minutes per level for a normal player; music that changes with the
play; full screen with a beautiful title.

## A level

- One screen tall and about 480 to 720 cells wide, divided into 5 to 7 laps.
- A flawless run takes 75 to 132 seconds. A normal player should need 3 to 5 minutes; this is an estimate.
- Every lap starts at a lantern on safe ground. Passing it, even in the air, lights it.
- Death costs the way back to the last lantern. Time, deaths and collected glimmers stay.
- Reaching the ground at or beyond the door finishes the level. "Restart level" in the pause menu starts from the beginning.
- In some levels the exit runs away three times before it gives up.
- Level, lap, time, deaths, points and glimmers are saved at every lap and whenever the app is left.

## What can happen

| Piece | Rule | Fairness |
|---|---|---|
| Thorns | Deadly | Always visible |
| Raft | Glides sideways or up and down, and carries the player | Regular rhythm |
| Loose stones | Fall 0.5 s after someone steps on them, return after 2.4 s | Visible cracks, shaking |
| Mushroom | Throws the player up about 5 cells | Harmless |
| Hidden thorns | Shoot up when someone comes near | Visible buds, 0.42 s of stirring |
| Pod | Falls when someone walks below | Hangs in view, 0.35 s of trembling |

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
like something known, happens once, and is in the same place after a defeat, so it can be learnt.

| Trick | What happens |
|---|---|
| Shifting ground | Falls or slides away when stepped on, approached or jumped over. Some only looks suspicious. |
| Sneaky thorns | Chase the player, or hide in fear |
| Sudden wall | Rises out of the ground |
| Crusher | A sleeping stone that slams down. Some keep sleeping. |
| Invisible block | Appears when a head hits it |
| Spring ground | Throws whoever steps on it |
| Fake exit | Laughs and disappears |
| Runaway exit | The real one, but shy |
| Gift box | Something good, or thorns after 0.34 s of shaking |

A deck deals the tricks: none returns before all others were played, and the pause between two varies.

## Food

| Food | Effect |
|---|---|
| Berry | Shield against one hit, then 1.4 s of safety |
| Star | 7 s invincible; creatures lose on contact |
| Dandelion | A second jump in the air for 14 s |
| Fruit | Points |

Nothing helps against falling. A defeat takes all effects away. No level needs food: the route finder plays without it.

## Points

| For | Points |
|---|---|
| Glimmer | 10. Every 25 also give a shield. |
| Lap | 200 |
| Stomp | 100, doubled for each further one without landing, up to 3,200 |
| Food and finds | 30 to 100 |
| Finished level | 1,000, plus 1,000 without defeat, plus 500 for all glimmers |

A finished level gives one star, a second for 70% of the glimmers, a third for at most 3 defeats. Each piece pays once per level.

## Variety

A lap strings together passages, short stretches with one idea each. There are 34, and 11 of them are tricks. New ones join in
the first levels. Two ordinary passages of the same kind never follow each other. Difficulty rises quickly at first and
then levels off, in waves of five levels: introduce, practise, combine, challenge, recover. Eight worlds take turns, and
the scenery is arranged differently in every level.

## Music

Every world has a song in three layers: calm, drums, and a high second voice. The music grows from lap to lap, jumps up with
series of stomps, plays in full and faster with a star, and calms down after a defeat, while standing still and in the pause menu.
