[English](../README.md) | [فارسی](README.fa.md) | [中文](README.zh-CN.md) | [Español](README.es.md) | [हिन्दी](README.hi.md) | [العربية](README.ar.md) | [Français](README.fr.md) | **Português** | [Русский](README.ru.md) | [日本語](README.ja.md) | [Deutsch](README.de.md) | [Türkçe](README.tr.md)

**⬇ [Baixar para macOS (.dmg)](https://github.com/plaipa/mac-vpn-share/releases/latest)**

<p align="center"><img src="../assets/icon.png" width="128" alt="Share VPN icon"></p>

# Share VPN para macOS

Envie os dispositivos que usam o **Compartilhamento de Internet** do seu Mac, como um **PlayStation**, outros computadores ligados por cabo de rede (LAN) ou o ponto de acesso Wi-Fi do próprio Mac, pela **VPN** do Mac.

O Compartilhamento de Internet do macOS normalmente entrega aos dispositivos conectados a conexão *física* do Mac, então eles ignoram a VPN. O Share VPN direciona esses dispositivos para a interface de VPN do Mac.

- Interface em inglês e persa (com layout da direita para a esquerda)
- Detecta a interface de VPN automaticamente, ou você escolhe uma, ou envia o tráfego compartilhado **diretamente**
- Mostra a origem e as saídas atuais do Compartilhamento de Internet (definidas nos Ajustes do Sistema)
- Um clique para aplicar ou remover o roteamento pela VPN
- Funciona com qualquer VPN que crie uma interface virtual: IKEv2, L2TP, WireGuard, OpenVPN (veja a tabela abaixo)

## Tutorial em vídeo

<a href="https://youtu.be/yGxkIfRAlWg"><img src="https://img.youtube.com/vi/yGxkIfRAlWg/maxresdefault.jpg" width="640" alt="Share VPN video tutorial"></a>

▶ [Assista ao guia de configuração de 90 segundos (em inglês, com legendas)](https://youtu.be/yGxkIfRAlWg)

## Instalação

1. Abra a [versão mais recente](https://github.com/plaipa/mac-vpn-share/releases/latest), role até **Assets** e baixe `Share-VPN-<version>.dmg` (também há um `.zip`).
2. Abra a imagem de disco e arraste **Share VPN.app** para a pasta **Applications** ao lado.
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
2. Em *System Settings → General → Sharing → Internet Sharing*, ative o compartilhamento e escolha a **origem** (por exemplo Wi-Fi ou iPhone USB) e as **saídas** (o adaptador onde seu PlayStation ou LAN está ligado e/ou o ponto de acesso Wi-Fi).
3. Abra o **Share VPN** e defina **Send shared traffic through** como *VPN (auto-detect)*, uma interface de VPN específica ou *Direct*.
4. Clique em **Apply** e digite a senha do Mac.
5. No PlayStation: conecte o cabo e deixe a rede em **automático (DHCP)**.

Clique em **Apply** de novo após reiniciar, depois que a VPN reconectar ou depois de mudar o Compartilhamento de Internet. **Remove VPN routing** devolve os dispositivos compartilhados à conexão direta.

### Ponto de acesso Wi-Fi

Se você ativar o ponto de acesso Wi-Fi do Mac nos Ajustes do Sistema, os dispositivos dele usam a mesma bridge e também passam pela VPN. O Wi-Fi do Mac não pode ser a origem da internet e um ponto de acesso ao mesmo tempo: use **iPhone USB** (cabo) ou **Ethernet** como origem.

### Por que o app não pode mudar a origem e as saídas?

O macOS não permite que apps iniciem ou reiniciem o serviço de Compartilhamento de Internet (Proteção de Integridade do Sistema), então só os Ajustes do Sistema podem controlá-lo. O Share VPN mostra o que você definiu lá e gerencia apenas o roteamento pela VPN.

## Como funciona

O Compartilhamento de Internet cria uma bridge (`bridge100`) e faz NAT dos clientes pela interface física, forçando-os com uma regra do pf (`rtable 11`). Por isso eles ignoram a VPN. O Share VPN adiciona um pequeno anchor do pf (`com.apple/260.VPNShare`) que:

1. roteia o tráfego que chega à bridge para a interface de VPN (`pass in quick … route-to <vpn>`, que sobrepõe a regra do próprio Compartilhamento de Internet),
2. aplica NAT nele na interface de VPN (`nat on <vpn> … -> (<vpn>)`),
3. limita o MSS do TCP ao MTU da VPN.

O app nunca edita suas configurações de Compartilhamento de Internet; ele só as lê para achar a bridge certa. A regra é **temporária**: some ao reiniciar ou quando a VPN reconecta. Abra o app e clique em **Apply** de novo.

O trabalho privilegiado está em [`share-vpn.sh`](../share-vpn.sh) (também usável manualmente: `sudo bash share-vpn.sh status`).

## Compatibilidade

| Tipo de VPN | Interface típica | Status |
|---|---|---|
| IKEv2 | `ipsec0` | Testado |
| L2TP | `ppp0` | Deve funcionar, não testado |
| WireGuard | `utunN` | Deve funcionar, não testado |
| OpenVPN | `utunN` | Deve funcionar, não testado |
| V2Box, Star VPN e similares | `utunN` | Só no modo VPN/TUN, não no modo proxy |

Testado no macOS 27 (Apple Silicon) com origem Wi-Fi e saída Ethernet USB. Também foi confirmado que os dispositivos no ponto de acesso Wi-Fi do Mac funcionam. Relatos de problemas e pull requests são bem-vindos.

## Limitações e observações

- **Regra temporária:** aplique de novo após reiniciar ou reconectar a VPN.
- **Se a VPN cair, os dispositivos compartilhados devem ficar sem internet.** O tráfego deles é roteado apenas para a interface de VPN e não deveria voltar para a sua conexão real, mas isso não foi verificado em todas as situações. Não dependa disso como kill switch.
- **Apps só de proxy** (HTTP/SOCKS, sem interface virtual) não podem ser compartilhados assim.
- **Split tunnel:** a detecção automática só encontra uma VPN que leve a rota padrão. Escolha a interface manualmente na lista.
- **O tipo de NAT do PlayStation** provavelmente será *Estrito* (Tipo 3) por causa das várias camadas de NAT. Se estiver lento, defina o MTU do console como 1280.
- **O Compartilhamento de Internet é definido nos Ajustes do Sistema:** no macOS atual o app não pode mudar sua origem nem suas saídas, e o arquivo de configuração dele não é uma API pública. O app apenas o lê.

## Desinstalar

1. Abra o app e clique em **Remove VPN routing**.
2. Apague `/Applications/Share VPN.app`.
3. Limpeza opcional (a regra some ao reiniciar de qualquer forma; versões antigas também guardavam um backup das configurações):

   ```bash
   sudo pfctl -a "com.apple/260.VPNShare" -F all
   sudo rm -rf "/Library/Application Support/ShareVPN"
   ```

## Segurança

O app pede a senha de administrador e executa `share-vpn.sh` como root pelo diálogo de autorização padrão do macOS. O script fica dentro do pacote do app: instale o app como administrador e não o deixe em uma pasta onde outros programas possam gravar. Leia o script antes de executá-lo; ele é curto.

## Aviso legal e privacidade

- **Nenhuma coleta de dados:** o app não tem código de rede nem análises. Ele apenas altera e lê as configurações de rede do seu Mac.
- **Sua responsabilidade:** usar uma VPN e compartilhar uma conexão com outros dispositivos pode ser restrito por lei, pelos termos do seu provedor de VPN ou pelas regras da sua rede em alguns países e redes. Este projeto não fornece um serviço de VPN; ele só compartilha uma conexão VPN que você já tem. Você é responsável por cumprir as regras que se aplicam a você.
- **Marcas:** PlayStation é marca da Sony Interactive Entertainment Inc.; macOS, Mac, iPhone e Apple são marcas da Apple Inc.; WireGuard é marca registrada de Jason A. Donenfeld; OpenVPN é marca registrada da OpenVPN Inc. São usadas apenas para descrever compatibilidade. Este projeto é independente e não é afiliado nem endossado por elas.

## Licença

[MIT](../LICENSE). Sem garantia: o app altera configurações de rede do sistema, use por sua conta e risco.
