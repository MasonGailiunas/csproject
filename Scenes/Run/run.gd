class_name Run
extends Node

#battles
#const BATTLE_SCENE_1 := preload("res://Scenes/Battles/battle1.tscn")
#const BATTLE_SCENE_2 := preload("res://Scenes/Battles/battle2.tscn")
#const BATTLE_SCENE_3 := preload("res://Scenes/Battles/battle3.tscn")
#const BATTLE_SCENE_4 := preload("res://Scenes/Battles/battle4.tscn")
#const BATTLE_SCENE_5 := preload("res://Scenes/Battles/battle5.tscn")
#const BATTLE_SCENE_6 := preload("res://Scenes/Battles/battle6.tscn")

#others
#const BATTLE_REWARD_SCENE := preload("res://Scenes/Campfire/campfire.tscn")
const CAMPFIRE_SCENE := preload("res://Scenes/Campfire/campfire.tscn")
const SHOP_SCENE := preload("res://Scenes/Shop/shop.tscn")
const TREASURE_SCENE := preload("res://Scenes/Treasure/treasure.tscn")
const REWARD_SCENE := preload("res://Scenes/Rewards/rewards.tscn")
const OCCURRENCE_SCENE := preload("res://Scenes/Occurrence/occurrence.tscn")
const SMITH_SCENE := preload("res://Scenes/Smith/smith.tscn")
const MAIN_MENU := preload("res://Scenes/Main Menu/main_menu.tscn")

@onready var current_view: Node = $CurrentView
@onready var map: Map = $Map
@onready var campfire_button: Node = %CampfireButton
@onready var map_button: Node = %MapButton
@onready var treasure_button: Node = %TreasureButton
@onready var shop_button: Node = %ShopButton
@onready var battle_button: Node = %BattleButton
@onready var reward_button: Node = %RewardsButton
@onready var occurrence_button: Node = %OccurrenceButton
@onready var smith_button: Node = %SmithButton

func _ready() -> void:
	_change_view(MAIN_MENU)
	_start_run()
	

func _start_run() -> void:
	_setup_event_connections()
	map.show_map()


func _change_view(scene: Variant) -> void:
	_clear_view()
	map.hide_map()
	get_tree().paused = false
	
	if scene is PackedScene:
		current_view.add_child(scene.instantiate())
	elif scene is Node:
		current_view.add_child(scene)

func _clear_view() -> void:
	for child in current_view.get_children():
		child.queue_free()


func _show_map() -> void:
	_clear_view()
	get_tree().paused = false
	map.show_map()


# Called when a room's encounter is finished
func _return_to_map() -> void:
	print("RETURN TO MAP")
	_show_map()
	map.unlock_next_rooms()
	


func _setup_event_connections() -> void:
	#Events.battle_won.connect(_change_view.bind(BATTLE_REWARD_SCENE))
	Events.battle_reward_exited.connect(_return_to_map)
	Events.campfire_exited.connect(_return_to_map)
	Events.map_exited.connect(_on_map_exited)
	Events.rewards_exited.connect(_return_to_map)
	Events.shop_exited.connect(_return_to_map)
	Events.treasure_exited.connect(_return_to_map)
	Events.occurrence_exited.connect(_return_to_map)
	Events.smith_exited.connect(_return_to_map)
	Events.main_menu_exited.connect(_return_to_map)
	Events.game_over_exited.connect(_change_view.bind(MAIN_MENU))

	battle_button.pressed.connect(func(): _change_view(load("res://Scenes/Battles/battle" + str(Global.battle_num) + ".tscn")))
	campfire_button.pressed.connect(_change_view.bind(CAMPFIRE_SCENE))
	map_button.pressed.connect(_show_map)
	reward_button.pressed.connect(_change_view.bind(REWARD_SCENE))
	shop_button.pressed.connect(_change_view.bind(SHOP_SCENE))
	occurrence_button.pressed.connect(_change_view.bind(OCCURRENCE_SCENE))
	treasure_button.pressed.connect(_change_view.bind(TREASURE_SCENE))
	smith_button.pressed.connect(_change_view.bind(SMITH_SCENE))
	


func _on_map_exited(room: Room) -> void:
	match room.type:
		#battles
		Room.Type.BATTLE:
			_change_view(load("res://Scenes/Battles/battle" + str(Global.battle_num) + ".tscn"))
		#others
		Room.Type.CAMPFIRE:
			_change_view(CAMPFIRE_SCENE)
		Room.Type.SHOP:
			_change_view(SHOP_SCENE)
		Room.Type.OCCURRENCE:
			_change_view(OCCURRENCE_SCENE)
		Room.Type.SMITH:
			_change_view(SMITH_SCENE)
		Room.Type.TREASURE:
			_change_view(TREASURE_SCENE)
