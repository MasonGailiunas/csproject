extends Node2D


@onready var pm: PopupMenu = $TrueDeckPopupMenu
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#for i in get_parent().visual_deck:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func open_true_deck():
	var viewport = get_viewport().size
	pm.popup(get_viewport_rect())
