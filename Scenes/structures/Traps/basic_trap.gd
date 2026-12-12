extends structure
class_name trap

@export var open: bool
@export var cooldown: Timer

func _ready() -> void:
	super._ready()
	add_to_group("traps")

func _process(_delta: float) -> void:
	super._process(_delta)
	
func set_preview_mode(is_preview: bool) -> void:
	super.set_preview_mode(is_preview)

func set_range_circle_visibility(is_visible: bool) -> void:
	super.set_range_circle_visibility(is_visible)

func is_valid_spot() -> bool:
	var areas = get_overlapping_areas()
	for area in areas:
		if area == self or area.get_parent() == self:
			continue
	if !get_parent().check_valid_source_id([1]):
		return false
	if get_parent().occupied_tiles.has(get_parent().get_local_grid_pos()):
			return false
	if has_overlapping_bodies():
		return false
	return true

func remove():
	super.remove()
	
func can_trigger(enemy: Node2D) -> bool:
	return cooldown.time_left <= 0

func trigger(body: Node2D):
	open = true
	cooldown.start(cooldown.wait_time)
	on_trigger(body)
	
func on_trigger(body: Node2D):
	print("triggered")

func _on_body_entered(body: Node2D) -> void:
	if is_placed: if body.is_in_group("enemies"): if can_trigger(body): trigger(body)
