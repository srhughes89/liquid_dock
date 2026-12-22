# Acceptance

This page records package milestones. Application-specific integration notes stay outside this repository.

Passing analysis on one machine does not mean the package has been run on every platform.

## LD-002

- The package directory has its own Git history.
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
- Reference captures stay outside this repository.
- `dart pub publish --dry-run` is inspected before any publish decision.

## LD-005R.2

Playground 0.0.4+4 at `1c5c278135eb33ae6a8dfe1b9863dbfc1feadb0a` was accepted after physical Android testing. That history is on `main`. No pub.dev release was made.

## LD-005R.3

Playground 0.0.9+9 at `e6660d956dbda7b6cbf134c08fcd5697e8b63a49` was accepted after physical Android testing. CI for that candidate succeeded. The accepted history is the playground closeout on `main`. No pub.dev release was made.

Playground features stay frozen unless a later change is needed to reproduce a defect.

## LD-005A

Library corrections through `ed6a38f211fd4fc3a62f05157a714c14087be10b` are accepted.

Accepted library history on `main`:

- `66c50207205d7b81119013f6e0704532c4153568` aligns the expanded Search clear mark.
- `d09a416a0628221deea5ed7ab6f96b098d110c98` restores Search chrome with the collapsing keyboard inset.
- `00683339386a9ed59fe8af154707d67c3bc1943c` reopens the Search keyboard from a single field tap.
- `2b7a6c780b869efd46488d2f185cfadbe5bdf706` expands a minimized dock on an upward scroll from any list position.
- `ed6a38f211fd4fc3a62f05157a714c14087be10b` lets accessory actions use a separate group gap. Default `spacing` remains 8. Null `actionSpacing` keeps that existing gap.

Physical Android acceptance covers a reviewed phone. This note does not qualify physical iOS, tablet layout, accessibility, or performance. The package remains unpublished. LD-005B is not started.

## LD-006A

Documentation acceptance refreshed the public screenshots and GIFs, corrected the multiple-task example, and reconciled keyboard and safe-area documentation with executable examples.

Accepted documentation covers the README, progressive guides, configuration reference, troubleshooting, known limitations, and CI-checked examples. The library runtime stayed at the LD-005A baseline `8d3397c4620b568402d39437b847ecf624db0466`. The package remains unpublished.

## LD-005A.2

An independent second application adoption was accepted on physical Android. Documentation records that `onChanged` can report presentation changes, and that a custom scaffold bar needs `includeSafeInset` unless an ancestor already reserved the home-indicator inset.

The library runtime stayed at `8d3397c4620b568402d39437b847ecf624db0466`. Physical Android acceptance covers the reviewed phone. Physical iOS, tablet layout, and related application qualification remain untested. The package remains unpublished. LD-005B is not started.

## LD-007

Playground 0.0.10+10 at `ec6d1a9dd9cfead00e0f68cbb2a535e78a5130e9` was accepted after physical Android review.

`LiquidAccessoryTextScroll` and `LiquidAccessoryTextScrollPolicy` were public on that candidate. `LiquidAccessoryScrollingText` is the standalone line widget. Pill defaults remain disabled.

The accepted library candidate is `99eaf55a52e4ba8c7cd3438d9422790e595749e1`. The playground demonstration default is overflow title scrolling. Library defaults remain disabled.

The GitHub repository is public. The package remains unpublished. LD-005B is not started.

## LD-005B

A second real application integration is accepted for development-stage use. The reviewed candidate pins this library at `5d41261213a1bb34fc796ff1709d0d8266218596`. The library runtime stayed unchanged.

The reviewed web runtime covered Liquid and Plain navigation on one shared dock, saved style persistence, scroll minimization, a circular trailing action, a top accessory, and a desktop navigation rail. Widget tests and a browser review passed for that candidate.

This note does not qualify physical iOS, physical Android, tablet layout, screen readers, or performance. Those remain deferred qualification and are not recorded as passed. The application integration is not merged. The package remains unpublished. No release tag was created.
