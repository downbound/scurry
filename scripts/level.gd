extends Node2D

@export var death_delay: float = 0.6 # En s
@export var reset_button: Button

@onready var _player: Player = $Player
@onready var _camera: Camera2D = $Camera2D
@onready var _screens: Node2D = $Screens

var _current_index: int = 0
var _respawn_pending: bool = false

func _ready() -> void:
	_player.died.connect(_on_player_died)
	reset_button.pressed.connect(restart)
	_enter_screen(0)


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

# La caméra d'un écran s'aligne sur le bord gauche de la bande qui y mène.
# Le premier n'en a pas : elle s'aligne alors sur son propre bord gauche.
func _camera_x_for(index: int) -> float:
	if index == 0:
		return (_screens.get_child(0) as Screen).global_position.x
	return (_screens.get_child(index - 1) as Screen).get_exit_x()
