extends gadget
var status_effects: Array[int] = []

func _ready() -> void:
	status_effects.resize(10)
	super._ready()

func _process(_delta: float) -> void:
	pass
	
func set_preview_mode(is_preview: bool) -> void:
	pass

func set_range_circle_visibility(is_visible: bool) -> void:
	pass

func is_valid_spot() -> bool:
	return super.is_valid_spot()

func can_activate() -> bool:
	return true

func activate():
	active = true
	on_activate()
	
func on_activate():
	pass
