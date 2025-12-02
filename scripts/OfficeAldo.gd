# scripts/OfficeAldo.gd
extends Node2D

## Controla la lógica de la Oficina de Aldo:
## - Conecta los objetos interactivos (grupo "interactive")
## - Maneja el flujo de diálogos
## - Procesa el clic del mouse:
##     * Si clicas un objeto interactivo → Aldo camina hasta él y luego interactúa
##     * Si clicas el suelo → Aldo camina en una línea horizontal

@onready var dialogue_manager = $DialogueLayer/DialoguePanel
@onready var aldo: CharacterBody2D = $Aldo

var inbox_checked: bool = false
var has_seen_marla_notice: bool = false

var walk_line_y: float = 0.0                    # Y fija donde camina Aldo
var current_interaction_object: Area2D = null   # Último objeto clickeado (si hay)


func _ready() -> void:
	print("OfficeAldo READY -> conectando objetos interactivos...")
	walk_line_y = aldo.global_position.y

	# Conectamos la señal de llegada de Aldo
	aldo.arrived_to_target.connect(_on_aldo_arrived)

	# Conectamos los interactuables (Inbox, Desk, Door, etc.)
	_connect_interactive_objects()


func _connect_interactive_objects() -> void:
	print("Buscando objetos interactivos...")

	var list = get_tree().get_nodes_in_group("interactive")
	print("Encontrados: ", list.size())

	for node in list:
		print("Intentando conectar: ", node.name)
		if node.has_signal("interaction_requested"):
			node.connect("interaction_requested", Callable(self, "_on_interaction_requested"))
			print("   ✔ Conectado")
		else:
			print("   ✘ NO tiene señal")


func _on_interaction_requested(interaction_id: String) -> void:
	var id := interaction_id.to_lower()
	print("Interacción recibida desde: ", id)
	match id:
		"inbox":
			_handle_inbox_interaction()
		"desk":
			_handle_desk_interaction()
		"door":
			_handle_door_interaction()
		_:
			print("Interacción no reconocida: ", id)


# -----------------------
#  CLIC PARA MOVER A ALDO
# -----------------------
func _unhandled_input(event: InputEvent) -> void:
	# Solo nos interesan clicks del botón izquierdo
	if event is InputEventMouseButton \
	and event.button_index == MOUSE_BUTTON_LEFT \
	and event.pressed:

		# Si el diálogo está visible, no movemos a Aldo
		if dialogue_manager.visible:
			return

		var mouse_pos: Vector2 = event.position
		_handle_click(mouse_pos)


func _handle_click(mouse_pos: Vector2) -> void:
	# 1) Raycast en la posición del mouse para ver si tocamos un Area2D
	var space_state := get_world_2d().direct_space_state
	var query := PhysicsPointQueryParameters2D.new()
	query.position = mouse_pos
	query.collide_with_areas = true

	var results: Array = space_state.intersect_point(query, 32)

	# 🔧 NUEVO: buscamos el interactuable MÁS CERCANO AL CLIC
	var best_obj: Area2D = null
	var best_dist := INF

	for item in results:
		var obj: Area2D = item["collider"] as Area2D
		if obj and obj.is_in_group("Interactable"):
			var dist := (mouse_pos - obj.global_position).length()
			if dist < best_dist:
				best_dist = dist
				best_obj = obj

	if best_obj:
		print("Click sobre interactuable: ", best_obj.name)
		current_interaction_object = best_obj

		var target_position: Vector2
		if best_obj.has_method("get_interaction_position"):
			target_position = best_obj.get_interaction_position()
		else:
			target_position = best_obj.global_position

		# Usamos X del punto de interacción y Y de la línea de caminata
		target_position = Vector2(target_position.x, walk_line_y)

		aldo.move_to_position(target_position)
		return

	# 2) Si no se clicó ningún interactuable → mover a Aldo en el suelo
	current_interaction_object = null
	var ground_target := Vector2(mouse_pos.x, walk_line_y)
	print("Click en suelo, moviendo a Aldo hacia: ", ground_target)
	aldo.move_to_position(ground_target)


# -----------------------
#  CUANDO ALDO LLEGA AL DESTINO
# -----------------------
func _on_aldo_arrived() -> void:
	if current_interaction_object and current_interaction_object.has_method("interact"):
		print("Aldo llegó a ", current_interaction_object.name, " → interact()")
		current_interaction_object.interact()

	current_interaction_object = null


# -----------------------
#  INTERACCIONES (DIÁLOGOS)
# -----------------------
func _handle_inbox_interaction() -> void:
	if not inbox_checked:
		inbox_checked = true
		has_seen_marla_notice = true
		print("Mostrando diálogo de NOTIFICACIÓN DE MARLA (archivo).")
		dialogue_manager.show_dialogue_from_file("res://resources/dialogs/office_intro_aldomarla.txt")
	else:
		print("Mostrando diálogo de BANDEJA VACÍA.")
		dialogue_manager.show_dialogue("office_inbox_empty")


func _handle_desk_interaction() -> void:
	if not has_seen_marla_notice:
		print("Mostrando diálogo de ESCRITORIO antes de la noticia.")
		dialogue_manager.show_dialogue("office_desk_idle")
	else:
		print("Mostrando diálogo de ESCRITORIO después de la noticia.")
		dialogue_manager.show_dialogue("office_desk_after_notice")


func _handle_door_interaction() -> void:
	if not has_seen_marla_notice:
		print("Mostrando diálogo de PUERTA (no puede salir aún).")
		dialogue_manager.show_dialogue("office_door_cant_leave")
	else:
		print("Mostrando diálogo de PUERTA (siguiente paso).")
		dialogue_manager.show_dialogue("office_door_next_step")
		# Más adelante: aquí cargaremos la siguiente escena
