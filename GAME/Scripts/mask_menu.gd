extends Control

var pending_mask_id: int = -1

@onready var b1: BaseButton = get_node_or_null("Panel/Mask1")
@onready var b2: BaseButton = get_node_or_null("Panel/Mask2")
@onready var b3: BaseButton = get_node_or_null("Panel/Mask3")
@onready var b4: BaseButton = get_node_or_null("Panel/Mask4")
@onready var b5: BaseButton = get_node_or_null("Panel/Mask5")
@onready var back_btn: BaseButton = get_node_or_null("Panel/Back")

@onready var confirm_panel: ConfirmationDialog = get_node_or_null("ConfirmationDialog")
@onready var info_label: Label = get_node_or_null("Panel/InfoLabel")

const GAME_SCENE := "res://Scenes/main.tscn"
const MENU_SCENE := "res://Scenes/menu.tscn"

const MASK_INFO := {
	1: "Runner:\n+ Speed\n+ Dash",
	2: "Acrobat:\n+ Double Jump",
	3: "High Jump:\n+ Higher Jump",
	4: "Shield:\nAbsorbs 1 hit",
	5: "Gunslinger:\n+ Faster shooting\n+ Dash",
}

func _ready() -> void:
	# Debug: se sbagli path, lo vedi subito
	if b1 == null: push_error("mask_menu: NON TROVO Panel/Mask1")
	if b2 == null: push_error("mask_menu: NON TROVO Panel/Mask2")
	if b3 == null: push_error("mask_menu: NON TROVO Panel/Mask3")
	if b4 == null: push_error("mask_menu: NON TROVO Panel/Mask4")
	if b5 == null: push_error("mask_menu: NON TROVO Panel/Mask5")
	if back_btn == null: push_error("mask_menu: NON TROVO Panel/Back")
	if confirm_panel == null: push_error("mask_menu: NON TROVO ConfirmationDialog")
	if info_label == null: push_error("mask_menu: NON TROVO Panel/InfoLabel")

	# Click maschere
	if b1: b1.pressed.connect(func(): _ask_confirm(1, b1))
	if b2: b2.pressed.connect(func(): _ask_confirm(2, b2))
	if b3: b3.pressed.connect(func(): _ask_confirm(3, b3))
	if b4: b4.pressed.connect(func(): _ask_confirm(4, b4))
	if b5: b5.pressed.connect(func(): _ask_confirm(5, b5))

	# Back
	if back_btn:
		back_btn.pressed.connect(func(): get_tree().change_scene_to_file(MENU_SCENE))

	# Dialog
	if confirm_panel:
		confirm_panel.confirmed.connect(_on_confirm_yes)
		confirm_panel.canceled.connect(_on_confirm_no)

	# Preview info
	_bind_preview(b1, 1)
	_bind_preview(b2, 2)
	_bind_preview(b3, 3)
	_bind_preview(b4, 4)
	_bind_preview(b5, 5)

	# Focus iniziale
	if b1:
		_set_info(b1, 1)
		await get_tree().process_frame
		b1.grab_focus()

func _ask_confirm(id: int, btn: BaseButton) -> void:
	pending_mask_id = id
	_set_info(btn, id)
	if confirm_panel:
		confirm_panel.dialog_text = "Do you want to use this mask?"
		confirm_panel.popup_centered()

func _on_confirm_yes() -> void:
	if pending_mask_id == -1:
		return

	# ✅ QUESTO è il punto chiave
	Global.set_mask(pending_mask_id)

	# vai al gioco
	get_tree().change_scene_to_file(GAME_SCENE)

func _on_confirm_no() -> void:
	pending_mask_id = -1

func _bind_preview(btn: BaseButton, id: int) -> void:
	if btn == null or info_label == null:
		return
	btn.mouse_entered.connect(func(): _set_info(btn, id))
	btn.focus_entered.connect(func(): _set_info(btn, id))
	btn.mouse_exited.connect(func(): info_label.visible = false)
	btn.focus_exited.connect(func(): info_label.visible = false)

func _set_info(btn: Control, id: int) -> void:
	if info_label == null or btn == null:
		return
	info_label.text = MASK_INFO.get(id, "")
	info_label.visible = true
	info_label.size = info_label.get_minimum_size()

	var btn_pos := btn.global_position
	var btn_size := btn.size
	info_label.global_position = btn_pos + Vector2(
		btn_size.x * 0.5 - info_label.size.x * 0.5,
		btn_size.y + 8
	)
