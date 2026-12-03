@abstract
class_name Interactable
extends Area2D

## Émis quand l'état de l'objet change, quelle que soit la nature de cet état.
signal state_changed


func _ready() -> void:
	input_pickable = true
	add_to_group("resettable")
	input_event.connect(_on_input_event)


## Revenir à l'état initial, sans rien émettre.
@abstract func reset() -> void


## Appelée quand le joueur presse le bouton d'interaction sur cet objet.
@abstract func _on_interact_pressed() -> void


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event.is_action_pressed("interact"):
		_on_interact_pressed()
