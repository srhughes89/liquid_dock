# LD-002 acceptance criteria

- The package directory is outside the reference application repository and has its own Git history.
- `pubspec.yaml` names the package `liquid_dock`.
- `flutter pub get`, `dart format`, `flutter analyze`, and `flutter test` succeed.
- Two controller instances do not share selection or scroll state.
- Disposal, replacement, external ownership, and a second attach are tested.
- Scroll after disposal does not throw. Other mutations do.
- Disabling minimization stops scroll collapse and clears an existing scroll collapse.
- Trailing selection does not change `selectedIndex`.
- Rendered height matches `LiquidDockMetrics.resolve` in a loose-height test.
- `lib/` does not import Material, Cupertino, `material_ui`, or an upstream navigation package.
- The foundation surface does not use `BackdropFilter`.
- Reference captures and the reference-application license note stay outside this repository.
- `dart pub publish --dry-run` is inspected before any publish decision.

Passing analysis on one machine does not mean the package has been run on iOS, Android, or the web.

## LD-005R.2

Playground 0.0.4+4 at `1c5c278135eb33ae6a8dfe1b9863dbfc1feadb0a` was accepted after physical Android testing. All 23 checklist items passed. An independent review of the emulator evidence also passed. That history was fast-forwarded onto `main`. No public release was made.

LD-QA-034 and LD-QA-035 were recorded as carry-forward refinements and are corrected on the LD-005R.3 branch. LD-005R.3 is not accepted by this note.

## LD-005R.3

Playground 0.0.9+9 at `e6660d956dbda7b6cbf134c08fcd5697e8b63a49` was accepted after physical Android testing. The seven closeout checks for `431458a3ef1c2480acecf24c425028958c06cdb8` passed, and LD-QA-047 was accepted on the correction candidate. CI for that candidate succeeded. The accepted history is the playground closeout on `main`. No public release was made.

Playground features are frozen unless a later change is needed to reproduce an integration defect. LD-005A, the Gospel Trumpet integration, is authorized. The Gospel Trumpet integration is not accepted by this note.
