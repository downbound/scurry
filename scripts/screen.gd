class_name Screen
extends Node2D

@export var width: float = 1920.0 # En px
@export var exit_band: float = 240.0 # En px

@onready var _exit: ColorRect = $Exit
@onready var _spawn_point: Marker2D = $SpawnPoint

func get_spawn_position() -> Vector2:
	return _spawn_point.global_position


## Abscisse du bord gauche de la bande : là où la caméra s'arrête.
func get_exit_x() -> float:
	return global_position.x + width - exit_band

## Le rectangle à atteindre, en coordonnées globales.
func get_exit_rect() -> Rect2:
	return Rect2(_exit.global_position, _exit.size)

## Affiche ou masque le rectangle de sortie. C'est le niveau qui décide.
func set_exit_visible(value: bool) -> void:
	_exit.visible = value
