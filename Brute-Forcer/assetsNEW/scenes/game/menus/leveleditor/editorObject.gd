extends Resource
class_name EditorObject

@export var variables : Array[editorVariable]
@export_file("*.tscn") var object : String
@export var credit : String
@export var objectPreviewOverwrite : Texture2D
@export var objectPreviewOverwriteScale := Vector2(1,1)
