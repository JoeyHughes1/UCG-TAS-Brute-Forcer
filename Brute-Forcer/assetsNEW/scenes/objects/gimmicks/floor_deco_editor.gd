extends EditorSand
@export var decoTypes : Array[Texture]

var variables = {"deco" : 0}
var decos = {
	TILES = 0,
	GOLF = 1,
	DIRT = 2,
	ASPHALT = 3,
	CHUCKLE = 4,
	MART = 5,
	ARCADE = 6,
	SNOW = 7,
	METAL = 8,
	GRASS = 9,
	GOLFCENTRAL = 10
}
func _ready():
	if level == null and owner is Level:
		level = owner
	var a = 0
	for i in $Polygon2D.polygon:
		var p = $points/point1.duplicate()
		$points.add_child(p)
		points.append(p)
		p.position = i
		a += 1
	$points/point1.queue_free()
	$CollisionPolygon2D.polygon = $Polygon2D.polygon
	if !is_in_group("editorObject"):
		$points.queue_free()
	$Polygon2D.texture = decoTypes[deco]


func _physics_process(delta):
	$Polygon2D.texture = decoTypes[deco]
	var a = 0
	if is_in_group("editorObject"):
		deco = variables.deco
		for i in points:
			if i == null:
				queue_free()
				return
			$Polygon2D.polygon[a] = i.position
			a += 1
		$CollisionPolygon2D.polygon = $Polygon2D.polygon
