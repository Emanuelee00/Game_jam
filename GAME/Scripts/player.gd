extends CharacterBody2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var cam: Camera2D = get_viewport().get_camera_2d()
@onready var muzzle: Marker2D = $AnimatedSprite2D/Muzzle
@onready var mask_sprite: Sprite2D = $AnimatedSprite2D/MaskSprite  
@onready var mask_anchor: Marker2D = $AnimatedSprite2D/MaskAnchor
@onready var mask_anchor_weapon: Marker2D = $AnimatedSprite2D/MaskAnchorWeapon


# Base movement
@export var base_speed: float = 200.0
@export var jump_velocity: float = -700.0
@export var gravity: float = 1200.0
@export var fall_limit_from_camera: float = 800.0

# Jetpack + air control (dal nuovo)
@export var jetpack_force: float = -400.0
@export var air_friction: float = 0.97
var jumped_this_frame := false

#Mask
@export var mask_offset_x: float = 150.0
@export var mask_skew_amount: float = 0.4
@export var mask_rotation_deg: float = 5

# Scoring (altezza)
@export var pixels_per_point: float = 32.0

#Projectile
@export var projectile_scene: PackedScene
@export var shoot_cooldown: float = 0.25
@export var bullet_offset := Vector2(50, 0)
@export var special_projectile_scene: PackedScene
@export var special_every: int = 5

var shots_fired: int = 0




# Weapon toggle (dal nuovo)
var weapon: bool = false

# State / powers
var speed: float
var can_shoot := true
var facing := 1 # 1 = right, -1 = left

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

var muzzle_offset_x := 0.0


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
	muzzle_offset_x = abs(muzzle.position.x)
	
	apply_mask(Global.selected_mask_id)
	apply_mask_powers(Global.selected_mask_id)
	Global.mask_changed.connect(_on_mask_changed)




func _on_mask_changed(new_id: int) -> void:
	apply_mask(new_id)
	apply_mask_powers(new_id)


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
		push_error("Player: projectile_scene non assegnata nell'Inspector.")
		return

	shots_fired += 1
	var use_special := (special_projectile_scene != null and shots_fired % special_every == 0)

	var scene_to_spawn: PackedScene = special_projectile_scene if use_special else projectile_scene

	can_shoot = false

	var p := scene_to_spawn.instantiate() as Area2D
	get_tree().current_scene.add_child(p)

	# posizione (con il tuo offset se lo usi)
	p.global_position = muzzle.global_position

	# direzione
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
	if global_position.y < last_record_y:
		var delta_height := last_record_y - global_position.y
		var points := int(delta_height / pixels_per_point)

		if points > 0:
			Global.add_score(points)
			last_record_y -= points * pixels_per_point


func _physics_process(delta: float) -> void:
	# Toggle arma (UNA volta a pressione)
	if Input.is_action_just_pressed("toggle_weapon"):
		weapon = not weapon
		
	# Sparo (solo se weapon attiva)
	if weapon and Input.is_action_just_pressed("shoot") and can_shoot:
		_shoot()

	# Gravità
	if not is_on_floor():
		velocity.y += gravity * delta

	# Reset salti quando tocchi terra
	if is_on_floor():
		jumps_done = 0

	# Movimento orizzontale
	var dir := Input.get_axis("left", "right")

	if not is_dashing:
		velocity.x = dir * speed

	# Attrito in aria (dal nuovo)
	if not is_on_floor():
		velocity.x *= air_friction
	
	#Direzione (per shooting + muzzle)
	if dir > 0:
		facing = 1
	elif dir < 0:
		facing = -1

	# Flip corpo
	animated_sprite.flip_h = (facing < 0)

	# Scegli l'ancora giusta
	var a := mask_anchor_weapon if weapon else mask_anchor

	if a:
		mask_sprite.position = a.position
		mask_sprite.position.x = abs(a.position.x) * facing
	else:
		# Fallback se manca l'ancora (così non crasha)
		mask_sprite.position.x = mask_offset_x * facing

	# Se vuoi che la maschera sia specchiata quando guardi a sinistra
	mask_sprite.flip_h = (facing < 0)

	# Finto tilt 3D (skew)
	mask_sprite.skew = -mask_skew_amount * facing

	# Rotazione Z (opzionale)
	mask_sprite.rotation_degrees = mask_rotation_deg * facing
	
	muzzle.position.x = muzzle_offset_x * facing




	
	jumped_this_frame = false

	# Salto (normale + doppio)
	if Input.is_action_just_pressed("jump") and jumps_done < max_jumps:
		velocity.y = jump_velocity * jump_mult
		jumps_done += 1
		jumped_this_frame = true

	# Jetpack (dal nuovo) solo in aria mentre tieni premuto jump
	if Input.is_action_pressed("jump") and not is_on_floor() and not jumped_this_frame:
		velocity.y = jetpack_force

	# Dash
	if can_dash and dash_ready and Input.is_action_just_pressed("dash"):
		_start_dash()


	move_and_slide()
	_update_animation(dir)

	# Morte per caduta
	if cam != null and global_position.y > cam.global_position.y + fall_limit_from_camera:
		get_tree().reload_current_scene()

	_update_height_score()	


func _update_animation(dir: float) -> void:
	# Helper: usa animazioni con suffisso _weapon se esistono
	var suf := ""

	if weapon == true:
		suf = "_weapon"


	# In aria
	if not is_on_floor():
		# Se premi jump in aria -> fly, altrimenti fall
		var wants_fly := Input.is_action_pressed("jump")
		var anim := ""

		if wants_fly:
			anim = "fly" + suf
		else:
			anim = "fall" + suf


		# Se non esiste, fallback senza suffisso
		if animated_sprite.sprite_frames.has_animation(anim):
			animated_sprite.play(anim)
		else:
			var fallback := ""

			if wants_fly:
				fallback = "fly"
			else:
				fallback = "fall"

			if animated_sprite.sprite_frames.has_animation(fallback):
				animated_sprite.play(fallback)
		return

	# A terra
	if dir != 0.0:
		var run_anim := "run" + suf
		if animated_sprite.sprite_frames.has_animation(run_anim):
			animated_sprite.play(run_anim)
		else:
			if animated_sprite.sprite_frames.has_animation("run"):
				animated_sprite.play("run")
	else:
		var idle_anim := "idle" + suf
		if animated_sprite.sprite_frames.has_animation(idle_anim):
			animated_sprite.play(idle_anim)
		else:
			if animated_sprite.sprite_frames.has_animation("idle"):
				animated_sprite.play("idle")
