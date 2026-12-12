extends structure
class_name gadget

func _ready() -> void:
	super._ready()
	add_to_group("gadgets")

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
	if !get_parent().check_valid_source_id([0]):
		return false
	if get_parent().occupied_tiles.has(get_parent().get_local_grid_pos()):
			return false
	if has_overlapping_bodies():
		return false
	return true

func remove():
	super.remove()
	
func can_activate() -> bool:
	return true

func activate():
	active = true
	on_activate()
	
func on_activate():
	pass
