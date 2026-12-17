# LD-003 visual evidence

These files are screenshots of the example's web release build, served locally and captured in Chrome. They are not mockups. Widget-test goldens live in `test/goldens/` and `example/test/goldens/`. Those goldens use Flutter's test font, so glyphs appear as boxes. The web screenshots use real fonts and icons.

| File | What it shows |
| --- | --- |
| `ld003-web-wide-glass-dark.png` | Wide layout, dark glass, top accessory, trailing action, three destinations, colored panels behind the dock |
| `ld003-web-after-click.png` | Same scene after the destination count was set to five, including Search as a normal destination |
| `ld003-web-plain.png` | Five destinations, trailing slot turned off |
| `ld003-web-click-plain-try.png` | Trailing slot off, glass cluster only |
| `ld003-web-plain-or-miss.png` | Same trailing-off glass state |
| `ld003-web-style.png` | Opaque toggle turned on, five destinations, trailing slot off |
| `ios-simulator-glass.png` | iPhone 17 Pro simulator, narrow layout, dark glass, top accessory, trailing action, and the control chips |

No animation recording was captured. Collapse, selection, and style changes are covered by widget tests, including a mid-animation height check.

The reference application was not launched. Its working tree already had local modifications, and this milestone does not change that project.
