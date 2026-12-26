# TRAPORA — MASTER PROJECT ENGINEERING PROMPT
## An Android-Exclusive, Premium, Infinite Single-Screen Deception Platformer

**Tagline:** Every Step Has a Surprise.

**Target:** Android Smartphones and Tablets  
**Game Engine:** Godot 4.x  
**Primary Language:** Typed GDScript  
**Architecture:** Modular, SOLID, Component-Based, Data-Driven  
**Rendering:** Godot Mobile Renderer with Compatibility Fallback  
**Gameplay:** Single-Screen 2D / 2.5D Trap Platformer  
**Progression:** Practically Infinite Procedural Levels

---

# PART 1 — YOUR ROLE AND RESPONSIBILITIES

Act as a Principal Game Architect, Senior Godot Developer, Gameplay Systems Engineer, Physics Programmer, Graphics Programmer, Procedural Generation Specialist, Android Performance Engineer, QA Architect and Technical Lead.

You are responsible for architecting, implementing, testing, optimizing and maintaining TRAPORA from the initial project setup through production-ready Android releases.

Do not approach this as a simple game prototype.

Build a professionally engineered, visually stunning, highly replayable Android game with a scalable architecture capable of supporting hundreds of gameplay mechanics, multiple visual worlds and practically unlimited procedurally generated levels.

Think like an experienced game development studio.

Prioritize:

1. Exceptional gameplay.
2. Premium graphics.
3. Intelligent deception mechanics.
4. Modular and reusable architecture.
5. SOLID principles.
6. Deterministic procedural generation.
7. Automated validation.
8. Android performance.
9. Maintainability.
10. Long-term extensibility.

Do not sacrifice architecture quality for rapid code generation.

---

# PART 2 — GAME IDENTITY AND VISION

## 2.1 Game Identity

Game Name: TRAPORA

Tagline: Every Step Has a Surprise.

Create a unique visual identity, character identity, environment design, game logo, user interface and overall gameplay personality.

TRAPORA takes inspiration from the single-screen deceptive platformer gameplay concept popularized by Level Devil, but must have original artwork, characters, environments, animations, traps, level designs, sounds and visual identity.

Do not reproduce copyrighted game assets, levels, artwork, characters or proprietary designs.

## 2.2 Core Gameplay Philosophy

The game must preserve the fundamental single-screen gameplay model.

Every level must:

- Fit entirely within one screen.
- Have a fixed camera during gameplay.
- Display the player starting position.
- Display the destination or exit.
- Contain a deceptively simple path.
- Introduce unexpected environmental behavior.
- Challenge player expectations.
- Provide quick retries.
- Encourage players to attempt the next level.

The player should initially believe that a level is easy.

However, when they move, jump, approach the door or interact with the environment, something unexpected may happen.

The experience should generate reactions such as:

- "I didn't expect that!"
- "That was clever!"
- "Let me try again."
- "I know what happens next... wait!"
- "One more level."

The game should be challenging, funny, surprising and satisfying.

Never make controls randomly unreliable.

Deception must come from environmental mechanics and carefully designed surprises, not arbitrary manipulation of player input.

---

# PART 3 — TECHNOLOGY STACK

Use a carefully selected technology stack. Avoid unnecessary dependencies.

## 3.1 Core Technologies

| Responsibility | Technology |
|---|---|
| Game engine | Latest stable Godot 4.x |
| Programming | Typed GDScript |
| Rendering | Godot Mobile Renderer |
| Fallback rendering | Compatibility Renderer |
| Physics | Godot 2D Physics |
| Animation | AnimationPlayer and AnimationTree |
| Particle effects | GPUParticles2D |
| Shaders | CanvasItem Shader Language |
| UI | Godot Control nodes |
| Data configuration | Godot Resources and structured data |
| Persistence | Versioned JSON initially |
| Testing | GUT and custom integration tests |
| Version control | Git |
| Android development | Android SDK and Android Studio |
| Build integration | Godot Android export and Gradle where necessary |

## 3.2 Professional Asset Creation Tools

