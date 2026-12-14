#extends CanvasLayer
#
#@export var tower: Node2D
#
#@onready var energy_label: Label = %EnergyLabel
#@onready var pause_menu: Control = %PauseMenu
#
#func _ready() -> void:
	#print("HUD READY")
	#process_mode = Node.PROCESS_MODE_ALWAYS
	#if tower == null and get_parent() != null:
		#tower = get_parent().get_node_or_null("MainTower")
	#_sync_energy()
#
#func _process(_delta: float) -> void:
	#_sync_energy()
#
#func _sync_energy() -> void:
	#if tower != null and energy_label != null and "energy" in tower:
		#var formatted_text: String = "Energy: %d" % tower.energy
		#if energy_label.text != formatted_text:
			#energy_label.text = formatted_text
#
#func _on_pause_button_pressed() -> void:
	#_set_paused(true)	
#
#func _on_resume_button_pressed() -> void:
	#_set_paused(false)
#
#func _set_paused(paused: bool) -> void:
	#get_tree().paused = paused
	#pause_menu.visible = paused
extends CanvasLayer

@export var tower: Node2D
@onready var energy_label: Label = %EnergyLabel

func _process(_delta: float) -> void:
	if energy_label != null:
		energy_label.text = "Energy: " + str(tower.energy)
