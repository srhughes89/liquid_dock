# Release checklist

Do not publish 0.0.1. It is not a usable preview.

## Before the first public preview

- [x] Owner confirms the copyright line in `LICENSE`.
- [x] Owner approves the GitHub account or organization.
- [x] Public repository created only after that approval.
- [x] Renderer, accessories, and example are usable.
- [x] Source-similarity and license review recorded in `doc/provenance-review.md`.
- [ ] `dart pub publish --dry-run` file list reviewed.
- [ ] Version, changelog, and git tag match.
- [ ] Operator explicitly approves the first publish.

The first publish of a new pub.dev package is a local `dart pub publish`. Later releases can use GitHub OIDC with tags `v{{version}}` through the Dart team's publish workflow. Add that workflow only when a release is authorized.

## Stable 1.0

- [ ] Two real applications integrate the package. The example does not count.
- [ ] API marked stable in the changelog.
- [ ] GitHub Pages documentation deployed only after the site is approved.

A verified pub.dev publisher needs a domain. Flutter Favorite is not a target for the preview.
