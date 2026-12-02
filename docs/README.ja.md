[English](../README.md) | [فارسی](README.fa.md) | [中文](README.zh-CN.md) | [Español](README.es.md) | [हिन्दी](README.hi.md) | [العربية](README.ar.md) | [Français](README.fr.md) | [Português](README.pt-BR.md) | [Русский](README.ru.md) | **日本語** | [Deutsch](README.de.md) | [Türkçe](README.tr.md)

<p align="center"><img src="../assets/icon.png" width="128" alt="Share VPN icon"></p>

# Share VPN for macOS

Mac の **VPN** を、**PlayStation**、LAN ケーブルでつないだほかのコンピュータ、または Mac 自身の Wi-Fi ホットスポットと共有できる小さなアプリです。

macOS の「インターネット共有」は通常、Mac の*物理*接続を接続機器に渡すため、それらの機器は VPN を経由しません。Share VPN はそれらの機器の通信を Mac の VPN インターフェイスへ振り向け、さらに「インターネット共有」自体の設定（共有元と出力先）もアプリから行えるので、システム設定を探し回る必要がありません。

- 英語とペルシア語に対応（ペルシア語は右から左のレイアウト）
- **物理接続**を選択（Wi-Fi、iPhone USB、Ethernet）
- 共有トラフィックを **VPN**（自動検出または指定インターフェイス）または**直接**経由で送信
- **出力先**を選択：Ethernet / USB LAN アダプタと Mac の Wi-Fi ホットスポット
- ワンクリックで**オフ**と**元の設定に戻す**（インターネット共有の設定のバックアップを保持）
- 仮想インターフェイスを作る VPN ならどれでも利用可能：IKEv2、L2TP、WireGuard、OpenVPN（下の互換性表を参照）

## インストール

1. [最新リリース](https://github.com/plaipa/mac-vpn-share/releases/latest)から `Share-VPN-<version>.zip` をダウンロードして展開します。
2. **Share VPN.app** を `/Applications` にドラッグします。
3. 初回は macOS が「開発元を確認できない」と警告します（アドホック署名で、公証はされていません）。アプリを**右クリック → 開く → 開く**、または次を実行してください：

   ```bash
   xattr -dr com.apple.quarantine "/Applications/Share VPN.app"
   ```

macOS 14 以降が必要です（Apple シリコンと Intel の両対応）。

### ソースからビルド

Xcode Command Line Tools が必要です（`xcode-select --install`）。

```bash
git clone https://github.com/plaipa/mac-vpn-share.git
cd mac-vpn-share
bash build-app.sh        # お使いの Mac 用にビルドして /Applications にインストール
bash build-release.sh    # ユニバーサルビルド + dist/ に zip
```

## 使い方

1. Mac で **VPN に接続**します（インターネット通信をすべて通す設定にしてください）。
2. **Share VPN** を開きます。
3. **Physical connection**（物理接続）を選びます（例：Wi-Fi または iPhone USB）。
4. **Send shared traffic through** を *VPN (auto-detect)*、特定の VPN インターフェイス、または *Direct* に設定します。
5. **出力先**にチェックを入れます：PlayStation や LAN をつないだアダプタ、および/または **Mac Wi-Fi hotspot**。
6. **Apply** を押し、Mac のパスワードを入力します。インターネット共有が再起動するため、数秒間共有が途切れます。
7. PlayStation 側：ケーブルをつなぎ、ネットワーク設定を**自動（DHCP）**にします。

### Wi-Fi ホットスポット

Mac の Wi-Fi は、インターネットの接続元とホットスポットを同時に兼ねられません。ホットスポットを使うには、物理接続を **iPhone USB**（ケーブル）または **Ethernet** にしてください。ホットスポットの名前とパスワードは *System Settings → General → Sharing → Internet Sharing* で一度だけ設定します。アプリはそれを保持し、ホットスポットのオン/オフだけを行います。

## 仕組み

インターネット共有はブリッジ（`bridge100`）を作り、クライアントを物理インターフェイス経由で NAT します。その際 pf ルール（`rtable 11`）で物理インターフェイスに固定するため、VPN を迂回してしまいます。Share VPN は小さな pf アンカー（`com.apple/260.VPNShare`）を追加し、次のことを行います：

1. ブリッジに届いた通信を VPN インターフェイスへルーティング（`pass in quick … route-to <vpn>`。インターネット共有自身のルールを上書き）
2. VPN インターフェイスで NAT（`nat on <vpn> … -> (<vpn>)`）
3. TCP MSS を VPN の MTU に合わせて制限

インターネット共有のオプションは `PlistBuddy` で `/Library/Preferences/SystemConfiguration/com.apple.nat.plist` に書き込まれ、その後サービスが再起動されます。初回は元のファイルが `/Library/Application Support/ShareVPN/` にバックアップされます。

pf ルールは**一時的**です。再起動や VPN の再接続で消えます。アプリを開いてもう一度 **Apply** を押してください。

特権が必要な処理は [`share-vpn.sh`](../share-vpn.sh) にあります（手動でも使えます：`sudo bash share-vpn.sh status`）。

## 互換性

| VPN の種類 | 一般的なインターフェイス | 状態 |
|---|---|---|
| IKEv2 | `ipsec0` | テスト済み |
| L2TP | `ppp0` | 動作するはず、未テスト |
| WireGuard | `utunN` | 動作するはず、未テスト |
| OpenVPN | `utunN` | 動作するはず、未テスト |
| V2Box、Star VPN など | `utunN` | VPN/TUN モードのみ（プロキシモードは不可） |

macOS 27（Apple シリコン）で、Wi-Fi を接続元、USB Ethernet を出力先としてテストしました。Wi-Fi ホットスポット出力と「オフ/元に戻す」ボタンは実装済みですが、テストは少なめです。不具合報告やプルリクエストを歓迎します。

## 制限事項と注意

- **ルールは一時的：**再起動や VPN の再接続後は、もう一度適用してください。
- **VPN が切れると、共有機器はインターネットに出られません。**通信は VPN にしか流れないため、本当の IP は露出しません。
- **プロキシ専用アプリ**（HTTP/SOCKS で仮想インターフェイスなし）はこの方法では共有できません。
- **スプリットトンネル：**自動検出はデフォルトルートを担う VPN のみ見つけます。リストから手動でインターフェイスを選んでください。
- **PlayStation の NAT タイプ**は、NAT が何段にもなるため *厳しい*（Type 3）になる可能性が高いです。遅い場合は本体の MTU を手動で 1280 にしてください。
- **非公開の設定：**インターネット共有の設定ファイルは公開 API ではないため、将来の macOS で変更される可能性があります。おかしいときは **Restore original settings** を使ってください。

## アンインストール

1. アプリを開き、**Restore original settings** を押します。
2. `/Applications/Share VPN.app` を削除します。
3. 任意のクリーンアップ：

   ```bash
   sudo pfctl -a "com.apple/260.VPNShare" -F all
   sudo rm -rf "/Library/Application Support/ShareVPN"
   ```

## セキュリティ

このアプリは管理者パスワードを求め、macOS 標準の認証ダイアログ経由で `share-vpn.sh` を root として実行します。スクリプトはアプリのバンドル内にあります。アプリは管理者としてインストールし、ほかのプログラムが書き込めるフォルダには置かないでください。実行前にスクリプトを読んでください。短いものです。

## ライセンス

[MIT](../LICENSE)。無保証です。システムのネットワーク設定を変更するため、自己責任でお使いください。