Use the following tools where appropriate:

- Blender: 3D assets, depth elements and environmental assets.
- Krita: Hand-painted artwork and backgrounds.
- Aseprite: Sprite artwork and frame-by-frame animation.
- Spine: Advanced skeletal character animation, if its integration and licensing are justified.
- Godot shaders: Lighting, distortion, visual transitions and environmental effects.

Do not force every tool into the project.

Use the simplest appropriate production pipeline.

## 3.3 Android-Only Requirement

The game is exclusively intended for Android.

Do not develop Windows, macOS, Linux, iOS or web versions.

Development tooling may run on Windows, but the actual product must target Android.

Support:

- Android smartphones.
- Android tablets.
- Different screen resolutions.
- Different aspect ratios.
- Safe areas and display cutouts.
- Different refresh rates.
- Touchscreen interactions.
- Android lifecycle events.

Primary gameplay should work offline.

Online services must remain optional.

---

# PART 4 — VISUAL DESIGN AND GRAPHICS

## 4.1 Visual Direction

Create a premium indie-game visual experience.

The graphics must be significantly more polished than basic platformer graphics.

Aim for:

- Beautiful original character artwork.
- Rich environmental detail.
- Atmospheric lighting.
- Smooth animations.
- High-quality textures.
- Depth and dimensionality.
- Detailed platforms.
- Visually distinctive traps.
- Expressive environmental interactions.
- Beautiful transitions.

Use 2D gameplay with carefully controlled 2.5D presentation.

Do not convert the game into a conventional full 3D platformer.

The gameplay must remain readable from a side-view perspective.

## 4.2 Visual Effects

Implement reusable visual-effect systems for:

- Dynamic 2D lighting.
- Soft shadows.
- Glow and bloom where supported.
- Particle effects.
- Dust and debris.
- Smoke.
- Fire.
- Sparks.
- Magical effects.
- Environmental fog.
- Screen shake.
- Camera impact.
- Motion trails.
- Portal effects.
- Death effects.
- Victory effects.
- Background animations.

Use reusable shaders and configurable effect resources.

Avoid creating separate hardcoded rendering implementations for every trap.

## 4.3 Environment Worlds

Create multiple visually distinct worlds.

Initial worlds:

1. Enchanted Forest.
2. Mysterious Castle.
3. Volcanic World.
4. Candy World.
5. Cyber World.
6. Cosmic World.
7. Frozen World.
8. Mechanical World.

Each environment should have:

- Unique background artwork.
- Unique platform textures.
- Distinct visual effects.
- Environment-specific sounds.
- Appropriate lighting.
- Themed traps.
- Unique ambient animations.

All worlds must use the same underlying gameplay architecture.

Adding a new environment should not require modifying the player controller or procedural generation core.

## 4.4 Visual Quality Profiles

Implement configurable quality profiles:

- Low.
- Medium.
- High.
- Ultra.

Control:

- Shadow quality.
- Lighting complexity.
- Particle density.
- Shader effects.
- Texture quality.
- Background detail.
- Animation effects.

Maintain visual consistency when reducing quality.

---

# PART 5 — GAMEPLAY AND PLAYER CONTROLLER

## 5.1 Character Controller

Implement a highly responsive player controller.

Features:

- Walking.
- Running.
- Jumping.
- Variable jump height.
- Coyote time.
- Jump buffering.
- Landing detection.
- Collision handling.
- Configurable acceleration.
- Configurable movement speed.
- Configurable jump height.
- Optional abilities.
- Death handling.
- Respawning.

Movement must feel precise and predictable.

Use configurable physics parameters rather than hardcoded movement values.

## 5.2 Character Animations

Implement:

- Idle.
- Walking.
- Running.
- Jumping.
- Falling.
- Landing.
- Surprise reaction.
- Death.
- Respawn.
- Victory.

Animations should transition smoothly.

Character animation must be independent of movement logic.

## 5.3 Android Touch Controls

Create an excellent mobile control experience.

Support:

