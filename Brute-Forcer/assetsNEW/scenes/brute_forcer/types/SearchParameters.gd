## Parameters for a search for a single best next shot. Lists the bounds of the
## angle, power, and delay of a shot
class_name SearchParameters
extends Node


var angle_min: float = -180
var angle_max: float = 180
var angle_step: float = 1
## How many angles to check between min and max
var angle_granularity: int:
	set(new_val):
		angle_step = _get_float_step_size(angle_min, angle_max, new_val)
	get:
		return floori(((angle_max - angle_min) / angle_step) + 0.00001) + 1

## A range of angles within angle_min and angle_max can be excluded from the search.
## INF means no exclusion.
var exclude_angle_min: float = INF
var exclude_angle_max: float = INF

var power_min: float = 175
var power_max: float = 175
var power_step: float = 0
## How many power values to check between min and max
var power_granularity: int:
	set(new_val):
		power_step = _get_float_step_size(power_min, power_max, new_val)
	get:
		return floori(((power_max - power_min) / power_step) + 0.00001) + 1

var delay_min: int = 0
var delay_max: int = 0
## The jump between delay values checked between min and max. 1 means every value is checked, 2 is every other, etc.
var delay_step: int = 0

func print_steps() -> void:
	print("Search param steps: A: %.12f, P: %.12f, D: %d" % [angle_step, power_step, delay_step])

func has_excluded_angles() -> bool:
	return exclude_angle_min != INF and exclude_angle_max != INF

## Sets this params angle values, with a min, max, and granularity. Returns self for chaining
## Resets angle exclusions to nothing.
func set_angle(min: float, max: float, granularity: float = 0) -> SearchParameters:
	angle_min = min
	angle_max = max
	if angle_max < angle_min:
		print("YOUR ANGLE MIN AND MAX ARE BACKWARDS!!! FIX IT!!!!")
	angle_granularity = granularity
	exclude_angle_min = INF
	exclude_angle_max = INF
	return self

## Sets this params min and max angle values to the first param plus and minus
## the second, and sets the granularity. Returns self for chaining.
## Resets angle exclusions to nothing.
func set_angle_around(angle: float, radius: float, granularity: float = 0) -> SearchParameters:
	angle_min = angle - radius
	angle_max = angle + radius
	if angle_max < angle_min:
		print("YOUR ANGLE MIN AND MAX ARE BACKWARDS!!! FIX IT!!!!")
	angle_granularity = granularity
	exclude_angle_min = INF
	exclude_angle_max = INF
	return self

## Sets the angle exclusion range, with a min and max.
func excl_angle(min: float, max: float) -> SearchParameters:
	if min <= angle_min or min >= angle_max:
		print("Search Parameters angle exclusion set failed, min was out of range.")
		return self
	if max <= angle_min or max >= angle_max:
		print("Search Parameters angle exclusion set failed, max was out of range.")
		return self
	exclude_angle_min = min
	exclude_angle_max = max
	if !is_zero_approx(angle_step):
		var angle_total := angle_max - angle_min
		var exclusion_total := exclude_angle_max - exclude_angle_min
		angle_step = (angle_total - exclusion_total) / (angle_total / angle_step)
	return self

## Sets this params power values, with a min, max, and granularity
func set_power(min: float, max: float, granularity: float = 0) -> SearchParameters:
	power_min = min
	power_max = max
	power_granularity = granularity
	return self

## Sets this params delay values, with a min, max, and step
func set_delay(min: int, max: int, step: int = 0) -> SearchParameters:
	delay_min = min
	delay_max = max
	delay_step = step
	return self

static func _get_float_step_size(min_val: float, max_val: float, count: int):
	if count <= 1 or is_equal_approx(min_val, max_val):
		return 0
	return (max_val - min_val) / float(count - 1)

## Generates Search Parameters for searching around the given shot with the
## given radii for each val.
## If angle or power radii are 0, sets them to higher values to ensure we search around all three vals.
## If delay radius is 0, sets it to 1. But if force_no_delay is true then delay_radius is always set to 0.
static func around_shot(
	shot: Shot,
	honing_radii: HoningRadii,
	angle_gran: int = 11,
	power_gran: int = 11,
	force_no_delay: bool = false
) -> SearchParameters:
	var shot_angle = shot.angle()
	var shot_power = shot.power()
	
	var final_angle_radius := maxf(honing_radii.angle_radius, 0.0)
	var final_power_radius := maxf(honing_radii.power_radius, 0.0)
	var final_delay_radius := maxi(1, honing_radii.delay_radius/2) if not force_no_delay else 0
	
	var search_params := SearchParameters.new()
	search_params.angle_min = shot_angle - final_angle_radius
	search_params.angle_max = shot_angle + final_angle_radius
	search_params.angle_granularity = angle_gran
	search_params.power_min = maxf(shot_power - final_power_radius, Player.DRAG_CANCEL)
	search_params.power_max = minf(shot_power + final_power_radius, Player.MAX_DRAG)
	search_params.power_granularity = power_gran
	search_params.delay_min = maxi(shot.delay - final_delay_radius, 0)
	search_params.delay_max = shot.delay + final_delay_radius
	search_params.delay_step = maxi(final_delay_radius/10, 1) if not force_no_delay else 0
	
	return search_params

static func around_shots(
	shots: Array[Shot],
	honing_radii_list: Array[HoningRadii],
	angle_gran: int = 11,
	power_gran: int = 11,
	force_no_delay: bool = false
) -> Array[SearchParameters]:
	var params_list: Array[SearchParameters] = []
	for i in range(shots.size()):
		params_list.append(around_shot(
			shots[i],
			honing_radii_list[i],
			angle_gran,
			power_gran,
			force_no_delay
		))
	
	return params_list
