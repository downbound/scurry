extends Node2D

@export var death_delay: float = 0.6 # En s
@export var reset_button: Button
@export var slide_duration: float = 0.8 # En s
@export var exit_margin: float = 60.0 # En px, demi-largeur du corps

@onready var _player: Player = $Player
@onready var _camera: Camera2D = $Camera2D
@onready var _screens: Node2D = $Screens

var _current_index: int = 0
var _respawn_pending: bool = false
var _is_sliding: bool = false


func _ready() -> void:
	_player.died.connect(_on_player_died)
	reset_button.pressed.connect(restart)
	_enter_screen(0)


func _physics_process(_delta: float) -> void:
	if _is_sliding or _current_index >= _screens.get_child_count() - 1:
		return
	# Rétréci d'une demi-largeur de corps : le centre n'y entre que lorsque
	# le personnage est entièrement dans la zone.
	var inner := _current_screen().get_exit_rect().grow_individual(
		-exit_margin, 0.0, -exit_margin, 0.0)
	if inner.has_point(_player.global_position):
		_advance()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		restart()


func _on_player_died() -> void:
	_respawn_pending = true
	await get_tree().create_timer(death_delay).timeout
	if not _respawn_pending:
		return # un redémarrage manuel est passé devant pendant l'attente
	_respawn_pending = false
	_reset_scene()

# Reinitialisation de la scène via input ou bouton
func restart() -> void:
	if _is_sliding:
		return
	_respawn_pending = false
	_reset_scene()


func _reset_scene() -> void:
	get_tree().call_group("resettable", "reset")
	_player.respawn()
	_player.blink()

func _current_screen() -> Screen:
	return _screens.get_child(_current_index) as Screen


# Pose la caméra et le personnage sur un écran, sans transition.
func _enter_screen(index: int) -> void:
	_current_index = index
	_camera.position.x = _camera_x_for(index)
	_player.spawn_position = _current_screen().get_spawn_position()
	_player.respawn()
	_refresh_exits()
	
# La caméra d'un écran s'aligne sur le bord gauche de la bande qui y mène.
# Le premier n'en a pas : elle s'aligne alors sur son propre bord gauche.
func _camera_x_for(index: int) -> float:
	if index == 0:
		return (_screens.get_child(0) as Screen).global_position.x
	return (_screens.get_child(index - 1) as Screen).get_exit_x()


func _advance() -> void:
	_is_sliding = true
	_player.freeze()
	# Ce qui est en poche est acquis au franchissement, pas au ramassage.
	get_tree().call_group("validatable", "validate")

	_current_index += 1
	_player.spawn_position = _current_screen().get_spawn_position()

	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_camera, "position:x",
		_camera_x_for(_current_index), slide_duration)
	# La caméra part à cette image : le changement se fond dans le mouvement.
	_refresh_exits()
	await tween.finished

	_is_sliding = false
	_player.unfreeze()

# La sortie visible est celle de l'écran courant, et seulement s'il existe un
# écran suivant : au bout du niveau, elle ne mènerait nulle part.
func _refresh_exits() -> void:
	for i in _screens.get_child_count():
		var screen := _screens.get_child(i) as Screen
		screen.set_exit_visible(i == _current_index)