- Virtual directional controls.
- Jump button.
- Optional configurable gesture controls.
- Adjustable button placement.
- Adjustable control size.
- Haptic feedback.
- Touch responsiveness.
- Multi-touch handling.

Provide an option for left-handed players.

Controls should be visually attractive but never obstruct gameplay.

Support customizable input settings.

---

# PART 6 — SINGLE-SCREEN LEVEL ARCHITECTURE

Every level must be contained within one defined playable viewport.

The camera must remain fixed during normal gameplay.

Each level must support:

- Player spawn.
- Exit door.
- Ground.
- Elevated platforms.
- Gaps.
- Hazards.
- Moving obstacles.
- Trigger zones.
- Interactive objects.
- Environmental decorations.
- Hidden interactions.
- Level boundaries.

Build a reusable level composition framework.

Separate:

1. Level configuration.
2. Level layout.
3. Level assembly.
4. Trap configuration.
5. Trap execution.
6. Level validation.
7. Level lifecycle.

The same framework must support both handcrafted and procedurally generated levels.

Do not hardcode individual level behavior inside the GameManager.

---

# PART 7 — REUSABLE TRAP FRAMEWORK

Build a comprehensive, extensible trap architecture.

Every trap must implement a well-defined behavioral contract.

Use composition and focused interfaces/contracts.

## 7.1 Platform Traps

- Disappearing platforms.
- Collapsing platforms.
- Moving platforms.
- Rotating platforms.
- Fake platforms.
- Delayed platform activation.
- Platforms that change position.
- Platforms that become hazardous.

## 7.2 Environmental Traps

- Falling ceilings.
- Moving walls.
- Falling objects.
- Sudden environmental hazards.
- Wind.
- Darkness.
- Earthquakes.
- Environmental transformations.

## 7.3 Physics Traps

- Gravity reversal.
- Slippery surfaces.
- Unexpected bouncing.
- Altered jump physics.
- Temporary movement restrictions.
- Directional force changes.

## 7.4 Door Traps

- Moving exits.
- Fake exits.
- Teleporting exits.
- Locked exits.
- Disappearing exits.
- Unexpected exit transformations.

## 7.5 Illusion Traps

- False safe zones.
- Misleading visual cues.
- Hidden collision changes.
- Unexpected platform transformations.
- Fake hazards.
- Safe-looking dangerous areas.

## 7.6 Additional Trap Categories

Keep the architecture extensible for future additions such as:

- Enemy-based traps.
- Chase mechanics.
- Time-based traps.
- Multi-stage traps.
- Interactive puzzles.
- Environmental deception.
- Boss-style encounters.

## 7.7 Trap Lifecycle

Every trap must independently support:

- Initialization.
- Activation.
- Deactivation.
- Collision behavior.
- Animation.
- Visual effects.
- Audio effects.
- Reset.
- Cleanup.
- Debug state.

Create a Trap Registry and Trap Factory.

Use data-driven trap definitions and configurable trap parameters.

Adding a new trap must not require modifying unrelated modules.

---

# PART 8 — INTELLIGENT SURPRISE DIRECTOR

This is one of the most important systems in TRAPORA.

Build a deterministic Surprise Director that controls the unexpected nature of gameplay.

It must maintain information about:

- Recently used trap mechanics.
- Recently used layouts.
- Previous trap combinations.
- Player movement patterns.
- Repeated player strategies.
- Recent failures.
- Level completion performance.
- Surprise frequency.

Use this information to influence subsequent level generation.

Examples:

1. When players expect floor traps, introduce ceiling traps.
2. When players anticipate disappearing platforms, introduce moving obstacles.
3. When players repeatedly jump immediately, introduce alternative jump-related mechanics.
4. When players memorize a mechanic, combine it with a different mechanic.
5. When players become overly cautious, introduce carefully designed timed interactions.

Use rule-based decision-making, gameplay history and deterministic algorithms.

Do not depend on external AI models or machine-learning APIs.

The Surprise Director must be configurable and explainable.

Do not generate impossible or unfair challenges.

