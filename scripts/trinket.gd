class_name Trinket
extends Area2D

@export_range(0.0, 1.0) var ghost_alpha: float = 0.25

var is_in_pocket: bool = false
var is_validated: bool = false

@onready var _visual: ColorRect = $Visual

func _ready() -> void:
	add_to_group("resettable")
	body_entered.connect(_on_body_entered)
	reset()
	


func _on_body_entered(_body: Node2D) -> void:
	is_in_pocket = true
	modulate.a = 0.0
	set_deferred("monitoring", false)


func reset() -> void:
	is_in_pocket = false
	if is_validated:
		# Déjà acquis : il reste en fantôme, mais ne se ramasse plus.
		modulate.a = ghost_alpha
		_visual.color = Color.AQUA
		set_deferred("monitoring", false)
	else:
		modulate.a = 1.0
		set_deferred("monitoring", true)
