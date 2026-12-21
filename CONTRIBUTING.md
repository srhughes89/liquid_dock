# Contributing

Liquid Dock is an independent package. Contributions must not add source, shaders, screenshots, or assets copied from another project.

## Checks

From the package root:

```sh
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Then, in `example`:

```sh
flutter analyze
```

## Scope

The package renders and positions the dock. It does not own routing, playback, search queries, or application settings.

Public behavior changes need a changelog entry and a test. Deferred features listed in `doc/roadmap.md` stay out until their milestone.

## Commits

Keep commits focused. Do not commit credentials, local device captures, or a private application.

Report vulnerabilities privately. See [SECURITY.md](SECURITY.md).
