# Contributing / 贡献指南

## English

Thanks for considering a contribution to XiaoWaiStudio.

1. Search existing issues before opening a new one.
2. For a substantial feature or behavioral change, open an issue first to align on scope.
3. Keep pull requests focused and include a clear explanation of the user-visible change.
4. Do not include certificates, provisioning profiles, device identifiers, personal media, or credentials in commits.
5. Run the relevant tests before requesting review:

   ```bash
   xcodebuild test \
     -project XiaoWaiStudio.xcodeproj \
     -scheme XiaoWaiStudio \
     -destination 'platform=iOS Simulator,name=iPhone 16'
   ```

6. Update tests and documentation whenever behavior changes.

By contributing, you agree that your contribution is licensed under the project's MIT License.

## 中文

感谢你考虑为小歪工作台贡献代码。

1. 新建 Issue 前，请先搜索是否已有相同问题。
2. 涉及较大功能或行为调整时，请先创建 Issue 对齐范围。
3. 保持 Pull Request 聚焦，并清楚说明用户可见的变化。
4. 请勿提交证书、描述文件、设备标识、个人媒体文件或任何凭据。
5. 请求评审前，运行相关测试：

   ```bash
   xcodebuild test \
     -project XiaoWaiStudio.xcodeproj \
     -scheme XiaoWaiStudio \
     -destination 'platform=iOS Simulator,name=iPhone 16'
   ```

6. 功能行为发生变化时，同步更新测试与文档。

提交贡献即表示你同意该贡献按照本项目的 MIT License 授权。
