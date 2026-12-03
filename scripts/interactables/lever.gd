class_name Lever
extends Interactable

@export var starts_on: bool = false
@export var on_color: Color = Color.ORANGE_RED
@export var off_color: Color = Color.ORANGE

@onready var _visual: ColorRect = $Visual

var is_on: bool

func _ready() -> void:
	super()
	is_on = starts_on
	_visual_refresh()


func reset() -> void:
	is_on = starts_on
	_visual_refresh()


func _on_interact_pressed() -> void:
	is_on = not is_on
	emit_signal("state_changed")
	_visual_refresh()


func _visual_refresh() -> void:
	if is_on:
		_visual.color = on_color
	else:
		_visual.color = off_color
