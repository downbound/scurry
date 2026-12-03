class_name Door
extends AnimatableBody2D

@export var controlled_by: Lever
@export var slide_distance: float = 160.0 # En px, descente pour s'effacer
@export var slide_duration: float = 0.4 # En s

var _closed_y: float
var _slide_tween: Tween


func _ready() -> void:
	add_to_group("resettable")
	_closed_y = position.y
	controlled_by.state_changed.connect(_on_lever_changed)
	_apply(controlled_by.starts_on, false)


# On lit starts_on et non is_on : l'ordre de parcours du groupe resettable
# n'est pas garanti, et starts_on ne change jamais.
func reset() -> void:
	_apply(controlled_by.starts_on, false)


func _on_lever_changed() -> void:
	_apply(controlled_by.is_on, true)


func _apply(is_open: bool, animated: bool) -> void:
	# Une animation en cours doit mourir avant qu'une autre ne commence.
	if _slide_tween != null and _slide_tween.is_valid():
		_slide_tween.kill()

	var target_y := _closed_y
	if is_open:
		target_y += slide_distance

	if not animated:
		position.y = target_y
		return

	_slide_tween = create_tween()
	# Un corps physique animé depuis la boucle de rendu tremble.
	_slide_tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_slide_tween.tween_property(self, "position:y", target_y, slide_duration)
