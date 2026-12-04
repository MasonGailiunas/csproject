extends spell

@onready var visual_time = $VisualTime
@onready var animated_sprite = $AnimatedSprite2D
@onready var preview = $Sprite2D
@onready var active_time = $ActiveTime
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super._ready()
	animated_sprite.hide()
	animated_sprite.stop()
	animated_sprite.animation_finished.connect(queue_free)

var hidden_time: float = 0.0
const DELETE_DELAY: float = 3.0

func _process(delta: float) -> void:
	
	if active_time.time_left() == 0:
		queue_free()

func set_preview_mode(is_preview: bool) -> void:
	super.set_preview_mode(is_preview)
	if is_preview:
		animated_sprite.hide()
		animated_sprite.stop()
	else:
		preview.hide()
		range_circle.hide()
		animated_sprite.position = Vector2.ZERO   # was: global_position = get_global_mouse_position()
		animated_sprite.show()
		animated_sprite.frame = 0
		animated_sprite.play("strike_spell")

func set_range_circle_visibility(is_visible: bool) -> void:
	super.set_range_circle_visibility(is_visible)
		

func is_valid_spot() -> bool:
	return super.is_valid_spot()

		
func apply_effect_to_targets():
	for i in target_enenmies:
		i.takedamage(damage)
		


func _on_range_circle_area_body_entered(body: Node2D) -> void:
	super._on_range_circle_area_body_entered(body)


func _on_range_circle_area_body_exited(body: Node2D) -> void:
	super._on_range_circle_area_body_exited(body)
