# Contributing

Thanks for considering a contribution to XWatermark.

1. Search existing issues before opening a new one.
2. For a substantial feature or behavioral change, open an issue first to align on scope.
3. Keep pull requests focused and include a clear explanation of the user-visible change.
4. Do not include certificates, provisioning profiles, device identifiers, personal media, or credentials in commits.
5. Run the relevant tests before requesting review:

   ```bash
   xcodebuild test \
     -project XWatermark.xcodeproj \
     -scheme XWatermark \
     -destination 'platform=iOS Simulator,name=iPhone 16'
   ```

6. Update tests and documentation whenever behavior changes.

By contributing, you agree that your contribution is licensed under the project's MIT License.
