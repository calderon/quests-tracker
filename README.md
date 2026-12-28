# Quests Tracker

A quest tracker for World of Warcraft that replaces the usual quest tracker and the world map's quest log. For WoW Forever.

*Work in progress: the tracker is being built piece by piece.*

## Features

- **The tracker window**: a header with the Quests Tracker logo. Click **−** to collapse it to the header and **+** to expand it again; each character keeps its state.
- **Place it in Edit Mode**: open the game's HUD Edit Mode to move Quests Tracker like any other part of the interface. Drag its right edge, its bottom edge or its corner to make it wider or taller, or use the sliders in its panel. Each Edit Mode layout keeps its own place and size.
- **A list that scrolls**: when your quests don't fit, scroll them with the mouse wheel.
- **Fades while you play**: when the mouse isn't over it, the tracker fades so you can see what's behind it; the quests you track stay fully visible (unless you choose otherwise). Move the mouse over it and it's fully visible again.
- **Replaces the game's tracker**: the game's own quest tracker is hidden while Quests Tracker is on. If Questie's tracker is on too, Quests Tracker leaves it alone and, at login, offers to open Questie's options right at the option that turns it off.
- **Your quests in order**: the quests you track come first; the rest are under **In your zone** and **Rest of the world**. Each group goes by level, highest first, then by name; quests move between them as you travel. Click a section's **−** or **+** to collapse or expand it.
- **Three views**: the **Log** tab groups your quests as above; the **By level** tab lists them all by level, the tracked ones first; the **By zone** tab is the classic quest log, each quest under its zone (the tracked ones first), starting with yours. Each character keeps its tab.
- **Quest details**: click a quest to see its details in the world map (with MapScout, its quest card, and its place on the map highlighted).
- **Quest cards**: every quest of your log as a card, colored by how hard it is for you (red, orange, yellow, green or gray, as the game's quest log). Dungeon quests show **M** after their level and a green frame; the quests you track, a light one. Each card lists its objectives, or "Ready to turn in" once complete. The **eye** tracks or stops tracking the quest; the **X** abandons it, after asking.

- **Settings**: click the gear (or type `/qt`) to hide or show the game's tracker, turn fading on or off, choose whether the quests you track fade too and how faded it gets, and change the tracker's scale.

## Commands

- `/qt` or `/queststracker`: open the settings
- `/qt version`: show the version
- `/qt help`: list the commands
- `/qt quests`: list your quests as the tracker reads them (to check it)

## Bugs and ideas

Open an issue at https://github.com/calderon/quests-tracker/issues

---

# Quests Tracker (español)

Un seguimiento de misiones para World of Warcraft que sustituye al seguimiento habitual y al registro de misiones del mapa del mundo. Para WoW Forever.

*En desarrollo: el seguimiento se está construyendo pieza a pieza.*

## Funciones

- **La ventana del seguimiento**: una cabecera con el logo de Quests Tracker. Pulsa **−** para plegarla hasta la cabecera y **+** para desplegarla otra vez; cada personaje guarda su estado.
- **Colócalo en el modo edición**: abre el modo edición del HUD del juego para mover Quests Tracker como cualquier otra parte de la interfaz. Arrastra su borde derecho, su borde de abajo o su esquina para hacerlo más ancho o más alto, o usa los controles de su panel. Cada diseño del modo edición guarda su sitio y su tamaño.
- **Una lista que se desplaza**: cuando tus misiones no caben, desplázalas con la rueda del ratón.
- **Se disipa mientras juegas**: sin el ratón encima, el seguimiento se disipa para que veas lo que hay detrás; las misiones que sigues se quedan a plena vista (salvo que elijas lo contrario). Pasa el ratón por encima y vuelve a verse entero.
- **Sustituye al seguimiento del juego**: el seguimiento de misiones del juego se oculta mientras Quests Tracker está activado. Si el rastreador de Questie también lo está, Quests Tracker no lo toca y, al entrar, se ofrece a abrir las opciones de Questie justo en la que lo desactiva.
- **Tus misiones en orden**: primero las que sigues; el resto, bajo **En tu zona** y **En el resto del mundo**. Cada grupo va por nivel, de mayor a menor, y luego por nombre; las misiones pasan de una a otra según viajas. Pulsa el **−** o el **+** de una sección para plegarla o desplegarla.
- **Tres vistas**: la pestaña **Registro** agrupa tus misiones como arriba; la pestaña **Por nivel** las lista todas por nivel, primero las seguidas; la pestaña **Por zona** es el registro clásico, cada misión bajo su zona (primero las seguidas), empezando por la tuya. Cada personaje guarda su pestaña.
- **Detalles de la misión**: pulsa una misión para ver sus detalles en el mapa del mundo (con MapScout, su ficha de la misión y su sitio resaltado en el mapa).
- **Tarjetas de misión**: cada misión de tu registro en una tarjeta, del color de lo difícil que es para ti (roja, naranja, amarilla, verde o gris, como el registro del juego). Las de mazmorra llevan **M** tras el nivel y un marco verde; las que sigues, uno claro. Cada tarjeta lista sus objetivos, o «Lista para entregar» al completarla. El **ojo** sigue o deja de seguir la misión; la **X** la abandona, tras preguntar.

- **Opciones**: pulsa el engranaje (o escribe `/qt`) para ocultar o mostrar el seguimiento del juego, activar o quitar el disipado, elegir si también se disipan las que sigues y cuánto se disipa, y cambiar la escala del seguimiento.

## Comandos

- `/qt` o `/queststracker`: abre las opciones
- `/qt version`: muestra la versión
- `/qt help`: lista los comandos
- `/qt quests`: lista tus misiones tal como las lee el seguimiento (para comprobarlo)

## Errores e ideas

Abre una issue en https://github.com/calderon/quests-tracker/issues
