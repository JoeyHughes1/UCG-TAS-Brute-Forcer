extends CanvasLayer
class_name EndlessHUD

@onready var tscore_text := $TotalScore as RichTextLabel
@onready var lcleared_text := $LevelsCleared as RichTextLabel

@onready var skips_text = $Skips as Label
@onready var etime_text = $EndlessTime as RichTextLabel
@onready var nlevel_text = $NextLevel as RichTextLabel
@onready var demon_bar = $DemonBar as TextureProgressBar
@onready var demon_glow: TextureRect = $DemonBar/DemonGlow

func extra_skip() -> void:
	$SkipAnimation.play(&"extra_skip")
