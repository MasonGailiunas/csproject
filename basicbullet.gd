extends Area2D

@export var speed: float = 2000.0
var damage: int
@export var piercing: float
@export var max_lifetime: float = 1.0

var direction: Vector2 = Vector2.ZERO:
	set(value):
		direction = value
		if direction != Vector2.ZERO:
			rotation = direction.angle()

var _hit_rids: Array[RID] = []

func _ready() -> void:
	get_tree().create_timer(max_lifetime).timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
	if direction == Vector2.ZERO:
		return

	var from := global_position
	var to := from + direction * speed * delta
	var space := get_world_2d().direct_space_state
	var exclude: Array[RID] = _hit_rids.duplicate()

	while true:
		var query := PhysicsRayQueryParameters2D.create(from, to, collision_mask, exclude)
		query.collide_with_areas = false
		query.hit_from_inside = true
		var result := space.intersect_ray(query)
		if result.is_empty():
			break

		var collider: Node = result.collider
		exclude.append(result.rid)

		if collider.is_in_group("enemies"):
			_hit_rids.append(result.rid)
			if _hit(collider):
				global_position = result.position
				queue_free()
				return

	global_position = to

# Returns true if the bullet should be destroyed
func _hit(body: Node) -> bool:
	if body.has_method("takedamage"):
		body.takedamage(damage)
	if piercing > 0:
		piercing -= 1
		return false
	return true
