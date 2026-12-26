# Roadmap

Each phase ends in something that runs. A phase is finished when its exit test has been carried out, not when its
files exist.

| Phase | Delivers | Exit test | Needs from the owner |
|---|---|---|---|
| 0 Foundation | Project, toolchain, tests, documents, Android preset | Checks pass and a debug APK builds | Done |
| 1 Core gameplay | Movement, touch, camera, level, exit, death, retry | Scripted player finishes and dies in the real scene; movement tried on a phone | A phone for the feel test |
| 2 Visual slice | One world with final-quality art, lighting, sound and UI | Owner agrees it looks like a real game, at 60 FPS on a phone | Judgement of the look and sound |
| 3 Traps | 57 kinds of pieces exist, 60 written tricks, one more for each world; tricks grow up and mix | A rule test for each; more trap ideas | - |
| 4 Level design | Passages for generated levels, instead of 20 handcrafted single screens | Played by people who have not seen them | Playtesters |
| 5 Generation | Seeded levels with fallbacks | Same request gives the same level over 10,000 seeds | - |
| 6 Surprise | Director and anti-repetition; the anti-repetition is done (`TrickBook`) | Each decision can be explained; repetition measured against a baseline | - |
| 7 Validation | Reachability, simulation, fairness | Simulator matches the engine; no unvalidated level can be played | - |
| 8 Worlds | Thirty worlds exist, and six behind the rifts | A world is added with a recipe and a song only | - |
| 9 Progression | Saves, statistics, achievements, menus | Saves survive interrupted writes and version upgrades | - |
| 10 Performance | Quality profiles, profiling | Measured on low-end and high-end phones | Devices |
| 11 Release | Signed AAB, store material | Release checklist complete | Play account, signing key |

**Order change on 2026-12-23:** the owner asked for long endless levels with laps. Generation (5), route checking (7), most
worlds (8) and saving (9) were therefore built early. See `GAMEPLAY_DESIGN.md`.
