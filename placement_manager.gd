extends Node2D

@export var item_scene_t1: PackedScene
@export var item_scene_t2: PackedScene
@export var tile_map_layer: TileMapLayer

var current_preview: Area2D = null
var tower: Area2D = null
var source_id = 0

var occupied_tiles: Array[Vector2i] = []
var structures_placed: Array[Area2D] = []

func _ready() -> void:
	pass

func _input(event: InputEvent) -> void:
	#if event.is_action_pressed("toggle_build_t1") and current_preview == null:
		#start_placement_mode_t1()
	#elif event.is_action_pressed("toggle_build_t2") and current_preview == null:
		#start_placement_mode_t2()
		
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var gadget = check_for_gadgets()
		if gadget != null: if gadget.can_activate(): gadget.activate()

	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		pass # Check tower stats and set target priority

func check_for_gadgets():
	if occupied_tiles.has(get_local_grid_pos()):
		if structures_placed[occupied_tiles.find(get_local_grid_pos())].is_in_group("gadgets"):
			return structures_placed[occupied_tiles.find(get_local_grid_pos())]
	return null

func get_local_grid_pos():
	var mouse_pos = get_global_mouse_position()
	var local_grid_pos = tile_map_layer.local_to_map(tile_map_layer.to_local(mouse_pos))
	return local_grid_pos

func check_valid_source_id(list) -> bool:
	var found
	for i in list:
		if tile_map_layer.get_cell_source_id(get_local_grid_pos()) == i:
			found = true
	if found: return true
	return false
	
func _process(_delta: float) -> void:
	if current_preview:
		update_preview_position()
		current_preview.set_range_circle_visibility(true)
	else:
		var space = get_world_2d().direct_space_state
		var parameters = PhysicsRayQueryParameters2D.create(
			get_global_mouse_position(), 
			get_global_mouse_position() + Vector2(0.1, 0.1)
		)
		parameters.collide_with_areas = true
		parameters.collide_with_bodies = false
		parameters.hit_from_inside = true
		
		parameters.collision_mask = 2
		
		var ray_hit = space.intersect_ray(parameters)
		
		if ray_hit and ray_hit.has("collider"):
			var hovered_tower = ray_hit["collider"]
			
			if hovered_tower.has_method("set_range_circle_visibility"):
				if is_instance_valid(tower) and tower != hovered_tower:
					tower.set_range_circle_visibility(false)
				
				tower = hovered_tower
				tower.set_range_circle_visibility(true)
		else:
			if is_instance_valid(tower):
				tower.set_range_circle_visibility(false)
			tower = null

func start_placement_mode_t1() -> void:
	current_preview = item_scene_t1.instantiate()
	add_child(current_preview)
	current_preview.set_preview_mode(true)
	
func start_placement_mode_t2() -> void:
	current_preview = item_scene_t2.instantiate()  
	add_child(current_preview)
	current_preview.set_preview_mode(true)

func start_placement_mode(path: String) -> void:
	current_preview = load(path).instantiate()
	add_child(current_preview)
	current_preview.set_preview_mode(true)

func update_preview_position() -> void:
	var mouse_pos = get_global_mouse_position()
	
	
	var local_grid_pos = tile_map_layer.local_to_map(tile_map_layer.to_local(mouse_pos))
	var snapped_world_pos = tile_map_layer.to_global(tile_map_layer.map_to_local(local_grid_pos))
	
	var source_id = tile_map_layer.get_cell_source_id(local_grid_pos)
	
	
	current_preview.global_position = snapped_world_pos
	
	if current_preview.is_valid_spot():
			current_preview.modulate = Color(0.5, 1.0, 0.5, 0.6)
	else:
		current_preview.modulate = Color(1.0, 0.5, 0.5, 0.6)
		
func finalize_placement(grid_pos: Vector2i) -> void:
	current_preview.set_preview_mode(false)
	occupied_tiles.append(grid_pos) 
	structures_placed.append(current_preview)
	current_preview.is_placed = true
	tower = current_preview
	current_preview.modulate = Color(1.0, 1.0, 1.0, 1.0)
	current_preview = null

func finalize_spell_placement(grid_pos: Vector2i):
	current_preview.global_position = tile_map_layer.to_global(tile_map_layer.map_to_local(grid_pos))
	current_preview.set_preview_mode(false)
	current_preview.active_time.start()
	tower = current_preview
	current_preview.modulate = Color(1.0, 1.0, 1.0, 1.0)
	current_preview = null
	return tower
	
func remove_structure(structure: Area2D):
	var index = structures_placed.find(structure)
	occupied_tiles.remove_at(index)
	structures_placed.remove_at(index)
	

func cancel_placement() -> void:
	current_preview.queue_free()
	current_preview = null


func get_main_tower():
	return $"../MainTower/maintowerhealth"
