extends Node2D


@onready var panel: PopupPanel = $TrueDeckPopupPanel
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#for i in get_parent().visual_deck:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func open_true_deck():
	panel.popup_centered()
