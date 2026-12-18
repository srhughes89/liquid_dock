// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Commit this playground build was produced from.
///
/// The release APK passes `LD_COMMIT`. The default is the accepted main
/// commit so a local run still identifies that revision.
const playgroundCommit = String.fromEnvironment(
  'LD_COMMIT',
  defaultValue: '1c5c278135eb33ae6a8dfe1b9863dbfc1feadb0a',
);

/// Version name stamped into the playground build.
const playgroundVersion = String.fromEnvironment(
  'LD_VERSION',
  defaultValue: '0.0.5+5',
);

/// Identifies the installed playground build.
class PlaygroundBuildScreen extends StatelessWidget {
  /// Creates the build information screen.
  const PlaygroundBuildScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Build info')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: const [
          Text(
            'Liquid Dock',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 8),
          Text(
            'Playground for the LD-005R.3 accessory-extensibility candidate.',
          ),
          SizedBox(height: 24),
          _InfoRow(label: 'Version', value: playgroundVersion),
          _InfoRow(label: 'Commit', value: playgroundCommit),
          _InfoRow(
            label: 'Application ID',
            value: 'dev.srhughes.liquid_dock.playground',
          ),
          _InfoRow(
            label: 'Demonstrations',
            value: 'Media, Game, Mission, and Lab',
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          SelectableText(value),
        ],
      ),
    );
  }
}
