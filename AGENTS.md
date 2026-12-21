# Agent instructions

Liquid Dock is a public-oriented Flutter package. Version 0.0.1 is the foundation only.

## Boundaries

- Implement behavior from `doc/api.md` and `doc/architecture.md`.
- Do not copy another navigation bar, shader, screenshot, or example asset into this repository.
- Do not add Riverpod, a router, audio or video plugins, or a global dock singleton.
- Do not import `package:flutter/material.dart` or `package:flutter/cupertino.dart` from `lib/`.
- Do not add `material_ui` only to raise a pub.dev score. The example may use the legacy Material library.
- Do not publish to pub.dev or create a GitHub remote unless the operator approves the owner and the release.
- Do not put private reference captures or the reference application's source in this repository.

## Current milestone

LD-005A, LD-006A, LD-005A.2, and LD-007 playground 0.0.10+10 are accepted. Exporting `LiquidAccessoryScrollingText` is submitted for review and is not merged. Do not change accepted runtime behavior unless an API defect is separately approved. Do not publish, and do not merge an application integration without a separate authorization. LD-005B is not started.

## Verification

Run format, analyze, and test before calling a change done. Widget behavior needs a widget test, not only a controller test.
