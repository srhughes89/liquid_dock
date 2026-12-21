# Provenance, similarity, and licensing review

Review date: 2026-12-21.

This review covers the public Liquid Dock tree at accepted `main` commit `bce182a8004cb85057aec942d08298ad60b0e60f`, plus the documentation corrections that follow that commit. It is an engineering record. It is not a lawyer's opinion and not a clean-room certification.

Private reference captures, the reference-application source, and private license notes stay outside this repository.

## Verified findings

- `LICENSE` is the MIT License. The copyright line is `Copyright (c) 2026 Sean Hughes`.
- `NOTICE` records that version 0.0.1 contains no third-party source, shaders, images, or copied documentation.
- The package runtime dependency is the Flutter SDK. `lib/` imports Flutter widgets, foundation, services, `dart:math`, and `dart:ui`. It does not vendor another package.
- `lib/` contains 23 Dart files and no shader, image, or font assets.
- No Liquid Dock library file is byte-identical to a Dart file in the local `liquid_tabbar_minimize` 1.0.9 tree.
- Public documentation images and review-gallery images are playground captures with fictional content. Their file hashes do not match the private reference screenshots.
- The example Android application id is `dev.srhughes.liquid_dock.playground`.
- Flutter SDK code is imported, not copied into this repository. The SDK BSD license stays with the SDK.

## Unresolved provenance questions

These questions are release qualification items. They stay open until the operator records a decision. This review does not claim a legally certified clean-room implementation.

- Liquid Dock implements a documented dock behavior that was specified from private reference screenshots. Matching layout, motion, or theme tokens is not, by itself, a finding that source was copied, and it is not a finding that the work is legally independent.
- A line comparison against the local `liquid_tabbar_minimize` 1.0.9 tree found no identical files. Most shared distinctive lines are ordinary Flutter boilerplate. A few scroll-lock identifiers and the `handleScroll(offset, delta)` signature also appear in that upstream tree. The surrounding Liquid Dock controller code is not a copy of that file. Whether those overlaps need any further legal review remains open.
- `LiquidDockTheme.referenceDark` uses a selected blue sampled from the private reference screenshots. Public light and dark defaults do not use that blue.
- The official published archive of the upstream package was not re-verified in this review.
- This record does not decide copyright ownership of the separate reference application.

## Release qualification

Before a pub.dev release or a stable 1.0, record a decision for each item:

- [ ] Whether behavioral similarity to the private reference screenshots requires any further action.
- [ ] Whether the shared scroll-lock identifiers and `handleScroll(offset, delta)` signature require any further action.
- [ ] Whether the official published archive of the compared upstream package must be verified, or the local-tree comparison is sufficient.
- [ ] That copyright for the separate reference application stays outside this package.

Leaving these boxes open is intentional. Checking them requires an operator decision. It does not, by itself, create a legal certification.

## Licensing

Liquid Dock 0.0.1 is offered under MIT. If a later version vendors third-party code or assets, `NOTICE` must record the work, the copyright holder, and the license text in the same change.

See [provenance.md](provenance.md), [../NOTICE](../NOTICE), and [../LICENSE](../LICENSE).
