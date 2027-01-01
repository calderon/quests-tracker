-- Quests Tracker: textos en español (esES y esMX).
-- Solo los textos traducidos: lo que falte sale en inglés (Locales/enUS.lua).

local _, ns = ...

local locale = GetLocale()
if locale ~= "esES" and locale ~= "esMX" then
	return
end

local L = ns.L

-- Comandos
L.HELP_TITLE = "comandos (/queststracker o /qt):"
L.HELP_HELP = "esta lista"
L.HELP_VERSION = "muestra la versión"
L.HELP_NEW_VERSION = "muestra el aviso de versión nueva, como si otro jugador tuviera <x.y.z>"
L.VERSION_NEW = "hay una versión nueva (%s). Actualízalo desde la aplicación de CurseForge."
L.HELP_SETTINGS = "abre las opciones (también /qt a secas)"
L.HELP_QUESTS = "lista las misiones tal como las lee el seguimiento (para comprobarlo)"
L.HELP_DUNGEON = "muestra las tarjetas de la vista de mazmorra, o deja de hacerlo (hasta que MapScout conozca las misiones de cada mazmorra)"
L.HELP_THEME = "el tema y sus opciones; /qt theme backgrounds (fondos), /qt theme ornaments (adornos), sí o no"
L.THEME_LIST = "temas: %s (en uso: %s). Fondos: %s. Adornos: %s."
L.SETTINGS_THEME = "Tema"
L.THEME_HORDE = "Horda"
L.DUNGEON_MISSING = "No la tienes: pídela al grupo"
L.DUNGEON_DONE = "Completada"
L.DUNGEON_HOW_TURN_IN = "Entrega «%s» para obtenerla"
L.DUNGEON_HOW_FIRST = "Completa «%s» primero"
L.DUNGEON_HOW_ITEM_FROM = "Se obtiene con %s, de %s"
L.DUNGEON_HOW_ITEM = "Se obtiene con %s"
L.DUNGEON_ASK = "Pedir"
L.DUNGEON_SHARE = "Compartir"
L.DUNGEON_ASK_TEXT = "¿Alguien puede compartirme:"
L.DUNGEON_JOURNAL = "Abrir el diario de la mazmorra"
L.DUNGEON_NONE = "No te queda ninguna misión de esta mazmorra."
L.THEME_ALLIANCE = "Alianza"
L.THEME_DWARVES = "Enanos"
L.THEME_UNDEAD = "No muertos"
L.THEME_COLOURBLIND = "Daltónicos"
L.THEME_HIGH_CONTRAST = "Alto contraste"
L.SETTINGS_NO_BACKGROUNDS = "Quitar fondos"
L.SETTINGS_NO_ORNAMENTS = "Quitar adornos"
L.ON = "sí"
L.OFF = "no"
L.THEME_UNKNOWN = "no hay ningún tema «%s». Escribe /qt theme para ver la lista."
L.VERSION = "versión %s"
L.UNKNOWN_COMMAND = "no conozco el comando «%s». Escribe /qt help para ver la lista."

-- El seguimiento
L.TRACKER_SETTINGS = "Opciones"
L.EDIT_WIDTH = "Ancho"
L.EDIT_LIST_HEIGHT = "Alto de la lista"
L.EDIT_GRIP_WIDTH = "Arrastra para hacerlo más ancho o más estrecho"
L.EDIT_GRIP_HEIGHT = "Arrastra para hacer la lista más alta o más baja"
L.EDIT_GRIP_SIZE = "Arrastra para cambiar su ancho y su alto"

-- Vistas
L.VIEW_LOG = "Registro"
L.VIEW_LEVEL = "Por nivel"
L.VIEW_ZONE = "Por zona"
L.SECTION_HERE_NAMED = "En tu zona (%s)"
L.ZONE_OTHER = "Otras"
L.SECTION_HERE = "En tu zona"
L.SECTION_REST = "En el resto del mundo"

-- Tarjetas de misión
L.CARD_READY = "Lista para entregar"
L.DETAILS_HIDE = "Ocultar los detalles de las misiones"
L.DETAILS_SHOW = "Mostrar los detalles de las misiones"
L.ROUTE_SET = "Mostrar el camino"
L.ROUTE_CLEAR = "Dejar de mostrar el camino"
L.ROUTE_NO_PLACE = "todavía no se sabe dónde se hace «%s»."
L.BANNER_TITLE = "¡Nueva quest!"
L.BANNER_TRACK = "Seguir"
L.BANNER_UNTRACK = "Dejar de seguir"
L.BANNER_MORE = "Más información"
L.BANNER_LESS = "Menos información"
L.BANNER_NEEDS = "Necesitas"
L.BANNER_ZONE = "Zona"
L.BANNER_NOTHING = "Todavía no se sabe nada más."
L.READY_ONE = "1 misión lista para entregar"
L.READY_MANY = "%d misiones listas para entregar"
L.CARD_FAILED = "Fallida"
L.CARD_TIME_LEFT = "Tiempo: %s"
L.TIMER_WARNING = "«%s»: quedan %s"
L.TIMER_MOCK = "«%s» tiene ahora %s para hacerla (simulado, para ver la cuenta atrás)."
L.TIMER_NO_QUEST = "No hay ninguna misión a la que poner tiempo: coge una antes."
L.HELP_TIMER = "pone a una misión un límite de <segundos>, para ver la cuenta atrás (otra vez para quitarlo)"
L.CARD_TRACK = "Seguir"
L.CARD_UNTRACK = "Dejar de seguir"
L.CARD_EYE_TRACKING = "Siguiendo"
L.CARD_EYE_TRACK = "Seguir"
L.DETAILS_IN_COMBAT = "los detalles de la misión no se pueden abrir en combate: vuelve a intentarlo al acabar."
L.DETAILS_GAMEPAD = "con la interfaz del mando, abre el registro de misiones con el mando."
L.CLOSE = "Cerrar"

-- Opciones
L.SETTINGS_ABOUT = "Mueve y cambia el tamaño del seguimiento en el modo edición del juego."
L.SETTINGS_HIDE_GAME_TRACKER = "Ocultar el seguimiento de misiones del juego"
L.SETTINGS_REPLACE_MAP_LOG = "Sustituir el registro de misiones del mapa"
L.SETTINGS_NEW_VERSION = "Avisarme cuando otro jugador tenga una versión más nueva"
L.SETTINGS_FADE = "Disiparse sin el ratón encima"
L.SETTINGS_FADE_TRACKED = "Disipar también las misiones que sigues"
L.SETTINGS_FADE_ALPHA = "Opacidad al disiparse"
L.SETTINGS_SCALE = "Escala"
L.SETTINGS_AFTER_COMBAT = "las opciones se abrirán al acabar el combate."

-- Los otros seguimientos
L.QUESTIE_NOTICE = "El rastreador de misiones de Questie también está activado, así que ves dos. Para quedarte solo con este, desmarca «Activar rastreador» en las opciones de Questie (Questie recarga la interfaz)."
L.QUESTIE_NOTICE_OPEN = "Abrir las opciones de Questie"
L.QUESTIE_NOTICE_OFF = "No volver a avisar"
L.QUESTIE_NOTICE_BY_HAND = "No se han podido abrir las opciones de Questie desde aquí: escribe /questie y desmarca «Activar rastreador» en su pestaña «Rastreador»."
