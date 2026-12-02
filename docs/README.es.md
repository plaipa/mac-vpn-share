[English](../README.md) | [فارسی](README.fa.md) | [中文](README.zh-CN.md) | **Español** | [हिन्दी](README.hi.md) | [العربية](README.ar.md) | [Français](README.fr.md) | [Português](README.pt-BR.md) | [Русский](README.ru.md) | [日本語](README.ja.md) | [Deutsch](README.de.md) | [Türkçe](README.tr.md)

**⬇ [Descargar para macOS (.dmg)](https://github.com/plaipa/mac-vpn-share/releases/latest)**

<p align="center"><img src="../assets/icon.png" width="128" alt="Share VPN icon"></p>

# Share VPN para macOS

Envía los dispositivos que usan **Compartir Internet** de tu Mac, como una **PlayStation**, otros equipos conectados por cable de red (LAN) o el punto de acceso Wi-Fi del propio Mac, a través de la **VPN** del Mac.

Compartir Internet de macOS normalmente entrega al resto de dispositivos la conexión *física* del Mac, así que se saltan la VPN. Share VPN enruta esos dispositivos hacia la interfaz VPN del Mac.

- Interfaz en inglés y persa (con diseño de derecha a izquierda)
- Detecta la interfaz VPN automáticamente, puedes elegir una o enviar el tráfico compartido **directamente**
- Muestra el origen y las salidas actuales de Compartir Internet (se configuran en Ajustes del Sistema)
- Un clic para aplicar o quitar el enrutamiento por VPN
- Funciona con cualquier VPN que cree una interfaz virtual: IKEv2, L2TP, WireGuard, OpenVPN (consulta la tabla de abajo)

## Videotutorial

<a href="https://youtu.be/yGxkIfRAlWg"><img src="https://img.youtube.com/vi/yGxkIfRAlWg/maxresdefault.jpg" width="640" alt="Share VPN video tutorial"></a>

▶ [Mira la guía de configuración de 90 segundos (en inglés, con subtítulos)](https://youtu.be/yGxkIfRAlWg)

## Instalación

1. Abre la [última versión](https://github.com/plaipa/mac-vpn-share/releases/latest), baja hasta **Assets** y descarga `Share-VPN-<version>.dmg` (también hay un `.zip`).
2. Abre la imagen de disco y arrastra **Share VPN.app** a la carpeta **Applications** que aparece al lado.
3. La primera vez, macOS avisará de que la app es de un desarrollador no identificado (tiene firma ad hoc, no está notarizada). Haz **clic derecho en la app → Abrir → Abrir**, o ejecuta:

   ```bash
   xattr -dr com.apple.quarantine "/Applications/Share VPN.app"
   ```

Requiere macOS 14 o posterior (Apple Silicon e Intel).

### Compilar desde el código fuente

Necesitas las Xcode Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/plaipa/mac-vpn-share.git
cd mac-vpn-share
bash build-app.sh        # compila para tu Mac e instala en /Applications
bash build-release.sh    # compilación universal + zip en dist/
```

## Uso

1. **Conecta tu VPN** en el Mac (debe llevar todo el tráfico de Internet).
2. En *System Settings → General → Sharing → Internet Sharing*, activa la función y elige el **origen** (por ejemplo Wi-Fi o iPhone USB) y las **salidas** (el adaptador donde está conectada tu PlayStation o tu LAN, y/o el punto de acceso Wi-Fi).
3. Abre **Share VPN** y pon **Send shared traffic through** en *VPN (auto-detect)*, una interfaz VPN concreta o *Direct*.
4. Pulsa **Apply** e introduce la contraseña de tu Mac.
5. En la PlayStation: conecta el cable y pon la red en **automático (DHCP)**.

Vuelve a pulsar **Apply** tras reiniciar, tras reconectar la VPN o tras cambiar Compartir Internet. **Remove VPN routing** devuelve los dispositivos compartidos a la conexión directa.

### Punto de acceso Wi-Fi

Si activas el punto de acceso Wi-Fi del Mac en Ajustes del Sistema, sus dispositivos usan el mismo puente y también se enrutan por la VPN. El Wi-Fi del Mac no puede ser a la vez el origen de Internet y un punto de acceso: usa **iPhone USB** (cable) o **Ethernet** como origen.

### ¿Por qué la app no puede cambiar el origen y las salidas?

macOS no permite que las apps inicien o reinicien el servicio de Compartir Internet (Protección de Integridad del Sistema), así que solo Ajustes del Sistema puede controlarlo. Share VPN muestra lo que configuras allí y solo gestiona el enrutamiento por VPN.

## Cómo funciona

Compartir Internet crea un puente (`bridge100`) y hace NAT de sus clientes por la interfaz física, forzándolos con una regla de pf (`rtable 11`). Por eso se saltan la VPN. Share VPN añade un pequeño anchor de pf (`com.apple/260.VPNShare`) que:

1. enruta el tráfico que llega al puente hacia la interfaz VPN (`pass in quick … route-to <vpn>`, que anula la regla propia de Compartir Internet),
2. le hace NAT en la interfaz VPN (`nat on <vpn> … -> (<vpn>)`),
3. ajusta el MSS de TCP al MTU de la VPN.

La app nunca edita tus ajustes de Compartir Internet; solo los lee para encontrar el puente correcto. La regla es **temporal**: desaparece al reiniciar o al reconectar la VPN. Abre la app y pulsa **Apply** otra vez.

El trabajo con privilegios está en [`share-vpn.sh`](../share-vpn.sh) (también se puede usar a mano: `sudo bash share-vpn.sh status`).

## Compatibilidad

| Tipo de VPN | Interfaz habitual | Estado |
|---|---|---|
| IKEv2 | `ipsec0` | Probado |
| L2TP | `ppp0` | Debería funcionar, sin probar |
| WireGuard | `utunN` | Debería funcionar, sin probar |
| OpenVPN | `utunN` | Debería funcionar, sin probar |
| V2Box, Star VPN y similares | `utunN` | Solo en modo VPN/TUN, no en modo proxy |

Probado en macOS 27 (Apple Silicon) con origen Wi-Fi y salida Ethernet USB. También se ha confirmado que funcionan los dispositivos del punto de acceso Wi-Fi del Mac. Se agradecen informes y pull requests.

## Limitaciones y notas

- **Regla temporal:** vuelve a aplicarla tras reiniciar o reconectar la VPN.
- **Si la VPN se cae, los dispositivos compartidos deberían quedarse sin Internet.** Su tráfico solo se enruta hacia la interfaz VPN, por lo que no debería volver a tu conexión real, pero no se ha verificado en todas las situaciones. No dependas de ello como kill switch.
- **Apps solo proxy** (HTTP/SOCKS, sin interfaz virtual) no se pueden compartir de este modo.
- **Split tunnel:** la detección automática solo encuentra una VPN que lleve la ruta por defecto. Elige la interfaz manualmente en la lista.
- **El tipo de NAT de la PlayStation** probablemente será *Estricto* (Tipo 3) por las varias capas de NAT. Si va lenta, pon el MTU de la consola en 1280.
- **Compartir Internet se configura en Ajustes del Sistema:** en el macOS actual la app no puede cambiar su origen ni sus salidas, y su archivo de configuración no es una API pública. La app solo lo lee.

## Desinstalar

1. Abre la app y pulsa **Remove VPN routing**.
2. Borra `/Applications/Share VPN.app`.
3. Limpieza opcional (la regla desaparece igualmente al reiniciar; versiones anteriores también guardaban una copia de los ajustes):

   ```bash
   sudo pfctl -a "com.apple/260.VPNShare" -F all
   sudo rm -rf "/Library/Application Support/ShareVPN"
   ```

## Seguridad

La app te pide la contraseña de administrador y ejecuta `share-vpn.sh` como root mediante el diálogo de autorización estándar de macOS. El script está dentro del paquete de la app: instálala como administrador y no la guardes en una carpeta donde otros programas puedan escribir. Lee el script antes de ejecutarlo; es corto.

## Aviso legal y privacidad

- **Sin recopilación de datos:** la app no tiene código de red ni analítica. Solo cambia y lee los ajustes de red de tu Mac.
- **Tu responsabilidad:** usar una VPN y compartir una conexión con otros dispositivos puede estar restringido por la ley, por las condiciones de tu proveedor de VPN o por las normas de tu red en algunos países y redes. Este proyecto no ofrece un servicio de VPN; solo comparte una conexión VPN que ya tienes. Eres responsable de cumplir las normas que te apliquen.
- **Marcas comerciales:** PlayStation es una marca de Sony Interactive Entertainment Inc.; macOS, Mac, iPhone y Apple son marcas de Apple Inc.; WireGuard es una marca registrada de Jason A. Donenfeld; OpenVPN es una marca registrada de OpenVPN Inc. Se usan solo para describir la compatibilidad. Este proyecto es independiente y no está afiliado ni respaldado por ellas.

## Licencia

[MIT](../LICENSE). Sin garantía: modifica ajustes de red del sistema, úsala bajo tu propia responsabilidad.
