#class_name MapRoom
#extends Area2D
#
#signal selected(room: Room)
#
#const ICONS := {
	#Room.Type.NOT_ASSIGNED: [null, Vector2.ONE],
	#Room.Type.CAMPFIRE: [preload("res://images/Art/Fight.png"), Vector2.ONE],
	#Room.Type.SHOP: [preload("res://images/Art/Fight.png"), Vector2.ONE],
	#Room.Type.TREASURE: [preload("res://images/Art/Fight.png"), Vector2.ONE],
	#Room.Type.OCCURRENCE: [preload("res://images/Art/Fight.png"), Vector2.ONE],
	#Room.Type.MONSTER: [preload("res://images/Art/Fight.png")]
#}
#
#@onready var sprite_2d: Sprite2D = $Visuals/Sprite2D
#@onready var line_2d: Line2D = $Visuals/Line2D
#@onready var animation_player: AnimationPlayer = $AnimationPlayer
#
#var available := false : set = set_available
#var room : Room : set = set_room
#
#func set_available(new_value: bool) -> void:
	#available = new_value
	#
	#if available:
		#animation_player.play("Fight Icon ")
	#elif not room.selected:
		#animation_player.play("RESET")
		#
		#
#func set_room(new_data: Room) -> void:
	#room = new_data
	#position = room.position
	#line_2d.rotation_degrees = randi_range(0, 360)
	#sprite_2d.texture = ICONS[room.type][0]
	#sprite_2d.scale = ICONS[room.type][1]
	#
	#
#func show_selected() -> void:
	#line_2d.modulate = Color.WHITE
#
#func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	#if not available or not event.is_action_pressed("left_mouse"):
		#return
		#
	#room.selected = true
	#animation_player.play("Click")
#
#func on_map_room_selected() -> void:
	#selected.emit(room)
	#

class_name MapRoom
extends Area2D

signal selected(room: Room)

const ICONS := {
	Room.Type.NOT_ASSIGNED: [null, Vector2.ONE],
	Room.Type.CAMPFIRE: [preload("res://images/Art/Room_Icons/Rest_Icon.png"), Vector2(0.25, 0.25)],
	Room.Type.SHOP: [preload("res://images/Art/Room_Icons/Shop_Icon.png"), Vector2(0.25, 0.25)],
	Room.Type.TREASURE: [preload("res://images/Art/Room_Icons/Treasure_Icon.png"), Vector2(0.25, 0.25)],
	Room.Type.OCCURRENCE: [preload("res://images/Art/Room_Icons/Occurrence_Icon.png"), Vector2(0.25, 0.25)],
	Room.Type.BATTLE: [preload("res://images/Art/Room_Icons/Battle_Icon.png"), Vector2(0.25, 0.25)],
	Room.Type.SMITH: [preload("res://images/Art/Room_Icons/Smith_Icon.png"), Vector2(0.25, 0.25)]
}

@onready var sprite_2d: Sprite2D = $Visuals/Sprite2D
@onready var line_2d: Line2D = $Visuals/Line2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var available := false : set = set_available
var room: Room : set = set_room


func set_available(new_value: bool) -> void:
	available = new_value

	if not is_node_ready():
		await ready

	#if available:
		#animation_player.play("Fight Icon ")
	#elif room == null or not room.selected:
		#animation_player.play("RESET")


func set_room(new_data: Room) -> void:
	room = new_data

	if not is_node_ready():
		await ready

	position = room.position
	#line_2d.rotation_degrees = randi_range(0, 360)
	sprite_2d.texture = ICONS[room.type][0]
	sprite_2d.scale = ICONS[room.type][1]


func show_selected() -> void:
	line_2d.modulate = Color.WHITE


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		print("Area2D clicked! room row=", room.row if room else -1, " available=", available)
	if not available:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		room.selected = true
		available = false
		selected.emit(room)


# Called from the "Click" animation (call method track) when it finishes
func on_map_room_selected() -> void:
	selected.emit(room)


func _ready() -> void:
	print("sprite: ", sprite_2d, " | line: ", line_2d, " | anim: ", animation_player)
	print_tree_pretty()