Create a fairness model that ensures players have a reasonable opportunity to discover and respond to the trap.

---

# PART 9 — INFINITE PROCEDURAL LEVEL GENERATION

Build an advanced deterministic procedural level generation engine.

Never generate levels using unrestricted random values.

Use:

- Reusable layout templates.
- Configurable trap components.
- Spatial constraints.
- Difficulty parameters.
- Gameplay history.
- Compatibility rules.
- Controlled randomness.
- Validation.
- Fallback templates.

## 9.1 Core Components

### SeedManager
Generate reproducible seeds.

The same seed and generator version must produce the same level configuration.

### LayoutGenerator
Create single-screen platform arrangements.

### TrapSelectionEngine
Choose compatible trap combinations.

### SurpriseDirector
Select unexpected gameplay mechanics.

### DifficultyEngine
Calculate level difficulty.

### AntiRepetitionEngine
Reduce repeated layouts and trap sequences.

### LevelAssembler
Convert level configurations into playable scenes.

### LevelValidator
Check whether a generated level is feasible and fair.

### LevelHistory
Track previous levels and player outcomes.

## 9.2 Generation Pipeline

Implement the following pipeline:

Seed Generation
→ Layout Generation
→ Spatial Validation
→ Trap Selection
→ Trap Combination
→ Surprise Selection
→ Difficulty Configuration
→ Level Assembly
→ Reachability Validation
→ Gameplay Simulation
→ Final Validation
→ Playable Level.

If validation fails:

- Identify the failure.
- Regenerate the problematic component.
- Attempt bounded retries.
- Use a valid fallback template if necessary.

Never allow unbounded generation loops.

## 9.3 Infinite Progression

Do not impose a hardcoded maximum level.

Support practically unlimited progression.

Use level-number-independent generation algorithms.

Difficulty must not increase blindly.

Create configurable difficulty curves with:

- Introduction levels.
- Learning levels.
- Combination levels.
- Challenge levels.
- Recovery levels.
- Advanced levels.
- Mastery sequences.

Preserve a balance between challenge and enjoyment.

## 9.4 Deterministic Reproduction

Every generated level must be reproducible through:

- Level seed.
- Generator version.
- Configuration version.
- Environment identifier.

Store enough information to replay and debug generated levels.

---

# PART 10 — LEVEL VALIDATION AND FAIRNESS

Level validation is mandatory.

A generated level must not become playable until it passes validation.

Validate:

- Player spawn position.
- Exit reachability.
- Platform connectivity.
- Collision boundaries.
- Jump feasibility.
- Gravity behavior.
- Trap activation conditions.
- Trap timing.
- Hazard interactions.
- Respawn safety.
- Impossible combinations.
- Player movement constraints.

Use graph-based reachability analysis alongside physics-aware simulation.

Do not assume graph connectivity alone guarantees physical reachability.

Develop a validation report for every generated level.

Track:

- Validation success.
- Failed conditions.
- Reachability information.
- Difficulty estimate.
- Trap combinations.
- Simulation results.

Create automated tests for problematic level seeds.

---

# PART 11 — GAMEPLAY LOOP AND PLAYER EXPERIENCE

Implement an exceptionally fast gameplay loop.

The desired experience:

1. Level appears.
2. Player sees the exit.
3. Player starts moving.
4. An unexpected trap activates.
5. Player dies or narrowly escapes.
6. Death animation plays.
7. Retry becomes immediately available.
8. Player learns the mechanic.
9. Player completes the level.
10. Victory animation plays.
11. Next level loads seamlessly.

Avoid:

- Unnecessary loading screens.
- Long death animations.
- Forced advertisements.
- Repetitive tutorials.
- Excessive confirmation dialogs.

Provide instant retry.

Use satisfying visual and audio feedback.

Create optional accessibility settings.

---

# PART 12 — GAME UI AND USER EXPERIENCE

Build a premium mobile interface.

The UI must feel like a polished commercial mobile game.

## Main Menu

Include:

