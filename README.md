# OneTapCodes · 验证码练习

**当旁白读到两个连续的零，你能听出是两个吗？**

对第一次用手机登录的人来说，认出是哪项服务、听清每一位数字、知道接下来按哪里，都可能比输入数字更难。OneTapCodes 是为长辈和视障用户设计的 SwiftUI 练习原型。我们想先把这三步做清楚。

**[看图提一句建议](https://github.com/wugu380-ctrl/OneTapCodes/issues/1) · [帮忙实测中文旁白](https://github.com/wugu380-ctrl/OneTapCodes/issues/2) · [检查最大字号](https://github.com/wugu380-ctrl/OneTapCodes/issues/3)**

*An accessible SwiftUI practice app for older adults and people who use VoiceOver. All examples are simulated. [English overview](#english)*

## 24 秒听码演示

**开头有几个零？** 打开声音，先听一遍，再看数字。留意两组交界处的两个七，能听出它们是两位吗？

https://github.com/user-attachments/assets/9cd76286-c8d9-4bfa-9760-2c83a81e52c5

[下载新版竖屏演示（MP4，9.5 MB）](https://github.com/wugu380-ctrl/OneTapCodes/raw/refs/heads/main/docs/OneTapCodes-V2-Demo.mp4) · [文字版](#试一次听码练习) · [用 iPhone 实测中文旁白](https://github.com/wugu380-ctrl/OneTapCodes/issues/2)

动画使用固定练习码和中文合成样音，不读取短信。实际旁白的读法和停顿需要在 iPhone 上验证。

<details>
<summary>观看第一版听码演示</summary>

https://github.com/user-attachments/assets/28dcc0e9-409d-4520-ba4e-7a3910be3dd8

[下载第一版 · MP4，9.5 MB](https://github.com/wugu380-ctrl/OneTapCodes/raw/refs/heads/main/docs/OneTapCodes-Demo.mp4) · [文字版](#试一次听码练习)

</details>

<details>
<summary>查看浅色与深色界面</summary>

![浅色和深色界面预览。主卡片先显示示例服务和用途，六位练习码分成两组，下方有听码、慢读和复制按钮。列表内还有其他服务和已过期的示例。](docs/preview.png)

*上图为交互原型预览。示例中的服务名称仅用于说明使用场景，本项目与所列服务无隶属或合作关系。*

</details>

## 试一次听码练习

1. 选「模拟接收」→「听码练习」。第一次会看到 `007 711`。
2. 点「听码」，再点「慢读」。开头的两个零、跨组的两个七，哪一处最容易听漏？
3. 点「隐藏全部验证码」，再模拟接收一次。此时旁白应提示数字已隐藏，不能念出数字。

内置 6 类共 12 组固定样例，离线运行，不读取短信、不连接真实账号。示例数字不能用于登录。点击复制会替换本机剪贴板内容，最长保留 60 秒，且不会超过样例的有效期。

## 怎么参与

只看预览也能帮忙。在 [#1](https://github.com/wugu380-ctrl/OneTapCodes/issues/1) 留一句「我以为这个按钮会……」就能帮助改进中文文案。有设备的朋友也可以直接在 [#2](https://github.com/wugu380-ctrl/OneTapCodes/issues/2) 或 [#3](https://github.com/wugu380-ctrl/OneTapCodes/issues/3) 记录观察到的问题。

请只使用内置样例。不要在公开反馈中上传真实验证码、电话号码、短信截图或包含私人通知的录屏。

## 运行和验证

- **运行界面**　用 Xcode 27.1 打开 `OneTapCodes.xcodeproj`，选择 `OneTapCodes` 和一台 iPhone 模拟器。部署目标为 iOS 16。
- **测试数据模型**　在仓库根目录运行 `swift test`。模型见 [DemoModel.swift](OneTapCodes/DemoModel.swift)，语音逻辑见 [DemoVoice.swift](OneTapCodes/DemoVoice.swift)。
- **完整编译检查**　在已安装 Xcode 的 Mac 上运行 `zsh ./Verify.command`。维护者也可在 [GitHub Actions](https://github.com/wugu380-ctrl/OneTapCodes/actions/workflows/ios-check.yml) 手动运行相同检查。

[首次构建记录](https://github.com/wugu380-ctrl/OneTapCodes/actions/runs/49956912196)使用 Xcode 27.1、Swift 6.4 和 iOS Simulator SDK 27.1。12 项模型测试全部通过，未签名的模拟器构建成功。真机旁白、最大字号和旧系统兼容性仍待验证。

## English

OneTapCodes lets people practise identifying a service, listening to digits one at a time and replaying them in groups. It runs offline with 12 fixed examples. It never reads SMS or connects to real accounts. The numbers cannot be used to sign in.

We welcome feedback on [Chinese button labels](https://github.com/wugu380-ctrl/OneTapCodes/issues/1), [Chinese VoiceOver on an iPhone](https://github.com/wugu380-ctrl/OneTapCodes/issues/2) and [large text on small screens](https://github.com/wugu380-ctrl/OneTapCodes/issues/3). Please use only the built-in examples and keep personal data out of reports.

Open `OneTapCodes.xcodeproj` in Xcode 27.1 to try the app. On a Mac with Xcode, run `zsh ./Verify.command` to test the model and build the simulator target without signing.

## 代码许可 · License

本仓库中作者有权授权的项目源代码（包括 Swift 源码、测试、构建脚本和工程配置）按 [MIT 许可证](LICENSE)发布。图片、图标、设计素材和界面预览不在本次代码授权范围内。示例中的第三方名称、商标和标识归各自权利人所有。

The [MIT License](LICENSE) applies to the project source code the author has the right to license, including Swift sources, tests, build scripts and project configuration. This grant excludes images, icons, design assets and previews. Third-party names, trademarks and logos belong to their respective owners.
