extends Area2D
class_name editorDeco
var animSpeed := 0
var f := 0.0
var fr = 0
var collision = false
var d = 0
var color : Color
var imageFileName = ""
@onready var sprite: Sprite2D = $Sprite2D
var levelPath = ""
var fail = false
func _ready() -> void:
	$CollisionShape2D.shape = $CollisionShape2D.shape.duplicate()
	if imageFileName != "":
		sprite.texture = load_image(levelPath + "/" + imageFileName)

func load_image(path: String):
	var image = Image.load_from_file(path)
	var texture = ImageTexture.create_from_image(image)
	if texture == null:
		fail = true
	return texture


func _physics_process(delta: float) -> void:
	if fail:
		sprite.texture = load("res://assetsNEW/graphics/stage/deco/EDITOR/error.png")
	if sprite.texture == null:
		if imageFileName != "":
			sprite.texture = load_image(levelPath + "/" + imageFileName)
	if sprite.texture == null:
		sprite.texture = load("res://assetsNEW/graphics/stage/deco/EDITOR/error.png") #last resort
	if d == 0:
		d = 1
		if collision:
			var bitmap = BitMap.new()
			bitmap.create_from_image_alpha(sprite.texture.get_image())
			var polygons = bitmap.opaque_to_polygons(Rect2(Vector2(0, 0), bitmap.get_size()),1)
			for polygon in polygons:
				var collider = CollisionPolygon2D.new()
				collider.polygon = polygon
				$StaticBody2D.add_child(collider)
				collider.position -= sprite.texture.get_size()/2
	$CollisionShape2D.shape.size = sprite.texture.get_size() / sprite.hframes*sprite.vframes
	f += animSpeed
	if f > 100:
		f = 0
		fr += 1 
		if fr > (sprite.hframes*sprite.vframes)-1:
			fr = 0
	sprite.frame = fr
