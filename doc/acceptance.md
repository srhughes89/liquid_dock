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

## LD-005A

The operator accepted LD-005A after physical Android review of Gospel Trumpet R4.2, including the preceding LD-005A corrections.

Accepted library history on `main`:

- `66c50207205d7b81119013f6e0704532c4153568` aligns the expanded Search clear mark.
- `d09a416a0628221deea5ed7ab6f96b098d110c98` restores Search chrome with the collapsing keyboard inset.
- `00683339386a9ed59fe8af154707d67c3bc1943c` reopens the Search keyboard from a single field tap.
- `2b7a6c780b869efd46488d2f185cfadbe5bdf706` expands a minimized dock on an upward scroll from any list position.
- `ed6a38f211fd4fc3a62f05157a714c14087be10b` lets accessory actions use a separate group gap. Default `spacing` remains 8. Null `actionSpacing` keeps that existing gap.

Physical Android acceptance covers the packaged Gospel Trumpet integration on the reviewed phone. This note does not qualify physical iOS, tablet layout, accessibility, or performance. The repository stays private. No pub.dev release was made. LD-005B, the second application integration, is not started.

## LD-006A

The operator accepted LD-006A.R1 at `fe4af43f46a34548e8b295471b13c4b5417a7b69`. That candidate refreshed the public screenshots and GIFs, corrected the multiple-task example, and reconciled keyboard and safe-area documentation with executable examples.

Accepted documentation covers the README, progressive guides, configuration reference, troubleshooting, known limitations, and CI-checked examples. The library runtime stayed at the LD-005A baseline `8d3397c4620b568402d39437b847ecf624db0466`. The repository stays private. No pub.dev release was made. LD-005A.2 is authorized as an independent Gospel Trumpet adoption test and is not accepted by this note.
