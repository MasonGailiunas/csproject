extends structure

@export var projectile_scene: PackedScene = preload("res://basicbullet.tscn")
@export var range_circle: Sprite2D
@export var range_area: Area2D
@export var shoot_timer: Timer
@export var predicts_movement: bool = false
@export var use_hitscan: bool = false
@export var hitscan_max_distance: float = 4000.0
@export_flags_2d_physics var hitscan_collision_mask: int = 1
@export var hitscan_collide_with_areas: bool = false
@export var hitscan_piercing: int = 0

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

func _spawn_tracer(from: Vector2, to: Vector2) -> void:
	var line := Line2D.new()
	line.points = PackedVector2Array([from, to])
	line.width = 3.0
	line.default_color = Color(1.0, 0.95, 0.6, 1.0)
	line.top_level = true
	get_parent().add_child(line)

	var tween := line.create_tween()
	tween.tween_property(line, "modulate:a", 0.0, 0.12)
	tween.tween_callback(line.queue_free)

func _fire_hitscan(from: Vector2, dir: Vector2) -> void:
	var norm_dir := dir.normalized()
	if norm_dir == Vector2.ZERO:
		return

	var to := from + norm_dir * hitscan_max_distance
	var space := get_world_2d().direct_space_state
	var exclude: Array[RID] = []
	var remaining_pierce := hitscan_piercing
	var current_from := from
	var hit_point := to

	while true:
		var query := PhysicsRayQueryParameters2D.create(current_from, to, hitscan_collision_mask, exclude)
		query.collide_with_areas = hitscan_collide_with_areas
		query.hit_from_inside = true
		var result := space.intersect_ray(query)
		if result.is_empty():
			break

		hit_point = result.position
		exclude.append(result.rid)
		var collider: Node = result.collider

		if collider.is_in_group("enemies"):
			if collider.has_method("takedamage"):
				collider.takedamage(damage)
			if remaining_pierce > 0:
				remaining_pierce -= 1
				current_from = result.position + norm_dir * 2.0
				continue
		break

	_spawn_tracer(from, hit_point)

func shoot_projectile() -> void:
	if not _is_target_in_range():
		return

	if use_hitscan:
		var aim_dir := (current_target.global_position - self.global_position).normalized()
		_fire_hitscan(self.global_position, aim_dir)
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
