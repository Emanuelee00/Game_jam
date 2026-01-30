extends Node2D

@export var platform: PackedScene
@export var enemy: PackedScene

@export var spawn_gap_y := 180.0
@export var spawn_range_x := 260.0
@export var keep_distance := 900.0
@export var enemy_chance := 0.99
@export var enemy_offset_y := 200.0
@export var step_x: float = 160.0   # déplacement horizontal max entre 2 plateformes
var last_x: float = 0.0             # dernier X utilisé

var next_y := 0.0
var platforms: Array[Node2D] = []
var pattern := [ -200.0, 0.0, 200.0, 0.0 ]
var pattern_i := 0


@onready var cam: Camera2D = get_viewport().get_camera_2d()

func _ready() -> void:
	randomize()

	if cam == null:
		push_error("Spawner: pas de Camera2D trouvée.")
		return

	next_y = cam.global_position.y - 200.0
	last_x = cam.global_position.x

	# plateformes de départ
	for i in range(10):
		_spawn_platform()


func _process(_delta: float) -> void:
	if cam == null:
		return

	while next_y > cam.global_position.y - 1000.0:
		_spawn_platform()

	for p in platforms.duplicate():
		if p != null and p.global_position.y > cam.global_position.y + keep_distance:
			platforms.erase(p)
			p.queue_free()


func _spawn_platform() -> void:
	var obj := platform.instantiate()
	if obj == null or not (obj is Node2D):
		return

	var p := obj as Node2D
	add_child(p)

	var center_x: float = cam.global_position.x
	var x_pos: float = last_x + randf_range(-step_x, step_x)
	x_pos = clampf(x_pos, center_x - spawn_range_x, center_x + spawn_range_x)

	p.global_position = Vector2(x_pos, next_y)
	last_x = x_pos
	platforms.append(p)

	# enemy random
	if enemy != null and randf() < enemy_chance:
		var eobj := enemy.instantiate()
		if eobj != null and eobj is Node2D:
			var e := eobj as Node2D
			p.add_child(e)
			e.global_position = p.global_position + Vector2(0, -enemy_offset_y)

	next_y -= spawn_gap_y
