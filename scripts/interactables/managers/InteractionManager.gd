# scripts/interactables/managers/InteractionManager.gd
extends Node2D

##
## Manager de interacciones:
## - Escucha clic izquierdo del ratón
## - Detecta si el clic fue sobre un objeto del grupo "Interactable"
## - Manda a Aldo a la posición de interacción del objeto
## - Cuando Aldo llega, llama a interact() del objeto
##

@export var player: CharacterBody2D    # Arrastra aquí el nodo Aldo desde la escena

var current_interaction_object: Area2D = null
var walk_line_y: float = 0.0


func _ready() -> void:
	if player:
		walk_line_y = player.global_position.y
		player.arrived_to_target.connect(_on_player_arrived)
	else:
		push_warning("InteractionManager: 'player' no está asignado en el inspector.")


func _unhandled_input(event: InputEvent) -> void:
	# Escuchamos clic izquierdo del mouse
	if event is InputEventMouseButton \
	and event.button_index == MOUSE_BUTTON_LEFT \
	and event.pressed:
		_handle_click(event.position)


func _handle_click(mouse_pos: Vector2) -> void:
	# 1) Usamos una query puntual para ver si clicamos un Area2D
	var space_state := get_world_2d().direct_space_state
	var query := PhysicsPointQueryParameters2D.new()
	query.position = mouse_pos
	query.collide_with_areas = true

	var results: Array = space_state.intersect_point(query, 32)

	for item in results:
		# item es un Dictionary → sacamos el collider y lo casteamos a Area2D
		var obj: Area2D = item["collider"] as Area2D
		if obj and obj.is_in_group("Interactable"):
			current_interaction_object = obj

			var target_position: Vector2
			if obj.has_method("get_interaction_position"):
				target_position = obj.get_interaction_position()
			else:
				target_position = obj.global_position

			# Mantenemos la línea horizontal de caminata
			target_position.y = walk_line_y

			player.move_to_position(target_position)
			return    # ya encontramos un interactuable, no seguimos

	# 2) Si no clickeamos ningún interactuable → mover a Aldo en el suelo
	current_interaction_object = null
	var ground_target := Vector2(mouse_pos.x, walk_line_y)
	player.move_to_position(ground_target)


func _on_player_arrived() -> void:
	# Se llama cuando Aldo emite arrived_to_target
	if current_interaction_object and current_interaction_object.has_method("interact"):
		current_interaction_object.interact()

	current_interaction_object = null
