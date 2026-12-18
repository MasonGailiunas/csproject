extends CanvasLayer

@export var tower: Area2D
@export var fallback_tower_path: NodePath = NodePath("../MainTower/TowerHealth")

@onready var energy_label: Label = %EnergyLabel
@onready var pause_menu: Control = %PauseMenu

func _ready() -> void:
	print("TOWER:", tower, " HAS ENERGY:", tower != null and "energy" in tower)
	process_mode = Node.PROCESS_MODE_ALWAYS

	if pause_menu != null:
		pause_menu.process_mode = Node.PROCESS_MODE_ALWAYS
		pause_menu.visible = false

	if tower == null and get_parent() != null and not fallback_tower_path.is_empty():
		tower = get_parent().get_node_or_null(fallback_tower_path) as Area2D

	_sync_energy()

func _process(_delta: float) -> void:
	_sync_energy()

func _sync_energy() -> void:
	if energy_label == null:
		return

	if tower != null and "energy" in tower:
		var formatted_text: String = "Energy: %s" % str($"../MainTower/maintowerhealth".energy)
		if energy_label.text != formatted_text:
			energy_label.text = formatted_text
	else:
		if energy_label.text != "Energy: --":
			energy_label.text = "Energy: --"

func _on_pause_button_pressed() -> void:
	_set_paused(true)

func _on_resume_button_pressed() -> void:
	_set_paused(false)

func _set_paused(paused: bool) -> void:
	get_tree().paused = paused
	if pause_menu != null:
		pause_menu.visible = paused
#extends CanvasLayer
#
#@export var energy_source: Area2D
#@onready var energy_label: Label = %EnergyLabel
#
#func _process(_delta: float) -> void:
	#if energy_label == null:
		#return
#
	#if energy_source != null and "energy" in energy_source:
		#energy_label.text = "Energy: " + str(energy_source.energy)
	#else:
		#energy_label.text = "Energy: --"
