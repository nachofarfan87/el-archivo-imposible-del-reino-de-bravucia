# scripts/systems/DialogueManager.gd
extends Panel

## Gestiona diálogos:
## - Puede cargar desde un archivo de texto (formato simple)
## - También tiene algunos diálogos internos de ejemplo

@onready var character_label: Label = $OptionsContainer/CharacterLabel
@onready var text_label: Label = $OptionsContainer/TextLabel

var current_lines: Array = []
var current_index: int = 0

# Diccionario de diálogos internos (para Desk, Door, etc.)
var dialogues := {
	"office_inbox_empty": [
		{"Personaje": "Aldo", "Texto": "Nada nuevo... por ahora."}
	],
	"office_desk_idle": [
		{"Personaje": "Aldo", "Texto": "Mi escritorio. La montaña de formularios sigue mirándome con juicio."}
	],
	"office_desk_after_notice": [
		{"Personaje": "Aldo", "Texto": "Si Marla es legalmente inexistente, ¿qué pasa con todos los formularios que firmó?"}
	],
	"office_door_cant_leave": [
		{"Personaje": "Aldo", "Texto": "No puedo irme todavía. Ni siquiera sé qué está pasando con Marla."}
	],
	"office_door_next_step": [
		{"Personaje": "Aldo", "Texto": "Tengo que ir a buscar respuestas. Esto huele a burocracia podrida."}
	]
}


func _ready() -> void:
	hide()
	set_process_input(false)
	# Esto ayuda a que el panel no robe clicks cuando está fuera de pantalla
	mouse_filter = Control.MOUSE_FILTER_STOP


# ---------- CARGA DESDE ARCHIVO ----------

func load_dialogue_from_file(path: String) -> Array:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("No se pudo cargar el archivo de diálogo: " + path)
		return []

	var content := file.get_as_text()
	file.close()

	var lines: Array = []
	var block := {
		"Personaje": "",
		"Texto": "",
		"Opciones": []
	}

	for raw_line in content.split("\n"):
		var line := raw_line.strip_edges()

		if line == "":
			continue

		if line.begins_with("ID:"):
			# Si el bloque actual ya tiene texto, lo guardamos y empezamos uno nuevo
			if block["Texto"] != "":
				lines.append(block)
				block = {"Personaje": "", "Texto": "", "Opciones": []}

		elif line.begins_with("Personaje:"):
			block["Personaje"] = line.replace("Personaje:", "").strip_edges()

		elif line.begins_with("Texto:"):
			block["Texto"] = line.replace("Texto:", "").strip_edges()

		elif line.begins_with("Opciones:"):
			# Por ahora ignoramos opciones
			continue

	# Añadir el último bloque si tiene texto
	if block["Texto"] != "":
		lines.append(block)

	return lines


func show_dialogue_from_file(path: String) -> void:
	current_lines = load_dialogue_from_file(path)
	if current_lines.is_empty():
		return

	print("Mostrando diálogo DESDE ARCHIVO: ", path)
	current_index = 0
	_show_current_line()
	show()
	set_process_input(true)


# ---------- DIÁLOGOS INTERNOS ----------

func show_dialogue(dialogue_id: String) -> void:
	if not dialogues.has(dialogue_id):
		push_warning("Diálogo no encontrado: " + dialogue_id)
		return

	print("Mostrando diálogo INTERNO: ", dialogue_id)
	current_lines = dialogues[dialogue_id]
	current_index = 0
	_show_current_line()
	show()
	set_process_input(true)


# ---------- FLUJO DE TEXTO ----------

func _show_current_line() -> void:
	if current_index >= current_lines.size():
		_end_dialogue()
		return

	var line = current_lines[current_index]
	character_label.text = str(line.get("Personaje", ""))
	text_label.text = str(line.get("Texto", ""))


func _input(event: InputEvent) -> void:
	if not visible:
		return

	if event.is_action_pressed("ui_accept") \
	or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		current_index += 1
		_show_current_line()


func _end_dialogue() -> void:
	print("Diálogo finalizado.")
	hide()
	set_process_input(false)
	current_lines = []
	current_index = 0
