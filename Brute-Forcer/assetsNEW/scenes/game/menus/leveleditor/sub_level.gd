extends Button
var idx = 0
var file = ""
var list = []
var worldName = ""
@onready var player: EditorLevelPlayer = $"../../../../../.."

func _ready() -> void:
	connect("pressed",pressed)


func pressed():
	player.start(file,idx,list,worldName)
