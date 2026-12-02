[English](../README.md) | [فارسی](README.fa.md) | [中文](README.zh-CN.md) | [Español](README.es.md) | [हिन्दी](README.hi.md) | [العربية](README.ar.md) | [Français](README.fr.md) | [Português](README.pt-BR.md) | [Русский](README.ru.md) | **日本語** | [Deutsch](README.de.md) | [Türkçe](README.tr.md)

**⬇ [macOS 用をダウンロード (.dmg)](https://github.com/plaipa/mac-vpn-share/releases/latest)**

<p align="center"><img src="../assets/icon.png" width="128" alt="Share VPN icon"></p>

# Share VPN for macOS

Mac の「インターネット共有」を使う機器（**PlayStation**、LAN ケーブルでつないだほかのコンピュータ、Mac 自身の Wi-Fi ホットスポットなど）を、Mac の **VPN** 経由にします。

macOS の「インターネット共有」は通常、Mac の*物理*接続を接続機器に渡すため、それらの機器は VPN を経由しません。Share VPN はそれらの機器の通信を Mac の VPN インターフェイスへ振り向けます。

- 英語とペルシア語に対応（ペルシア語は右から左のレイアウト）
- VPN インターフェイスを自動検出、手動選択、または共有トラフィックを**直接**送信
- 現在のインターネット共有の共有元と出力先を表示（設定はシステム設定で行います）
- ワンクリックで VPN ルーティングを適用または解除
- 仮想インターフェイスを作る VPN ならどれでも利用可能：IKEv2、L2TP、WireGuard、OpenVPN（下の表を参照）

## 動画チュートリアル

<a href="https://youtu.be/yGxkIfRAlWg"><img src="https://img.youtube.com/vi/yGxkIfRAlWg/maxresdefault.jpg" width="640" alt="Share VPN video tutorial"></a>

▶ [90 秒のセットアップ動画を見る（英語・字幕付き）](https://youtu.be/yGxkIfRAlWg)

## インストール

1. [最新リリース](https://github.com/plaipa/mac-vpn-share/releases/latest)を開き、下にスクロールして **Assets** から `Share-VPN-<version>.dmg` をダウンロードします（`.zip` もあります）。
2. ディスクイメージを開き、**Share VPN.app** を隣に表示される **Applications** フォルダにドラッグします。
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
2. *System Settings → General → Sharing → Internet Sharing* で共有をオンにし、**共有元**（例：Wi-Fi または iPhone USB）と**出力先**（PlayStation や LAN をつないだアダプタ、および/または Wi-Fi ホットスポット）を選びます。
3. **Share VPN** を開き、**Send shared traffic through** を *VPN (auto-detect)*、特定の VPN インターフェイス、または *Direct* に設定します。
4. **Apply** を押し、Mac のパスワードを入力します。
5. PlayStation 側：ケーブルをつなぎ、ネットワーク設定を**自動（DHCP）**にします。

再起動後、VPN の再接続後、またはインターネット共有を変更した後は、もう一度 **Apply** を押してください。**Remove VPN routing** は共有機器を直接接続に戻します。

### Wi-Fi ホットスポット

システム設定で Mac の Wi-Fi ホットスポットをオンにすると、その機器も同じブリッジを使い、VPN 経由になります。Mac の Wi-Fi は、インターネットの接続元とホットスポットを同時に兼ねられません。共有元には **iPhone USB**（ケーブル）または **Ethernet** を使ってください。

### アプリが共有元と出力先を変更できない理由

macOS はアプリがインターネット共有サービスを起動・再起動することを許可していない（システム整合性保護 SIP）ため、システム設定だけがこれを制御できます。Share VPN はそこで設定した内容を表示し、VPN ルーティングだけを管理します。

## 仕組み

インターネット共有はブリッジ（`bridge100`）を作り、クライアントを物理インターフェイス経由で NAT します。その際 pf ルール（`rtable 11`）で物理インターフェイスに固定するため、VPN を迂回してしまいます。Share VPN は小さな pf アンカー（`com.apple/260.VPNShare`）を追加し、次のことを行います：

1. ブリッジに届いた通信を VPN インターフェイスへルーティング（`pass in quick … route-to <vpn>`。インターネット共有自身のルールを上書き）
2. VPN インターフェイスで NAT（`nat on <vpn> … -> (<vpn>)`）
3. TCP MSS を VPN の MTU に合わせて制限

アプリはインターネット共有の設定を一切編集せず、正しいブリッジを見つけるために読み取るだけです。ルールは**一時的**で、再起動や VPN の再接続で消えます。アプリを開いてもう一度 **Apply** を押してください。

特権が必要な処理は [`share-vpn.sh`](../share-vpn.sh) にあります（手動でも使えます：`sudo bash share-vpn.sh status`）。

## 互換性

| VPN の種類 | 一般的なインターフェイス | 状態 |
|---|---|---|
| IKEv2 | `ipsec0` | テスト済み |
| L2TP | `ppp0` | 動作するはず、未テスト |
| WireGuard | `utunN` | 動作するはず、未テスト |
| OpenVPN | `utunN` | 動作するはず、未テスト |
| V2Box、Star VPN など | `utunN` | VPN/TUN モードのみ（プロキシモードは不可） |

macOS 27（Apple シリコン）で、Wi-Fi を共有元、USB Ethernet を出力先としてテストしました。Mac の Wi-Fi ホットスポットに接続した機器でも動作を確認しています。不具合報告やプルリクエストを歓迎します。

## 制限事項と注意

- **ルールは一時的：**再起動や VPN の再接続後は、もう一度適用してください。
- **VPN が切れると、共有機器はインターネットに出られなくなるはずです。**通信は VPN インターフェイスにのみ振り向けられ、本来の接続にフォールバックしないはずですが、あらゆる状況で検証したわけではありません。キルスイッチとしては当てにしないでください。
- **プロキシ専用アプリ**（HTTP/SOCKS で仮想インターフェイスなし）はこの方法では共有できません。
- **スプリットトンネル：**自動検出はデフォルトルートを担う VPN のみ見つけます。リストから手動でインターフェイスを選んでください。
- **PlayStation の NAT タイプ**は、NAT が何段にもなるため *厳しい*（Type 3）になる可能性が高いです。遅い場合は本体の MTU を手動で 1280 にしてください。
- **インターネット共有はシステム設定で設定します：**現在の macOS ではアプリが共有元や出力先を変更できず、設定ファイルも公開 API ではありません。アプリは読み取るだけです。

## アンインストール

1. アプリを開き、**Remove VPN routing** を押します。
2. `/Applications/Share VPN.app` を削除します。
3. 任意のクリーンアップ（ルールは再起動でも消えます。古いバージョンは設定のバックアップも保存していました）：

   ```bash
   sudo pfctl -a "com.apple/260.VPNShare" -F all
   sudo rm -rf "/Library/Application Support/ShareVPN"
   ```

## セキュリティ

このアプリは管理者パスワードを求め、macOS 標準の認証ダイアログ経由で `share-vpn.sh` を root として実行します。スクリプトはアプリのバンドル内にあります。アプリは管理者としてインストールし、ほかのプログラムが書き込めるフォルダには置かないでください。実行前にスクリプトを読んでください。短いものです。

## 法的事項とプライバシー

- **データ収集なし：**このアプリにはネットワーク通信のコードも解析ツールもありません。お使いの Mac のネットワーク設定を変更・読み取りするだけです。
- **利用者の責任：**国やネットワークによっては、VPN の利用や接続のほかの機器との共有が、法律、VPN プロバイダの規約、またはネットワークの規則で制限されている場合があります。このプロジェクトは VPN サービスを提供せず、すでにお持ちの VPN 接続を共有するだけです。適用される規則を守る責任は利用者にあります。
- **商標：**PlayStation は Sony Interactive Entertainment Inc. の商標です。macOS、Mac、iPhone、Apple は Apple Inc. の商標です。WireGuard は Jason A. Donenfeld の登録商標、OpenVPN は OpenVPN Inc. の登録商標です。互換性の説明のためにのみ使用しており、本プロジェクトは独立したもので、これらの企業との提携や承認はありません。

## ライセンス

[MIT](../LICENSE)。無保証です。システムのネットワーク設定を変更するため、自己責任でお使いください。
