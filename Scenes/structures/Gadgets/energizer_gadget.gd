extends gadget

var energy: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	SignalBus.round_ended.connect(add_energy)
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
	return energy > 0

func activate():
	active = true
	on_activate()
	
func on_activate():
	get_parent().get_main_tower().energy += energy
	print(get_parent().get_main_tower().energy)
	energy = 0
	#explosion animation
	remove()
	
func add_energy():
	energy += 2
	print("ADDED YOUR ENERGY YES")
