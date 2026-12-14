extends Node2D
class_name card

signal hovered
signal hovered_off
var in_return_box

@export var cost: int = 0
@export var rarity = 0
@export_file("*.tscn") var tower_scene_path: String
@export var damage: int = 0
@export var block = 0
@export var draw_add = 0
@export var status_effects: Array[int] = []

var interactable

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("cards")
	get_parent().get_parent().connect_card_signals(self)

func _process(delta: float) -> void:
	display_status_effects(status_effects)
	if $RichTextLabel.text.contains("{d}"):
		$RichTextLabel.text = $RichTextLabel.text.replace("{d}", str(damage))
	if $RichTextLabel.text.contains("{b}"):
		$RichTextLabel.text = $RichTextLabel.text.replace("{b}", str(block))
	if $RichTextLabel.text.contains("{s}"):
		$RichTextLabel.text = $RichTextLabel.text.replace("{s}", str(draw_add))
	if $RichTextLabel.text.contains("{s;}"):
		if draw_add != 1:
			$RichTextLabel.text = $RichTextLabel.text.replace("{s;}", "s")
		else:
			$RichTextLabel.text = $RichTextLabel.text.replace("{s;}", "")
			
func display_status_effects(list):
	for i in list:
		if $RichTextLabel.text.contains("{"+str(list.find(i))+"}"):
			$RichTextLabel.text = $RichTextLabel.text.replace("{"+str(list.find(i))+"}", str(i))

func _on_area_2d_mouse_entered() -> void:
	emit_signal("hovered", self)


func _on_area_2d_mouse_exited() -> void:
	emit_signal("hovered_off", self)

func set_interactibility(set_type: int):
	if set_type == 0: # Full interactablility
		show() 
		$Area2D/CollisionShape2D.set_deferred("dissabled", false)
		interactable = true
	else: if set_type == 1: # Not interactable
		hide()
		$Area2D/CollisionShape2D.set_deferred("dissabled", true)
		interactable = false
	else: if set_type == 2: # Display only
		show()
		$Area2D/CollisionShape2D.set_deferred("dissabled", true)
		interactable = false
	else: # Functional and invisable
		hide()
		$Area2D/CollisionShape2D.set_deferred("dissabled", false)
		interactable = true

func can_play() -> bool:
	var card_manager_ref = get_parent().get_parent()
	if card_manager_ref.get_main_tower().energy < cost:
		return false
	return true

func play_card():
	var card_manager_ref = get_parent().get_parent()
	card_manager_ref.get_card_return_box().hide()
	card_manager_ref.get_hand().discard_card(self)
	if draw_add > 0:
		card_manager_ref.get_deck().draw_cards(draw_add)
	set_interactibility(1)
	card_manager_ref.get_hand().update_hand_position()
	card_manager_ref.get_main_tower().energy -= cost
	print(card_manager_ref.get_main_tower().energy)
