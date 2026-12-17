# LD-003 visual evidence

The review gallery is a capture of the running example, not a mockup and not a widget-test golden.

Open this file:

`doc/evidence/ld-003-visual-review.html`

It embeds the stills and the animation GIFs. The same files also live beside it:

| Path | What it is |
| --- | --- |
| `review/01-expanded-glass-light.png` through `review/16-interactive-controls.png` | macOS debug build, general-purpose example theme |
| `review/17-reference-home.png` through `review/21-reference-search.png` | `LiquidDockTheme.referenceDark` on a phone-sized viewport |
| `review/22-centered-desktop.png` | General-purpose dark theme, 480 px maximum width, centered |
| `review/*.gif` | Same build, including the top accessory moving between the circles and an interrupted transition |
| `review/17-iphone-status-bar.png` | Earlier iPhone 17 Pro simulator check of title clearance |

Widget-test goldens in `test/goldens/` and `example/test/goldens/` use Flutter's test font. Letters there are boxes. They are not the review images.

The reference screenshots are not in this directory. Scenes labeled reference theme use `LiquidDockTheme.referenceDark` and placeholder content. They are not copies of the reference application.

`doc/evidence/` is excluded from the pub package.
