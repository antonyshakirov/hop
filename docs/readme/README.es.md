<div align="center">

<img src="../../assets/icon/hop-icon-app.svg" width="96" alt="Icono de la app Hop – asterisco de cuatro líneas">

# Hop

**2.6.3**

- Portapapeles: una lista desplegada siempre se puede volver a contraer.
- Monitor: en Apple Silicon la temperatura del procesador viene de los sensores de los núcleos, igual que en la ventana de refrigeración, y los gráficos tienen su propia lectura.
- Monitor: la fila del disco puede mostrar el espacio libre en vez del usado.

**2.6.2**

- Asistente de primer inicio: «Omitir» lleva a una pantalla de resumen con todo lo activado, y el nuevo paso de atajos tiene un interruptor general, así que la tecla del panel se puede desactivar.
- Ajustes → Automatización conecta un agente de IA (Claude Code, Codex, Cursor, VS Code y otros programas): Hop muestra el comando o bloque de configuración listo, y el agente puede poner temporizadores, añadir tareas y activar el rastreador. Funciona con hopctl mcp, un servidor MCP.
- Rastreador: exporta tu historial en CSV o JSON.
- Los ajustes y el manual tienen búsqueda, y hay una paleta de comandos.
- Detalles: los nombres de la bandeja caben bajo sus iconos y el puente de agentes consume menos CPU.

**2.6.1**

- El modo tapa mantiene el Mac despierto aunque otra app vuelva a permitir el reposo.
- El monitor muestra cuántos núcleos de CPU están ocupados, por ejemplo 8/10.
- Temporizador: al terminar, añade 5 minutos desde la notificación. El registro muestra tu racha de días activos.
- Shift-clic abre una entrada del portapapeles, el estante admite archivos y carpetas, y un módulo oculto vuelve a su sitio. En las capturas de pantalla, la barra de ajustes del desenfoque siempre permanece en pantalla.

**2.6.0**

- Nuevo módulo teleprompter: muestra texto para leer sobre la pantalla mientras transmites o presentas.
- Errores corregidos de la tapa cerrada y la refrigeración.
- El desinstalador elimina apps de la App Store: pide la contraseña de administrador en lugar del acceso total al disco.
- Otros pequeños errores corregidos.

**2.5.10**

- El modo tapa sigue activo al volver a abrir la tapa, sin importar cuánto tiempo estuvo cerrada.

**2.5.9**

- El modo tapa sigue activo hasta que lo apagues, se acabe su tiempo o el Mac entre en reposo o se apague.
- El menú para quitar un torrent cabe en una línea. El aviso de refrigeración solo aparece al terminar un modo manual de ventiladores.

**2.5.8**

- Las órdenes de los agentes de IA siempre llegan a Hop, aunque haya una versión de prueba de Hop instalada al lado.

**2.5.7**

- Con la tapa cerrada y la pantalla apagada, Awake y el botón de la tapa ya no se apagan al cabo de un minuto y medio. Si una protección apaga el botón de la tapa, Awake sigue funcionando.

**2.5.6**

- Iniciar el mezclador de audio y detener Hop Mix ya no detiene Hop. El mezclador muestra el arranque desde el clic.

**2.5.5**

- Los controles responden al hacer clic: el botón de tapa cerrada, los modos de refrigeración, la VPN, el filtro de red, el bloqueo del teclado, el inicio al iniciar sesión y la parada del test de velocidad. Un cambio rechazado vuelve atrás con su motivo.
- Desinstalar apps, vaciar la papelera, instalar una actualización y colocar ventanas ya no detienen Hop.

**2.5.3**

- Plugins personales: importa tus archivos en los ajustes. Cada plugin empieza desactivado y pide acceso antes de ejecutarse.
- Los modos de refrigeración se aplican al elegirlos; el monitor muestra el modo confirmado. Los Mac sin ventiladores lo indican.
- El botón de la tapa y el temporizador Awake funcionan por separado.
- Pasa el cursor sobre una entrada del portapapeles para ver el texto o la imagen. Su atajo está desactivado por defecto.

[SDK](../plugins/sdk-v1.md) · [crear tu propio plugin](../plugins/authoring.md)

**Un pequeño compañero de barra de menús para macOS: temporizador,
seguimiento de tiempo, tareas pendientes, modo antisueño, monitor del
sistema, historial del portapapeles, conversor de archivos, gestor de
ventanas, un cliente de torrents ligero, capturas de pantalla, dibujo sobre la
pantalla, reconocimiento de texto y más. Activas los que necesitas y los
repartes en hasta cuatro pestañas del icono. Un clic – y todo lo que
necesitas está ahí.**

