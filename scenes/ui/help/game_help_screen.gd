extends CanvasLayer

@onready var scroll_control = $MarginContainer/VBoxContainer/Control

@onready var basics_v_box_container = %BasicsVBoxContainer
@onready var spells_v_box_container = %SpellsVBoxContainer
@onready var bonus_v_box_container = %BonusVBoxContainer

@onready var button = $MarginContainer/VBoxContainer/MarginContainer/Button

var previous_scene_path = ""
var inital_scroll

func _ready():
	inital_scroll = scroll_control.scroll_vertical
	previous_scene_path = GameVariables.previous_scene
	if previous_scene_path == "res://scenes/gamemode/free/game.tscn":
		button.text = "SKIP"


func _on_tab_bar_tab_selected(tab):
	if tab == 0:
		basics_v_box_container.visible = true
		spells_v_box_container.visible = false
		bonus_v_box_container.visible = false
	elif tab == 1:
		basics_v_box_container.visible = false
		spells_v_box_container.visible = true
		bonus_v_box_container.visible = false
	elif tab == 2:
		basics_v_box_container.visible = false
		spells_v_box_container.visible = false
		bonus_v_box_container.visible = true
	scroll_control.scroll_vertical = inital_scroll

func _on_close_button_pressed():
	get_tree().change_scene_to_file(previous_scene_path)
