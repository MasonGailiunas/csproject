extends Area2D
class_name spell

@export var range_circle: Sprite2D
@export var range_area: Area2D
var current_target: Node2D = null
@export var active_time : Timer
@export var animated_sprite: AnimatedSprite2D
var damage
var target_enenmies = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	range_circle.apply_scale(Vector2(2,2))
	range_circle.modulate.a = 0.5
	#animated_sprite.hide()
	#animated_sprite.stop()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
		

func set_preview_mode(is_preview: bool) -> void:
	if is_preview:
		range_circle.show()
		current_target = null
		#animated_sprite.hide()
		#animated_sprite.stop()
		
	else:
		range_circle.hide()
		#animated_sprite.global_position = range_circle.global_position
		#animated_sprite.show()
		#animated_sprite.frame = 0
		#animated_sprite.play("strike_spell")
		
		# Sweep for any beefy enemies already sitting here when placed
		var bodies = range_area.get_overlapping_bodies()
		for body in bodies:
			if is_instance_valid(body) and body.is_in_group("enemies") and body.health > 0:
				current_target = body
				break
		
		
func set_range_circle_visibility(is_visible: bool) -> void:
	if is_visible:
		range_circle.show()
	else:
		range_circle.hide()
		

func is_valid_spot() -> bool:
	var areas = get_overlapping_areas()
	for area in areas:
		if area == self or area.get_parent() == self:
			continue
	if !get_parent().check_valid_source_id([0,1,2]):
		return false
	return true

		
func apply_effect_to_targets():
	pass


func _on_range_circle_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies") && active_time.time_left > 0:
		target_enenmies.append(body)


func _on_range_circle_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("enemies") && active_time.time_left > 0:
		target_enenmies.erase(body)
