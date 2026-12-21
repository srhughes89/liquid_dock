# Liquid Dock

Liquid Dock is a Flutter bottom dock. It paints a floating Liquid bar or a traditional Plain bar, keeps two optional accessory slots, and can minimize when the page scrolls.

The package is simple by default: three destinations and a controller are enough. Search, media, progress, and custom accessories are optional.

Liquid Dock paints and positions the dock. The application owns routing, search results, playback, artwork colors, and scroll forwarding.

Version `0.0.1` is unpublished. The GitHub repository is public.

![Liquid Dock in light Liquid mode](doc/images/glass-light.png)

![Liquid Dock in dark Liquid mode](doc/images/glass-dark.png)

## Features

- Two to five destinations, with labels, selected icons, and semantics.
- Liquid (`glass`) and Plain styles. Switching styles keeps the selected destination.
- Scroll minimization in Liquid mode. An upward scroll expands the dock at any offset.
- One trailing slot and one top accessory slot.
- Optional `LiquidSearchPill`, `LiquidMediaPill`, and `LiquidAccessoryPill`.
- Optional accessory title and subtitle scrolling, with reduced-motion ellipsis.
- `LiquidAccessoryScrollingText` for a custom bar that keeps its own layout.
- Custom accessory widgets, including widgets that paint their own surface.
- Light, dark, opaque, and optional `referenceDark` themes.
- Safe-area metrics, content clearance, reduced motion, and RTL layout.

![Plain navigation](doc/images/plain-light.png)

![Minimized Liquid navigation](doc/images/glass-minimized.png)

![Search](doc/images/search-expanded.png)

![Now Playing minimized](doc/images/media-minimized.png)

![Selection](doc/images/selection.gif)

![Scroll minimization and direction-based expansion](doc/images/scroll-minimize.gif)

![Plain and Liquid](doc/images/style-switch.gif)

![Search and keyboard](doc/images/search-keyboard.gif)

## Install

### Git dependency

This is the current install path. The repository is public, so GitHub credentials are not required.

```yaml
dependencies:
  flutter:
    sdk: flutter
  liquid_dock:
    git:
      url: https://github.com/srhughes89/liquid_dock.git
      ref: main
```

Pin `ref` to a commit when you need a reproducible build. The accepted library closeout on `main` is `bce182a8004cb85057aec942d08298ad60b0e60f`. For a local checkout:

```yaml
dependencies:
  liquid_dock:
    path: ../liquid_dock
```

Then:

```sh
flutter pub get
```

### pub.dev

**Unavailable until publication.** Do not add a hosted dependency yet.

```yaml
# Not available. The package is unpublished.
# dependencies:
#   liquid_dock: ^0.0.1
```

## Minimal example

```dart
import 'package:flutter/material.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() => runApp(const BasicNavigationApp());

class BasicNavigationApp extends StatefulWidget {
  const BasicNavigationApp({super.key});

  @override
  State<BasicNavigationApp> createState() => _BasicNavigationAppState();
}

class _BasicNavigationAppState extends State<BasicNavigationApp> {
  final LiquidDockController _controller = LiquidDockController(itemCount: 3);
  double _clearance = 0;

  static const _pages = ['Home', 'Library', 'Create'];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        extendBody: true,
        body: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            return ListView(
              padding: EdgeInsets.only(bottom: _clearance),
              children: [
                const SizedBox(height: 24),
                Text(
                  _pages[_controller.selectedIndex],
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                for (var i = 0; i < 20; i++)
                  ListTile(title: Text('Item ${i + 1}')),
              ],
            );
          },
        ),
        bottomNavigationBar: LiquidDock(
          controller: _controller,
          clearance: LiquidDockClearance.includeSafeInset,
          items: const [
            LiquidDockItem(label: 'Home', icon: Icon(Icons.home_outlined)),
            LiquidDockItem(
              label: 'Library',
              icon: Icon(Icons.library_music_outlined),
            ),
            LiquidDockItem(label: 'Create', icon: Icon(Icons.add)),
          ],
          onMetrics: (metrics) {
            if (metrics.contentClearance != _clearance) {
              setState(() => _clearance = metrics.contentClearance);
            }
          },
        ),
      ),
    );
  }
}
```

The complete file is `example/lib/guides/basic_navigation.dart`. Liquid Dock does not import Material. Icons can be any widget.

Replace the new project's `lib/main.dart` with that example. If you run `flutter test`, also replace or delete the template counter test in `test/widget_test.dart`. Flutter 3.50 templates import `package:material_ui/material_ui.dart`. The examples import `package:flutter/material.dart`, which still provides the same widgets.

If you omit `controller`, the dock creates one and disposes it. If you pass a controller, dispose it yourself. Use one controller per dock.

## Guides

Start with the first guide. Each later guide adds one optional feature.

1. [Basic navigation](doc/guides/01-basic-navigation.md)
2. [Plain and Liquid](doc/guides/02-plain-and-liquid.md)
3. [Scroll minimization](doc/guides/03-scroll-minimization.md)
4. [Search](doc/guides/04-search.md)
5. [Keyboard and query handling](doc/guides/05-keyboard.md)
6. [Media accessories](doc/guides/06-media.md)
7. [Artwork-derived Plain colors](doc/guides/07-artwork-colors.md)
8. [Progress accessories](doc/guides/08-progress.md)
9. [Summary of active tasks](doc/guides/09-summary-tasks.md)
10. [Custom accessories](doc/guides/10-custom-accessory.md)
11. [Phone, tablet, and desktop](doc/guides/11-responsive.md)
12. [Migrating existing navigation](doc/guides/12-migration.md)

Also see:

- [Configuration reference](doc/configuration.md)
- [Troubleshooting](doc/troubleshooting.md)
- [Known limitations](doc/limitations.md)
- [Public API](doc/api.md)
- [Accessories](doc/accessories.md)
- [Platforms](doc/platforms.md)
- [Roadmap](doc/roadmap.md)

## Platforms

Checked with Flutter 3.50.1 and Dart 3.14. Older SDKs are not claimed.

| Target | Status |
| --- | --- |
| Package analysis and tests | Run on Ubuntu CI and the development Mac |
| Golden images | Run on macOS CI |
| Android | Playground and later integration checks ran on an emulator and a physical phone. This is not a device matrix. |
| iOS | Example launched on an iPhone simulator. Physical iPhone and iPad are not claimed. |
| macOS | Example debug build |
| Web | Example release build opened in Chrome. Backdrop blur can differ by browser. |
| Windows and Linux | Not tested |
| Screen readers, tablets as a support matrix, and performance budgets | Not claimed |

Details are in [doc/platforms.md](doc/platforms.md).

## What the application still owns

- Routes and the selected page.
- Search text, filtering, and results.
- Playback, artwork, extracted artwork colors, and whether a generic accessory is active for text scrolling.
- Forwarding scroll offset and delta to `controller.handleScroll(offset, delta)`.
- Padding scrollable content with `metrics.contentClearance`.
- Padding `Scaffold.bottomNavigationBar` with `viewInsets.bottom`. The scaffold resizes the body. It does not lift the bar.
- Lifting a stacked dock above the keyboard once, with `resizeToAvoidBottomInset: false`.

## License

MIT. See [LICENSE](LICENSE), [NOTICE](NOTICE), [doc/provenance.md](doc/provenance.md), and [doc/provenance-review.md](doc/provenance-review.md).

## Security

See [SECURITY.md](SECURITY.md). Report vulnerabilities privately.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). Do not add copied navigation bars, shaders, screenshots, or private application source.
