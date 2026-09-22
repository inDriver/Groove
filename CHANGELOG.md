# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.1]

### Added

- Absolute `moveX(from:to:duration:curve:)` and `moveY(from:to:duration:curve:)` overloads.
- Optional `from:` parameter on all effect builders.

## [1.0.0]

Initial release.

- Fluent `CALayer.groove { }` entry point.
- Effects: `fade`, `moveX`, `moveY`, `rotate`, `scale`, `width`, `height`, `color`, `corner`.
- Composition: `then()`, `wait(_:)`, `loop()`, `loop(with:)`, `autoreverse(_:)`.
- Timing curves including custom cubic Bézier.
- Runtime control: `start()`, `pause()`, `resume()`, `stopAndSnap()`, `onComplete(_:)`.

[Unreleased]: https://github.com/inDriver/Groove/compare/1.0.1...HEAD
[1.0.1]: https://github.com/inDriver/Groove/compare/1.0.0...1.0.1
[1.0.0]: https://github.com/inDriver/Groove/releases/tag/1.0.0
