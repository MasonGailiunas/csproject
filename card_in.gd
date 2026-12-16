extends Node2D

var card_scenes = [preload("res://Scenes/CardScenes/card.tscn"),preload("res://Scenes/CardScenes/strike.tscn"),preload("res://Scenes/CardScenes/defend.tscn"),preload("res://Scenes/CardScenes/balista_card.tscn") ,preload("res://Scenes/CardScenes/draw2.tscn"), preload("res://Scenes/CardScenes/flame_strike.tscn") , preload("res://Scenes/CardScenes/ignite.tscn"), preload("res://Scenes/CardScenes/faithful_draw.tscn"), preload("res://Scenes/CardScenes/sniper_card.tscn")]

var type : String
var cost
var rarity

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func instance_card(parent):
	var new_card = load("res://Scenes/CardScenes/" + type + ".tscn").instantiate() # instantiate doesn't fully add it
	parent.add_child(new_card) # Add here
	return new_card
