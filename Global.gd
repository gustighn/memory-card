extends Node

var player_count: int = 1
var scores: Array[int] = [0, 0, 0, 0]
var current_turn: int = 0

func reset_game() -> void:
	scores = [0, 0, 0, 0]
	current_turn = 0
