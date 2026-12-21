extends Control

@onready var texture_rect: TextureRect = $SubViewportContainer/SubViewport/TextureRect
@onready var sub_viewport: SubViewport = $SubViewportContainer/SubViewport

var texture: ImageTexture

func _ready() -> void:
	texture = ImageTexture.create_from_image(sub_viewport.get_texture().get_image())
	texture_rect.texture = texture

func _process(delta: float) -> void:
	texture.update(sub_viewport.get_texture().get_image())
