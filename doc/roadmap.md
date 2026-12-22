# Roadmap

Formal acceptance happens at milestone boundaries. Related work inside a milestone does not wait for a separate approval.

This page is a historical milestone record plus the current remaining work. Current package behavior is defined by the library, `doc/api.md`, and the developer guides.

| Milestone | Outcome |
| --- | --- |
| LD-001 | Discovery and architecture. Conditionally accepted. |
| LD-002 | Independent project, controller, metrics, and foundation surface. |
| LD-003 | Glass and plain renderers, selection animation, minimization animation, and theming. |
| LD-004 | Accessory widgets, Search, media, accessibility pass, and the interactive example. Accepted with the playground closeout. |
| LD-005 | Two real application integrations, visual comparison, and device performance. The example is not the second application. LD-005A and LD-005A.2 are accepted on physical Android. LD-005B is accepted for development-stage integration on the reviewed web runtime. Device performance remains open. |
| LD-006 | Developer documentation, public GitHub, pub.dev, documentation site, and controlled releases. LD-006A is accepted. Publishing is not authorized. |

A public 0.x preview can happen before LD-005B if it contains a usable dock. Stable 1.0 waits for two real consumers.

## Current package behavior

- Liquid and Plain navigation, Search, media, generic accessories, and custom slots are in the library.
- The playground is closed. New playground features stay frozen unless they are needed to reproduce an integration defect.
- The GitHub repository is public. Publishing to pub.dev is not authorized.
- LD-005A.2, an independent second application adoption, is accepted on physical Android.
- LD-007 overflow scrolling is accepted. Playground 0.0.10+10 remains the accepted playground candidate. The accepted library candidate is `99eaf55`, including the standalone scrolling-text export.
- LD-005B, a second real application integration, is accepted for development-stage use on the reviewed web runtime. The library runtime stayed unchanged. The application integration is not merged.
- LD-005B physical iOS, physical Android, tablet layout, screen-reader qualification, and performance budgets remain deferred qualification. LIVE stream, sleep-timer, and a tablet support matrix also remain open. Those items are not recorded as passed.

## Deferred, still tracked

These do not block the current unpublished library:

- Physical iOS, physical Android, Windows, and Linux validation for the LD-005B application integration.
- Tablet layout, screen-reader qualification, and physical-device performance profiling.
- An older Flutter and Dart floor. The current floor stays at the validated SDK.

## 0.0.1

Unpublished library. Not a pub.dev preview and not a name reservation publish.