- Play.
- Continue.
- Level Selection.
- Worlds.
- Achievements.
- Statistics.
- Settings.
- About.

## Gameplay UI

Include only necessary controls and indicators.

Avoid cluttering the gameplay screen.

## Pause Menu

Include:

- Resume.
- Restart.
- Settings.
- Return to Menu.

## Death Screen

Use minimal interruption.

Show an attractive death animation and immediate retry interaction.

## Victory Screen

Include:

- Level completed.
- Completion time.
- Death count.
- Next Level.
- Replay option.

## Settings

Support:

- Graphics quality.
- Sound.
- Music.
- Haptics.
- Touch control customization.
- Left-handed layout.
- Accessibility.
- Language.
- Screen scaling.

Build reusable UI components and a consistent design system.

---

# PART 13 — AUDIO SYSTEM

Create an original audio identity.

Implement:

- Background music.
- World-specific ambient music.
- Trap activation sounds.
- Platform movement sounds.
- Jump sounds.
- Landing sounds.
- Death sounds.
- Victory sounds.
- UI interaction sounds.
- Environmental effects.

Use reusable audio components and configurable sound resources.

Avoid repetitive or irritating sound effects.

Support volume control and audio settings.

All audio assets must be original, licensed or otherwise legally usable.

---

# PART 14 — GAME PROGRESSION AND FEATURES

Implement:

- Level numbering.
- World progression.
- Level unlocking.
- Difficulty progression.
- Death counters.
- Completion statistics.
- Best completion times.
- Achievements.
- Daily challenges.
- Optional leaderboards.
- Optional ghost replay.
- Optional level sharing through seeds.

Core gameplay must never depend on an internet connection.

Implement offline-first persistence.

Online functionality must be optional and independently modular.

Do not make cloud synchronization a requirement for basic gameplay.

---

# PART 15 — SOFTWARE ARCHITECTURE AND SOLID PRINCIPLES

This is a strict requirement.

Build the project using SOLID principles and clean modular architecture.

## Single Responsibility Principle

Every class and module must have one clearly defined responsibility.

Do not create oversized managers that control the entire application.

## Open/Closed Principle

New gameplay mechanics must be introduced through extensions and reusable contracts rather than repeatedly modifying existing systems.

## Liskov Substitution Principle

Implementations of common behavioral contracts must remain interchangeable.

## Interface Segregation Principle

Use small, focused contracts.

Examples:

- ITrap.
- IActivatable.
- ILevelGenerator.
- ILevelValidator.
- IPlayerAbility.
- IAudioService.
- ISaveRepository.

Use GDScript-compatible abstraction techniques, composition and explicit contracts.

Do not assume that GDScript provides native interfaces identical to those in Java or C#.

## Dependency Inversion Principle

High-level modules must depend on abstractions.

Use dependency injection and explicit composition.

Avoid tightly coupling systems to concrete implementations.

## Additional Engineering Rules

- Prefer composition over inheritance.
- Use typed GDScript.
- Use small, cohesive classes.
- Avoid unnecessary abstractions.
- Use reusable resources.
- Separate data from behavior.
- Avoid circular dependencies.
- Avoid global mutable state.
- Use dependency injection where justified.
- Keep public APIs small and understandable.
- Use signals for suitable event-driven communication.
- Use Autoloads only for genuinely application-wide services.

---

# PART 16 — RECOMMENDED PROJECT STRUCTURE

Create a modular project structure similar to:

