# Changelog

All notable changes to XWatermark are documented here.

## [0.3.0] - 2026-12-28

### Added

- Session persistence now lives in Application Support, migrates existing cache data, validates decoded settings, and rejects stale rendered output.
- Large photo imports are downsampled with ImageIO to a 4096-pixel maximum edge while preserving orientation.
- Preset save and delete failures are reported to the user with localized notices.
- Unit tests run on the macOS 26 Intel runner before the unsigned IPA build.
- README now documents requirements, Xcode setup, IPA build and signing, tests, and local data handling.
- Bundle identifiers are `com.local.XWatermark` for the app and `com.local.XWatermarkTests` for tests.

### Changed

- Marketing version is `0.3.0` and build number is `4`.
- CI runs unit tests without parallel simulator clones to keep simulator startup deterministic.

## [0.2.0] - 2026-12-28

### Added

- Pinned preview: the preview stays at its original position and remains visible while the watermark settings scroll.
- Photo rotation: a rotate button at the bottom-right corner of the preview turns the photo 90 degrees clockwise on every tap.
- Named watermark presets: save the current watermark settings as a preset and apply a saved preset to another photo. Presets are persisted locally in Application Support.
- Save Preset and Apply Preset buttons below the Save to Photos button.
- Localized interface in Simplified Chinese and English; the app follows the system language. The app display name and photo-library usage descriptions are localized too.
- Accessibility labels for all watermark sliders; debounced preview rendering avoids a full redraw on every slider tick.
- CI now compiles the unit-test target before building the unsigned IPA.

### Changed

- Removed the top navigation bar; the settings button remains as a floating button in the preview area.
- Watermark direction slider is now limited to 0-180 degrees.
- Full-screen watermark rows now alternate direction (180 degrees) and are staggered by half a tile.
- Removed the Share button.
- Source identifiers and file names remain English.
- The last watermarked photo and all watermark settings are restored from a local cache on launch.

## [0.1.1] - 2026-07-24

### Added

- MIT License for clear open-source reuse terms.
- README, contribution guide, security policy, and release notes.

### Changed

- Updated the project marketing version to `0.1.1` and build number to `2`.
- Clarified unsigned IPA installation and signing requirements.

## [0.1.0] - 2026-07-20

### Added

- Initial SwiftUI iOS release with image watermark workflows.

[0.1.1]: https://github.com/lufeilon/XiaoWaiStudio-iOS/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/lufeilon/XiaoWaiStudio-iOS/releases/tag/v0.1.0
