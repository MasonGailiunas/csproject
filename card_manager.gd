extends Node2D

const COLLISION_MASK_CARD = 1
var card_dragged
var screen_size
var card_hovered

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if (event.is_pressed()):
			var card = raycast_for_card()
			if card:
				card_dragged = card
		else:
			if card_dragged != null &&!card_dragged.in_return_box: 
				if card_dragged.can_play(): 
					card_dragged.play_card()
			var index = $"../PlayerHand".hand.find(card_dragged)
			$"../PlayerHand".animate_card_to_position(card_dragged, $"../PlayerHand".calculate_card_pos(index))
			card_dragged = null

func raycast_for_card():
	var space_state = get_world_2d().direct_space_state
	var parameters = PhysicsPointQueryParameters2D.new()
	parameters.position = get_global_mouse_position()
	parameters.collide_with_areas = true
	parameters.collide_with_areas = COLLISION_MASK_CARD
	var result = space_state.intersect_point(parameters)
	result = filter_raycast_for_cards(result)
	if result.size() > 0:
		return find_highest_z_index(result)
	return null

func filter_raycast_for_cards(list):
	var removes = []
	for i in list:
		if !i.collider.get_parent().is_in_group("cards"):
			removes.insert(0,i)
		else: if !i.collider.get_parent().interactable:
			removes.insert(0,i)
	for i in removes:
		list.erase(i)
	return list
	
func find_highest_z_index(list):
	var highest = list[0].collider.get_parent()
	for	i in range(1, list.size()):
		var current = list[i].collider.get_parent()
		if current.z_index > highest.z_index:
			highest = current
	return highest
	
func connect_card_signals(card):
		card.connect("hovered", on_hovered)
		card.connect("hovered_off", on_hovered_off)

func on_hovered(card):
	if (card_hovered == null || card_hovered != card) && card_dragged == null:
		if card_hovered != null:
			highlight(card_hovered, false)
		card_hovered = card
		highlight(card_hovered, true)
func on_hovered_off(card):
	highlight(card, false)
	card_hovered = null
	
func highlight(card, hovered):
	if hovered:
		card.scale = Vector2(1.55, 1.55)
		card.z_index = 2
	else:
		card.scale = Vector2(1.5,1.5)
		card.z_index = 1
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screen_size = get_viewport_rect().size


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if card_dragged:
		var mouse_pos = get_global_mouse_position()
		card_dragged.position = Vector2(clamp(mouse_pos.x, 0, screen_size.x),clamp(mouse_pos.y, 0, screen_size.y) )

func get_hand():
	return $"../PlayerHand"

func get_discard_pile():
	return $"../DiscardPile"

func get_deck():
	return $"../PlayerDeck"

func get_card_return_box():
	return $"../CardReturnBox"

func get_placement_manager():
	return $"../../PlacementManager"

func get_main_tower():
	return $"../../MainTower/maintowerhealth"
	
