@tool
extends RigidBody2D

@export_range(0.25, 3.0, 0.05) var size := 1.0 : set = set_size

@onready var visuals: Node2D = $Visuals
@onready var col: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	set_size(size)  # apply on instantiate

func set_size(v: float) -> void:
	size = v
	if visuals:
		visuals.scale = Vector2(size, size)
	if col:
		col.scale = Vector2(size, size)
