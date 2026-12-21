extends RichTextLabel


## Speed at which the marquee scrolls in px/s.
@export_custom(0, "suffix:px/s") var speed: float
@export var extra_margin: float
@export_multiline var prefix: String


@onready var start_pos = global_position.x


func _ready() -> void:
	text = prefix + tr(text)
	reset_size()
	global_position.x = extra_margin


func _process(delta: float) -> void:
	var rect = get_global_rect()
	if rect.end.x <= start_pos:
		global_position.x = extra_margin
	global_position.x -= speed * delta
