<div align="center">

<img src="docs/banner.png" alt="Inicio ATV" width="320">

# Inicio ATV

**Tu Fire TV con estilo Apple TV, sin anuncios y más rápida.**
Un launcher propio de unos 50 KB y unos scripts que limpian Fire OS por ADB, sin root.
Todo se puede deshacer con un comando.

[![Licencia MIT](https://img.shields.io/badge/licencia-MIT-34d399?style=flat-square)](LICENSE)
[![Fire OS 8](https://img.shields.io/badge/Fire%20OS-8-ff9900?style=flat-square)](#-dispositivos-compatibles)
[![Sin root](https://img.shields.io/badge/root-no%20necesario-34d399?style=flat-square)](#-cómo-funciona)
[![Java](https://img.shields.io/badge/Java-framework%20puro-1f2937?style=flat-square)](launcher/src/com/josue/atvhome)
[![APK](https://img.shields.io/badge/APK-53%20KB-1f2937?style=flat-square)](#-el-launcher)
[![Estrellas](https://img.shields.io/github/stars/Josuerti/firetv-inicio-atv?style=flat-square&color=34d399)](https://github.com/Josuerti/firetv-inicio-atv/stargazers)

<img src="docs/inicio.png" alt="Pantalla de inicio" width="760">

</div>

---

## ✨ Cómo funciona

| Paso | Qué pasa | Herramienta |
|:---:|---|---|
| **1** | Te conectas a la Fire TV por Wi-Fi con ADB, la herramienta oficial de Android | `adb` |
| **2** | Se guarda un respaldo de la TV y se desactivan la telemetría, la publicidad y las apps de Amazon que sobran | `tools/optimizar.ps1` |
| **3** | Se instala **Inicio ATV** y un servicio hace que el botón Inicio del mando lo abra siempre | `tools/build.ps1` + `adb install` |

> **En resumen:** la pantalla de Amazon desaparece, los menús van el doble de rápido y no se borra nada.

---

## 🚀 Inicio rápido

| Necesitas | Para qué |
|---|---|
| Fire TV Stick 4K (2.ª gen.) u otra Fire TV con Fire OS 8 | El dispositivo |
| PC con Windows 10 u 11 | Ejecutar los scripts |
| PC y TV en la misma red Wi-Fi | Conectarse por ADB |

| # | En la TV | En el PC |
|:---:|---|---|
| 1 | *Configuración → Mi Fire TV → Acerca de* → pulsa **7 veces** el nombre del dispositivo | |
| 2 | *Opciones para desarrolladores* → activa **Depuración ADB** | `winget install Google.PlatformTools` |
| 3 | Apunta la IP: *Acerca de → Red* | `tools\optimizar.ps1 -Ip 192.168.x.x` |
| 4 | Acepta **"Permitir siempre"** cuando salga el aviso | `tools\setup-sdk.ps1` y luego `tools\build.ps1` |
| 5 | | Instala y activa el launcher (ver abajo) |
| 6 | **Desactiva la Depuración ADB** al terminar | |

```powershell
adb connect 192.168.x.x:5555
adb install -r InicioATV.apk
# En la TV, activa Inicio ATV desde Ajustes -> Accesibilidad.
adb shell pm grant com.josue.atvhome android.permission.ACCESS_FINE_LOCATION   # opcional: muestra el nombre del Wi-Fi
adb shell pm grant com.josue.atvhome android.permission.WRITE_SECURE_SETTINGS   # opcional: reactiva solo el botón Inicio si Fire OS lo apaga
```

<details>
<summary><b>🪟 Notas para Windows</b></summary>

- Ejecuta los scripts con `powershell -ExecutionPolicy Bypass -File tools\<script>.ps1`.
- `winget` instala ADB en `%LOCALAPPDATA%\Microsoft\WinGet\Packages\Google.PlatformTools_...`. Los scripts lo buscan ahí solos, aunque no esté en el `PATH`.
- `setup-sdk.ps1` instala Microsoft OpenJDK 17 y el Android SDK mínimo (plataforma 30 y build-tools 34), unos 2 GB. Solo hace falta para compilar.
- La primera vez, `build.ps1` crea una llave de firma y solicita la contraseña de forma oculta. Para automatizar la compilación, suministra `INICIO_ATV_SIGNING_PASSWORD` como secreto de entorno. Puedes elegir una ubicación fuera del proyecto con `-KeystorePath`. Conserva la llave original para actualizar el APK.
- Si ya usabas el antiguo `keystore/password.txt`, la compilación aún lo admite con la llave predeterminada. Guarda esa contraseña en un gestor y elimina la copia en texto plano cuando compruebes que puedes volver a firmar.

</details>

---

## 🎁 Qué consigues

| | Antes (Fire OS de serie) | Después |
|---|---|---|
| Pantalla de inicio | Anuncios, vídeos que se reproducen solos, banners patrocinados | Reloj, tus apps y un fondo que toma el color de cada app |
| Animaciones | 1x | **0.5x** |
| Apps de Amazon en segundo plano | Todas activas | **18 desactivadas** |
| Reconocimiento de lo que ves (ACR) | Activado | Desactivado |
| Anuncios personalizados y datos de uso | Activados | Desactivados |
| RAM del launcher | — | ~60 MB, y libera las imágenes cuando abres otra app |

<table>
<tr>
<td width="50%"><img src="docs/inicio.png" alt="Inicio"><br><i>Inicio: saludo, próximos partidos con escudos, clima por horas de Milagro y dock.</i></td>
<td width="50%"><img src="docs/apps.png" alt="Apps"><br><i>Bajando desde el dock: todas tus apps. La que tiene el foco crece y muestra su nombre.</i></td>
</tr>
<tr>
<td width="50%"><img src="docs/oscuro.png" alt="Tema oscuro"><br><i>Tema oscuro, en Ajustes. El fondo se tiñe del color de la app con foco.</i></td>
<td width="50%" valign="middle">

**Mando**

| Botón | Acción |
|---|---|
| OK | Abrir |
| Menú ☰ / mantener OK | Opciones de la app |
| ↓ desde el dock | Todas las apps |
| ↑ hasta arriba | Pestañas Inicio / Ajustes |
| Atrás | Volver al dock |
| Inicio | Siempre aquí |

</td>
</tr>
</table>

---

## 📺 Dispositivos compatibles

| Dispositivo | Fire OS | Estado |
|---|---|---|
| Fire TV Stick 4K (2.ª gen., AFTKM) | 8.1.8.5 | ✅ Probado |
| Otras Fire TV con Fire OS 8 | 8.x | 🟡 Debería funcionar (no probado) |
| Fire TV con Fire OS 6 o 7 | 6.x / 7.x | 🟡 Debería funcionar, aunque algunas apps de la lista no existen |
| Fire OS 5 | 5.x | ❌ No compatible (el APK pide Android 7.1 o superior) |
| Android TV / Google TV | — | ⚠️ El launcher sirve, pero la lista de limpieza es solo para Amazon |

---

## 🧹 Qué desactiva `optimizar.ps1`

Los paquetes presentes se desactivan para el usuario principal. Los que ya estaban desactivados conservan su estado. `restaurar.ps1 -Todo` recupera los ajustes y estados que se guardaron antes de optimizar.

<details>
<summary><b>Ver las 18 apps</b></summary>

| Paquete | Qué es |
|---|---|
| `com.amazon.tv.acr` | Reconocimiento automático de contenido (analiza lo que ves) |
| `com.amazon.device.telemetry.emitter` | Envío de telemetría |
| `com.amazon.dp.logger`, `com.amazon.perfcollection`, `com.amazon.wirelessmetrics.service`, `com.amazon.neo.minerva.logcat` | Registros y métricas |
| `com.amazon.shoptv.client`, `com.amazon.shoptv.firetv.client` | Amazon Shop |
| `com.amazon.minitv.android.app` | MiniTV |
| `com.amazon.sneakpeek` | Vídeos de prueba que se reproducen solos |
| `com.amazon.gamehub` | Game Hub |
| `com.amazon.bueller.photos`, `com.amazon.bueller.music` | Amazon Photos y Music |
| `com.amazon.ods.kindleconnect` | Kindle |
| `com.amazon.tv.earlyaccess` | Programa de acceso anticipado |
| `com.amazon.smarthomemapviewapp` | Mapa de la casa inteligente |
| `com.amazon.storm.lightning.tutorial`, `com.amazon.tmm.tutorial` | Tutoriales |

</details>

<details>
<summary><b>Ajustes que cambia</b></summary>

| Ajuste | Valor |
|---|---|
| `window_animation_scale`, `transition_animation_scale`, `animator_duration_scale` | `0.5` |
| `com.amazon.tv.settings.featured_item_video_enabled` / `_volume` | `0` |
| `advertisingIdApp:interestBasedAds:value` | `0` |
| `settingsApp:appUsageData:value`, `settingsApp:deviceUsageData:value` | `0` |
| `usage_metrics_marketing_enabled` | `0` |

</details>

<details>
<summary><b>Qué NO toca, a propósito</b></summary>

- **Actualizaciones de Fire OS:** siguen funcionando.
- **Launcher de Amazon** (`com.amazon.tv.launcher`): está protegido y quitarlo puede dejar la TV sin pantalla de inicio.
- **Prime Video y Live TV:** gastan RAM, pero desactivarlos rompe partes del sistema.
- **Paquetes protegidos** (`crashmanager`, `logmanager`): Fire OS no deja desactivarlos.

</details>

---

## 🏠 El launcher

| Función | Detalle |
|---|---|
| Pestañas | **Inicio** y **Ajustes** arriba, como en tvOS. Al bajar a las apps, la barra se desvanece |
| Saludo y reloj | "Buenos días / tardes / noches", la fecha en español y la hora arriba a la derecha |
| ⚽ Partidos | Tarjeta con hasta 8 partidos de **Emelec**, **Real Madrid** y la **Champions League**, con **escudos**: **en vivo** (marcador y minuto), **resultados finales** de las últimas 30 h y **próximos** (hora y fecha). Se desplaza a los lados. OK abre el partido en ESPN. Datos de la API pública de ESPN leídos en streaming; los días sin partidos pesan ~2 KB y los escudos ~9 KB |
| 🌤️ Clima | Tarjeta con temperatura, estado, máxima/mínima y las próximas 4 horas de la ciudad de tu zona horaria, con [Open-Meteo](https://open-meteo.com) (sin cuenta ni ubicación). Se actualiza cada 30 minutos |
| Dock | Hasta 6 apps. Por defecto: Netflix, Disney+, YouTube, Crunchyroll, Stremio y Paramount+ |
| Apps | Debajo del dock: el resto de apps en orden alfabético, en cuadrícula de 6 |
| Ajustes | Wi-Fi (con el nombre de la red), Ajustes de Fire TV, inicio de Amazon, **tema claro u oscuro** y apps ocultas |
| Fondo con color | Al enfocar una app, **todo el fondo se tiñe suavemente** de su color (rojo apagado con Netflix, melocotón con Crunchyroll…), con transición suave |
| Limpieza | Oculta las herramientas internas de Fire OS que salen con icono genérico |
| Se repara solo | Si Fire OS apaga el servicio del botón Inicio, Inicio ATV lo vuelve a encender al abrirse (con el permiso `WRITE_SECURE_SETTINGS`) |
| Ligero | Sin Gradle ni AndroidX: cinco clases Java, unos 53 KB |

<details>
<summary><b>¿Cómo sustituye a la pantalla de Amazon si Fire OS no lo permite?</b></summary>

Fire OS 8 no deja cambiar la pantalla de inicio por defecto. `HomeService` es un **servicio de accesibilidad** que solo escucha los cambios de ventana. Cuando aparece `com.amazon.tv.launcher/.ui.HomeActivity_vNext` (al pulsar Inicio, al arrancar o después de elegir perfil), abre Inicio ATV encima.

- Solo mira el nombre de la app que está en primer plano. No lee ni guarda nada más.
- El botón *Inicio Amazon* desactiva la redirección hasta que abras otra app, para que puedas usar perfiles, Live TV, etc.
- Al pulsar Inicio puede verse **medio segundo** la pantalla de Amazon. Es normal.

</details>

<details>
<summary><b>🔨 Compilar desde el código</b></summary>

`tools/build.ps1` no usa Gradle. Hace la cadena a mano:

```
aapt2 compile/link  →  javac --release 8  →  d8 --min-api 25  →  zipalign  →  apksigner (v2 + v3)
```

Fire OS 8 rechaza los APK firmados solo con v1. `apksigner` firma con v2 y v3 por defecto.

</details>

<details>
<summary><b>🎨 Personalizar</b></summary>

| Qué | Dónde |
|---|---|
| Apps del dock por defecto | `DEFAULT_DOCK` en `HomeActivity.java` (en la TV, con el botón Menú ☰) |
| Apps que siempre se ocultan | `EXCLUDE` en `AppEntry.java` |
| Tamaño de los recuadros y columnas | `tileW`, `tileH`, `COLS` en `HomeActivity.java` |
| Icono y banner | `tools/make-art.ps1` |
| Textos | `launcher/res/values/strings.xml` |

</details>

---

## ↩️ Restaurar

```powershell
powershell -ExecutionPolicy Bypass -File tools\restaurar.ps1 -Ip 192.168.x.x
powershell -ExecutionPolicy Bypass -File tools\restaurar.ps1 -Ip 192.168.x.x -Todo
```

El primer comando retira Inicio ATV y conserva los demás servicios de accesibilidad. El segundo recupera también los valores anteriores de animación, privacidad y reproducción automática, junto con los estados de los paquetes.

`optimizar.ps1` guarda los valores originales que va a modificar en `backup/optimizacion-<id>.json`. Si lo ejecutas otra vez sobre la misma TV, reutiliza ese respaldo. `-Todo` lo archiva después de una restauración exitosa. Si falla un paso, el respaldo queda disponible para reintentar.

Para un respaldo anterior creado en `backup/<fecha>/`, agrega `-RespaldoAnterior "backup\<fecha>"` al segundo comando. Selecciona un respaldo que sepas que pertenece a esa TV. El formato anterior recupera el estado habilitado o deshabilitado de cada paquete, sin distinguir el estado predeterminado del habilitado explícitamente.

---

## 🛠️ Solución de problemas

- 🔌 **`unauthorized` al conectar:** acepta el aviso en la TV. Si no sale, pulsa Inicio para despertarla y vuelve a ejecutar `adb connect`.
- 🏠 **Vuelve a salir la pantalla de Amazon:** una actualización ha apagado el servicio. Ve a *Ajustes → Accesibilidad → Inicio ATV → Activar*. Fire OS también lo apaga si fuerzas el cierre de Inicio ATV (`am force-stop`): al actualizar, usa solo `adb install -r`.
- 🌤️ **No sale el clima:** necesita internet. Si no hay red, se reintenta cada minuto.
- 📶 **El botón dice "Wi-Fi" sin el nombre de la red:** falta el permiso de ubicación. Ejecuta el `pm grant` del inicio rápido.
- 🖤 **`adb screencap` sale negro:** la TV está en reposo. Ejecuta `adb shell input keyevent KEYCODE_WAKEUP`.
- 🔁 **Después de actualizar Fire OS vuelve alguna app de Amazon:** vuelve a ejecutar `optimizar.ps1`. Se puede repetir sin problema.
- ❌ **`INSTALL_FAILED_UPDATE_INCOMPATIBLE`:** compilaste con otra llave. Usa la `keystore/` original o desinstala la app antes.
- ⌨️ **`javac: invalid flag`:** usa el `build.ps1` del repo. PowerShell parte algunos argumentos de `javac` si no van entre comillas.

---

## ❓ Preguntas frecuentes

<details><summary><b>¿Necesito root?</b></summary>

No. Todo se hace con ADB y con los permisos que Fire OS da a la depuración.
</details>

<details><summary><b>¿Pierdo la garantía o las actualizaciones?</b></summary>

No se modifica el sistema ni se desbloquea nada. Las actualizaciones de Fire OS siguen llegando.
</details>

<details><summary><b>¿Es un launcher de verdad o una app?</b></summary>

Técnicamente es una app que se pone encima de la pantalla de Amazon cada vez que esta aparece. Fire OS no permite otra cosa sin root. En la práctica, el botón Inicio siempre te lleva a Inicio ATV.
</details>

<details><summary><b>¿Gasta más memoria tener dos launchers?</b></summary>

El de Amazon sigue cargado, como siempre. Inicio ATV usa unos 60 MB y suelta las imágenes cuando abres otra app. A cambio, te ahorras los vídeos y anuncios de la pantalla de Amazon.
</details>

<details><summary><b>¿Y la depuración ADB? ¿Es seguro dejarla activada?</b></summary>

No. Mientras está activada, cualquiera en tu red puede intentar conectarse (aunque tendrías que aceptarlo en la TV). **Desactívala al terminar.**
</details>

<details><summary><b>¿Por qué no hay "Seguir viendo" como en Apple TV?</b></summary>

Lo probamos. La lista del sistema (`content://android.media.tv/watch_next_program`) existe en Fire OS 8, pero **está vacía**: Netflix, Disney+, YouTube y las demás apps de Fire TV no publican ahí lo que estás viendo. 
</details>

<details><summary><b>¿El clima es de mi ciudad?</b></summary>

Usa una ciudad según tu zona horaria: `America/Guayaquil` → **Milagro**, `America/Bogota` → Bogotá, etc. Para otra ciudad, edita `cityFor` en `Weather.java`.
</details>

<details><summary><b>¿Puedo usar la tienda de apps (Appstore)?</b></summary>

Sí. En Fire OS 8 la tienda se muestra **dentro** de la pantalla de Amazon, así que Inicio ATV la deja abierta mientras navegas por ella (sabe que estás en la tienda por su pestaña *Categorías*). En cuanto sales a la portada de Amazon (Atrás o Inicio), vuelves a Inicio ATV.
</details>

<details><summary><b>¿Se actualizan solos el clima y los partidos?</b></summary>

Sí, **mientras la pantalla de inicio está a la vista**: el clima cada 30 minutos y los partidos cada 10, o **cada minuto si hay uno en vivo** (marcador y minuto). Al volver de una app se actualiza al momento si toca. Mientras ves Netflix u otra app no se descarga nada.
</details>

<details><summary><b>¿Puedo cambiar las apps del dock?</b></summary>

Sí. Pulsa Menú ☰ sobre cualquier app: *Añadir al dock*, *Quitar del dock*, *Mover a la izquierda / derecha*.
</details>

---

## 🙏 Créditos

- Inspirado en [CleanYourTV](https://github.com/Gathin23/cleanyourtv) de Gathin23, que limpia Android TV y Google TV. Este proyecto lleva la idea a Fire TV, donde aquel no funciona.
- La idea del clima con Open-Meteo viene de [Luma TV](https://github.com/0xProbabillity/luma-tv) de 0xProbabillity (MIT).
- Hecho con [Claude Code](https://claude.com/claude-code).

## ⚖️ Aviso legal

- Proyecto independiente, sin relación con Amazon, Apple ni ninguna de las apps que aparecen. Fire TV, Fire OS, Apple TV, Netflix, Disney+, YouTube, Crunchyroll y Stremio son marcas de sus dueños.
- No incluye, enlaza ni facilita contenido protegido por derechos de autor.
- Lo usas bajo tu responsabilidad. Haz siempre el respaldo y ten a mano `restaurar.ps1`.

## 📄 Licencia

[MIT](LICENSE) © 2026 Josuerti

---
