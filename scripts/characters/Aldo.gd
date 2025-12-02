# scripts/characters/Aldo.gd
extends CharacterBody2D

##
## Controla el movimiento básico de Aldo:
## - Se mueve hacia una posición objetivo
## - Usa una velocidad constante
## - Emite una señal cuando llega al destino
##

signal arrived_to_target    # Señal que usará el InteractionManager

@export var move_speed: float = 200.0

var target_position: Vector2
var is_moving: bool = false


func _ready() -> void:
	# Empezamos sin movernos; el objetivo es la posición inicial
	target_position = global_position
	is_moving = false


func _physics_process(delta: float) -> void:
	if not is_moving:
		velocity = Vector2.ZERO
		return

	var direction: Vector2 = target_position - global_position

	# Si estamos muy cerca del objetivo, paramos
	if direction.length() < 4.0:
		global_position = target_position
		velocity = Vector2.ZERO
		is_moving = false

		emit_signal("arrived_to_target")   # ⚡ Se avisa al sistema que Aldo llegó
		return

	# Movimiento normal hacia el objetivo
	velocity = direction.normalized() * move_speed
	move_and_slide()


func move_to_position(new_target: Vector2) -> void:
	##
	## Llama a este método desde cualquier parte del juego para mover a Aldo.
	## Ejemplo: player.move_to_position(Vector2(300, 200))
	##
	target_position = new_target
	is_moving = true
