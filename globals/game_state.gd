extends Node

var score: int = 0:
	set = _set_score


func _set_score(new_score: int) -> void:
	score = new_score
	Events.score_changed.emit(score)
