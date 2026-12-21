## A single shot within a LevelTas. Has a x and y velocity, as well as a delay before shooting
## Should be treated as immutable.
class_name Shot
extends Node

## The x velocity of the shot. The vector this is part of should be analogous
## to the mouse drag distance, already taking into account invert shot and power sensitivity
var vx: float = 0
## The y velocity of the shot. The vector this is part of should be analogous
## to the mouse drag distance, already taking into account invert shot and power sensitivity
var vy: float = 0
## The integer delay in frames between being able to shoot and making the shot.
## Must be non negative. A delay of 0 is essentially possible in vanilla by using buffer shot,
## so it is allowed here.
var delay: int = 0

func _init(new_vx: float, new_vy: float, new_delay: int) -> void:
	vx = FloatUtils.to_single_precision(new_vx)
	vy = FloatUtils.to_single_precision(new_vy)
	delay = new_delay

## Returns the shot's vx and vy as a Vector2
func vec() -> Vector2:
	return Vector2(vx, vy)

## Returns this Shot as a dictionary.
func to_primitives() -> Dictionary:
	return {
		"vx": FloatUtils.as_hex_string(vx),
		"vy": FloatUtils.as_hex_string(vy),
		"delay": delay
	}

func _to_string() -> String:
	return "Vec(%s, %s, %d)  /  Polar(%.18f, %.18f, %d)" % [FloatUtils.to_exact_string(vx), FloatUtils.to_exact_string(vy), delay, angle(), power(), delay]

## The angle of this shot in polar, in degrees.
func angle() -> float:
	return rad_to_deg(vec().angle())

## The power of this shot, i.e. the length of it as a vector.
func power() -> float:
	return vec().length()

## Returns true if this is a valid, shootable shot.
func is_valid() -> bool:
	var power = power()
	return power <= Player.MAX_DRAG and power >= Player.DRAG_CANCEL and delay >= 0

## Returns a string that uniquely identifies this shot
func as_key_string() -> String:
	return FloatUtils.as_hex_string(vx) + "," + FloatUtils.as_hex_string(vy) + "," + IntUtils.as_hex_string(delay)

## Returns a Shot created from a key string
static func from_key_string(key: String) -> Shot:
	var strings = key.split(",")
	return Shot.new(
		FloatUtils.from_hex_string(strings[0]),
		FloatUtils.from_hex_string(strings[1]),
		IntUtils.from_hex_string(strings[2])
	)

## Creates a shot with a direction vector made from polar inputs
static func from_polar(deg: float, distance: float, delay: int) -> Shot:
	var vec = Vector2.from_angle(deg_to_rad(deg)) * distance
	return Shot.new(vec.x, vec.y, delay)


## Returns a Shot from the dictionary, or null if something went wrong with parsing.
static func from_dict(dict: Dictionary) -> Shot:
	var raw_vx = dict.get("vx")
	var raw_vy = dict.get("vy")
	var raw_delay = dict.get("delay")
	
	if raw_vx == null or raw_vx is not String or is_nan(FloatUtils.from_hex_string(raw_vx)):
		push_error("Shot has no valid vx")
		return null
	if raw_vy == null or raw_vy is not String or is_nan(FloatUtils.from_hex_string(raw_vy)):
		push_error("Shot has no valid vy")
		return null
	if raw_delay == null or (raw_delay is not float and raw_delay is not int):
		push_error("Shot has no valid delay")
		return null
	if raw_delay < 0:
		push_error("Shot delay is negative")
		return null
	
	return Shot.new(FloatUtils.from_hex_string(raw_vx), FloatUtils.from_hex_string(raw_vy), int(raw_delay))
