extends structure

@export var projectile_scene: PackedScene = preload("res://basicbullet.tscn")
@export var range_circle: Sprite2D
@export var range_area: Area2D
@export var shoot_timer: Timer
@export var predicts_movement: bool = false

var current_target: Node2D = null
var last_target_position: Vector2 = Vector2.ZERO
var estimated_target_velocity: Vector2 = Vector2.ZERO

func _ready() -> void:
	super._ready()
	add_to_group("towers")
	range_circle.apply_scale(Vector2(2,2))
	range_circle.modulate.a = 0.5
	if not shoot_timer.timeout.is_connected(_on_timer_timeout):
		shoot_timer.timeout.connect(_on_timer_timeout)

func set_preview_mode(is_preview: bool) -> void:
	super.set_preview_mode(is_preview)
	is_placed = !is_preview
	if is_preview:
		range_circle.show()
		assign_target(null)
		shoot_timer.stop()
	else:
		range_circle.hide()
		call_deferred("_check_initial_overlap")

func assign_target(new_target: Node2D) -> void:
	current_target = new_target
	if is_instance_valid(current_target):
		last_target_position = current_target.global_position
		estimated_target_velocity = Vector2.ZERO
	else:
		estimated_target_velocity = Vector2.ZERO

func _is_target_in_range() -> bool:
	return is_instance_valid(current_target) and range_area.overlaps_body(current_target)

func _check_initial_overlap() -> void:
	if not is_placed:
		return
	var bodies = range_area.get_overlapping_bodies()
	for body in bodies:
		if is_instance_valid(body) and body.is_in_group("enemies") and body.health > 0:
			assign_target(body)
			if shoot_timer.is_stopped():
				shoot_timer.start()
			break

func set_range_circle_visibility(is_visible: bool) -> void:
	super.set_range_circle_visibility(is_visible)
	if is_visible:
		range_circle.show()
	else:
		range_circle.hide()

func is_valid_spot() -> bool:
	var areas = get_overlapping_areas()
	for area in areas:
		if area == self or area.get_parent() == self:
			continue
	if !get_parent().check_valid_source_id([0]):
		return false
	if get_parent().occupied_tiles.has(get_parent().get_local_grid_pos()):
			return false
	if has_overlapping_bodies():
		return false
	return true

func remove():
	super.remove()
	
func _process(delta: float) -> void:
	super._process(delta)
	if not is_placed:
		return
		
	if _is_target_in_range():
		$Sprite2D.look_at(current_target.global_position)
		
		if delta > 0:
			var instantaneous_velocity = (current_target.global_position - last_target_position) / delta
			estimated_target_velocity = estimated_target_velocity.lerp(instantaneous_velocity, 0.3)
		last_target_position = current_target.global_position
	else:
		find_next_target()

func try_shoot() -> void:
	if not _is_target_in_range():
		return
		
	if shoot_timer.is_stopped():
		shoot_projectile()
		shoot_timer.start()

func shoot_projectile() -> void:
	if not _is_target_in_range():
		return
		
	var bullet = projectile_scene.instantiate() as Area2D
	get_parent().add_child(bullet)
	bullet.damage = damage
	bullet.global_position = self.global_position
	
	var shoot_direction = (current_target.global_position - self.global_position).normalized()
	
	if predicts_movement and "speed" in bullet and bullet.speed > 0:
		var target_pos = current_target.global_position
		var target_vel = estimated_target_velocity
		var bullet_speed = bullet.speed
		
		var to_target = target_pos - self.global_position
		var a = target_vel.dot(target_vel) - (bullet_speed * bullet_speed)
		var b = 2.0 * to_target.dot(target_vel)
		var c = to_target.dot(to_target)
		
		var t = -1.0
		if abs(a) > 0.0001:
			var discriminant = (b * b) - (4.0 * a * c)
			if discriminant >= 0:
				t = (-b - sqrt(discriminant)) / (2.0 * a)
		elif abs(b) > 0.0001:
			# Bullet and target speeds match, so the equation is linear
			t = -c / b
		
		if t > 0:
			var intercept_pos = target_pos + (target_vel * t)
			shoot_direction = (intercept_pos - self.global_position).normalized()

	if "direction" in bullet:
		bullet.direction = shoot_direction

func _on_timer_timeout() -> void:
	if not is_placed:
		return
		
	if _is_target_in_range():
		shoot_projectile()
		shoot_timer.start()
	else:
		find_next_target()

func _on_enemy_entered(body: Node2D) -> void:
	if not is_placed:
		return
	if body.is_in_group("enemies") and not is_instance_valid(current_target):
		assign_target(body)
		if shoot_timer.is_stopped():
			shoot_timer.start()

func _on_enemy_exited(body: Node2D) -> void:
	if not is_placed:
		return
	if body == current_target:
		assign_target(null)
		find_next_target()

func find_next_target() -> void:
	var bodies = range_area.get_overlapping_bodies()
	for b in bodies:
		if is_instance_valid(b) and b.is_in_group("enemies") and b.health > 0:
			assign_target(b)
			if shoot_timer.is_stopped():
				shoot_projectile()
				shoot_timer.start()
			return
			
	assign_target(null)

func _on_body_entered(_body: Node2D) -> void:
	pass
