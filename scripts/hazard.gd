@tool
class_name Hazard
extends Area2D

@export var size: Vector2 = Vector2(200.0, 200.0): # En px
	set(value):
		size = value
		_update_shape()


func _ready() -> void:
	_update_shape()
	if Engine.is_editor_hint():
		return
	body_entered.connect(_on_body_entered)


func _update_shape() -> void:
	# Le setter peut se déclencher avant que les enfants n'existent, au
	# chargement de la scène : sans cette garde, on planterait l'éditeur.
	var node := get_node_or_null(^"CollisionShape2D") as CollisionShape2D
	if node == null:
		return
	# Une forme neuve par instance : jamais de partage à surveiller.
	var rect := RectangleShape2D.new()
	rect.size = size
	node.shape = rect


func _on_body_entered(body: Node2D) -> void:
	# Le masque ne laisse passer que le calque player.
	(body as Player).die()
