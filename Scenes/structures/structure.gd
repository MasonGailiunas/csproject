extends Area2D
class_name structure

@export var is_placed: bool = false
@export var damage : int
@export var active: bool

var mods = []

func _ready() -> void:
	add_to_group("structures")

func _process(_delta: float) -> void:
	pass
	
func set_preview_mode(is_preview: bool) -> void:
	pass

func set_range_circle_visibility(is_visible: bool) -> void:
	pass

func is_valid_spot() -> bool:
	return true

func remove():
	get_parent().remove_structure(self)
	queue_free()
