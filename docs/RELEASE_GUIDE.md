# Release guide

`.github/workflows/android.yml` does the work on GitHub.

| When | What happens |
|---|---|
| A pull request is opened or updated | All tests run and the app is built, to show that the change is sound. Nothing is published. |
| A change reaches `main` | The same, then a new version appears under Releases. Changes to documents only are left out. |

The newest version is always at <https://github.com/KiranKK1111/trapora/releases/latest/download/trapora.apk>. Opening that
link on a phone downloads it. It installs over the version before and keeps the progress.

## Version numbers

The commit messages since the last version decide. With a squash merge, that is the title of the pull request.

| Message starts with | Example | Next version after 0.1.4 |
|---|---|---|
| `feat:` | `feat: add a wind trap` | 0.2.0 |
| `feat!:`, `fix!:` or a line `BREAKING CHANGE: ...` | `feat!: new save format` | 1.0.0 |
| Anything else | `fix: beetle walks into the air` | 0.1.5 |

Nobody edits version numbers by hand. The tag on GitHub is the record, and `tools/version.sh` writes the number into the app
during the build. The number in `project.godot` only counts for the very first version. Android's own version code is
major x 1,000,000 + minor x 1,000 + patch.

## Signing

Android only accepts an update signed with the same key as the installed app. The key is in `signing/` on the owner's PC,
which Git ignores. **Keep a copy of that folder somewhere safe. Without it, nobody can update an installed app.**

GitHub needs it once: in the repository under Settings, Secrets and variables, Actions, add two repository secrets.

| Name | Value |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | The whole content of `signing/ANDROID_KEYSTORE_BASE64.txt` |
| `ANDROID_KEYSTORE_PASSWORD` | The whole content of `signing/ANDROID_KEYSTORE_PASSWORD.txt` |

Without them the pipeline still tests and builds, but stops before publishing.

APKs from `tools/build_android.ps1` use a debug key. A phone that has one of those must uninstall it before the first
published version, which also deletes the progress.

## Google Play

Not set up. It needs a Play developer account and an app bundle (AAB), which Godot builds with Gradle.
