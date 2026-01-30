extends Control

signal mask_selected(mask_id: int)

var pending_mask_id: int = -1

@onready var b1: BaseButton = get_node_or_null("Panel/Mask1")
@onready var b2: BaseButton = get_node_or_null("Panel/Mask2")
@onready var b3: BaseButton = get_node_or_null("Panel/Mask3")
@onready var b4: BaseButton = get_node_or_null("Panel/Mask4")
@onready var b5: BaseButton = get_node_or_null("Panel/Mask5")
@onready var close_btn: BaseButton = get_node_or_null("Panel/Back")

@onready var confirm_panel: ConfirmationDialog = $ConfirmationDialog
@onready var info_label: Label = $Panel/InfoLabel

const MASK_INFO := {
	1: "Runner:\n+ Speed\n+ Dash",
	2: "Acrobat:\n+ Double Jump",
	3: "High Jump:\n+ Higher Jump",
	4: "Shield:\nAbsorbs 1 hit",
	5: "Gunslinger:\n+ Faster shooting\n+ Dash",
}

func _set_info(btn: Control, id: int) -> void:
	if info_label == null:
		return

	info_label.text = MASK_INFO.get(id, "")
	info_label.visible = true
	info_label.z_index = 1000

	# posizione: sopra il bottone
	var btn_pos := btn.global_position
	var btn_size := btn.size

	info_label.size = info_label.get_minimum_size()

	info_label.global_position = btn_pos + Vector2(
		btn_size.x / 2 - info_label.size.x / 2,
		btn_size.y + 8
	)


func _bind_preview(btn: BaseButton, id: int) -> void:
	if btn == null:
		return

	btn.mouse_entered.connect(func():
		_set_info(btn, id)
	)

	btn.focus_entered.connect(func():
		_set_info(btn, id)
	)

	btn.mouse_exited.connect(func():
		info_label.visible = false
	)

	btn.focus_exited.connect(func():
		info_label.visible = false
	)


func _ready() -> void:
	visible = true

	if b1 == null: push_error("NON TROVO Panel/Mask1")
	if b2 == null: push_error("NON TROVO Panel/Mask2")
	if b3 == null: push_error("NON TROVO Panel/Mask3")
	if b4 == null: push_error("NON TROVO Panel/Mask4")
	if b5 == null: push_error("NON TROVO Panel/Mask5")
	if close_btn == null: push_error("NON TROVO Panel/Back")

	if b1: b1.pressed.connect(func(): _ask_confirm(1))
	if b2: b2.pressed.connect(func(): _ask_confirm(2))
	if b3: b3.pressed.connect(func(): _ask_confirm(3))
	if b4: b4.pressed.connect(func(): _ask_confirm(4))
	if b5: b5.pressed.connect(func(): _ask_confirm(5))
	if close_btn: close_btn.pressed.connect(_go_back)

	confirm_panel.confirmed.connect(_on_confirm_yes)
	confirm_panel.canceled.connect(_on_confirm_no)

	_bind_preview(b1, 1)
	_bind_preview(b2, 2)
	_bind_preview(b3, 3)
	_bind_preview(b4, 4)
	_bind_preview(b5, 5)

	# focus + info
	_set_info(b1, 1)
	await get_tree().process_frame
	if b1: b1.grab_focus()

func _ask_confirm(id: int) -> void:
	pending_mask_id = id
	confirm_panel.dialog_text = "Do you want to use this mask?"
	confirm_panel.popup_centered()

func _on_confirm_yes() -> void:
	Global.selected_mask_id = pending_mask_id
	emit_signal("mask_selected", pending_mask_id)
	call_deferred("_go_to_game")

func _go_to_game() -> void:
	get_tree().change_scene_to_file("res://Scenes/main.tscn")

func _on_confirm_no() -> void:
	pending_mask_id = -1

func _go_back() -> void:
	get_tree().change_scene_to_file("res://Scenes/menu.tscn")
