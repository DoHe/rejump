class_name Player
extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
const fruit_collision_mask = 0b10
const ground_collision_mask = 0b10000
const use_rays = false

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var num_good_fruit_eaten: int = 0
var in_air: bool = false
var visible_fruits: Array[Vector2] = []
var visible_evil_fruits: Array[Vector2] = []
var visible_death_fruits: Array[Vector2] = []
var visible_grounds = []
var all_seen_x: Array[float] = []
var max_good_fruit: int = 0
@onready var sprite = %AnimatedSprite2D
@onready var ai_controller = %AIController2D


func _ready():
	var fruits := get_tree().get_nodes_in_group("fruit")
	for fruit: Fruit in fruits:
		if fruit.kind == Fruit.FruitKind.GOOD:
			max_good_fruit += 1
	ai_controller.init(self)


func _physics_process(delta):
	if ai_controller.needs_reset:
		reset()
		return

	if not is_on_floor():
		handle_in_air(delta)

	if use_rays:
		cast_rays()
	else:
		get_closest()

	input_to_move()

	move_and_slide()

	var novel = true
	for seen_x in all_seen_x:
		if abs(seen_x - position.x) <= 50:
			novel = false
			break

	if novel:
		all_seen_x.append(position.x)
		GameState.score += 1


func game_over():
	ai_controller.done = true
	ai_controller.needs_reset = true


func reset():
	ai_controller.reset()
	position = Vector2(0, 0)
	GameState.score = 0
	num_good_fruit_eaten = 0
	for fruit in get_tree().get_nodes_in_group("fruit"):
		fruit.eaten = false
		fruit.sprite.animation = "default"
	visible_fruits = []
	visible_evil_fruits = []
	visible_death_fruits = []
	visible_grounds = []
	all_seen_x = []


func handle_in_air(delta):
	in_air = true
	velocity.y += gravity * delta
	if velocity.y < 0:
		if sprite.animation != "jump":
			sprite.animation = "jump"
	else:
		if sprite.animation != "fall":
			sprite.animation = "fall"


func get_closest():
	visible_fruits = []
	visible_evil_fruits = []
	visible_death_fruits = []
	visible_grounds = []
	for fruit: Fruit in get_tree().get_nodes_in_group("fruit"):
		if fruit.eaten:
			continue
		if fruit.kind == Fruit.FruitKind.GOOD:
			visible_fruits.append(fruit.global_position)
		elif fruit.kind == Fruit.FruitKind.EVIL:
			visible_evil_fruits.append(fruit.global_position)
		elif fruit.kind == Fruit.FruitKind.DEATH:
			visible_death_fruits.append(fruit.global_position)


func cast_rays():
	visible_fruits = []
	visible_evil_fruits = []
	visible_death_fruits = []
	visible_grounds = []
	var fruit_hits = cast_rays_in_circle(200, 30, true)
	for fruit_hit in fruit_hits:
		var fruit = fruit_hit.collider.get_parent()
		if fruit.eaten:
			continue
		if fruit.kind == "good":
			visible_fruits.append(fruit_hit.position)
		elif fruit.kind == "evil":
			visible_evil_fruits.append(fruit_hit.position)
		elif fruit.kind == "death":
			visible_death_fruits.append(fruit_hit.position)
	var ground_hits = cast_rays_in_circle(200, 4, false)
	for ground_hit in ground_hits:
		visible_grounds.append(ground_hit.position)


func cast_rays_in_circle(length: int, num_rays: int, fruit: bool):
	var hits = []
	for i in range(num_rays):
		var angle = i * 2 * PI / num_rays
		var direction = Vector2(cos(angle), sin(angle))

		var mask = fruit_collision_mask if fruit else ground_collision_mask
		var query = PhysicsRayQueryParameters2D.create(
			position,
			position + direction * length,
			mask,
			[self],
		)
		query.collide_with_areas = fruit
		query.collide_with_bodies = !fruit
		var space_state = get_world_2d().direct_space_state
		var result = space_state.intersect_ray(query)
		if result:
			hits.append(result)
	return hits


func input_to_move():
	var direction: float
	var jump: bool
	if ai_controller.heuristic == "human":
		direction = Input.get_axis("left", "right")
		jump = Input.is_action_just_pressed("jump")
	else:
		direction = ai_controller.move_action
		jump = ai_controller.jump_action

	if jump and is_on_floor():
		velocity.y = JUMP_VELOCITY

	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	if velocity.x == 0:
		if sprite.animation != "idle" and is_on_floor():
			sprite.animation = "idle"
	else:
		if sprite.animation != "run" and is_on_floor():
			sprite.animation = "run"

		sprite.flip_h = velocity.x < 0


func fruit_eaten(kind: Fruit.FruitKind):
	match kind:
		Fruit.FruitKind.GOOD:
			good_fruit_eaten()
		Fruit.FruitKind.EVIL:
			evil_fruit_eaten()
		Fruit.FruitKind.DEATH:
			death_fruit_eaten()


func good_fruit_eaten():
	GameState.score += 10
	num_good_fruit_eaten += 1
	if num_good_fruit_eaten == max_good_fruit:
		GameState.score += 100
		await get_tree().create_timer(1).timeout
		game_over()


func evil_fruit_eaten():
	GameState.score -= 10


func death_fruit_eaten():
	GameState.score = -1000
	game_over()
