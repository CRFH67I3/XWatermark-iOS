# 小歪工作台 iOS

原生 SwiftUI iOS 工程，最低支持 iOS 16，无第三方依赖。

## 已实现

- 图片选取、文字水印、位置/字号/透明度调整
- 二维码生成与颜色选择
- 电子名片编辑与高清图片导出
- 本地素材库、预览、分享、保存到照片和删除
- iPhone/iPad 自适应界面与完整 App Icon
- 核心图片服务及素材存储单元测试

## Xcode 构建

1. 使用 Xcode 15 或更高版本打开 `XiaoWaiStudio.xcodeproj`。
2. 在 `Signing & Capabilities` 选择 Apple Developer Team。
3. 将 Bundle Identifier `com.local.XiaoWaiStudio` 改为账号下唯一的标识。
4. 选择模拟器或已登记设备后运行 `XiaoWaiStudio` scheme。

工程也包含 `project.yml`。安装 XcodeGen 后可运行 `xcodegen generate` 重新生成工程文件。

## 导出 IPA

在已登录 Apple 开发者账号的 macOS/Xcode 环境执行：

```bash
DEVELOPMENT_TEAM=你的TeamID bash scripts/build-ipa.sh
```

默认导出 development IPA。TestFlight/App Store 构建可设置：

```bash
DEVELOPMENT_TEAM=你的TeamID EXPORT_METHOD=app-store-connect bash scripts/build-ipa.sh
```

输出位于 `build/ipa/`。

## GitHub Actions

推送到 `main` 或手动运行 `Build iOS IPA` workflow 后，Actions 会在 macOS runner 上生成 `XiaoWaiStudio-unsigned-ipa` artifact。该 IPA 未包含个人开发证书，可在下载后使用自己的证书重签名。

## 测试

```bash
xcodebuild test \
  -project XiaoWaiStudio.xcodeproj \
  -scheme XiaoWaiStudio \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```
