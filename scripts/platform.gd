class_name Platform
extends AnimatableBody2D

@export var rail_offset: Vector2 = Vector2(400, 0) # En px, de l'extrémité A vers B
@export_range(0.0, 1.0) var starts_at: float = 0.0
@export var max_drag_speed: float = 600.0 # En px/s

@onready var _visual: ColorRect = $Visual
@onready var _rail_line: Line2D = $Rail

var _rail_a: Vector2
var _rail_b: Vector2
var _is_dragging: bool = false


func _ready() -> void:
	input_pickable = true
	add_to_group("resettable")
	input_event.connect(_on_input_event)
	_rail_a = global_position
	_rail_b = _rail_a + rail_offset
	_rail_line.z_as_relative = false
	_rail_line.z_index = 0
	
		# Le rail ne coulisse pas avec la plateforme : top_level le détache de la
	# transformation du parent, et ses points sont donc en coordonnées globales.
	_rail_line.top_level = true
	_rail_line.position = Vector2.ZERO
	_rail_line.points = PackedVector2Array([_rail_a, _rail_b])
	_rail_line.width = 24.0
	_rail_line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	_rail_line.end_cap_mode = Line2D.LINE_CAP_ROUND
	_rail_line.default_color = _visual.color.darkened(0.55)
	
	reset()


func reset() -> void:
	_is_dragging = false
	global_position = _rail_a.lerp(_rail_b, starts_at)


# L'appui est un événement, et il ne compte que sur la plateforme elle-même.
func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event.is_action_pressed("interact"):
		_is_dragging = true


func _physics_process(delta: float) -> void:
	if not _is_dragging:
		return
	# Le maintien est un état : on l'interroge. Le relâchement peut très bien
	# arriver loin de la plateforme, d'où la lecture globale.
	if not Input.is_action_pressed("interact"):
		_is_dragging = false
		return
	
	var d := _rail_b - _rail_a
	var p := get_global_mouse_position()
	# Projection du curseur sur le rail, ramenée à une fraction du segment.
	var t := clampf((p - _rail_a).dot(d) / d.length_squared(), 0.0, 1.0)
	var target := _rail_a + d * t
	
	global_position = global_position.move_toward(target, max_drag_speed * delta)
