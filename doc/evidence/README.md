# LD-003 visual evidence

The review gallery is a capture of the running example, not a mockup and not a widget-test golden.

Open this file:

`doc/evidence/ld-003-visual-review.html`

It embeds the stills and the animation GIFs. The same files also live beside it:

| Path | What it is |
| --- | --- |
| `review/01-expanded-glass-light.png` through `review/16-interactive-controls.png` | macOS debug build, logical pixels, fixed viewports |
| `review/*.gif` | Same build. Playback is slower than the running animation so the motion can be reviewed |
| `review/17-iphone-status-bar.png` | iPhone 17 Pro simulator. The title sits below the status bar |

Widget-test goldens in `test/goldens/` and `example/test/goldens/` use Flutter's test font. Letters there are boxes. They are not the review images.

The reference application was not launched. Nothing here is a visual-parity comparison.

`doc/evidence/` is excluded from the pub package.
