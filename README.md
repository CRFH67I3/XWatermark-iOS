# XiaoWaiStudio / 小歪工作台

[English](#english) | [中文](#中文)

XiaoWaiStudio is a native SwiftUI toolkit for composing images, watermarks, QR codes, and business cards on iPhone and iPad. It supports iOS 16 and later. Its only third-party dependency is the MIT-licensed AudioKit Controls package, used for the rotation knob.

小歪工作台是一个原生 SwiftUI 图片设计工具，可在 iPhone 和 iPad 上制作水印、二维码和电子名片，支持 iOS 16 及以上系统。唯一的第三方依赖是 MIT 许可的 AudioKit Controls，用于方向转盘。

## English

### Features

- Import images and add text watermarks with configurable position (including full-screen tiling), font color, size, opacity, and rotation.
- Generate QR codes and choose their colors.
- Design business cards and export high-resolution images.
- Manage a local material library with preview, sharing, photo-library save, and deletion actions.
- Use a responsive interface designed for both iPhone and iPad.
- Build and test with the included Swift unit tests.
- The watermark direction dial uses [AudioKit Controls](https://github.com/AudioKit/Controls) (MIT); see `THIRD_PARTY_NOTICES.md`.

### Requirements

- Xcode 15 or later
- iOS 16.0 or later
- An Apple Developer Team only when signing an IPA for a physical device or distribution

### Run from Xcode

1. Open `XiaoWaiStudio.xcodeproj` in Xcode.
2. Select your Apple Developer Team under **Signing & Capabilities**.
3. Replace `com.local.XiaoWaiStudio` with a unique bundle identifier owned by your team.
4. Select a simulator or registered device and run the `XiaoWaiStudio` scheme.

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
  -project XiaoWaiStudio.xcodeproj \
  -scheme XiaoWaiStudio \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

### Privacy and Security

XiaoWaiStudio works with the images and materials you choose on your device. Review [SECURITY.md](SECURITY.md) before reporting a vulnerability.

### Contributing

Issues and pull requests are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) before submitting a change.

### License

Distributed under the [MIT License](LICENSE).

## 中文

### 功能

- 导入图片，并调整文字水印的位置（含全屏平铺）、字体颜色、字号、透明度和方向。
- 生成二维码并自定义颜色。
- 编辑电子名片并导出高清图片。
- 管理本地素材库，支持预览、分享、保存到照片和删除。
- 提供适配 iPhone 与 iPad 的响应式界面。
- 包含 Swift 单元测试，可直接构建和验证。
- 水印方向转盘使用 [AudioKit Controls](https://github.com/AudioKit/Controls)（MIT）；见 `THIRD_PARTY_NOTICES.md`。

### 环境要求

- Xcode 15 或更高版本
- iOS 16.0 或更高版本
- 仅在为真机或分发签名 IPA 时需要 Apple Developer Team

### 使用 Xcode 运行

1. 使用 Xcode 打开 `XiaoWaiStudio.xcodeproj`。
2. 在 **Signing & Capabilities** 中选择自己的 Apple Developer Team。
3. 将 `com.local.XiaoWaiStudio` 修改为该团队拥有的唯一 Bundle Identifier。
4. 选择模拟器或已登记设备，运行 `XiaoWaiStudio` scheme。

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
  -project XiaoWaiStudio.xcodeproj \
  -scheme XiaoWaiStudio \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

### 隐私与安全

小歪工作台仅处理你在设备上选择的图片和本地素材。报告安全问题前，请先阅读 [SECURITY.md](SECURITY.md)。

### 参与贡献

欢迎提交 Issue 和 Pull Request。提交改动前请阅读 [CONTRIBUTING.md](CONTRIBUTING.md)。

### 许可证

本项目采用 [MIT License](LICENSE) 发布。
