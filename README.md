# XWatermark / X水印

[English](#english) | [中文](#中文)

XWatermark is a native SwiftUI photo watermark app for iPhone and iPad. It opens directly to the 图片水印 page, supports iOS 16 and later, and has no third-party runtime dependencies.

X水印是一个原生 SwiftUI 图片水印工具，支持 iPhone 与 iPad、iOS 16 及以上系统，不依赖第三方运行时库。

## English

### Features

- Opens directly to the 图片水印 editor; there is no bottom tab bar.
- Import a photo with PhotosPicker and add text watermarks.
- Position: top-left, top-right, center, bottom-left, bottom-right, and full-screen tiling.
- Font color, font size, opacity (0–100%), and rotation (-180°...180°).
- Full-screen density: character spacing, block spacing (gap between repeated copies in a row), and line spacing.
- Save to Photos or share the result.
- The last watermarked photo and all watermark settings are cached locally; the next launch restores them so you can keep editing.
- Top-right Settings button opens a page with clear-local-cache, app version, and About (with the open-source address).

Open-source address: https://github.com/CRFH67I3/XWatermark-iOS

### Requirements

- Xcode 15 or later
- iOS 16.0 or later
- An Apple Developer Team only when signing an IPA for a physical device or distribution

### Run from Xcode

1. Open `XWatermark.xcodeproj` in Xcode.
2. Select your Apple Developer Team under **Signing & Capabilities**.
3. Replace `com.local.XWatermark` with a unique bundle identifier owned by your team.
4. Select a simulator or registered device and run the `XWatermark` scheme.

The repository also includes `project.yml`. After installing XcodeGen, run `xcodegen generate` to regenerate the Xcode project.

### Build an IPA

On macOS with Xcode and an Apple Developer account:

```bash
DEVELOPMENT_TEAM=<YOUR_TEAM_ID> bash scripts/build-ipa.sh
```

For TestFlight or App Store Connect exports:

```bash
DEVELOPMENT_TEAM=<YOUR_TEAM_ID> EXPORT_METHOD=app-store-connect bash scripts/build-ipa.sh
```

The output is written to `build/ipa/`. Never commit certificates, provisioning profiles, or exported signed builds.

GitHub Actions also produces an unsigned IPA for every push to `main` and for manual workflow runs. An unsigned IPA cannot be installed directly on a physical device; sign it with your own Apple development or distribution certificate first.

### Test

```bash
xcodebuild test \
  -project XWatermark.xcodeproj \
  -scheme XWatermark \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

### Privacy and Security

X水印 works only with the photos you choose on your device. Review [SECURITY.md](SECURITY.md) before reporting a vulnerability.

### Contributing

Issues and pull requests are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) before submitting a change.

### License

Distributed under the [MIT License](LICENSE).

## 中文

### 功能

- 打开即进入「图片水印」页面，没有底部标签栏。
- 通过系统照片选择器导入图片，添加文字水印。
- 位置：左上、右上、居中、左下、右下、全屏。
- 字体颜色、字号、不透明度（0–100%）、方向（-180°~180°）。
- 全屏密集度：字间隔、段间隔（同一行相邻重复水印副本的间距）、行间隔。
- 存入照片或分享。
- 最近一次加水印的照片和全部水印设置会保存在本地缓存；下次打开自动恢复，可在此基础上继续修改。
- 右上角设置按钮：清理本地缓存、应用版本、关于（含本开源地址）。

本开源地址：https://github.com/CRFH67I3/XWatermark-iOS

### 环境要求

- Xcode 15 或更高版本
- iOS 16.0 或更高版本
- 仅在为真机或分发签名 IPA 时需要 Apple Developer Team

### 使用 Xcode 运行

1. 使用 Xcode 打开 `XWatermark.xcodeproj`。
2. 在 **Signing & Capabilities** 中选择自己的 Apple Developer Team。
3. 将 `com.local.XWatermark` 修改为该团队拥有的唯一 Bundle Identifier。
4. 选择模拟器或已登记设备，运行 `XWatermark` scheme。

仓库同时提供 `project.yml`。安装 XcodeGen 后，可执行 `xcodegen generate` 重新生成 Xcode 工程。

### 构建 IPA

在已安装 Xcode 且登录 Apple Developer 账号的 macOS 环境中执行：

```bash
DEVELOPMENT_TEAM=<你的 Team ID> bash scripts/build-ipa.sh
```

构建 TestFlight 或 App Store Connect 包时：

```bash
DEVELOPMENT_TEAM=<你的 Team ID> EXPORT_METHOD=app-store-connect bash scripts/build-ipa.sh
```

产物会写入 `build/ipa/`。请勿提交证书、描述文件或已签名 IPA。

每次推送至 `main` 或手动运行 GitHub Actions 工作流时，仓库都会生成无签名 IPA。无签名 IPA 不能直接安装到真机，下载后需使用自己的 Apple 开发或分发证书重新签名。

### 测试

```bash
xcodebuild test \
  -project XWatermark.xcodeproj \
  -scheme XWatermark \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

### 隐私与安全

X水印仅处理你在设备上选择的图片。报告安全问题前，请先阅读 [SECURITY.md](SECURITY.md)。

### 参与贡献

欢迎提交 Issue 和 Pull Request。提交改动前请阅读 [CONTRIBUTING.md](CONTRIBUTING.md)。

### 许可证

本项目采用 [MIT License](LICENSE) 发布。
