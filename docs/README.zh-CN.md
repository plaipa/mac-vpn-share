[English](../README.md) | [فارسی](README.fa.md) | **中文** | [Español](README.es.md) | [हिन्दी](README.hi.md) | [العربية](README.ar.md) | [Français](README.fr.md) | [Português](README.pt-BR.md) | [Русский](README.ru.md) | [日本語](README.ja.md) | [Deutsch](README.de.md) | [Türkçe](README.tr.md)

<p align="center"><img src="../assets/icon.png" width="128" alt="Share VPN icon"></p>

# Share VPN for macOS

用一个小应用，把 Mac 上的 **VPN** 共享给 **PlayStation**、通过网线连接的其他电脑（局域网），或 Mac 自己的 Wi-Fi 热点。

macOS 的“互联网共享”通常把 Mac 的*物理*网络连接分享给设备，所以这些设备会绕过 VPN。Share VPN 会把这些设备的流量导入 Mac 的 VPN 接口，还能直接配置“互联网共享”本身（来源和输出），你不必再去系统设置里翻找。

- 界面支持英语和波斯语（含从右到左排版）
- 选择**物理连接**（Wi-Fi、iPhone USB、以太网）
- 共享流量走 **VPN**（自动检测或指定接口）或**直连**
- 选择**输出**：以太网/USB 网卡，以及 Mac 的 Wi-Fi 热点
- 一键**关闭**和**恢复原始设置**（会保留你原来的互联网共享设置备份）
- 适用于任何会创建虚拟网络接口的 VPN：IKEv2、L2TP、WireGuard、OpenVPN（见下方兼容性表）

## 安装

1. 从[最新发布](https://github.com/plaipa/mac-vpn-share/releases/latest)下载 `Share-VPN-<version>.zip` 并解压。
2. 把 **Share VPN.app** 拖进 `/Applications`。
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
2. 打开 **Share VPN**。
3. 选择 **Physical connection**（物理连接），例如 Wi-Fi 或 iPhone USB。
4. 把 **Send shared traffic through** 设为 *VPN (auto-detect)*、某个具体的 VPN 接口，或 *Direct*（直连）。
5. 勾选**输出**：连接 PlayStation 或局域网的网卡，和/或 **Mac Wi-Fi hotspot**。
6. 点击 **Apply**，输入 Mac 密码。互联网共享会重启，共享会中断几秒钟。
7. 在 PlayStation 上：插好网线，把网络设置为**自动（DHCP）**。

### Wi-Fi 热点

Mac 的 Wi-Fi 不能同时既是上网来源又是热点。要使用热点，请把物理连接设为 **iPhone USB**（数据线）或**以太网**。热点名称和密码请在 *System Settings → General → Sharing → Internet Sharing* 里设置一次；应用会保留它们，只负责开关热点。

## 工作原理

互联网共享会创建一个网桥（`bridge100`），并把客户端通过物理接口做 NAT，同时用一条 pf 规则（`rtable 11`）强制它们走物理接口，所以它们绕过了 VPN。Share VPN 添加了一个小的 pf anchor（`com.apple/260.VPNShare`），它会：

1. 把到达网桥的流量导入 VPN 接口（`pass in quick … route-to <vpn>`，覆盖互联网共享自带的规则），
2. 在 VPN 接口上做 NAT（`nat on <vpn> … -> (<vpn>)`），
3. 按 VPN 的 MTU 限制 TCP MSS。

互联网共享的选项通过 `PlistBuddy` 写入 `/Library/Preferences/SystemConfiguration/com.apple.nat.plist`，然后重启共享服务。首次使用时，你的原始文件会备份到 `/Library/Application Support/ShareVPN/`。

pf 规则是**临时的**：重启或 VPN 重新连接后会消失。打开应用再点一次 **Apply** 即可。

需要管理员权限的操作都在 [`share-vpn.sh`](../share-vpn.sh) 里（也可手动使用：`sudo bash share-vpn.sh status`）。

## 兼容性

| VPN 类型 | 常见接口 | 状态 |
|---|---|---|
| IKEv2 | `ipsec0` | 已测试 |
| L2TP | `ppp0` | 应该可用，未测试 |
| WireGuard | `utunN` | 应该可用，未测试 |
| OpenVPN | `utunN` | 应该可用，未测试 |
| V2Box、Star VPN 等 | `utunN` | 仅限 VPN/TUN 模式，代理模式不行 |

已在 macOS 27（Apple 芯片）上测试：Wi-Fi 作为来源、USB 以太网作为输出。Wi-Fi 热点输出以及“关闭/恢复”按钮已实现，但测试较少。欢迎反馈问题和提交 Pull Request。

## 限制与说明

- **规则是临时的：**重启或 VPN 重连后需要重新应用。
- **VPN 断开 = 共享设备断网。**它们的流量只会进入 VPN，因此不会暴露你的真实 IP。
- **仅代理的应用**（HTTP/SOCKS，没有虚拟接口）无法用这种方式共享。
- **分流隧道（split tunnel）：**自动检测只能找到承载默认路由的 VPN。请改为从列表中手动选择接口。
- **PlayStation 的 NAT 类型**因多层 NAT 很可能是*严格*（Type 3）。如果很慢，把主机的 MTU 设为 1280。
- **未公开的设置：**互联网共享的配置文件不是公开 API，未来的 macOS 版本可能会改动。如有异常，请使用**恢复原始设置**。

## 卸载

1. 打开应用，点击 **Restore original settings**。
2. 删除 `/Applications/Share VPN.app`。
3. 可选清理：

   ```bash
   sudo pfctl -a "com.apple/260.VPNShare" -F all
   sudo rm -rf "/Library/Application Support/ShareVPN"
   ```

## 安全

应用会请求你的管理员密码，并通过 macOS 标准授权对话框以 root 身份运行 `share-vpn.sh`。该脚本位于应用包内：请用管理员身份安装应用，不要把它放在其他程序可写的文件夹里。运行前请先阅读脚本，它很短。

## 许可证

[MIT](../LICENSE)。不提供任何担保：它会修改系统网络设置，请自行承担使用风险。
