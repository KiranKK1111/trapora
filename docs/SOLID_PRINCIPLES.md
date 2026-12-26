# SOLID in this project

| Principle | Rule here | Example |
|---|---|---|
| Single responsibility | If describing a class needs "and", split it. | `PlayerMotor` computes velocity, `PlayerController` moves the body, `PlayerView` draws it. |
| Open/closed | New content is new files. | A new level source or trap does not edit `GameplaySession`. |
| Liskov substitution | Shared contract tests run against every implementation. | Any `PlayerInputSource` can drive the player. |
| Interface segregation | A contract has one purpose and few methods. | `PlayerInputSource` has only `poll()`. |
| Dependency inversion | Receive collaborators, do not look them up. | `Main` builds services and passes them in. |

## Module guidelines

- Every declaration is typed. Untyped code is a compile error in this project.
- Signals go up, calls go down.
- No autoload without an entry in `ARCHITECTURE.md` explaining why injection cannot work.
- Add an abstraction with its second implementation, not before.
- No empty folders, placeholder classes or commented-out code.
- A new dependency between modules must be added to the table in `ARCHITECTURE.md` and `test_architecture.gd`.
