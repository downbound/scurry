@tool
class_name Ground
extends StaticBody2D

@export var size: Vector2 = Vector2(20.0, 20.0): # En px
	set(value):
		size = value
		_update_size()


func _ready() -> void:
	_update_size()


func _update_size() -> void:
	var shape_node := get_node_or_null(^"CollisionShape2D") as CollisionShape2D
	var visual := get_node_or_null(^"Visual") as ColorRect
	if shape_node == null or visual == null:
		return
	# Une forme neuve par instance : jamais de Make Unique à faire.
	shape_node.position = Vector2.ZERO
	var rect := RectangleShape2D.new()
	rect.size = size
	shape_node.shape = rect
	# La forme est centrée sur le nœud, le ColorRect part de sa position :
	# d'où le décalage d'une demi-taille.
	visual.size = size
	visual.position = -size / 2.0
