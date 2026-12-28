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
L.HELP_QUESTS = "lista las misiones tal como las lee el seguimiento (para comprobarlo)"
L.VERSION = "versión %s"
L.UNKNOWN_COMMAND = "no conozco el comando «%s». Escribe /qt help para ver la lista."

-- El seguimiento
L.TRACKER_SETTINGS = "Opciones"
L.EDIT_WIDTH = "Ancho"
L.EDIT_LIST_HEIGHT = "Alto de la lista"
L.EDIT_GRIP_WIDTH = "Arrastra para hacerlo más ancho o más estrecho"
L.EDIT_GRIP_HEIGHT = "Arrastra para hacer la lista más alta o más baja"
L.EDIT_GRIP_SIZE = "Arrastra para cambiar su ancho y su alto"

-- Tarjetas de misión
L.CARD_READY = "Lista para entregar"
L.CARD_FAILED = "Fallida"
L.CARD_TRACK = "Seguir"
L.CARD_UNTRACK = "Dejar de seguir"
L.CARD_ABANDON = "Abandonar"
L.CARD_ABANDON_CONFIRM = "¿Abandonar «%s»?"
L.CANCEL = "Cancelar"
