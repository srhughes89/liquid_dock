# Release checklist

Do not publish 0.0.1. It is not a usable preview.

## Before the first public preview

- [ ] Owner confirms the copyright line in `LICENSE`.
- [ ] Owner approves the GitHub account or organization.
- [ ] Private repository created only after that approval.
- [ ] Renderer, accessories, and example are usable.
- [ ] Source-similarity and license review recorded.
- [ ] `dart pub publish --dry-run` file list reviewed.
- [ ] Version, changelog, and git tag match.
- [ ] Operator explicitly approves the first publish.

The first publish of a new pub.dev package is a local `dart pub publish`. Later releases can use GitHub OIDC with tags `v{{version}}` through the Dart team's publish workflow. Add that workflow only when a release is authorized.

## Stable 1.0

- [ ] Two real applications integrate the package. The example does not count.
- [ ] API marked stable in the changelog.
- [ ] GitHub Pages documentation deployed only after the repository is public or the site is otherwise approved.

A verified pub.dev publisher needs a domain. Flutter Favorite is not a target for the preview.
