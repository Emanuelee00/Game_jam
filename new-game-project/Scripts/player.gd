extends CharacterBody2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var cam: Camera2D = get_viewport().get_camera_2d()
@onready var muzzle: Marker2D = $Muzzle

@export var base_speed: float = 200.0
@export var jump_velocity := -700.0
@export var gravity := 1200.0
@export var fall_limit_from_camera := 800.0

@export var projectile_scene: PackedScene
@export var shoot_cooldown := 0.25


@onready var mask_sprite: Sprite2D = $MaskSprite

@export var pixels_per_point := 32.0  # 32 pixel = 1 punto (≈ 1 metro)
var speed: float
var can_shoot := true
var facing := 1 # 1 = droite, -1 = gauche
var can_double_jump: bool = false
var can_dash: bool = false
var has_shield: bool = false
var jump_mult: float = 1.0
var max_jumps: int = 1
var jumps_done: int = 0

var is_dashing: bool = false
var dash_speed_mult: float = 2.0
var dash_time: float = 0.12
var dash_cooldown: float = 0.8
var dash_ready: bool = true

var shoot_cooldown_base: float
var last_record_y: float

var MASK_TEXTURES := {
	1: preload("res://Assets/Sprites/Masks/mask_6.png"),
	2: preload("res://Assets/Sprites/Masks/mexican/lucha_mask_9.png"),
	3: preload("res://Assets/Sprites/Masks/mask_3.png"),
	4: preload("res://Assets/Sprites/Masks/mexican/lucha_mask_3.png"),
	5: preload("res://Assets/Sprites/Masks/mask_5.png"),
}

func _ready() -> void:
	shoot_cooldown_base = shoot_cooldown
	last_record_y = global_position.y

	apply_mask(Global.selected_mask_id)
	apply_mask_powers(Global.selected_mask_id)


func apply_mask(id: int) -> void:
	if MASK_TEXTURES.has(id):
		mask_sprite.texture = MASK_TEXTURES[id]
	else:
		mask_sprite.texture = null


func apply_mask_powers(mask_id: int) -> void:
	var data := Global.get_mask_data(mask_id)

	speed = base_speed * float(data["speed_mult"])

	jump_mult = float(data["jump_mult"])
	can_double_jump = bool(data["double_jump"])
	max_jumps = 2 if can_double_jump else 1

	can_dash = bool(data["dash"])
	dash_speed_mult = float(data["dash_speed_mult"])
	dash_time = float(data["dash_time"])
	dash_cooldown = float(data["dash_cooldown"])

	has_shield = bool(data["shield"])

	shoot_cooldown = shoot_cooldown_base * float(data["shoot_cooldown_mult"])

	print("Mask:", data["name"], "speed:", speed, "jumps:", max_jumps)


func _shoot() -> void:
	if projectile_scene == null:
		push_error("Player: projectile_scene non assignée dans l'Inspector.")
		return

	can_shoot = false

	var p := projectile_scene.instantiate() as Area2D
	get_tree().current_scene.add_child(p)
	p.global_position = muzzle.global_position

	# ✅ direction selon facing
	p.direction = Vector2.RIGHT * facing

	await get_tree().create_timer(shoot_cooldown).timeout
	can_shoot = true


func _start_dash() -> void:
	is_dashing = true
	dash_ready = false
	velocity.x = facing * speed * dash_speed_mult

	await get_tree().create_timer(dash_time).timeout
	is_dashing = false

	await get_tree().create_timer(dash_cooldown).timeout
	dash_ready = true


func take_damage(amount: int) -> void:
	if has_shield:
		has_shield = false
		print("Shield absorbed damage")
		return

	print("Player damaged:", amount)


func _update_height_score() -> void:
	# se il player è salito più in alto di prima
	if global_position.y < last_record_y:
		var delta_height := last_record_y - global_position.y

		# quanti "metri" (pixel) ha fatto
		var points := int(delta_height / pixels_per_point)

		if points > 0:
			Global.add_score(points)
			last_record_y -= points * pixels_per_point


func _physics_process(delta: float) -> void:
	# gravità
	velocity.y += gravity * delta

	# reset salti quando tocchi terra
	if is_on_floor():
		jumps_done = 0

	# movimento orizzontale
	var dir := Input.get_axis("left", "right")

	if not is_dashing:
		velocity.x = dir * speed

	# direzione
	if dir > 0:
		facing = 1
	elif dir < 0:
		facing = -1

	# salto (normale + doppio + alto)
	if Input.is_action_just_pressed("jump") and jumps_done < max_jumps:
		velocity.y = jump_velocity * jump_mult
		jumps_done += 1

	# dash (PRIMA di move_and_slide)
	if can_dash and dash_ready and Input.is_action_just_pressed("dash"):
		_start_dash()

	# posizione del muzzle
	muzzle.position.x = abs(muzzle.position.x) * facing

	# sparo
	if Input.is_action_just_pressed("shoot") and can_shoot:
		_shoot()

	move_and_slide()
	_update_animation(dir)

	# morte per caduta
	if cam != null and global_position.y > cam.global_position.y + fall_limit_from_camera:
		get_tree().reload_current_scene()
	
	_update_height_score()


func _update_animation(dir: float) -> void:
	if not is_on_floor():
		if velocity.y < 0.0 and animated_sprite.sprite_frames.has_animation("jump"):
			animated_sprite.play("jump")
		elif velocity.y >= 0.0 and animated_sprite.sprite_frames.has_animation("fall"):
			animated_sprite.play("fall")
		return

	if dir > 0.0:
		if animated_sprite.sprite_frames.has_animation("run_right"):
			animated_sprite.play("run_right")
		elif animated_sprite.sprite_frames.has_animation("run"):
			animated_sprite.play("run")
	elif dir < 0.0:
		if animated_sprite.sprite_frames.has_animation("run_left"):
			animated_sprite.play("run_left")
		elif animated_sprite.sprite_frames.has_animation("run"):
			animated_sprite.play("run")
	else:
		if animated_sprite.sprite_frames.has_animation("idle"):
			animated_sprite.play("idle")
