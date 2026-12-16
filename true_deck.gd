extends Node2D

const COLLISION_MASK = 2
const CARD_IN_SCENE_PATH = "res://card_in.tscn"
var card_in_scene = preload(CARD_IN_SCENE_PATH)
var true_deck =[]
var visual_deck = []
var window_open

func _ready() -> void:
	create_starting_deck()

func _process(delta: float) -> void:
	$Sprite2D.rotation -= 0.01
	$Sprite2D2.rotation -= 0.02
	
func create_starting_deck():
	for i in range(20):
		var new_card_in = card_in_scene.instantiate() # instantiate doesn't fully add it
		add_child(new_card_in) # Add here
		new_card_in.type = "strike"
		if (i <4):
			new_card_in.type = "defend"
		if (i >= 4 && i < 9):
			new_card_in.type = "balista_card"
		if (i >= 9 && i < 12):
			new_card_in.type = "spike_pit_card"
		if (i >= 12 && i < 14):
			new_card_in.type = "draw2"
		if (i >= 14 && i < 16):
			new_card_in.type = "strengthen"
		if (i == 16):
			new_card_in.type = "molotov"
		true_deck.insert(0, new_card_in)

func create_visual_deck():
	for i in true_deck:
		visual_deck.insert(0, i.instance_card(self))

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if (event.is_pressed()):
			var found = raycast_for_target(self)
			if found:
					window_open = true
					$MenuManager.open_true_deck()
			else: if window_open:
					window_open = false
					#Close

func raycast_for_target(target):
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collide_with_areas = COLLISION_MASK
	var result = space_state.intersect_point(parameters)
	result = filter_raycast_for_target(result, target)
	if result.size() > 0:
		return true
	return false

func filter_raycast_for_target(list, target):
	var removes = []
	for i in list:
		if i.collider.get_parent() != target:
			removes.insert(0,i)
	for i in removes:
		list.erase(i)
	return list

func get_card_scene():
	return $"../CardScene"
