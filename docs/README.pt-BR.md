[English](../README.md) | [فارسی](README.fa.md) | [中文](README.zh-CN.md) | [Español](README.es.md) | [हिन्दी](README.hi.md) | [العربية](README.ar.md) | [Français](README.fr.md) | **Português** | [Русский](README.ru.md) | [日本語](README.ja.md) | [Deutsch](README.de.md) | [Türkçe](README.tr.md)

<p align="center"><img src="../assets/icon.png" width="128" alt="Share VPN icon"></p>

# Share VPN para macOS

Compartilhe a **VPN** do seu Mac com um **PlayStation**, outros computadores ligados por cabo de rede (LAN) ou com o ponto de acesso Wi-Fi do próprio Mac, usando um pequeno app.

O Compartilhamento de Internet do macOS normalmente entrega aos dispositivos conectados a conexão *física* do Mac, então eles ignoram a VPN. O Share VPN direciona esses dispositivos para a interface de VPN do Mac e também pode configurar o próprio Compartilhamento de Internet (origem e saídas), para você não precisar procurar nos Ajustes do Sistema.

- Interface em inglês e persa (com layout da direita para a esquerda)
- Escolha a **conexão física** (Wi-Fi, iPhone USB, Ethernet)
- Envie o tráfego compartilhado pela **VPN** (detectada automaticamente ou interface escolhida) ou **diretamente**
- Escolha as **saídas**: adaptadores Ethernet/USB LAN e o ponto de acesso Wi-Fi do Mac
- **Desligar** e **Restaurar configurações originais** com um clique (um backup das suas configurações de Compartilhamento de Internet é mantido)
- Funciona com qualquer VPN que crie uma interface virtual: IKEv2, L2TP, WireGuard, OpenVPN (veja a tabela de compatibilidade abaixo)

## Instalação

1. Baixe `Share-VPN-<version>.zip` da [versão mais recente](https://github.com/plaipa/mac-vpn-share/releases/latest) e descompacte.
2. Arraste **Share VPN.app** para `/Applications`.
3. Na primeira vez, o macOS avisa sobre um desenvolvedor não identificado (o app tem assinatura ad hoc, sem notarização). Clique com o **botão direito no app → Abrir → Abrir**, ou execute:

   ```bash
   xattr -dr com.apple.quarantine "/Applications/Share VPN.app"
   ```

Requer macOS 14 ou superior (Apple Silicon e Intel).

### Compilar a partir do código-fonte

Você precisa das Xcode Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/plaipa/mac-vpn-share.git
cd mac-vpn-share
bash build-app.sh        # compila para o seu Mac e instala em /Applications
bash build-release.sh    # build universal + zip em dist/
```

## Como usar

1. **Conecte a VPN** no Mac (ela deve levar todo o tráfego de internet).
2. Abra o **Share VPN**.
3. Escolha a **Physical connection** (conexão física), por exemplo Wi-Fi ou iPhone USB.
4. Defina **Send shared traffic through** como *VPN (auto-detect)*, uma interface de VPN específica ou *Direct*.
5. Marque as **saídas**: o adaptador onde seu PlayStation ou LAN está ligado e/ou o **Mac Wi-Fi hotspot**.
6. Clique em **Apply** e digite a senha do Mac. O Compartilhamento de Internet reinicia e é interrompido por alguns segundos.
7. No PlayStation: conecte o cabo e deixe a rede em **automático (DHCP)**.

### Ponto de acesso Wi-Fi

O Wi-Fi do Mac não pode ser a origem da internet e um ponto de acesso ao mesmo tempo. Para usar o ponto de acesso, defina a conexão física como **iPhone USB** (cabo) ou **Ethernet**. Configure o nome e a senha do ponto de acesso uma única vez em *System Settings → General → Sharing → Internet Sharing*; o app os mantém e apenas liga ou desliga o ponto de acesso.

## Como funciona

O Compartilhamento de Internet cria uma bridge (`bridge100`) e faz NAT dos clientes pela interface física, forçando-os com uma regra do pf (`rtable 11`). Por isso eles ignoram a VPN. O Share VPN adiciona um pequeno anchor do pf (`com.apple/260.VPNShare`) que:

1. roteia o tráfego que chega à bridge para a interface de VPN (`pass in quick … route-to <vpn>`, que sobrepõe a regra do próprio Compartilhamento de Internet),
2. aplica NAT nele na interface de VPN (`nat on <vpn> … -> (<vpn>)`),
3. limita o MSS do TCP ao MTU da VPN.

As opções do Compartilhamento de Internet são gravadas com `PlistBuddy` em `/Library/Preferences/SystemConfiguration/com.apple.nat.plist` e depois o serviço é reiniciado. Na primeira vez, seu arquivo original é salvo em `/Library/Application Support/ShareVPN/`.

A regra do pf é **temporária**: some ao reiniciar ou quando a VPN reconecta. Abra o app e clique em **Apply** de novo.

O trabalho privilegiado está em [`share-vpn.sh`](../share-vpn.sh) (também usável manualmente: `sudo bash share-vpn.sh status`).

## Compatibilidade

| Tipo de VPN | Interface típica | Status |
|---|---|---|
| IKEv2 | `ipsec0` | Testado |
| L2TP | `ppp0` | Deve funcionar, não testado |
| WireGuard | `utunN` | Deve funcionar, não testado |
| OpenVPN | `utunN` | Deve funcionar, não testado |
| V2Box, Star VPN e similares | `utunN` | Só no modo VPN/TUN, não no modo proxy |

Testado no macOS 27 (Apple Silicon) com origem Wi-Fi e saída Ethernet USB. A saída de ponto de acesso Wi-Fi e os botões Desligar/Restaurar estão implementados, mas foram menos testados. Relatos de problemas e pull requests são bem-vindos.

## Limitações e observações

- **Regra temporária:** aplique de novo após reiniciar ou reconectar a VPN.
- **Se a VPN cair, os dispositivos compartilhados ficam sem internet.** O tráfego deles só é roteado para a VPN, então seu IP real não é exposto.
- **Apps só de proxy** (HTTP/SOCKS, sem interface virtual) não podem ser compartilhados assim.
- **Split tunnel:** a detecção automática só encontra uma VPN que leve a rota padrão. Escolha a interface manualmente na lista.
- **O tipo de NAT do PlayStation** provavelmente será *Estrito* (Tipo 3) por causa das várias camadas de NAT. Se estiver lento, defina o MTU do console como 1280.
- **Configurações não documentadas:** o arquivo de configuração do Compartilhamento de Internet não é uma API pública e versões futuras do macOS podem alterá-lo. Use **Restore original settings** se algo parecer errado.

## Desinstalar

1. Abra o app e clique em **Restore original settings**.
2. Apague `/Applications/Share VPN.app`.
3. Limpeza opcional:

   ```bash
   sudo pfctl -a "com.apple/260.VPNShare" -F all
   sudo rm -rf "/Library/Application Support/ShareVPN"
   ```

## Segurança

O app pede a senha de administrador e executa `share-vpn.sh` como root pelo diálogo de autorização padrão do macOS. O script fica dentro do pacote do app: instale o app como administrador e não o deixe em uma pasta onde outros programas possam gravar. Leia o script antes de executá-lo; ele é curto.

## Licença

[MIT](../LICENSE). Sem garantia: o app altera configurações de rede do sistema, use por sua conta e risco.
