extends trap
var durability: int = 2
@export var anim: AnimatedSprite2D

func _ready() -> void:
	super._ready()

func _process(_delta: float) -> void:
	pass
	
func set_preview_mode(is_preview: bool) -> void:
	pass

func set_range_circle_visibility(is_visible: bool) -> void:
	pass

func is_valid_spot() -> bool:
	return super.is_valid_spot()

func remove():
	super.remove()
	
func can_trigger(enemy: Node2D) -> bool:
	return super.can_trigger(enemy)

func trigger(body: Node2D):
	super.trigger(body)
	
func on_trigger(body: Node2D):
	body.takedamage(damage)
	durability -= 1
	super.on_trigger(body)
	if durability <= 0:
		remove()
	anim.frame += 1

func _on_body_entered(body: Node2D) -> void:
	super._on_body_entered(body)
