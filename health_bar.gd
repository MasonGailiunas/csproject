extends ProgressBar

func _ready() -> void:
	fill_mode = ProgressBar.FILL_BEGIN_TO_END

	var enemy := get_parent()
	if enemy:
		min_value = 0.0
		max_value = enemy.max_health
		value = enemy.health
		_sync_visibility()
		enemy.health_changed.connect(_on_enemy_health_changed)

func _on_enemy_health_changed(new_health: float) -> void:
	value = clampf(new_health, min_value, max_value)
	_sync_visibility()

func _sync_visibility() -> void:
	# Visible when above 0; hidden once health reaches 0
	visible = value > min_value
