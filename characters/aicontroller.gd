extends AIController2D

@export var camera: Camera2D
@export var downscale_image: bool = true
@export var resized_image_resolution := Vector2i(64, 64)

# Stores the action sampled for the agent's policy, running in python
var move_action: float = 0.0
var jump_action: bool = false


func _distance_sort(base: Vector2, a: Vector2, b: Vector2) -> bool:
	return base.distance_to(a) < base.distance_to(b)


func _single_fruit_ob(visible_fruits: Array[Vector2]) -> Array[float]:
	var fruits: Array[Vector2] = visible_fruits.duplicate()
	fruits.sort_custom(func(a: Vector2, b: Vector2): return _distance_sort(_player.global_position, a, b))

	while len(fruits) < 2:
		fruits.append(Vector2(100000000, 100000000))

	return [fruits[0].x, fruits[0].y, fruits[1].x, fruits[1].y]


func get_fruit_obs():
	var fruit_obs = _single_fruit_ob(_player.visible_fruits)
	var evil_fruit_obs = _single_fruit_ob(_player.visible_evil_fruits)
	var death_fruit_obs = _single_fruit_ob(_player.visible_death_fruits)
	return fruit_obs + evil_fruit_obs + death_fruit_obs


func get_ground_obs():
	var grounds = _player.visible_grounds.duplicate()
	while len(grounds) < 4:
		grounds.append(Vector2(100000000, 100000000))

	var obs = []
	for ground in grounds:
		obs.append(ground.x)
		obs.append(ground.y)

	return obs


func get_camera_obs() -> String:
	var image := get_viewport().get_texture().get_image() as Image

	if downscale_image:
		image.resize(
			resized_image_resolution.x,
			resized_image_resolution.y,
			Image.INTERPOLATE_NEAREST,
		)

	return image.get_data().hex_encode()


func get_obs() -> Dictionary:
	var obs = [_player.global_position.x, _player.global_position.y, _player.in_air]
	obs += get_fruit_obs()
	# obs += get_ground_obs()
	# obs += [get_camera_obs()]

	return { "obs": obs }


func get_reward() -> float:
	return GameState.score


func get_action_space() -> Dictionary:
	return {
		"move_action": {
			"size": 1,
			"action_type": "continuous",
		},
		"jump_action": {
			"size": 1,
			"action_type": "discrete",
		},
	}


func set_action(action) -> void:
	move_action = clamp(action["move_action"][0], -1.0, 1.0)
	jump_action = bool(action["jump_action"])
