@tool
extends RigidBody2D

@export_range(0.25, 3.0, 0.05) var size := 1.0 : set = set_size
@export var letter := "A" : set = set_letter

@export var hover_color: Color = Color(0.37, 0.989, 0.344, 1.0)  # e.g. warm yellow
@export var hover_fade_time := 0.08                        # 0 = instant

@onready var hover_area: Area2D = $Hover
@onready var visuals: Node2D = $Visuals
@onready var col: CollisionShape2D = $CollisionShape2D
@onready var label: Label = $Visuals/Label

var hovered := false
var _base_color: Color

func _ready() -> void:
	set_size(size)
	set_letter(letter)

	# mouse hover setup
	hover_area.input_pickable = true
	hover_area.mouse_entered.connect(_on_mouse_entered)
	hover_area.mouse_exited.connect(_on_mouse_exited)
	_base_color = visuals.modulate

func _on_mouse_entered() -> void:
	hovered = true
	_set_visuals_color(hover_color)

func _on_mouse_exited() -> void:
	hovered = false
	_set_visuals_color(_base_color)

func _set_visuals_color(c: Color) -> void:
	if not visuals: return
	if hover_fade_time > 0.0:
		var t = create_tween()
		t.tween_property(visuals, "modulate", c, hover_fade_time)
	else:
		visuals.modulate = c

func set_size(v: float) -> void:
	size = v
	if visuals: visuals.scale = Vector2(size, size)
	if col: col.scale = Vector2(size, size) # (or resize shape data)
	if hover_area: hover_area.scale = Vector2(size, size)

func set_letter(s: String) -> void:
	letter = (s.strip_edges().substr(0,1)).to_upper()
	if label: label.text = letter

func _input(event: InputEvent) -> void:
	if not hovered: return
	if event is InputEventKey and event.pressed and not event.echo and event.unicode > 0:
		var ch := String.chr(event.unicode).to_upper()
		if ch == letter:
			queue_free()
