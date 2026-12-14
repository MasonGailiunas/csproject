extends Node2D


@onready var true_deck = $TrueDeckPopupMenu
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func open_true_deck():
	var viewport = get_viewport().size
	true_deck.popup(get_viewport_rect())
