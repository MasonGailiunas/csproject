extends gadget

var energy: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	SignalBus.round_ended.connect(add_energy)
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
	return energy > 0

func activate():
	active = true
	on_activate()
	
func on_activate():
	get_parent().get_main_tower().energy += energy
	print(get_parent().get_main_tower().energy)
	energy = 0
	#explosion animation
	queue_free()
	
func add_energy():
	energy += 2
	print("ADDED YOUR ENERGY YES")
