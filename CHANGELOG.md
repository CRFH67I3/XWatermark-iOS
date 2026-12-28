# Changelog / 更新日志

All notable changes to XWatermark are documented here.

X水印的重要变更都会记录在本文件中。

## [Unreleased]

### Added / 新增

- 全屏水印：在「位置」新增「全屏」选项，将文字水印按平铺、重复的方式铺满整张图片。
- 字体颜色：水印文字可使用颜色选择器自定义颜色。
- 方向滑动条：与「字号」相同的横向 Slider，可拖动调整水印文字的旋转方向（-180°~180°）。
- 密集度：全屏水印下新增「密集度」分组，细分为「字间隔」「段间隔」「行间隔」三个横向 Slider。
- 上次编辑恢复：自动缓存最近的水印照片及全部水印设置（位置、方向、颜色、字号、透明度、字间隔、段间隔、行间隔和文字），下次启动自动恢复并继续编辑。

### Changed / 调整

- 首页直接进入「图片水印」，移除底部标签栏及「素材」「设置」入口；右上角新增设置按钮。
- 设置页重做：清理本地缓存、应用版本、关于（含本开源地址）。
- 移除二维码、电子名片、本地素材库及相关页面代码。
- 不透明度滑块最低可到 0%。
- 项目名改为 XWatermark；App 显示名/品牌改为 X水印；Bundle Identifier 改为 com.local.XWatermark。

## [0.1.1] - 2026-07-24

### Added / 新增

- MIT License for clear open-source reuse terms. / 新增 MIT 开源许可证，明确使用与再分发条款。
- Bilingual README, contribution guide, security policy, and release notes. / 新增中英文 README、贡献指南、安全策略与发行说明。

### Changed / 调整

- Updated the project marketing version to `0.1.1` and build number to `2`. / 将项目营销版本更新为 `0.1.1`，构建号更新为 `2`。
- Clarified unsigned IPA installation and signing requirements. / 明确无签名 IPA 的安装与签名要求。

## [0.1.0] - 2026-07-20

### Added / 新增

- Initial SwiftUI iOS release with image watermark, QR code, business-card, and local-material workflows. / 首个 SwiftUI iOS 版本，提供图片水印、二维码、电子名片和本地素材工作流。

[0.1.1]: https://github.com/lufeilon/XiaoWaiStudio-iOS/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/lufeilon/XiaoWaiStudio-iOS/releases/tag/v0.1.0
