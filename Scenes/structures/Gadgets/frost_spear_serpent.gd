extends gadget
var status_effects: Array[int] = []

func _ready() -> void:
	status_effects.resize(10)
	super._ready()

func _process(_delta: float) -> void:
	super._process(_delta)
	
func set_preview_mode(is_preview: bool) -> void:
	super.set_preview_mode(is_preview)

func set_range_circle_visibility(is_visible: bool) -> void:
	super.set_range_circle_visibility(is_visible)

func is_valid_spot() -> bool:
	return super.is_valid_spot()

func remove():
	super.remove()

func can_activate() -> bool:
	return true

func activate():
	active = true
	on_activate()
	
func on_activate():
	pass
