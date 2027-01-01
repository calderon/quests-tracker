# Quests Tracker

> *[Versión en español más abajo](#espanol)*

## English

**Quests Tracker** is a quest tracker that replaces the game's. Every quest of your log is a card colored by how hard it is for you, with its objectives, and the quests you track come first. Group them by where you are, by level or by zone, like the classic quest log.

It is **light and clear**: it shows only what you need while you play, fades when you don't need it, and you place it like any other part of the interface, in the game's Edit Mode.

![Quests Tracker in relief: the New quest banner, the quests ready to turn in, tracked quests on parchment, a dungeon quest with its item buttons and an elite quest with the dragon wing](https://raw.githubusercontent.com/calderon/quests-tracker/main/docs/images/tracker.jpg)

### ✨ Features

* **New quest!**: right after you accept a quest, a banner at the top of the tracker shows it, even while the tracker is faded. The game tracks every quest you accept: **Stop tracking** undoes it. *More information* shows what it needs and its zone (for a dungeon quest, also where its entrance is). It closes by itself after 30 seconds (not while its information is open), leaving the quest tracked; quests accepted in a row come one after another.
* **Every quest as a card**: colored by how hard it is for you (red, orange, yellow, green or grey, as the game's quest log), with `[level] Name`, its objectives (done ones dimmed) or *Ready to turn in*.
* **Quests ready to turn in, apart**: they leave their sections and gather at the top in a folded block, *N quests ready to turn in*. Unfold it to see them all, in light blue.
* **See at a glance what each quest is**: elite quests have a golden dragon wing (without ornaments, a red frame, or a red line inside their frame); dungeon quests show **M** after their level and a green border; the quests you track, a light one; a tracked dungeon quest, a light green one.
* **Show or hide the details**: the button next to the gear turns every card into a single row (name, speaker and eye), to fit more quests; click it again to see their objectives.
* **Inside a dungeon, only its quests**: the others hide until you leave. With MapScout, once it knows the dungeon's quests, also those you haven't got (with how to get each: *Turn in «X» to get it*, *Do «X» first*, *From [item], dropped by [creature]*, or *Not in your log: ask the group*) and those you've done (to look them up or tell your group where to get them). Click one to see its details. At the top, the dungeon's name, **Ask for N** (asks your group in the chat for the quests you haven't got that they can share), **Share N** (shares yours that can be shared) and, with DungeonJournal, a button to open it on that dungeon.
* **Three views**, in tabs:
  * **Log**: the quests you track first, then *In your zone* and *Rest of the world*. Its tab says how full your log is (*Log 12/25*), in red when it's full.
  * **By level**: the quests you track first, then all the rest by level.
  * **By zone**: the classic quest log, each quest under its zone, starting with yours.
  * Within each group, by level (highest first) and then by name. Each section and zone folds on its own.
* **Track from the card**: the **eye** tracks a quest or stops tracking it.
* **Show the way**: the green **pin** on the left of a card sets a route to where the quest is done, or turned in once complete (a dungeon quest, to the dungeon's entrance); click it again to stop. It lights up while its route is on.
* **Use a quest's item from its card**: when a quest gives you an item to use, its button is on the card, also in combat. It greys out while on cooldown or out of range. During combat the list waits to rearrange itself (and doesn't scroll) until the fight ends.
* **Listen to a quest** with Spoken Quests: a speaker on the card reads it aloud, and turns into a stop button while it speaks. Starting another quest stops the one speaking.
* **The same tracker in the world map's quest log**: open the map and its quest list shows your tracker, with the same tabs, cards and buttons, instead of the game's list (you can turn it off in the options).
* **Click a quest to see its details** in the world map. With MapScout, its quest card, and its place highlighted on the map.
* **Shift+click a quest to share it in the chat**: its link goes into the chat box.
* **A countdown on timed quests**: the time left on the quest's card, orange under five minutes and red under one, with a warning on screen and in the chat at five minutes and at one.
* **Failed quests stand out**: their own dark card with a red edge and a red "Failed" tag instead of the objectives, in every theme.
* **Fades while you play**: when the mouse isn't over it, it fades so you can see what's behind it; the quests you track stay fully visible (you can choose to fade them too). Move the mouse over it and it's fully visible again.
* **Place it in Edit Mode**: move it like any other part of the interface, drag its edges to make it wider or taller, or use the sliders in its panel. Each Edit Mode layout keeps its own place and size.
* **A list that scrolls**: when your quests don't fit, scroll them with the mouse wheel. It fades out at its edges while there are more quests past them.
* **Replaces the game's tracker**: the game's own quest tracker is hidden while Quests Tracker is on.

---

### ⚙️ Installation

**With the CurseForge app (recommended):** search for **Quests Tracker** in the CurseForge app, under World of Warcraft (WoW Forever), and click **Install**. The app keeps it up to date.

**By hand:**

1. Close the game.
2. Download the zip from the CurseForge page and copy its `QuestsTracker` folder into `World of Warcraft/<your version>/Interface/AddOns/`. *(On WoW Forever, `<your version>` is the Forever folder, for example `_forever_`).*
   * **On Mac**, the folder is usually in `/Applications/World of Warcraft/`. If you can't find it: Battle.net app → game's gear icon → **Show in Finder**.
3. Start the game: the tracker appears on the right, under the minimap.

---

### 🖱️ Usage

| What you want to do | Windows | Mac |
|---|---|---|
| Fold the tracker to its header, or unfold it | Click **−** / **+** in the header | Same |
| Change the view | Click **Log**, **By level** or **By zone** | Same |
| Show or hide the quests' details | Click the **lines** next to the gear | Same |
| Fold a section or a zone | Click its heading | Same |
| See the quests ready to turn in | Click *N quests ready to turn in* | Same |
| See more quests | **Mouse wheel** over the list | Scroll with the trackpad or mouse |
| See a quest's details | **Click** its card | Same |
| Track a quest, or stop tracking it | Click its **eye** | Same |
| Show the way to a quest, or stop | Click its green **pin** | Same |
| Use a quest's item | Click its **item button** on the card | Same |
| Abandon a quest | **Click** its card and use *Abandon* in its details | Same |
| Listen to a quest, or stop it | Click its **speaker** (with Spoken Quests) | Same |
| Move it, make it wider or taller | Open the game's **Edit Mode** (**Esc** → *Edit Mode*) and drag it, its edges or its corner | Same |
| Options | The **gear** in the header, or `/qt` | Same |

#### Options

Hide or show the game's tracker, choose whether it replaces the map's quest log (on by default; off, the game's own list), choose whether to hear when another player in your group or guild has a newer version, turn fading on or off, choose whether the quests you track fade too and how faded it gets, and change the tracker's scale. Choose the theme (*Quests Tracker*, in relief, *Horde*, *Alliance*, *Dwarves*, *Undead*, *Colour-blind*: a bold font that is easy to read, colours told apart without red and green, normal quests blue, and each quest's difficulty also as bars, from none to four, with a check when ready to turn in; a check before each objective done, the eye crossed out on the quests you don't track, and a slash over an item you can't use right now; or *High contrast*: black cards with white text, a band on the left in the difficulty's colour with the level, the bars, the route and the items, and a "+" and a thick red frame for elite quests) and its two options: *No backgrounds* (flat colors instead of parchment) and *No ornaments*.

---

### ⌨️ Commands

`/queststracker` works the same as `/qt`.

| Command | Result |
|---|---|
| `/qt` | Open the options. |
| `/qt help` | List of commands. |
| `/qt version` | Show the installed version. |
| `/qt newversion` | Show the new version notice, to see what it looks like. |
| `/qt timer [seconds]` | Give a quest a time limit, to see the countdown (again to stop it). |
| `/qt quests` | List your quests as the tracker reads them (to check it). |
| `/qt theme` | The theme in use and its options. `/qt theme backgrounds` turns the backgrounds on or off; `/qt theme ornaments`, the ornaments. |

---

### 🤝 Synergies

Quests Tracker works on its own, and it gets better with these addons:

* **[MapScout](https://www.curseforge.com/wow/addons/mapscout)** (a search bar in the world map): clicking a quest opens MapScout's quest card, with who gives it and takes it, its chain and rewards, and goes to its place on the map, highlighted. The green pin also asks MapScout where each quest is done, so it knows far more places than the game.
* **[Bridge](https://www.curseforge.com/wow/addons/bridge)** (routes of stops on the map): the green pin sets its route to the quest, with its compass. Without it, the game's own map pin and arrow.
* **Spoken Quests** (voices for quests): each quest it has a voice for gets a speaker on its card. It follows Spoken Quests' own option for tracker buttons.
* **[Questie](https://www.curseforge.com/wow/addons/questie)**: Quests Tracker never changes Questie's settings. If Questie's own tracker is on, you see two trackers: at login, a window offers to open Questie's options right at the option that turns it off (*Enable Tracker*).

---

### 🌍 Languages

* **Spanish**: when the game is in Spanish (Spain or Mexico).
* **English**: in any other language.

---

### 🧩 For developers

* **Saved data**: `World of Warcraft/<your version>/WTF/Account/<ACCOUNT>/SavedVariables/QuestsTracker.lua` (options, and the place and size of each Edit Mode layout) and `…/WTF/Account/<ACCOUNT>/<realm>/<character>/SavedVariables/QuestsTracker.lua` (folded tracker, sections, chosen view and hidden details). The game writes them when you reload (`/reload`) or log out.
* **License**: Quests Tracker is *All Rights Reserved*: its code may not be copied, modified or re-uploaded without permission.

---

### 🐞 Contact and bug reports

* **Bugs, ideas and comments**: open an issue at [github.com/calderon/quests-tracker/issues](https://github.com/calderon/quests-tracker/issues) (you need a GitHub account), or leave a comment on the CurseForge project page. For a bug, say what you were doing, what you expected and, if the game showed a Lua error, copy it.

---

### 🙏 Credits

* **Edit Mode**: through [LibEditMode](https://github.com/p3lim-wow/LibEditMode) by **p3lim**, included unmodified as its license allows.
* **Font of the accessible themes**: [Atkinson Hyperlegible](https://www.brailleinstitute.org/freefont/) by the **Braille Institute of America**, under the SIL Open Font License 1.1 (`Media/fonts/AtkinsonHyperlegible-OFL.txt`).
* World of Warcraft is a trademark of Blizzard Entertainment, Inc.

<br>

---
---

<a name="espanol"></a>

## Español

**Quests Tracker** es un seguimiento de misiones que sustituye al del juego. Cada misión de tu registro es una tarjeta del color de lo difícil que es para ti, con sus objetivos, y las que sigues van primero. Agrúpalas según dónde estás, por nivel o por zona, como el registro clásico.

Es **ligero y claro**: enseña solo lo que necesitas mientras juegas, se disipa cuando no lo necesitas, y lo colocas como cualquier otra parte de la interfaz, en el modo edición del juego.

![Quests Tracker con relieve: el aviso de ¡Nueva quest!, las misiones listas para entregar, las seguidas sobre pergamino, una de mazmorra con sus botones de objeto y una élite con el ala de dragón](https://raw.githubusercontent.com/calderon/quests-tracker/main/docs/images/tracker.jpg)

### ✨ Funciones

* **¡Nueva quest!**: nada más aceptar una misión, un aviso arriba del seguimiento te la enseña, también con el seguimiento disipado. El juego sigue cada misión que aceptas: **Dejar de seguir** lo deshace. *Más información* enseña lo que pide y su zona (si es de mazmorra, también dónde está su entrada). Se cierra solo a los 30 segundos (no mientras su información está abierta) y la misión sigue seguida; si aceptas varias seguidas, salen una tras otra.
* **Cada misión en una tarjeta**: del color de lo difícil que es para ti (roja, naranja, amarilla, verde o gris, como el registro del juego), con `[nivel] Nombre`, sus objetivos (los hechos, atenuados) o *Lista para entregar*.
* **Las listas para entregar, aparte**: salen de sus secciones y se juntan arriba en un bloque plegado, *N misiones listas para entregar*. Despliégalo para verlas todas, en azul claro.
* **Qué es cada misión, de un vistazo**: las de élite llevan un ala de dragón dorada (sin adornos, un marco rojo, o una línea roja dentro de su marco); las de mazmorra llevan **M** tras el nivel y un borde verde; las que sigues, uno claro; una de mazmorra que sigues, uno verde claro.
* **Muestra u oculta los detalles**: el botón junto al engranaje deja cada tarjeta en una sola fila (nombre, altavoz y ojo), para que quepan más misiones; púlsalo otra vez para ver sus objetivos.
* **Dentro de una mazmorra, solo sus misiones**: las demás se ocultan hasta que sales. Con MapScout, cuando conozca las misiones de la mazmorra, salen también las que no tienes (con cómo conseguir cada una: *Entrega «X» para obtenerla*, *Completa «X» primero*, *Se obtiene con [objeto], de [criatura]*, o *No la tienes: pídela al grupo*) y las que ya hiciste (para consultarlas o decirle a tu grupo dónde conseguirlas). Pulsa una para ver su ficha. Arriba, el nombre de la mazmorra, **Pedir N** (pide en el chat del grupo las que no tienes y que te pueden compartir), **Compartir N** (comparte las tuyas que se puedan compartir) y, con DungeonJournal, un botón para abrirlo en esa mazmorra.
* **Tres vistas**, en pestañas:
  * **Registro**: primero las que sigues, después *En tu zona* y *En el resto del mundo*. Su pestaña dice cuánto tienes lleno el registro (*Registro 12/25*), en rojo si está lleno.
  * **Por nivel**: primero las que sigues, después todas las demás por nivel.
  * **Por zona**: el registro clásico, cada misión bajo su zona, empezando por la tuya.
  * Dentro de cada grupo, por nivel (de mayor a menor) y luego por nombre. Cada sección y cada zona se pliega por separado.
* **Seguir desde la tarjeta**: el **ojo** sigue una misión o deja de seguirla.
* **Muestra el camino**: el **pin** verde a la izquierda de una tarjeta pone una ruta hasta donde se hace la misión, o hasta donde se entrega si está completa (una de mazmorra, hasta la entrada de la mazmorra); púlsalo otra vez para quitarla. Se ilumina mientras su ruta está puesta.
* **Usa el objeto de una misión desde su tarjeta**: cuando una misión te da un objeto para usar, su botón está en la tarjeta, también en combate. Se apaga mientras se recarga o si estás fuera de alcance. En combate, la lista espera a que acabe la pelea para reordenarse (y no se desplaza).
* **Escucha una misión** con Spoken Quests: un altavoz en la tarjeta la lee en voz alta, y se convierte en un botón de stop mientras suena. Al poner otra misión, se para la que sonaba.
* **El mismo seguimiento en el registro de misiones del mapa**: abre el mapa y su lista de misiones enseña tu seguimiento, con las mismas pestañas, tarjetas y botones, en lugar de la lista del juego (se puede quitar en las opciones).
* **Pulsa una misión para ver sus detalles** en el mapa del mundo. Con MapScout, su ficha de la misión y su sitio resaltado en el mapa.
* **Mayús+clic en una misión para compartirla en el chat**: su enlace va a la caja del chat.
* **Cuenta atrás en las misiones con tiempo**: el tiempo que queda en la tarjeta de la misión, en naranja con menos de cinco minutos y en rojo con menos de uno, con un aviso en pantalla y en el chat a los cinco minutos y al minuto.
* **Las misiones fallidas destacan**: su propia tarjeta oscura con un filo rojo y una etiqueta roja «Fallida» en lugar de los objetivos, en todos los temas.
* **Se disipa mientras juegas**: sin el ratón encima, se disipa para que veas lo que hay detrás; las misiones que sigues quedan a plena vista (puedes elegir que también se disipen). Pasa el ratón por encima y vuelve a verse entero.
* **Colócalo en el modo edición**: muévelo como cualquier otra parte de la interfaz, arrastra sus bordes para hacerlo más ancho o más alto, o usa los controles de su panel. Cada diseño del modo edición guarda su sitio y su tamaño.
* **Una lista que se desplaza**: cuando tus misiones no caben, desplázalas con la rueda del ratón. Se desvanece en sus bordes mientras hay más misiones detrás.
* **Sustituye al seguimiento del juego**: el seguimiento de misiones del juego se oculta mientras Quests Tracker está activado.

---

### ⚙️ Instalación

**Con la aplicación de CurseForge (recomendado):** busca **Quests Tracker** en la aplicación de CurseForge, en World of Warcraft (WoW Forever), y pulsa **Instalar**. La aplicación lo mantiene al día.

**A mano:**

1. Cierra el juego.
2. Descarga el zip de la página de CurseForge y copia su carpeta `QuestsTracker` en `World of Warcraft/<tu versión>/Interface/AddOns/`. *(En WoW Forever, `<tu versión>` es la carpeta de Forever, por ejemplo `_forever_`).*
   * **En Mac**, la carpeta suele estar en `/Aplicaciones/World of Warcraft/`. Si no la encuentras: aplicación de Battle.net → rueda dentada del juego → **Mostrar en el Finder**.
3. Abre el juego: el seguimiento aparece a la derecha, bajo el minimapa.

---

### 🖱️ Uso

| Qué quieres hacer | Windows | Mac |
|---|---|---|
| Plegar el seguimiento hasta su cabecera, o desplegarlo | Pulsa **−** / **+** en la cabecera | Igual |
| Cambiar de vista | Pulsa **Registro**, **Por nivel** o **Por zona** | Igual |
| Mostrar u ocultar los detalles de las misiones | Pulsa las **líneas** junto al engranaje | Igual |
| Plegar una sección o una zona | Pulsa su encabezado | Igual |
| Ver las misiones listas para entregar | Pulsa *N misiones listas para entregar* | Igual |
| Ver más misiones | **Rueda del ratón** sobre la lista | Desliza con el trackpad o el ratón |
| Ver los detalles de una misión | **Pulsa** su tarjeta | Igual |
| Seguir una misión, o dejar de seguirla | Pulsa su **ojo** | Igual |
| Mostrar el camino a una misión, o quitarlo | Pulsa su **pin** verde | Igual |
| Usar el objeto de una misión | Pulsa su **botón de objeto** en la tarjeta | Igual |
| Abandonar una misión | **Pulsa** su tarjeta y usa *Abandonar* en sus detalles | Igual |
| Escuchar una misión, o pararla | Pulsa su **altavoz** (con Spoken Quests) | Igual |
| Moverlo, hacerlo más ancho o más alto | Abre el **modo edición** del juego (**Esc** → *Modo edición*) y arrástralo, o arrastra sus bordes o su esquina | Igual |
| Opciones | El **engranaje** de la cabecera, o `/qt` | Igual |

#### Opciones

Ocultar o mostrar el seguimiento del juego, elegir si sustituye al registro de misiones del mapa (activado por defecto; si lo quitas, la lista del propio juego), elegir si te avisa cuando otro jugador de tu grupo o hermandad tiene una versión más nueva, activar o quitar el disipado, elegir si también se disipan las misiones que sigues y cuánto se disipa, y cambiar la escala del seguimiento. Elegir el tema (*Quests Tracker*, con relieve, *Horda*, *Alianza*, *Enanos*, *No muertos*, *Daltónicos*: una letra en negrita fácil de leer, colores que se distinguen sin el rojo y el verde, las misiones normales en azul, y la dificultad de cada misión también con barras, de ninguna a cuatro, con un check cuando está lista para entregar; un check delante de cada objetivo hecho, el ojo tachado en las misiones que no sigues y una raya sobre el objeto que no puedes usar en ese momento; o *Alto contraste*: tarjetas negras con letra blanca, una banda a la izquierda del color de la dificultad con el nivel, las barras, la ruta y los objetos, y un «+» y un marco rojo grueso para las misiones élite) y sus dos opciones: *Quitar fondos* (colores lisos en lugar del pergamino) y *Quitar adornos*.

---

### ⌨️ Comandos

`/queststracker` funciona igual que `/qt`.

| Comando | Resultado |
|---|---|
| `/qt` | Abre las opciones. |
| `/qt help` | Lista de comandos. |
| `/qt version` | Muestra la versión instalada. |
| `/qt newversion` | Muestra el aviso de versión nueva, para ver cómo es. |
| `/qt timer [segundos]` | Pone un límite de tiempo a una misión, para ver la cuenta atrás (otra vez para quitarlo). |
| `/qt quests` | Lista tus misiones tal como las lee el seguimiento (para comprobarlo). |
| `/qt theme` | El tema en uso y sus opciones. `/qt theme backgrounds` pone o quita los fondos; `/qt theme ornaments`, los adornos. |

---

### 🤝 Sinergias

Quests Tracker funciona solo, y mejora con estos addons:

* **[MapScout](https://www.curseforge.com/wow/addons/mapscout)** (un buscador en el mapa del mundo): al pulsar una misión se abre la ficha de MapScout, con quién la da y quién la recibe, su cadena y sus recompensas, y el mapa va a su sitio, resaltado. El pin verde también le pregunta a MapScout dónde se hace cada misión, así que conoce muchos más sitios que el juego.
* **[Bridge](https://www.curseforge.com/wow/addons/bridge)** (rutas de paradas en el mapa): el pin verde pone su ruta hasta la misión, con su brújula. Sin él, la chincheta y la flecha del propio juego.
* **Spoken Quests** (voces para las misiones): cada misión que tiene voz lleva un altavoz en su tarjeta. Sigue la opción de Spoken Quests para los botones del seguimiento.
* **[Questie](https://www.curseforge.com/wow/addons/questie)**: Quests Tracker nunca cambia las opciones de Questie. Si el rastreador de Questie está activado, verás dos seguimientos: al entrar, una ventana se ofrece a abrir las opciones de Questie justo en la que lo desactiva (*Activar rastreador*).

---

### 🌍 Idiomas

* **Español**: con el juego en español (España o México).
* **Inglés**: en cualquier otro idioma.

---

### 🧩 Para desarrolladores

* **Datos guardados**: `World of Warcraft/<tu versión>/WTF/Account/<CUENTA>/SavedVariables/QuestsTracker.lua` (opciones, y el sitio y el tamaño de cada diseño del modo edición) y `…/WTF/Account/<CUENTA>/<reino>/<personaje>/SavedVariables/QuestsTracker.lua` (seguimiento plegado, secciones, vista elegida y detalles ocultos). El juego los escribe al recargar (`/reload`) o al salir.
* **Licencia**: Quests Tracker es *All Rights Reserved* (todos los derechos reservados): su código no se puede copiar, modificar ni volver a subir sin permiso.

---

### 🐞 Contacto y errores

* **Errores, ideas y comentarios**: abre una issue en [github.com/calderon/quests-tracker/issues](https://github.com/calderon/quests-tracker/issues) (necesitas una cuenta de GitHub), o deja un comentario en la página del proyecto en CurseForge. Si es un error, cuenta qué hacías, qué esperabas y, si el juego mostró un error de Lua, cópialo.

---

### 🙏 Créditos

* **Modo edición**: con [LibEditMode](https://github.com/p3lim-wow/LibEditMode), de **p3lim**, incluida sin modificar como permite su licencia.
* **Letra de los temas accesibles**: [Atkinson Hyperlegible](https://www.brailleinstitute.org/freefont/), del **Braille Institute of America**, con la licencia SIL Open Font License 1.1 (`Media/fonts/AtkinsonHyperlegible-OFL.txt`).
* World of Warcraft es una marca registrada de Blizzard Entertainment, Inc.
