[English](../README.md) | [فارسی](README.fa.md) | [中文](README.zh-CN.md) | **Español** | [हिन्दी](README.hi.md) | [العربية](README.ar.md) | [Français](README.fr.md) | [Português](README.pt-BR.md) | [Русский](README.ru.md) | [日本語](README.ja.md) | [Deutsch](README.de.md) | [Türkçe](README.tr.md)

<p align="center"><img src="../assets/icon.png" width="128" alt="Share VPN icon"></p>

# Share VPN para macOS

Comparte la **VPN** de tu Mac con una **PlayStation**, otros equipos conectados por cable de red (LAN) o con el punto de acceso Wi-Fi del propio Mac, desde una pequeña app.

La función Compartir Internet de macOS normalmente entrega al resto de dispositivos la conexión *física* del Mac, así que se saltan la VPN. Share VPN enruta esos dispositivos hacia la interfaz VPN del Mac y además puede configurar el propio Compartir Internet (origen y salidas), para que no tengas que buscar en Ajustes del Sistema.

- Interfaz en inglés y persa (con diseño de derecha a izquierda)
- Elige la **conexión física** (Wi-Fi, iPhone USB, Ethernet)
- Envía el tráfico compartido por la **VPN** (detectada automáticamente o una interfaz concreta) o **directamente**
- Elige las **salidas**: adaptadores Ethernet/USB LAN y el punto de acceso Wi-Fi del Mac
- **Apagar** y **Restaurar ajustes originales** con un clic (se guarda una copia de tus ajustes de Compartir Internet)
- Funciona con cualquier VPN que cree una interfaz virtual: IKEv2, L2TP, WireGuard, OpenVPN (consulta la tabla de compatibilidad más abajo)

## Instalación

1. Descarga `Share-VPN-<version>.zip` desde la [última versión](https://github.com/plaipa/mac-vpn-share/releases/latest) y descomprímelo.
2. Arrastra **Share VPN.app** a `/Applications`.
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
2. Abre **Share VPN**.
3. Elige la **Physical connection** (conexión física), por ejemplo Wi-Fi o iPhone USB.
4. Pon **Send shared traffic through** en *VPN (auto-detect)*, una interfaz VPN concreta o *Direct*.
5. Marca las **salidas**: el adaptador donde está conectada tu PlayStation o tu LAN, y/o el **Mac Wi-Fi hotspot**.
6. Pulsa **Apply** e introduce la contraseña de tu Mac. Compartir Internet se reinicia y se interrumpe unos segundos.
7. En la PlayStation: conecta el cable y pon la red en **automático (DHCP)**.

### Punto de acceso Wi-Fi

El Wi-Fi del Mac no puede ser a la vez el origen de Internet y un punto de acceso. Para usar el punto de acceso, pon la conexión física en **iPhone USB** (cable) o **Ethernet**. Configura el nombre y la contraseña del punto de acceso una sola vez en *System Settings → General → Sharing → Internet Sharing*; la app los conserva y solo lo enciende o apaga.

## Cómo funciona

Compartir Internet crea un puente (`bridge100`) y hace NAT de sus clientes por la interfaz física, forzándolos con una regla de pf (`rtable 11`). Por eso se saltan la VPN. Share VPN añade un pequeño anchor de pf (`com.apple/260.VPNShare`) que:

1. enruta el tráfico que llega al puente hacia la interfaz VPN (`pass in quick … route-to <vpn>`, que anula la regla propia de Compartir Internet),
2. le hace NAT en la interfaz VPN (`nat on <vpn> … -> (<vpn>)`),
3. ajusta el MSS de TCP al MTU de la VPN.

Las opciones de Compartir Internet se escriben con `PlistBuddy` en `/Library/Preferences/SystemConfiguration/com.apple.nat.plist` y después se reinicia el servicio. La primera vez, tu archivo original se guarda en `/Library/Application Support/ShareVPN/`.

La regla de pf es **temporal**: desaparece al reiniciar o al reconectar la VPN. Abre la app y pulsa **Apply** otra vez.

El trabajo con privilegios está en [`share-vpn.sh`](../share-vpn.sh) (también se puede usar a mano: `sudo bash share-vpn.sh status`).

## Compatibilidad

| Tipo de VPN | Interfaz habitual | Estado |
|---|---|---|
| IKEv2 | `ipsec0` | Probado |
| L2TP | `ppp0` | Debería funcionar, sin probar |
| WireGuard | `utunN` | Debería funcionar, sin probar |
| OpenVPN | `utunN` | Debería funcionar, sin probar |
| V2Box, Star VPN y similares | `utunN` | Solo en modo VPN/TUN, no en modo proxy |

Probado en macOS 27 (Apple Silicon) con origen Wi-Fi y salida Ethernet USB. La salida de punto de acceso Wi-Fi y los botones Apagar/Restaurar están implementados pero menos probados. Se agradecen informes y pull requests.

## Limitaciones y notas

- **Regla temporal:** vuelve a aplicarla tras reiniciar o reconectar la VPN.
- **Si la VPN se cae, los dispositivos compartidos se quedan sin Internet.** Su tráfico solo se enruta hacia la VPN, así que tu IP real no queda expuesta.
- **Apps solo proxy** (HTTP/SOCKS, sin interfaz virtual) no se pueden compartir de este modo.
- **Split tunnel:** la detección automática solo encuentra una VPN que lleve la ruta por defecto. Elige la interfaz manualmente en la lista.
- **El tipo de NAT de la PlayStation** probablemente será *Estricto* (Tipo 3) por las varias capas de NAT. Si va lenta, pon el MTU de la consola en 1280.
- **Ajustes no documentados:** el archivo de configuración de Compartir Internet no es una API pública y futuras versiones de macOS podrían cambiarlo. Usa **Restore original settings** si algo parece raro.

## Desinstalar

1. Abre la app y pulsa **Restore original settings**.
2. Borra `/Applications/Share VPN.app`.
3. Limpieza opcional:

   ```bash
   sudo pfctl -a "com.apple/260.VPNShare" -F all
   sudo rm -rf "/Library/Application Support/ShareVPN"
   ```

## Seguridad

La app te pide la contraseña de administrador y ejecuta `share-vpn.sh` como root mediante el diálogo de autorización estándar de macOS. El script está dentro del paquete de la app: instálala como administrador y no la guardes en una carpeta donde otros programas puedan escribir. Lee el script antes de ejecutarlo; es corto.

## Licencia

[MIT](../LICENSE). Sin garantía: modifica ajustes de red del sistema, úsala bajo tu propia responsabilidad.
