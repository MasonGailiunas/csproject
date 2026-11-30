extends card

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	super._process(delta)

func play_card():
	get_parent().get_parent().get_main_tower().defend += block
	print("played defend: " + str(get_parent().get_parent().get_main_tower().defend) + " defend now")
	super.play_card()
