extends TextureButton
class_name Card

signal card_clicked(card_instance: Card)

@export var card_id: int = 0
@export var back_texture: Texture2D
@export var front_texture: Texture2D

var is_flipped: bool = false
var is_matched: bool = false

func _ready() -> void:
	texture_normal = back_texture
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	if is_flipped or is_matched:
		return
	card_clicked.emit(self)

func flip_open() -> void:
	is_flipped = true
	var tween = create_tween()
	tween.tween_property(self, "scale:x", 0.0, 0.1)
	tween.tween_callback(func(): texture_normal = front_texture)
	tween.tween_property(self, "scale:x", 1.0, 0.1)

func flip_close() -> void:
	is_flipped = false
	var tween = create_tween()
	tween.tween_property(self, "scale:x", 0.0, 0.1)
	tween.tween_callback(func(): texture_normal = back_texture)
	tween.tween_property(self, "scale:x", 1.0, 0.1)