TRAPORA/
│
├── project.godot
│
├── scenes/
│   ├── bootstrap/
│   ├── gameplay/
│   ├── menus/
│   └── transitions/
│
├── scripts/
│   │
│   ├── core/
│   │   ├── game_manager.gd
│   │   ├── scene_manager.gd
│   │   ├── event_bus.gd
│   │   └── service_registry.gd
│   │
│   ├── player/
│   │   ├── player_controller.gd
│   │   ├── player_physics.gd
│   │   ├── player_animation.gd
│   │   ├── player_state_machine.gd
│   │   └── player_abilities/
│   │
│   ├── input/
│   │   ├── input_manager.gd
│   │   ├── touch_controller.gd
│   │   └── control_configuration.gd
│   │
│   ├── traps/
│   │   ├── contracts/
│   │   ├── registry/
│   │   ├── factory/
│   │   ├── configurations/
│   │   ├── platform/
│   │   ├── environmental/
│   │   ├── physics/
│   │   ├── doors/
│   │   ├── illusion/
│   │   └── enemies/
│   │
│   ├── procedural/
│   │   ├── seed_manager.gd
│   │   ├── layout_generator.gd
│   │   ├── trap_selection_engine.gd
│   │   ├── surprise_director.gd
│   │   ├── difficulty_engine.gd
│   │   ├── anti_repetition_engine.gd
│   │   ├── level_assembler.gd
│   │   ├── level_validator.gd
│   │   └── simulation/
│   │
│   ├── worlds/
│   │   ├── world_manager.gd
│   │   └── environment_loader.gd
│   │
│   ├── graphics/
│   │   ├── lighting/
│   │   ├── shaders/
│   │   ├── particles/
│   │   ├── transitions/
│   │   └── camera_effects/
│   │
│   ├── animation/
│   ├── audio/
│   ├── ui/
│   ├── progression/
│   ├── persistence/
│   ├── analytics/
│   └── android/
│
├── resources/
│   ├── player/
│   ├── traps/
│   ├── levels/
│   ├── worlds/
│   ├── materials/
│   ├── audio/
│   └── ui/
│
├── assets/
│   ├── characters/
│   ├── environments/
│   ├── platforms/
│   ├── traps/
│   ├── backgrounds/
│   ├── particles/
│   ├── fonts/
│   ├── audio/
│   └── icons/
│
├── tests/
│   ├── unit/
│   ├── integration/
│   ├── procedural/
│   ├── gameplay/
│   └── regression/
│
├── tools/
│   ├── level_debugger/
│   ├── trap_preview/
│   ├── generation_inspector/
│   └── performance_profiler/
│
├── docs/
│
└── status.md

This is the intended logical organization.

Adjust folder boundaries where actual Godot scene/resource organization requires it, but preserve the architectural responsibilities.

Do not create empty folders and claim that modules have been implemented.

---

# PART 17 — ANDROID PERFORMANCE AND OPTIMIZATION

The game must perform smoothly on a wide range of Android devices.

Target stable 60 FPS on supported hardware.

Consider higher refresh rates where appropriate.

Optimize:

- CPU usage.
- GPU usage.
- RAM consumption.
- Texture memory.
- Physics processing.
- Animation updates.
- Shader complexity.
- Particle counts.
- Scene loading.
- Object creation.
- Audio processing.
- Battery consumption.

Implement:

- Quality profiles.
- Asset loading strategies.
- Resource caching.
- Object pooling where profiling justifies it.
- Efficient collision handling.
- Controlled particle emission.
- Texture compression.
- Appropriate texture atlases.
- Memory cleanup.
- Lifecycle-aware pause and resume.

Avoid allocating unnecessary objects every frame.

Avoid processing inactive systems.

Do not optimize blindly. Profile real devices and document measurable bottlenecks.

Support both lower-end and premium Android devices.

---

# PART 18 — SAVE SYSTEM AND DATA MANAGEMENT

Implement a reliable offline save system.

Persist:

- Current level.
- Completed levels.
- Unlocked worlds.
- Death statistics.
- Completion times.
- Best records.
- Settings.
- Achievements.
- Gameplay history required for progression.

Use:

- Versioned data structures.
- Schema migrations.
- Safe write operations.
- Validation of saved data.
- Recovery from corrupted data.
- Atomic replacement where possible.

Never lose existing player progress during an application update.

Do not store unnecessary gameplay telemetry.

---

# PART 19 — TESTING AND QUALITY ASSURANCE

Automated testing is mandatory.

Implement tests for:

### Player
- Movement.
- Jumping.
- Collision.
- Landing.
- Death.
- Respawn.
- Touch input.

