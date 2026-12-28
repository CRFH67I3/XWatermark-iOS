# XWatermark

A native SwiftUI photo watermark app for iPhone and iPad. It runs entirely on-device and has no third-party runtime dependencies.

## Features

- The preview stays pinned at the top while the watermark settings scroll, so the preview is always visible.
- A rotate button at the bottom-right corner of the preview rotates the photo 90 degrees clockwise per tap.
- No top bar. A floating settings button opens Settings, which contains Clear Local Cache, App Version, and About.
- Text watermark with font color, font size, opacity (0-100%), and a 0-180 degree direction slider.
- Watermark positions: top left, top right, center, bottom left, bottom right, and full screen.
- Full-screen watermark rows alternate direction and are offset by half a tile; character, block, and line spacing are adjustable.
- Save the current watermark settings as a named preset and apply any saved preset to another photo. Presets persist locally on the device.
- Save the watermarked photo to Photos.
- Interface language follows the system and supports Simplified Chinese and English.
- The last watermarked photo and all watermark settings are restored from local storage on the next launch so editing can continue.

## Requirements

- Xcode 15 or later
- iOS 16.0 or later
- An Apple Developer Team only when signing an IPA for a physical device or distribution

## Run from Xcode

1. Open `XWatermark.xcodeproj` in Xcode.
2. Select your Apple Developer Team under **Signing & Capabilities**.
3. Replace `com.local.XWatermark` with a unique bundle identifier owned by your team for distribution.
4. Select a simulator or registered device and run the `XWatermark` scheme.

The repository also includes `project.yml`. After installing XcodeGen, run `xcodegen generate` to regenerate the Xcode project.

## Build an IPA

On macOS with Xcode and an Apple Developer account:

```bash
DEVELOPMENT_TEAM=<YOUR_TEAM_ID> bash scripts/build-ipa.sh
```

For TestFlight or App Store Connect exports:

```bash
DEVELOPMENT_TEAM=<YOUR_TEAM_ID> EXPORT_METHOD=app-store-connect bash scripts/build-ipa.sh
```

The output is written to `build/ipa/`. Never commit certificates, provisioning profiles, or exported signed builds.

GitHub Actions produces an unsigned IPA for every push to `main`, every pull request, and manual workflow runs. The workflow compiles the unit-test target, builds the device app, and uploads `XWatermark-unsigned-ipa`. An unsigned IPA cannot be installed directly on a physical device; sign it with your own Apple development or distribution certificate first.

## Test

```bash
xcodebuild test \
  -project XWatermark.xcodeproj \
  -scheme XWatermark \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

If that simulator is not installed, choose an available iPhone simulator from `xcrun simctl list devices available` and pass its name or UDID to `-destination`.

## Local data

- The last watermarked photo and watermark settings are stored in Application Support under `WatermarkSession`.
- Saved presets are stored in Application Support under `WatermarkPresets`.
- Both directories are inside the app sandbox and use iOS file protection.
- Settings > Clear Local Cache removes the watermark session, Caches, and temporary files. Saved presets are kept.

## License

Distributed under the [MIT License](LICENSE). See [SECURITY.md](SECURITY.md) for vulnerability reporting and [CONTRIBUTING.md](CONTRIBUTING.md) for contribution guidelines.
