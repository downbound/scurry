class_name Player
extends CharacterBody2D

signal died

@export var gravity: float = 970.0 # En px/s²
@export var walk_speed: float = 400.0 # En px/s
@export var brake_decel: float = 1200.0 # En px/s²
@export var fatal_fall_height: float = 180.0 # En px
@export var blink_count: int = 5
@export var blink_duration: float = 1.0 # En s, durée totale du clignotement
@export var step_height: float = 15.0 # En px, marche franchissable sans saut

var _target: float
var _is_dead: bool = false
var _was_on_floor: bool = false
var _fall_start_y: float
var spawn_position: Vector2
var _blink_tween: Tween
var _is_frozen: bool = false


func _ready() -> void:
	# Défaut écrasé par le niveau ; garde le personnage lançable seul.
	spawn_position = global_position
	floor_snap_length = step_height
	respawn()


func _physics_process(delta: float) -> void:
	if _is_dead or _is_frozen:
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
	
	_try_step_up(delta)
	move_and_slide()
	_carry_target(delta)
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
	global_position = spawn_position
	velocity = Vector2.ZERO
	_target = spawn_position.x
	_fall_start_y = spawn_position.y
	_was_on_floor = false
	_is_dead = false


func _unhandled_input(event: InputEvent) -> void:
	if _is_dead or _is_frozen:
		return
	if event.is_action_pressed("walk_to"):
		_target = get_global_mouse_position().x


func blink() -> void:
	# Deux tweens sur la même propriété se battent, et le personnage peut
	# rester semi-transparent : on tue le précédent s'il tourne encore.
	if _blink_tween != null and _blink_tween.is_valid():
		_blink_tween.kill()

	# Un clignotement, c'est une extinction puis un rallumage : d'où le ×2.
	var half := blink_duration / (blink_count * 2.0)
	_blink_tween = create_tween().set_loops(blink_count)
	_blink_tween.tween_property(self, "modulate:a", 0.2, half)
	_blink_tween.tween_property(self, "modulate:a", 1.0, half)

# Trois questions au moteur, aucun déplacement : y a-t-il une marche basse
# devant, et puis-je la monter ?
func _try_step_up(delta: float) -> void:
	if is_zero_approx(velocity.x):
		return

	var motion := Vector2(velocity.x * delta, 0.0)
	if not test_move(global_transform, motion):
		return # rien ne bloque

	var lift := Vector2(0.0, -step_height)
	if test_move(global_transform, lift):
		return # pas la place de se soulever

	if test_move(global_transform.translated(lift), motion):
		return # toujours bloqué une fois soulevé : vrai mur, pas une marche

	global_position += lift

# L'ordre de marche voyage avec le sol : une cible donnée sur une plateforme
# reste au même endroit de la plateforme, et non du monde.
func _carry_target(delta: float) -> void:
	if is_on_floor():
		_target += get_platform_velocity().x * delta

# Geler, c'est trois gestes indissociables : on s'arrête, on oublie l'ordre en
# cours — sinon le personnage repart tout seul au dégel — et on devient sourd.
func freeze() -> void:
	_is_frozen = true
	velocity = Vector2.ZERO
	_target = global_position.x


func unfreeze() -> void:
	_is_frozen = false