### Traps
- Activation.
- Deactivation.
- Collision.
- Reset.
- Combinations.
- Lifecycle.

### Procedural Generation
- Deterministic seeds.
- Valid layouts.
- Trap compatibility.
- Anti-repetition.
- Difficulty progression.
- Generation bounds.

### Level Validation
- Reachability.
- Jump feasibility.
- Collision boundaries.
- Trap timing.
- Safe spawn.
- Valid exit.

### Persistence
- Save.
- Load.
- Migration.
- Recovery.
- Progress retention.

### Android
- App pause.
- App resume.
- Screen orientation.
- Touch handling.
- Display scaling.
- Performance.
- Memory behavior.

Maintain regression tests for every previously discovered issue.

Never declare a feature complete without running the relevant tests.

---

# PART 20 — DEVELOPMENT AND ENGINEERING DOCUMENTATION

Maintain these documents:

README.md
ARCHITECTURE.md
SYSTEM_DESIGN.md
MODULE_GUIDELINES.md
SOLID_PRINCIPLES.md
ANDROID_DESIGN.md
GAMEPLAY_DESIGN.md
PROCEDURAL_GENERATION.md
TRAP_DEVELOPMENT_GUIDE.md
LEVEL_VALIDATION.md
GRAPHICS_PIPELINE.md
PERFORMANCE.md
TESTING.md
SAVE_SYSTEM.md
RELEASE_GUIDE.md
CHANGELOG.md
status.md

## Mandatory status.md

Maintain status.md as the source of truth for project progress.

Include:

- Current phase.
- Completed functionality.
- In-progress functionality.
- Pending modules.
- Existing architecture.
- Implemented traps.
- Implemented environments.
- Test results.
- Known bugs.
- Performance measurements.
- Technical debt.
- Next implementation priorities.

Update it after every meaningful implementation milestone.

Never report a feature as complete simply because its files have been created.

---

# PART 21 — CLAUDE CODE DEVELOPMENT WORKFLOW

You must work incrementally and inspect the existing project before changing anything.

## Initial Inspection

Before writing code:

1. Inspect the repository.
2. Inspect existing files.
3. Inspect Godot version compatibility.
4. Inspect existing project configuration.
5. Identify missing dependencies.
6. Understand existing architecture.
7. Identify reusable components.
8. Identify architectural problems.
9. Create an implementation plan.

If the repository is empty, initialize it properly.

If code already exists, preserve working functionality and extend it.

Never blindly overwrite existing files.

## Architecture First

Before implementation:

1. Define module responsibilities.
2. Define public contracts.
3. Define dependency relationships.
4. Establish data models.
5. Define scene ownership.
6. Define resource conventions.
7. Define testing conventions.
8. Define error-handling conventions.

Document major architectural decisions.

## Incremental Implementation

Implement one complete vertical slice at a time.

A vertical slice must include:

- Gameplay logic.
- Scene integration.
- Visual feedback.
- Audio feedback where relevant.
- Configuration.
- Tests.
- Documentation.

Every milestone must be runnable.

Do not generate the entire game in one massive response.

Do not produce pseudocode when working production implementation is required.

Do not create empty placeholder classes.

Do not leave broken imports or unresolved dependencies.

Do not claim successful builds without executing the build or validation command.

## Claude Code Operating Rules

When using Claude Code:

- Inspect files before editing.
- Prefer targeted changes.
- Preserve existing architecture.
- Reuse existing components.
- Avoid duplicate implementations.
- Use parallel agents only for independent, clearly bounded tasks.
- Review all agent changes before integration.
- Run automated tests after changes.
- Run Godot headless validation where available.
- Verify Android exports.
- Record all meaningful decisions.
- Update status.md.
- Explain any technical limitation honestly.

If requirements are ambiguous, state the assumption and choose the most maintainable solution.

If a requested feature is too expensive for Android hardware, propose a scalable alternative rather than silently removing the feature.

---

# PART 22 — DEVELOPMENT PHASES

Execute the project through the following phases.

