[English](../README.md) | [فارسی](README.fa.md) | **中文** | [Español](README.es.md) | [हिन्दी](README.hi.md) | [العربية](README.ar.md) | [Français](README.fr.md) | [Português](README.pt-BR.md) | [Русский](README.ru.md) | [日本語](README.ja.md) | [Deutsch](README.de.md) | [Türkçe](README.tr.md)

**⬇ [下载 macOS 版 (.dmg)](https://github.com/plaipa/mac-vpn-share/releases/latest)**

<p align="center"><img src="../assets/icon.png" width="128" alt="Share VPN icon"></p>

# Share VPN for macOS

[English](../README.md) | [فارسی](README.fa.md) | **中文** | [Español](README.es.md) | [हिन्दी](README.hi.md) | [العربية](README.ar.md) | [Français](README.fr.md) | [Português](README.pt-BR.md) | [Русский](README.ru.md) | [日本語](README.ja.md) | [Deutsch](README.de.md) | [Türkçe](README.tr.md)

让使用 Mac「互联网共享」的设备，例如 **PlayStation**、通过网线连接的其他电脑（局域网）或 Mac 自己的 Wi-Fi 热点，经由 Mac 的 **VPN** 上网。

macOS 的“互联网共享”通常把 Mac 的*物理*网络连接分享给设备，所以这些设备会绕过 VPN。Share VPN 会把这些设备的流量导入 Mac 的 VPN 接口。

- 界面支持英语和波斯语（含从右到左排版）
- 自动检测 VPN 接口，也可手动选择，或让共享流量**直连**
- 显示当前互联网共享的来源和输出（在系统设置中设置）
- 一键应用或移除 VPN 路由
- 适用于任何会创建虚拟网络接口的 VPN：IKEv2、L2TP、WireGuard、OpenVPN（见下表）

## 视频教程

<a href="https://youtu.be/yGxkIfRAlWg"><img src="https://img.youtube.com/vi/yGxkIfRAlWg/maxresdefault.jpg" width="640" alt="Share VPN video tutorial"></a>

▶ [观看 90 秒设置视频（英文，带字幕）](https://youtu.be/yGxkIfRAlWg)

## 安装

1. 打开[最新发布](https://github.com/plaipa/mac-vpn-share/releases/latest)页面，向下滚动到 **Assets**，下载 `Share-VPN-<version>.dmg`（也有 `.zip`）。
2. 打开磁盘映像，把 **Share VPN.app** 拖到旁边的 **Applications**（应用程序）文件夹。
3. 首次打开时，macOS 会提示“无法验证开发者”（应用使用临时签名，未经公证）。请**右键点击应用 → 打开 → 打开**，或运行：

   ```bash
   xattr -dr com.apple.quarantine "/Applications/Share VPN.app"
   ```

需要 macOS 14 或更高版本（Apple 芯片和 Intel 均可）。

### 从源码构建

需要 Xcode 命令行工具（`xcode-select --install`）。

```bash
git clone https://github.com/plaipa/mac-vpn-share.git
cd mac-vpn-share
bash build-app.sh        # 为你的 Mac 构建并安装到 /Applications
bash build-release.sh    # 通用二进制构建，zip 输出到 dist/
```

## 使用方法

1. 在 Mac 上**连接 VPN**（它应承载全部上网流量）。
2. 在 *System Settings → General → Sharing → Internet Sharing* 中打开共享，选择**来源**（例如 Wi-Fi 或 iPhone USB）和**输出**（连接 PlayStation 或局域网的网卡，和/或 Wi-Fi 热点）。
3. 打开 **Share VPN**，把 **Send shared traffic through** 设为 *VPN (auto-detect)*、某个具体的 VPN 接口，或 *Direct*。
4. 点击 **Apply**，输入 Mac 密码。
5. 在 PlayStation 上：插好网线，把网络设置为**自动（DHCP）**。

重启后、VPN 重新连接后或更改互联网共享后，请再点一次 **Apply**。**Remove VPN routing** 会让共享设备恢复直连。

### Wi-Fi 热点

如果你在系统设置中打开 Mac 的 Wi-Fi 热点，它的设备也使用同一个网桥，同样会走 VPN。Mac 的 Wi-Fi 不能同时既是上网来源又是热点：请把来源设为 **iPhone USB**（数据线）或**以太网**。

### 为什么应用不能更改来源和输出？

macOS 不允许应用启动或重启互联网共享服务（系统完整性保护 SIP），只有系统设置能控制它。Share VPN 只显示你在那里的设置，并且只管理 VPN 路由。

## 工作原理

互联网共享会创建一个网桥（`bridge100`），并把客户端通过物理接口做 NAT，同时用一条 pf 规则（`rtable 11`）强制它们走物理接口，所以它们绕过了 VPN。Share VPN 添加了一个小的 pf anchor（`com.apple/260.VPNShare`），它会：

1. 把到达网桥的流量导入 VPN 接口（`pass in quick … route-to <vpn>`，覆盖互联网共享自带的规则），
2. 在 VPN 接口上做 NAT（`nat on <vpn> … -> (<vpn>)`），
3. 按 VPN 的 MTU 限制 TCP MSS。

应用从不修改你的互联网共享设置，只读取它们以找到正确的网桥。规则是**临时的**：重启或 VPN 重新连接后会消失。打开应用再点一次 **Apply** 即可。

需要管理员权限的操作都在 [`share-vpn.sh`](../share-vpn.sh) 里（也可手动使用：`sudo bash share-vpn.sh status`）。

## 兼容性

| VPN 类型 | 常见接口 | 状态 |
|---|---|---|
| IKEv2 | `ipsec0` | 已测试 |
| L2TP | `ppp0` | 应该可用，未测试 |
| WireGuard | `utunN` | 应该可用，未测试 |
| OpenVPN | `utunN` | 应该可用，未测试 |
| V2Box、Star VPN 等 | `utunN` | 仅限 VPN/TUN 模式，代理模式不行 |

已在 macOS 27（Apple 芯片）上测试：Wi-Fi 作为来源、USB 以太网作为输出。也已确认连接 Mac Wi-Fi 热点的设备可以正常使用。欢迎反馈问题和提交 Pull Request。

## 限制与说明

- **规则是临时的：**重启或 VPN 重连后需要重新应用。
- **VPN 断开时，共享设备应当失去网络。**它们的流量只会被路由到 VPN 接口，不应回退到你的真实连接，但这并未在所有情况下验证过。请不要把它当作 kill switch 依赖。
- **仅代理的应用**（HTTP/SOCKS，没有虚拟接口）无法用这种方式共享。
- **分流隧道（split tunnel）：**自动检测只能找到承载默认路由的 VPN。请改为从列表中手动选择接口。
- **PlayStation 的 NAT 类型**因多层 NAT 很可能是*严格*（Type 3）。如果很慢，把主机的 MTU 设为 1280。
- **互联网共享在系统设置中设置：**在当前的 macOS 上，应用无法更改它的来源或输出，其配置文件也不是公开 API。应用只读取它。

## 卸载

1. 打开应用，点击 **Remove VPN routing**。
2. 删除 `/Applications/Share VPN.app`。
3. 可选清理（规则重启后也会消失；旧版本还保留过设置备份）：

   ```bash
   sudo pfctl -a "com.apple/260.VPNShare" -F all
   sudo rm -rf "/Library/Application Support/ShareVPN"
   ```

## 安全

应用会请求你的管理员密码，并通过 macOS 标准授权对话框以 root 身份运行 `share-vpn.sh`。该脚本位于应用包内：请用管理员身份安装应用，不要把它放在其他程序可写的文件夹里。运行前请先阅读脚本，它很短。

## 法律与隐私

- **不收集数据：**应用没有网络代码，也没有统计分析。它只修改并读取你 Mac 上的网络设置。
- **你的责任：**在某些国家和网络中，使用 VPN 以及与其他设备共享连接可能受到法律、VPN 服务商条款或网络规则的限制。本项目不提供 VPN 服务，只是共享你已有的 VPN 连接。你需自行遵守适用于你的规定。
- **商标：**PlayStation 是 Sony Interactive Entertainment Inc. 的商标；macOS、Mac、iPhone 和 Apple 是 Apple Inc. 的商标；WireGuard 是 Jason A. Donenfeld 的注册商标；OpenVPN 是 OpenVPN Inc. 的注册商标。这些名称仅用于说明兼容性。本项目是独立项目，与上述公司无关联，也未获其认可。

## 许可证

[MIT](../LICENSE)。不提供任何担保：它会修改系统网络设置，请自行承担使用风险。
