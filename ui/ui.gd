extends CanvasLayer

@onready var score_label = %ScoreLabel


func _ready() -> void:
	Events.score_changed.connect(_on_score_changed)


func _on_score_changed(new_score: int) -> void:
	score_label.text = "Score: " + str(new_score)
