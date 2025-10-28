class_name Fruit
extends Node2D

@onready var good_sprite = %GoodSprite
@onready var evil_sprite = %EvilSprite
@onready var death_sprite = %DeathSprite

enum FruitKind { GOOD, EVIL, DEATH }

@export var kind: FruitKind = FruitKind.GOOD

var eaten = false
var sprite: AnimatedSprite2D


func _ready():
	good_sprite.visible = false
	match kind:
		FruitKind.GOOD:
			sprite = good_sprite
		FruitKind.EVIL:
			sprite = evil_sprite
		FruitKind.DEATH:
			sprite = death_sprite

	sprite.visible = true


func _on_area_2d_body_entered(body: Node2D):
	if body.is_in_group("player"):
		var player: Player = body as Player
		if eaten:
			return
		eaten = true
		player.fruit_eaten(kind)
		sprite.animation = "eaten"
