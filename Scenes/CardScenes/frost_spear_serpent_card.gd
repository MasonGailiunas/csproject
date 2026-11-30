extends gadget_card

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)

func can_play():
	var placement_manager_ref = get_parent().get_parent().get_placement_manager()
	placement_manager_ref.current_preview.damage = damage
	placement_manager_ref.current_preview.status_effects[0] = status_effects[0]
	if placement_manager_ref.current_preview.is_valid_spot():
		return super.can_play()
	return false

func play_card():
	super.play_card()
