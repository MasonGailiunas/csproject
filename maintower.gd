#extends Node2D
#
#const  GAME_OVER_SCENE := preload("res://Scenes/Battle/game_over.tscn")
#
#@export var tower_health: float
#@onready var lost: bool = false
#
## Called when the node enters the scene tree for the first time.
#func _ready() -> void:
	#pass # Replace with function body.
#
#
## Called every frame. 'delta' is the elapsed time since the previous frame.
#func _process(delta: float) -> void:
	#pass
#
#func takedamage(damage: float) -> void:
	#tower_health -= damage
	#print("TOWER HEALTH" + str(tower_health))
	#if tower_health <= 0: 
		#var game_over_instance = GAME_OVER_SCENE.instantiate()
		#get_tree().root.add_child(game_over_instance)
		#get_tree().paused = true
		#lost = true
		#print("YOU LOSE!")

extends Node2D

const GAME_OVER_SCENE := preload("res://Scenes/Battle/game_over.tscn")
const REWARD_SCENE := preload("res://Scenes/Rewards/rewards.tscn")
@export var tower_health: float
@onready var lost: bool = false

var defend: float = 0
@onready var energy: int = 10

func _ready() -> void:
	Events.battle_won.connect(_on_battle_won)

func _on_battle_won() -> void:
	var instance = REWARD_SCENE.instantiate()
	add_child(instance)
	
func _process(delta: float) -> void:
	pass
func takedamage(damage: float) -> void:
	if lost: 
		return
		
	if defend <= 0:
		tower_health -= damage
		print("TOWER HEALTH: " + str(tower_health))
	else:
		defend -= damage
		print("DEFEND SAVED: " + str(damage) + " HEALTH")
		print("DEFEND LEFT: " + str(defend))
		if defend < 0:
			tower_health += defend
			print("TOWER HEALTH: " + str(tower_health) + " HEALTH")
			defend = 0
	
	if tower_health <= 0:
		lost = true
		AudioManager.play("BigBoom") 
		print("YOU LOSE!")
		var instance = GAME_OVER_SCENE.instantiate()
		add_child(instance)
