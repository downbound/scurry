class_name Player
extends CharacterBody2D

signal died

@export var gravity: float = 970.0 # En px/s²
@export var walk_speed: float = 400.0 # En px/s
@export var brake_decel: float = 1200.0 # En px/s²
@export var fatal_fall_height: float = 180.0 # En px

var _target: float
var _is_dead: bool = false
var _was_on_floor: bool = false
var _fall_start_y: float
var _spawn_position: Vector2


func _ready() -> void:
	_spawn_position = global_position
	respawn()


func _physics_process(delta: float) -> void:
	if _is_dead:
		return
	if not is_on_floor():
		velocity.x = 0.0
		velocity.y += gravity * delta
	else:
		var remaining := _target - global_position.x
		# La vitesse autorisée : walk_speed en croisière, et en approche la
		# vitesse maximale depuis laquelle on peut encore s'arrêter pile
		# sur la cible.
		var max_speed := minf(walk_speed, sqrt(2.0 * brake_decel * absf(remaining)))
		# remaining / delta poserait le personnage sur la cible en une seule
		# image : ce plafond attrape la dernière image et évite l'oscillation.
		velocity.x = clampf(remaining / delta, -max_speed, max_speed)

	move_and_slide()
	_check_fall()


# is_on_floor() rapporte le résultat du dernier move_and_slide() : la détection
# se fait donc après l'appel, sinon on mesure avec une image de retard.
func _check_fall() -> void:
	var on_floor := is_on_floor()
	if _was_on_floor and not on_floor:
		_fall_start_y = global_position.y
	elif on_floor and not _was_on_floor:
		# y croît vers le bas : tomber fait grandir global_position.y.
		if global_position.y - _fall_start_y > fatal_fall_height:
			die()
	_was_on_floor = on_floor


func die() -> void:
	if _is_dead:
		return
	_is_dead = true
	velocity = Vector2.ZERO
	died.emit()


# Réapparaître, c'est revenir à l'état de départ : c'est donc la même fonction
# que l'initialisation, et _ready() l'appelle plutôt que de la recopier.
func respawn() -> void:
	global_position = _spawn_position
	velocity = Vector2.ZERO
	_target = _spawn_position.x
	_fall_start_y = _spawn_position.y
	_was_on_floor = false
	_is_dead = false


func _unhandled_input(event: InputEvent) -> void:
	if _is_dead:
		return
	if event.is_action_pressed("walk_to"):
		_target = get_global_mouse_position().x