[![Latest release](https://img.shields.io/github/v/release/antonyshakirov/hop)](https://github.com/antonyshakirov/hop/releases/latest)
[![Downloads](https://img.shields.io/endpoint?url=https%3A%2F%2Fhop.tools%2Fapi%2Fhop%2Fdownloads&color=ffd60a)](https://hop.tools/api/hop/downloads)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](../../LICENSE)
![Platform](https://img.shields.io/badge/macOS-14%2B-black)
[![Stars](https://img.shields.io/github/stars/antonyshakirov/hop?style=social)](https://github.com/antonyshakirov/hop/stargazers)

[Local verification](../local-verification/README.md)

<a href="https://trendshift.io/repositories/213776"><img src="https://trendshift.io/api/badge/trendshift/repositories/213776/daily?language=Swift" alt="Trendshift: Swift repository of the day" width="250" height="55"></a>

⭐ Hop necesita 225 estrellas para entrar en el catálogo oficial de Homebrew, y cada estrella lo acerca un poco más.

📣 Sigue a Hop en [Instagram](https://www.instagram.com/hop.tools/) y [X](https://x.com/hoptools).

[![Support the project](https://img.shields.io/badge/support%20the%20project-555?logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjAgMCAyNCAyNCIgZmlsbD0iI0ZGNDUzQSI%2BPHBhdGggZD0iTTEyIDIxLjM1bC0xLjQ1LTEuMzJDNS40IDE1LjM2IDIgMTIuMjggMiA4LjUgMiA1LjQyIDQuNDIgMyA3LjUgM2MxLjc0IDAgMy40MS44MSA0LjUgMi4wOUMxMy4wOSAzLjgxIDE0Ljc2IDMgMTYuNSAzIDE5LjU4IDMgMjIgNS40MiAyMiA4LjVjMCAzLjc4LTMuNCA2Ljg2LTguNTUgMTEuNTRMMTIgMjEuMzV6Ii8%2BPC9zdmc%2B)](https://web.tribute.tg/d/Nvk)

[Bahasa Indonesia](README.id.md) · [Deutsch](README.de.md) · [English](../../README.md) · **Español** · [Français](README.fr.md) · [Italiano](README.it.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Português](README.pt.md) · [Türkçe](README.tr.md) · [Tiếng Việt](README.vi.md) · [Русский](README.ru.md) · [Српски](README.sr.md) · [עברית](README.he.md) · [العربية](README.ar.md) · [فارسی](README.fa.md) · [اردو](README.ur.md) · [हिन्दी](README.hi.md) · [ไทย](README.th.md) · [한국어](README.ko.md) · [中文](README.zh.md) · [日本語](README.ja.md)

<img src="https://hop.tools/screens/es/overview.webp" width="360" alt="Panel de Hop – temporizador en la barra de menús con pantalla de matriz de puntos, preajustes y ciclos de trabajo y descanso">

</div>

Hop vive en la barra de menús de tu Mac y sustituye a un puñado de pequeñas
utilidades: un temporizador estilo Pomodoro, un seguimiento de tiempo con
lista de tareas, un bloqueador de reposo al estilo de caffeinate, un monitor
del sistema, un gestor del portapapeles, un conversor de archivos por
arrastrar y soltar, un organizador de ventanas, un cortafuegos de aplicaciones y un cliente de torrents ligero – una sola app nativa y ligera, con los módulos que usas repartidos en
hasta cuatro pestañas del icono.


## Descarga

- **[Hop.dmg](https://github.com/antonyshakirov/hop/releases/latest/download/Hop.dmg)** – ábrelo y arrastra `Hop.app` a Aplicaciones (recomendado)
- Homebrew: `brew install --cask antonyshakirov/tap/hop`
- `Hop-x.y.z.zip` – la misma app como archivo comprimido (lo usa el actualizador integrado); consulta la [última versión](https://github.com/antonyshakirov/hop/releases/latest)
- Espejo rápido: [hop-dl.b-cdn.net/products/hop/Hop.dmg](https://hop-dl.b-cdn.net/products/hop/Hop.dmg)

Hop está firmada con un Apple Developer ID y notarizada por Apple, así que
macOS la abre como cualquier otra app. El código fuente es público y las
actualizaciones integradas se verifican con Ed25519. Requiere macOS 14 o
posterior.

### 2.4.6

### 2.4.5

- barra de menús: elige espacio en disco, memoria, batería y otros datos
- ajustes: los módulos se agrupan por función
- panel: altura ajustada a cada pestaña

### 2.4.4

- Registro de tiempo: se ha corregido la edición de duraciones guardadas con el teclado.
- Los campos de tiempo solo aceptan dígitos y dos puntos. El texto y la indicación están alineados igual.

### 2.4.3

- Torrents: los archivos no seleccionados ya no se crean ni se modifican.
- Registro de tiempo: cambiar la duración conserva la hora exacta de inicio.

### 2.4.1

- Otro clic en el icono de la barra de menús oculta el panel.
- Los campos numéricos conservan los cambios al pasar a otro ajuste.
- Con una sola pestaña se oculta la fila de ajustes y salida. Ambas acciones siguen en el menú del icono al hacer clic derecho.

### 2.3.2

- Monitor del sistema: la memoria y la carga gráfica encienden el aviso de problemas en la barra, y la carga gráfica tiene sus propios umbrales.
- Despierto: la sesión y el modo con la tapa cerrada vuelven después de una actualización.

### 2.3.1

- Con dos pantallas, el panel se queda junto a la barra de menús cuando su contenido es más alto que la pantalla.

### 2.3.0

- Hop encuentra y elimina los restos de apps que no se borraron del todo.
- macOS 27: mejor compatibilidad.
- Portapapeles: con clic derecho se puede guardar una entrada como archivo.
- Torrents: se puede quitar un solo archivo de un torrent, y el clic derecho en una fila abre un menú.
- Bloqueo de tráfico: un interruptor del filtro en su ventana.
- Otras correcciones de errores y mejoras.

### 2.2.1

- El módulo «bloqueo de tráfico» ya no muestra un aviso cuando el filtro se reinicia.

### 2.2.0

- Nuevo módulo «bloqueo de tráfico»: mira qué programas salen a internet y adónde, y bloquea con un clic un programa entero o solo una de sus direcciones.
- Hop está adaptado a macOS 27.
- Reconocimiento de texto: la primera lectura tras una actualización es inmediata, y un ajuste decide si se abre la ventana.
- El test de velocidad se puede detener antes.

### 2.1.8

- corrección de errores

## Funciones

### Espacios

El icono admite hasta cuatro pestañas, y arrastras cada módulo a la pestaña
que quieras: el temporizador en una, el monitor en otra, lo que abres rara
vez a un lado. El botón de encendido junto a un módulo lo
desactiva: conserva su sitio y deja de funcionar – sin atajo, sin marca y sin
nada recogido en segundo plano.

### Temporizador y ciclos

Una cuenta atrás de matriz de puntos que ajustas con un solo gesto: arrastra
los dígitos, teclea la hora como en un microondas o elige un preajuste.
Ciclos de trabajo y descanso (25/5 Pomodoro, 52/17, 90/15 – o los tuyos),
un cronómetro, un almacén que conserva un temporizador en marcha mientras
pruebas otro, y una alerta de final que además puede pausar tus medios. Al
terminar la cuenta atrás suena una sola vez y los dígitos parpadean hasta que
lo reinicias.

<div align="center">
<img src="https://hop.tools/screens/es/timer.webp" width="420" alt="Hop – Temporizador y ciclos">
</div>

→ [Pomodoro timer for Mac](https://hop.tools/features/pomodoro-timer/)

### Seguimiento de tiempo y tareas

Las tareas se agrupan en proyectos, cada uno con su propia suma, y un
interruptor sobre la lista muestra hoy, la semana o todo. Una tarea en marcha
cuenta el tramo en curso, desde cero; el ✓ que tiene al lado lo cierra y la
fila vuelve a la suma del periodo. Abre una tarea y ahí están todos sus
tramos: cambiar la duración o el momento, añadir una sesión que nadie
cronometró o borrar una; las correcciones a mano están en la misma lista, así
que las líneas suman el total de arriba. Si una corre demasiado, a las ocho
horas un aviso te lo recuerda. Al lado hay una lista de pendientes aparte,
donde lo terminado baja al fondo.

Varias tareas pueden correr a la vez, y la barra de menús muestra el reloj que
se inició en último lugar.

Haz clic en una tarea y la fila se abre: el texto completo en la primera línea,
una descripción debajo y una estrella para los favoritos. Un pendiente puede
llevar un recordatorio – día, hora y los días de la semana que quieras – y Hop
avisa: un aviso con «posponer» y «hecho», un sonido, una marca en la barra de
menús; cada uno se activa por separado.

**Tu propio agente de IA también puede añadir tareas.** La lista es un archivo
JSON normal y Hop recoge los cambios mientras funciona, así que un agente – o un
script, o tú en un editor de texto – puede añadir una tarea y verla aparecer. Hop
también ejecuta órdenes desde un archivo y entiende enlaces `hop://`: ese mismo
agente, o un atajo construido sobre uno de esos enlaces, puede iniciar un
temporizador, añadir una tarea con recordatorio o consultar qué está en marcha.
Ver [docs/automation.md](../automation.md).

<div align="center">
<img src="https://hop.tools/screens/es/tracker.webp" width="420" alt="Hop – Seguimiento de tiempo y tareas">
</div>

→ [Time tracker for Mac](https://hop.tools/features/time-tracker/)

### Sin reposo

Mantiene el Mac despierto de 15 minutos a ∞. «la pantalla sigue encendida» mantiene también la pantalla iluminada.

El botón de tapa activa o desactiva el modo con tapa cerrada independientemente de Awake. no selecciona ∞ ni cambia el temporizador. ámbar significa activo.

Con la tapa cerrada, el modo termina al vencer el tiempo de reposo del sistema si ninguna app mantiene el Mac despierto. macOS decide cuándo dormir; el modo de ventiladores se conserva.

El modo funciona con un servicio en segundo plano que se autoriza una vez en Ajustes del Sistema. el servicio restablece por sí solo el reposo y el control de ventiladores: con un 10% de batería sin corriente, ante una alerta de calor de macOS, justo después de que Hop se cierre o falle, y tras 90 segundos si Hop deja de responder.

Las actualizaciones esperan a que ambos controles estén desactivados. usa el Mac sobre una superficie firme y ventilada.

<div align="center">
<img src="https://hop.tools/screens/es/awake.webp" width="420" alt="Hop – Sin reposo">
</div>

→ [Keep your Mac awake](https://hop.tools/features/keep-mac-awake/)

### Monitor del sistema

Carga y temperatura de CPU y GPU, memoria y swap, red, disco, salud de la
batería y consumo de energía – valores en vivo con gráficos sparkline,
umbrales de color que defines tú mismo, °C/°F y una línea de tiempo de
actividad. Las lecturas vienen directamente de macOS y solo se actualizan
mientras la pestaña está abierta. La fila de memoria también avisa cuando
mucha memoria ha ido al disco, y no solo cuando macOS informa de que va justo.

<div align="center">
<img src="https://hop.tools/screens/es/system.webp" width="420" alt="Hop – Monitor del sistema">
</div>

→ [System monitor for Mac](https://hop.tools/features/system-monitor/)

refrigeración: automático / máximo / velocidad fija / por temperatura. El control manual está disponible en los Mac compatibles con ventiladores.

Un servicio autorizado por el administrador controla los ventiladores y protege las sesiones con la tapa cerrada.

las actualizaciones esperan a que ambos controles estén desactivados. usa el Mac sobre una superficie firme y ventilada.

### Historial del portapapeles

Las últimas 100 cosas que copiaste (hasta 300) – texto, imágenes y archivos –
con un clic para volver a copiarlas o pegarlas directamente en la app
anterior. Los archivos copiados se guardan por su nombre (varios a la vez
aparecen como «nombre +N»), y al pegar vuelve el archivo en sí. Las
contraseñas y otras entradas ocultas nunca se guardan.

El atajo para abrir el historial está desactivado por defecto. Asígnalo en ajustes → atajos. ⌘1–⌘9 copia un resultado; las flechas y enter seleccionan y copian. Escape cierra la ventana.

<div align="center">
<img src="https://hop.tools/screens/es/clipboard.webp" width="420" alt="Hop – Historial del portapapeles">
</div>

→ [Clipboard history for Mac](https://hop.tools/features/clipboard-history/)

### Conversor de archivos

Suelta un lote de imágenes, PDF, vídeos o audio sobre el panel: JPEG, PNG,
HEIC, AVIF y WebP de salida; compresión de PDF; reducción de vídeo HEVC con
una estimación de tamaño honesta y en vivo antes de convertir. Todo se procesa
en local. El vídeo también se puede reencuadrar al convertir – 9:16, 4:5,
cuadrado o 16:9, recortado, con barras o sobre una copia desenfocada – y la
compresión tiene su propio nivel, así que el tamaño prometido antes de
convertir es el que sale.

Un botón prepara el clip para su destino – reels, feed, tiktok, shorts o
youtube – fijando encuadre, resolución y compresión según recomienda la propia
plataforma, con el bitrate resultante junto al control. MKV y WebM se
reempaquetan primero a MP4 (macOS no abre ninguno) mediante un pequeño
ayudante que se descarga una vez. Los documentos de Pages, Numbers y Keynote
los exportan por lotes las propias apps: a PDF, o a docx, xlsx y pptx.

Las páginas web también se convierten: pega una dirección o suelta una página
guardada, y sale como PDF, docx, Markdown, RTF o texto plano.

<div align="center">
<img src="https://hop.tools/screens/es/converter.webp" width="480" alt="Hop – Conversor de archivos">
</div>

→ [File converter for Mac](https://hop.tools/features/file-converter/)

### Gestor de ventanas

Ajusta las ventanas a mitades, cuartos, tercios y al centro con un clic en
un glifo de zona o con un atajo ⌃⌥ – sin necesidad de otra app.

<div align="center">
<img src="https://hop.tools/screens/es/windows.webp" width="420" alt="Hop – Gestor de ventanas">
</div>

→ [Window manager for Mac](https://hop.tools/features/window-manager/)

### Torrents

Un cliente BitTorrent ligero en el mismo panel: suelta un archivo .torrent o
pega un enlace magnet, elige exactamente qué archivos descargar – antes o
incluso durante la descarga –, pausa, reanuda y comparte como seed, con una
parada opcional al llegar al ratio 1.0. El módulo viene desactivado por
defecto; al activarlo se descarga el motor de código abierto como un pequeño
paquete aparte (~26 MB, con firma verificada) que solo se comunica con Hop a
través de un puerto local. Hop también puede convertirse en la app por
defecto para archivos .torrent y enlaces magnet.

<div align="center">
<img src="https://hop.tools/screens/es/torrents.webp" width="420" alt="Torrents de Hop – cliente BitTorrent ligero en el panel de la barra de menús">
</div>

→ [Lightweight torrent client for Mac](https://hop.tools/features/torrent-client/)

### Archivos comprimidos

La fila del módulo abre una ventana, y ahí es donde se sueltan las cosas – ⌘V
también funciona, con varios archivos a la vez. Lo que añades espera en una
lista hasta que pulsas el botón: los comprimidos se extraen y todo lo demás se
junta en un comprimido. El resultado va al escritorio por defecto, o junto al
original, o a la carpeta que elijas. Se admiten zip, rar, 7z, tar, tar.gz,
tar.bz2, tar.xz y gz; para rar y 7z se descarga la primera vez un pequeño
ayudante (~6 MB) con la firma verificada. Hop extrae rar pero nunca lo crea: el
formato es propietario. «Hop por defecto para archivos comprimidos» en los ajustes
solo ofrece rar cuando ninguna app de Apple lo abre, y puede quitárselo a apps de
terceros; zip, 7z y los formatos nativos se quedan con Utilidad de Archivo.
Funciona con el módulo oculto, y la tarjeta muestra el estado real, así que
nunca se atribuye un formato que Finder ya ha cedido a otra app. Un doble clic en
un comprimido desde Finder lo extrae justo al lado del archivo, en su propia
ventana de progreso, y un fallo no deja nada oculto detrás. Los archivos que abre
Hop llevan su propio icono con el formato escrito encima, así una carpeta se lee
de un vistazo.

<div align="center">
<img src="https://hop.tools/screens/es/archives.webp" width="480" alt="Hop – Archivos comprimidos">
</div>

→ [Unzip rar, 7z and zip on your Mac](https://hop.tools/features/archive-manager/)

### Documentos

El conversor aprendió documentos: markdown → PDF compuesto por el propio Hop,
archivos de Word (.docx, .doc, .rtf) → PDF o markdown, y el texto de un PDF
como markdown – una página escaneada la lee Vision de Apple. Nativo y sin
conexión, sin suite ofimática incluida ni descargas.

→ [Document conversion on Mac](https://hop.tools/features/file-converter/)

### Selector de color

Toma cualquier color de la pantalla con la lupa del sistema y queda en una
lista: cada fila lleva hex, rgb y hsl en su propia columna y al pulsar una se
copia esa notación. El orden nunca cambia bajo el cursor, cuántos colores
guardar y cuántas filas ver son ajustes, y no hace falta permiso de grabación
de pantalla: la lupa devuelve un color y nada más.

<div align="center">
<img src="https://hop.tools/screens/es/colors.webp" width="420" alt="Hop – Selector de color">
</div>

→ [Color picker for Mac](https://hop.tools/features/color-picker/)

### Reconocimiento de texto

Encuadra un área de la pantalla, o suelta una imagen en la ventana y pega otra
con ⌘V: el texto y los códigos QR salen en una ventana que puedes leer, editar
y copiar, y llegan a la vez al historial del portapapeles. Los saltos de línea
se conservan, así que una tabla o un fragmento de código siguen legibles. El
reconocimiento es Vision, de Apple, todo en este Mac.

Si el resultado contiene una dirección web aparece el botón «abrir enlace»: el
enlace de un código QR de una factura se abre directamente en el navegador,
sin tocar el teléfono. Solo direcciones web: un código escaneado es entrada
ajena, así que un teléfono, una contraseña de Wi-Fi o una tarjeta de contacto
siguen siendo texto normal.

<div align="center">
<img src="https://hop.tools/screens/es/recognition.webp" width="480" alt="Hop – Reconocimiento de texto">
</div>

→ [Text recognition for Mac](https://hop.tools/features/text-recognition/)

→ [Scan a QR code on your Mac](https://hop.tools/features/scan-qr-code-on-mac/)

### Capturas de pantalla

Encuadra un área, captura la ventana bajo el cursor o toda la pantalla, y el
editor se abre con la imagen ya dentro. Márcala con lápiz, marcador, flechas,
formas, pasos numerados y texto, oculta lo que nadie necesita ver tras un
desenfoque o un mosaico – o desenfoca todo EXCEPTO aquello que señalas. Después
guarda el archivo o cópialo al portapapeles.

La misma área se repite con una tecla, que es lo que suele necesitar una serie
de capturas de una pantalla. La imagen puede vestirse para una página: fondo,
aire alrededor, esquinas redondeadas, sombra, marco del navegador – y tu propia
marca de agua, en texto o como imagen.

<div align="center">
<img src="https://hop.tools/screens/es/shot.webp" width="480" alt="Hop – Editor de capturas">
</div>

→ [Screenshots on Mac](https://hop.tools/features/screenshots/)

### Dibujar sobre la pantalla

Dibuja directamente en la pantalla durante una llamada, una grabación o una
revisión: lápiz, marcador ancho que deja legible el texto debajo, flechas, formas
y pasos numerados. La tinta que se desvanece desaparece sola un par de segundos
después de levantar el cursor, así que no hay que borrar nada a mitad de frase.
La lupa y el desenfoque también funcionan sobre la pantalla en vivo: amplía un
detalle para que todos en la llamada lo vean, o tapa un nombre que no debería
estar ahí.

Un interruptor devuelve los clics a las apps de debajo mientras las marcas siguen
en pantalla, así que puedes seguir trabajando con tus notas delante. «Guardar» y
«copiar» capturan la pantalla junto con el dibujo. Los demás ven las marcas
cuando compartes la pantalla completa; una sola ventana compartida la compone
macOS por su cuenta y ninguna capa puede sumarse a ella.

<div align="center">
<img src="https://hop.tools/screens/es/annotate.webp" width="480" alt="Hop – Dibujar sobre la pantalla">
</div>

→ [Draw on your screen](https://hop.tools/features/draw-on-screen/)

### Bloqueo del teclado

Pulsa 1, 5 o 15 minutos – o ∞ – y todo el teclado deja de responder, para
limpiarlo sin apagar el Mac ni cerrar la tapa. Una cubierta explica qué pasa y
el icono de la barra de menús se convierte en un teclado. Cuatro salidas: el
botón de la cubierta, el botón del panel, abrir el panel o mantener esc + shift cinco
segundos. Una pulsación corta del botón de encendido también se traga;
mantenerlo pulsado sigue apagando el Mac, porque de eso se encarga el hardware.

<div align="center">
<img src="https://hop.tools/screens/es/keyboard.webp" width="480" alt="Hop – Bloqueo del teclado">
</div>

→ [Lock your Mac keyboard](https://hop.tools/features/keyboard-lock/)

### Test de velocidad

Un toque mide la conexión con el propio networkQuality de macOS contra los servidores de Apple – bajada, subida y respuesta, y el último resultado se queda en la fila.

<div align="center">
<img src="https://hop.tools/screens/es/speed.webp" width="420" alt="Hop – Test de velocidad">
</div>

→ [Internet speed test for Mac](https://hop.tools/features/internet-speed-test/)

### El icono de la barra de menús

El icono lleva marcas pequeñas: el tiempo en marcha, el modo sin reposo, un
recordatorio que sonó, un punto mientras hay una VPN activa (naranja si deja de pasar
algo) y flechas mientras se mueven los torrents – en color o monocromo, cada una
desactivable. Las ventanas propias de Hop aparecen en el Dock mientras están abiertas,
así un clic devuelve una en vez de abrir el panel, y el icono se va con la última
ventana.

### Temas, atajos y modo seguro

Temas oscuro y claro con textura de grano de película, atajos globales, arranque al iniciar sesión y un modo seguro que saca la app de un bucle de fallos – todo en una ventana de ajustes.

<div align="center">
<img src="https://hop.tools/screens/es/settings.webp" width="480" alt="Hop – Ajustes">
</div>

### VPN

Todas las VPN que conoce tu Mac, cada una con su interruptor, sea del proveedor
que sea. Hop lee la lista directamente de los ajustes del sistema: un cliente que
instalaste ayer aparece solo, y uno que quitaste desaparece. Aquí no hay nada que
añadir ni que configurar, ni hay que esperar a que cada proveedor tenga soporte.

Conecta y desconecta sin abrir nada. Mientras un túnel está activo, un pequeño punto
se enciende en la esquina del icono de la barra de menús, junto a los demás
indicadores: verde mientras pasa algo, naranja cuando el túnel está activo pero no
vuelve nada por él. Una conexión que murió en silencio deja de parecer sana, y el
panel señala la fila de la que se trata. Pulsa el nombre y se abre la ventana de esa
VPN para cuando la necesites – para elegir un país o cambiar un ajuste –, y al
cerrarla Hop vuelve a cerrar la app, así que nunca se queda en el Dock ni en la
barra de menús por un interruptor que tocas dos veces por semana. La conexión se
mantiene: el túnel lo sostiene el sistema, no la app.

La fila muestra lo que informa el propio cliente: su nombre y, entre paréntesis,
lo que añade la configuración, normalmente el país. Hop nunca deduce el país de
la dirección del servidor: el registro dice dónde está registrado el rango, no
dónde está la máquina, y un país equivocado dicho con total seguridad es peor
que ninguno.

El punto se puede apagar en los ajustes: el módulo y sus interruptores siguen funcionando sin él.

<div align="center">
<img src="https://hop.tools/screens/es/vpn.webp" width="420" alt="Hop – Interruptores de VPN">
</div>

→ [VPN switcher for Mac](https://hop.tools/features/vpn-switcher/)

### Bloqueo de tráfico

Mira qué programas de tu Mac salen a internet, y adónde – y bloquea cualquiera de ellos. Cada programa que se conecta aparece con las direcciones a las que llegó. Un clic en su etiqueta corta la red a todo el programa; ábrelo, y una sola dirección se puede bloquear por su cuenta – una comprobación de licencia, por ejemplo, mientras el resto de su tráfico pasa. Una regla se puede fijar antes de que un programa llegue a conectarse: todas las apps instaladas aparecen en la lista, y una lista de direcciones cargada desde un archivo (una por línea, o un archivo hosts) se bloquea para todos los programas a la vez. La fila del panel cuenta los bloqueos; la ventana detrás guarda el resto, y una fila se queda donde está cuando la cambias.

Hop hace esto con el filtro de red que macOS ofrece justo para este trabajo, del tipo que usan LuLu y Little Snitch. La primera vez, macOS te pide permitirlo en los ajustes del sistema. El filtro decide en el primer paquete de una conexión y nunca mira dentro: bloquea un servidor entero, nunca una página suya, y Hop no descifra nada. Si el filtro alguna vez se detiene, internet sigue funcionando – no se bloquea nada hasta que vuelva –, y apagar el módulo detiene tus bloqueos, no internet.

El módulo está activado por defecto y se mantiene discreto: sin reglas, todo pasa. Preguntar por conexiones nuevas es un ajuste – activado, una tarjeta arriba a la derecha pregunta por una conexión que ninguna regla cubre, para esa dirección o para todo el programa.

<div align="center">
<img src="https://hop.tools/screens/es/network.webp" width="560" alt="Hop – bloqueo de tráfico: programas, sus direcciones, permitido y bloqueado">
</div>

→ [App firewall for Mac](https://hop.tools/features/app-firewall/)

### Apps

Una cuadrícula con los programas que abres todo el día, a un clic y sin pasar
por la carpeta de aplicaciones. Pulsa + y elígelos, o arrástralos desde el
Finder; caben nueve por fila, hasta ocho filas.

Arrastra un icono para moverlo: una línea amarilla muestra entre qué dos iconos
caerá y los demás se apartan, como en una pantalla de inicio. El botón de
edición inicia el balanceo, cada icono recibe una ✕ y la cuadrícula puede tener
su propio nombre; ahí mismo se apagan los nombres bajo los iconos, si reconoces
tus apps de vista. Puedes tener tantas cuadrículas como quieras – el trabajo en
un espacio, lo demás en otro – cada una con sus apps.

Las cuadrículas se crean y se borran donde ordenas los módulos: en ajustes o en
la propia tabla de módulos, donde la ✕ del chip de una cuadrícula la elimina
para siempre. Una cuadrícula nueva empieza vacía y lo dice hasta que la llenas.

<div align="center">
<img src="https://hop.tools/screens/es/apps.webp" width="420" alt="Hop – Cuadrícula de apps">
</div>

→ [App launcher for Mac](https://hop.tools/features/app-launcher/)

### Eliminar apps

Suelta una app en la fila, o elígela de la lista de todo lo instalado, y se va junto con lo que dejó en una treintena de sitios: application support, cachés, preferencias, contenedores, launch agents, plug-ins, recibos y lo demás. Cada app de la lista muestra cuánto pesa, el paquete y sus datos por separado. Una app que ya está en la papelera también se reconoce: el identificador sale del paquete que hay allí, o se deduce de los restos que lo nombran.

No se borra nada. Todo va a la papelera, así que un error cuesta una restauración y no un archivo, y lo que macOS no entrega se nombra con su motivo en vez de saltárselo en silencio.

<div align="center">
<img src="https://hop.tools/screens/es/uninstall.webp" width="480" alt="Hop – Eliminar una app con todo lo que dejó">
</div>

El mismo módulo limpia sin eliminar nada: cada app que guarda caché, las mayores primero; instaladores en Descargas, Escritorio y Documentos; datos de apps eliminadas hace años; y la papelera con su tamaño. Una casilla se lleva una sección entera. Lo que deja en paz a propósito también aparece – un contenedor donde caché y datos comparten carpeta, los veinte gigas de un mensajero entre ellos: solo esa app sabe qué mitad sobra.

<div align="center">
<img src="https://hop.tools/screens/es/clean.webp" width="480" alt="Hop – Limpiar cachés, instaladores, restos y la papelera">
</div>

→ [Uninstall apps on your Mac](https://hop.tools/features/app-uninstaller/)

### Sonido

Elige dispositivos de sonido y controla su volumen. Solo se silencia este micrófono; las apps con otro micrófono no se ven afectadas

Graba hasta 10 segundos. Detén y escucha. La muestra queda en memoria hasta cerrar esta ventana. El predeterminado sigue los dispositivos elegidos en macOS.

Inicia el mezclador para controlar cada app por separado. cada entrada tiene ganancia hasta el 200%, reducción de ruido y graves. elige Hop Input en tu app para usar la mezcla procesada. el mezclador sigue funcionando al cerrar la ventana; detenlo para liberar las entradas.

## Idiomas

Bahasa Indonesia, Deutsch, English, Español, Français, Italiano, Nederlands, Polski, Português, Türkçe, Tiếng Việt, Русский, Српски, עברית, العربية, فارسی, اردو, हिन्दी, ไทย, 한국어, 中文, 日本語 – la app sigue el idioma de tu sistema desde el
primer momento.

## Apoya el proyecto

Hop es gratis y lo seguirá siendo. Si se gana un sitio en tu barra de menús, una
aportación voluntaria ayuda a sacar funciones nuevas y a pulir las que ya están:
paga el tiempo que lleva, nada más.

**[→ Apoyar Hop](https://web.tribute.tg/d/Nvk)**

## Privacidad – y por qué los permisos se pueden dar sin miedo

**Hop no recopila nada. Ni ahora ni después.** Sin servidor propio, sin
analítica, sin telemetría, sin cuentas, sin informes de fallos. Cada permiso de
abajo lo pide macOS solo cuando usas la función que lo necesita, y existe
precisamente para que esa función trabaje: no se recopila nada de paso. No hace
falta creerlo: la app es de código abierto, y el código que recopilaría
sencillamente no existe. Busca en este repositorio un SDK de tracking o una
llamada de analítica y no la encontrarás.

Todo funciona en local: sin servidor, sin analíticas, sin cuentas. La app
solo toca la red para buscar actualizaciones, cuando ejecutas el test de
velocidad integrado y – si activas el módulo de torrents – para descargar el
motor una única vez y mover el propio tráfico de torrents. Esa comprobación
de actualizaciones envía la versión que usas, y nada que te identifique a ti
ni a tu Mac. Las actualizaciones y el motor de torrents se entregan como
archivos firmados y se verifican con una firma Ed25519 antes de instalarse.

La insignia `downloads` de arriba suma todas las descargas de todos los
archivos de cada versión: las imágenes de disco para Apple Silicon e Intel
junto con las compilaciones en zip. Cuenta cada descarga, así que un Mac en el
que se bajaron cinco versiones a mano vale cinco: la aplicación llegó allí
cinco veces. Las actualizaciones automáticas no entran en la cifra, porque el
actualizador las toma de hop.tools y nunca toca los archivos de la versión;
tampoco entran los archivos de firma que acompañan a un zip. La cuenta la lleva
GitHub, archivo por archivo, de modo que producirla no mide nada sobre ti: la
aplicación no envía ningún identificador y ningún registro de este sitio entra
en el número.

## Permisos

Hop pide un permiso solo cuando usas la función que lo necesita, y la ventana
de ajustes los enumera todos con su estado actual:

- **micrófono** – permite el acceso al micrófono en los ajustes de macOS para medir su nivel

- **red – hop.tools** – buscar y descargar actualizaciones, más los dos
  ayudantes opcionales (motor de torrents y archivador 7-Zip)
- **red – torrents, test de velocidad** – tráfico con otros pares con el módulo
  de torrents activo; el test usa networkQuality de macOS contra los servidores
  de Apple
- **accesibilidad** – pegar en la app de debajo, el gestor de ventanas y el
  bloqueo del teclado
- **grabación de pantalla** – el reconocimiento de texto al encuadrar un área,
  las capturas y la lupa y el desenfoque de la capa de dibujo; el selector de
  color no la necesita
- **notificaciones** – el aviso del temporizador y un torrent terminado
- **filtro de red** – una vez, para el bloqueo de tráfico: macOS te pide permitir el filtro de Hop en los ajustes del sistema; lo que ve se queda en este Mac
- **contraseña de administrador** – una vez, para el modo con la tapa cerrada
  (pmset solo funciona como root)
- **abrir al iniciar sesión** – desactivado hasta que lo enciendas

Nada se pide por un módulo que no hayas activado. La única petición que puede llegar al arrancar es el filtro de red, una vez, tras la actualización que trae el bloqueo de tráfico: ese módulo viene activado por defecto.
No hay analítica, ni telemetría, ni cuentas, ni informes de fallos: se contacta
con hop.tools solo para preguntar si existe una versión más nueva, y
para descargarla –o uno de los dos ayudantes opcionales– si dices que sí. Todo
lo demás se queda en este Mac: el historial del portapapeles, el tiempo
registrado, la lista de tareas, el texto reconocido y los colores tomados.

Cada permiso de arriba existe para que una función pueda trabajar, y para nada
más. No hace falta creerlo: Hop es de código abierto, y el código que tendría
que recopilar sencillamente no existe – léelo en este repositorio. La ventana de
ajustes de la app tiene una sección «permisos de la app» con la misma lista
y el estado actual de cada permiso.

Actualizar a 1.10.0 borra todos los permisos una vez y los vuelve a pedir. Un
permiso pertenece a una firma, y la de Hop cambió cuando Apple la firmó: los
concedidos a la firma anterior seguían en la lista pero ya no funcionaban.
Desde 1.10.0 sobreviven a una actualización.

Sitio web: [hop.tools](https://hop.tools)

## Gratis, y por qué

Hop es completamente gratis: sin prueba, sin versión pro, sin compras dentro
de la app. Sin anuncios, sin recopilación de datos, sin cuentas: no hay nada
que monetizar ni nada que vender. Es un proyecto personal: hice Hop para mí,
lo uso cada día y simplemente lo comparto. Si te resulta útil, pásalo. Y si
quieres aportar algo, ahora hay una forma de apoyar Hop – puramente un
regalo, sin nada a cambio.

## Compilar desde el código fuente

Swift Package Manager, macOS 14+, sin dependencias externas:

```bash
git clone https://github.com/antonyshakirov/hop.git
cd hop
swift build
./scripts/build-app.sh
```

El flujo de desarrollo, el pipeline de releases y la especificación de
comportamiento están en [docs/development.md](../development.md) y
[docs/spec.md](../spec.md).

## Apoya el proyecto

Tres formas, y las tres se agradecen:

- **[Apoyar Hop con una aportación](https://web.tribute.tg/d/Nvk)** – va directa
  a funciones nuevas y arreglos. Voluntaria, sin recompensas, sin nada de pago:
  todos los módulos son iguales para todos.
- **[Dar una estrella al repo](https://github.com/antonyshakirov/hop/stargazers)** –
  por las estrellas lo encuentran otros.
- **[Abrir un issue](https://github.com/antonyshakirov/hop/issues)** – un informe
  de error o una idea valen lo mismo.

## Autor y licencia

Creado por [Anton Shakirov](https://www.antonshakirov.com/en). Publicado
bajo la [licencia MIT](../../LICENSE): úsalo y modifícalo libremente,
conserva el aviso de copyright – hacer pasar la app por obra propia es una
violación de la licencia.
