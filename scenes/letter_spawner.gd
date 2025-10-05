extends Node2D

@export var spawn_scene: PackedScene
@export var running: bool = true

@export_range(0.05, 10.0, 0.05) var min_delay := 0.3
@export_range(0.05, 10.0, 0.05) var max_delay := 1.2

@export var use_markers := false
@export var area_size: Vector2 = Vector2(400, 300)
@export var markers: Array[Node2D] = []

@export var random_letter := true
@export var letter_pool_str := "QWERTASDFGZXCVB"

@export var max_alive := 30
var _alive := 0

@export var random_rotation := true
@export var random_scale := true
@export var scale_range := Vector2(0.8, 1.3)
@export var random_mass := true
@export var mass_range := Vector2(.1, 1.5)

var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	if spawn_scene:
		_spawn_loop()
	else:
		push_warning("Spawner has no spawn_scene set.")

func _exit_tree() -> void:
	running = false

func _random_point_in_area() -> Vector2:
	return Vector2(
		rng.randf_range(-area_size.x * 0.5, area_size.x * 0.5),
		rng.randf_range(-area_size.y * 0.5, area_size.y * 0.5)
	)

func _pick_spawn_position() -> Vector2:
	if use_markers and markers.size() > 0:
		var m: Node2D = markers[rng.randi_range(0, markers.size() - 1)]
		return m.global_position
	return global_position + _random_point_in_area()

func _apply_random_props(node: Node) -> void:
	if node is Node2D:
		if random_rotation:
			node.rotation = rng.randf_range(0.0, TAU)
		if random_scale:
			var s = rng.randf_range(scale_range.x, scale_range.y)
			node.size = s
	if random_mass:
		node.gravity_scale = rng.randf_range(mass_range.x, mass_range.y)
	if random_letter:
		var i = rng.randi_range(0, letter_pool_str.length()-1)
		node.letter = letter_pool_str.substr(i, 1)
	if node.has_method("setup_from_spawner"):
		node.call("setup_from_spawner", {"rng": rng})

func _on_child_freed(_n: Node) -> void:
	_alive = max(_alive - 1, 0)

func _spawn_loop() -> void:
	while running:
		var dt = rng.randf_range(min_delay, max_delay)
		await get_tree().create_timer(dt).timeout

		if not running or _alive >= max_alive:
			continue

		var obj := spawn_scene.instantiate()
		if obj is Node2D:
			(obj as Node2D).global_position = _pick_spawn_position()
		add_child(obj)
		_apply_random_props(obj)

		_alive += 1
		obj.tree_exited.connect(_on_child_freed.bind(obj))