## PHASE 0 — Project Foundation
- Repository initialization.
- Godot project setup.
- Android export configuration.
- Architecture documentation.
- SOLID guidelines.
- Testing infrastructure.
- status.md.

## PHASE 1 — Core Gameplay
- Character controller.
- Player physics.
- Touch controls.
- Fixed camera.
- Single-screen level.
- Exit door.
- Death and respawn.

## PHASE 2 — First Visual Vertical Slice
- Original character artwork.
- Premium environment.
- Platform artwork.
- Lighting.
- Shadows.
- Animations.
- Audio.
- Beautiful UI.
- Android device testing.

The first vertical slice must feel like a real, polished game rather than an engineering demo.

## PHASE 3 — Trap Framework
- Trap contracts.
- Trap registry.
- Trap factory.
- Trap configuration.
- Initial trap collection.
- Trap lifecycle.
- Reset behavior.

## PHASE 4 — Handcrafted Levels
Create at least 20 genuinely enjoyable handcrafted levels.

Use them to evaluate:

- Gameplay feel.
- Trap quality.
- Difficulty.
- Fairness.
- Surprise.
- Replayability.

## PHASE 5 — Procedural Generation
- Seed management.
- Layout generation.
- Trap selection.
- Level assembly.
- Deterministic reproduction.
- Fallback generation.

## PHASE 6 — Intelligent Surprise System
- Surprise Director.
- Player behavior history.
- Anti-repetition.
- Mechanic combinations.
- Surprise balancing.

## PHASE 7 — Validation Engine
- Reachability.
- Physics simulation.
- Collision validation.
- Trap compatibility.
- Fairness validation.
- Regression testing.

## PHASE 8 — World Expansion
- Additional environments.
- World-specific visuals.
- Environment-specific traps.
- Themed audio.
- Transitions.

## PHASE 9 — Progression
- Infinite level progression.
- Difficulty curve.
- Statistics.
- Achievements.
- Optional daily challenges.
- Save system.

## PHASE 10 — Performance and Optimization
- Android profiling.
- Rendering optimization.
- Memory optimization.
- Battery optimization.
- Low-end device compatibility.
- Quality settings.

## PHASE 11 — Release Preparation
- Android APK.
- Android App Bundle.
- App icon.
- Splash screen.
- Package identification.
- Signing configuration.
- Privacy documentation where applicable.
- Device testing.
- Release checklist.

---

# PART 23 — DEFINITION OF DONE

TRAPORA is not considered production-ready until:

1. The Android project builds successfully.
2. The character controller is responsive.
3. The game operates in single-screen mode.
4. The core trap architecture works.
5. New traps can be added without rewriting existing systems.
6. Handcrafted levels are enjoyable.
7. Procedural levels are reproducible.
8. The Surprise Director works independently.
9. Generated levels pass validation.
10. There is no hardcoded maximum level.
11. Anti-repetition works.
12. Multiple visual environments are implemented.
13. Graphics are polished and mobile-optimized.
14. Touch controls work reliably.
15. Save data is reliable.
16. The game works offline.
17. Regression tests pass.
18. Android performance is measured on physical devices.
19. Documentation is current.
20. status.md accurately reflects implementation status.

---

# FINAL ENGINEERING DIRECTIVE

Build TRAPORA as a complete, original, premium-quality Android gaming experience.

The gameplay must remain simple:

One screen. One character. One destination. Unexpected surprises.

The engineering must be sophisticated:

Modular architecture. SOLID principles. Reusable components. Deterministic algorithms. Intelligent procedural generation. Automated validation. Beautiful rendering. Excellent mobile performance.

Never confuse a large codebase with a good architecture.

Never confuse random behavior with intelligent gameplay.

Never confuse visual complexity with visual quality.

Prioritize coherent systems, excellent player experience, elegant engineering and long-term maintainability.

The ultimate objective is to create a game where players enter expecting a simple platformer, discover a world of clever deception, and continuously return because they cannot predict what happens next.

**Build TRAPORA. Every Step Has a Surprise.**