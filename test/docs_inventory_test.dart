import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final root = Directory.current;

  test('public documentation inventory is present', () {
    const required = [
      'README.md',
      'CONTRIBUTING.md',
      'LICENSE',
      'SECURITY.md',
      'doc/provenance-review.md',
      'doc/configuration.md',
      'doc/troubleshooting.md',
      'doc/guides/README.md',
      'doc/guides/01-basic-navigation.md',
      'doc/guides/02-plain-and-liquid.md',
      'doc/guides/03-scroll-minimization.md',
      'doc/guides/04-search.md',
      'doc/guides/05-keyboard.md',
      'doc/guides/06-media.md',
      'doc/guides/07-artwork-colors.md',
      'doc/guides/08-progress.md',
      'doc/guides/09-summary-tasks.md',
      'doc/guides/10-custom-accessory.md',
      'doc/guides/11-responsive.md',
      'doc/guides/12-migration.md',
      'doc/images/glass-light.png',
      'doc/images/glass-dark.png',
      'doc/images/plain-light.png',
      'doc/images/plain-dark.png',
      'doc/images/glass-minimized.png',
      'doc/images/search-expanded.png',
      'doc/images/media-expanded.png',
      'doc/images/media-minimized.png',
      'doc/images/progress-expanded.png',
      'doc/images/tasks-expanded.png',
      'doc/images/custom-cart.png',
      'doc/images/tablet.png',
      'doc/images/desktop.png',
      'doc/images/search-keyboard.png',
      'doc/images/keyboard-dismissed.png',
      'doc/images/scroll-minimize.gif',
      'doc/images/style-switch.gif',
      'doc/images/search-keyboard.gif',
      'doc/images/selection.gif',
      'doc/images/search-expand.gif',
      'doc/images/media-minimize.gif',
      'doc/limitations.md',
      'example/lib/guides/stacked_keyboard.dart',
      'example/lib/guides/custom_now_playing.dart',
      'example/test/keyboard_layout_test.dart',
      'example/lib/guides/basic_navigation.dart',
      'example/test/guides_test.dart',
    ];
    for (final path in required) {
      expect(File('${root.path}/$path').existsSync(), isTrue, reason: path);
    }
  });

  test('README documents Git install and unavailable pub.dev install', () {
    final readme = File('${root.path}/README.md').readAsStringSync();
    expect(readme, contains('https://github.com/srhughes89/liquid_dock.git'));
    expect(readme, contains('Unavailable until publication'));
    expect(readme, contains('The repository is public'));
    expect(readme, contains('SECURITY.md'));
    final review = File('${root.path}/doc/provenance-review.md')
        .readAsStringSync();
    expect(review, contains('Release qualification'));
    expect(review, contains('does not claim a legally certified clean-room'));
    expect(readme, contains('doc/guides/01-basic-navigation.md'));
    expect(readme, contains('_pages[_controller.selectedIndex]'));
    expect(readme, isNot(contains('Gospel Trumpet')));
    expect(readme, isNot(contains('repository is private')));
    expect(readme, isNot(contains('machine needs access')));
  });

  test(
    'consumer documentation omits private-repository and application notes',
    () {
      const paths = [
        'README.md',
        'CHANGELOG.md',
        'doc/acceptance.md',
        'doc/limitations.md',
        'doc/platforms.md',
        'doc/roadmap.md',
        'doc/provenance.md',
      ];
      for (final path in paths) {
        final text = File('${root.path}/$path').readAsStringSync();
        expect(text, isNot(contains('Gospel Trumpet')), reason: path);
        expect(text, isNot(contains('repository is private')), reason: path);
        expect(text, isNot(contains('stays private')), reason: path);
      }
    },
  );

  test('handleScroll is documented with positional offset then delta', () {
    final api = File('${root.path}/doc/api.md').readAsStringSync();
    expect(api, contains('controller.handleScroll(40, 12);'));
    expect(api, isNot(contains('handleScroll(delta:')));
    final scrollGuide = File(
      '${root.path}/doc/guides/03-scroll-minimization.md',
    ).readAsStringSync();
    expect(scrollGuide, contains('controller.handleScroll(offset, delta);'));
  });
}
