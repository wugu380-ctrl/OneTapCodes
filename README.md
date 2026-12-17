# OneTapCodes · 验证码练习

这是一款面向长辈和视障用户的 SwiftUI 交互原型。所有服务名称和数字均为固定练习样例。应用不读取短信，不连接真实账号，也不收集或上传验证码。

## 在 Windows 上发起检查

1. 先核对 GitHub 账户的 [Actions 用量和账单](https://docs.github.com/en/actions/concepts/billing-and-usage)。私有仓库的 macOS 任务会消耗额度，超出额度可能收费。
2. 在仓库中打开 **Actions → Check iOS prototype → Run workflow**，选择默认分支并运行。只有手动操作会触发这项检查。
3. 在运行记录里查看 Xcode 和 iOS 模拟器 SDK 的版本、Swift 测试及模拟器编译结果。作业超时为 15 分钟。

## 验证内容

- 工作流使用 GitHub 的 `xcode-27` 运行器，检查 Xcode 与 iOS 模拟器 SDK 的主版本是否均为 27。
- `zsh ./Verify.command` 先执行 Swift 数据模型测试，再编译通用 iOS 模拟器目标。无须 Apple 账号或签名证书。
- 如有安装了相应 Xcode 的 Mac，也可以在仓库根目录执行相同命令，或使用 Xcode 打开 `OneTapCodes.xcodeproj`。

## 仍需真机验收

编译不会生成可安装到 iPhone 的签名包。真机测试时请重点检查旁白逐位朗读和焦点顺序、最大字号、减少透明度与动态效果、深色外观以及旧系统兼容性。
