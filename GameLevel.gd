extends Control

@export var card_scene: PackedScene
@export var card_back_texture: Texture2D
@export var card_front_textures: Array[Texture2D]

@onready var grid_container: GridContainer = $GridContainer
@onready var score_label: Label = $HUD/ScoreLabel
@onready var turn_label: Label = $HUD/TurnLabel
@onready var timer_label: Label = $HUD/TimerLabel
@onready var win_panel: Control = $WinPanel
@onready var lose_panel: Control = $LosePanel

var flipped_cards: Array[Card] = []
var pairs_found: int = 0
var total_pairs: int = 6
var time_left: float = 60.0
var can_interact: bool = true
var is_game_over: bool = false

func _ready() -> void:
	win_panel.hide()
	lose_panel.hide()
	setup_board(total_pairs)
	update_hud()

func _process(delta: float) -> void:
	if is_game_over:
		return
	time_left -= delta
	timer_label.text = "Waktu: " + str(ceili(time_left))
	if time_left <= 0:
		game_over(false)

func setup_board(pair_count: int) -> void:
	var deck_ids: Array[int] = []
	for i in range(pair_count):
		deck_ids.append(i)
		deck_ids.append(i)
	deck_ids.shuffle()

	for id in deck_ids:
		var card: Card = card_scene.instantiate()
		card.card_id = id
		card.back_texture = card_back_texture
		card.front_texture = card_front_textures[id % card_front_textures.size()]
		card.card_clicked.connect(_on_card_clicked)
		grid_container.add_child(card)

func _on_card_clicked(card: Card) -> void:
	if not can_interact or flipped_cards.size() >= 2:
		return
	card.flip_open()
	flipped_cards.append(card)

	if flipped_cards.size() == 2:
		can_interact = false
		await get_tree().create_timer(0.8).timeout
		check_match()

func check_match() -> void:
	var card_a = flipped_cards[0]
	var card_b = flipped_cards[1]

	if card_a.card_id == card_b.card_id:
		card_a.is_matched = true
		card_b.is_matched = true
		pairs_found += 1
		Global.scores[Global.current_turn] += 10
		if pairs_found >= total_pairs:
			game_over(true)
	else:
		card_a.flip_close()
		card_b.flip_close()
		if Global.player_count > 1:
			Global.current_turn = (Global.current_turn + 1) % Global.player_count

	flipped_cards.clear()
	can_interact = true
	update_hud()

func update_hud() -> void:
	score_label.text = "Skor P" + str(Global.current_turn + 1) + ": " + str(Global.scores[Global.current_turn]) + "  |  "
	turn_label.text = "Giliran: Pemain " + str(Global.current_turn + 1) + "  |  "

func game_over(is_win: bool) -> void:
	is_game_over = true
	if is_win:
		win_panel.show()
	else:
		lose_panel.show()
