extends Area2D

##
## Script base para todos los objetos interactivos del juego.
## - Se adjunta a nodos Area2D (Inbox, Desk, Door, etc.)
## - Define un punto de interacción (interaction_point)
## - Se añade a los grupos "Interactable" y "interactive"
## - Emite una señal interaction_requested(interaction_id) cuando se llama a interact()
##

signal interaction_requested(interaction_id: String)

# Nodo donde Aldo debe pararse para interactuar
@export var interaction_point: Node2D

# Radio opcional (por si más adelante quieres comprobar distancia)
@export var interaction_radius: float = 32.0

# ID que usará OfficeAldo.gd para saber qué lógica disparar ("inbox", "desk", "door", etc.)
@export var interaction_id: String = ""


func _ready() -> void:
	# Aseguramos que está en los grupos que usan otros sistemas
	if not is_in_group("Interactable"):
		add_to_group("Interactable")    # Lo usa InteractionManager.gd

	if not is_in_group("interactive"):
		add_to_group("interactive")     # Lo usa OfficeAldo.gd (tu sistema viejo)

	# Solo para debug
	if interaction_id == "":
		print("⚠ Interactable sin interaction_id en: ", name)


func get_interaction_position() -> Vector2:
	##
	## Devuelve la posición global donde debe pararse Aldo.
	## Si hay un interaction_point asignado, usamos su posición.
	## Si no, usamos la posición del propio nodo.
	##
	## IMPORTANTE: Usamos global_position para evitar que Aldo camine
	## a coordenadas locales (como 0,0) relativas al padre.
	##
	if interaction_point:
		return interaction_point.global_position
	return global_position


func interact() -> void:
	##
	## Esta función la llama el InteractionManager o OfficeAldo cuando Aldo llega al objeto.
	## En vez de hacer la lógica aquí, emitimos una señal con interaction_id,
	## que es lo que espera OfficeAldo.gd en _on_interaction_requested().
	##
	if interaction_id != "":
		emit_signal("interaction_requested", interaction_id)
	else:
		print("Interacción base sin interaction_id en: ", name)
