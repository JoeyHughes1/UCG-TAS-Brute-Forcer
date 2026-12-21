class_name HoningRadii
extends Node

var angle_radius: float
var power_radius: float
var delay_radius: int

func _init(angle_rad: float, power_rad: float, delay_rad: int) -> void:
	angle_radius = angle_rad
	power_radius = power_rad
	delay_radius = delay_rad

## Returns a new HoningRadii object made from the step values from a search parameter object
static func from_search_param_steps(search_params: SearchParameters, default_angle_rad = null, default_power_rad = null) -> HoningRadii:
	var new_rad = HoningRadii.new(search_params.angle_step, search_params.power_step, search_params.delay_step)
	if default_angle_rad != null and is_zero_approx(new_rad.angle_radius):
		new_rad.angle_radius = default_angle_rad
	if default_power_rad != null and is_zero_approx(new_rad.power_radius):
		new_rad.power_radius = default_power_rad
	return new_rad

## Returns a list of honing radii made from the step values of each corresponding search params object
static func list_from_search_param_list(search_params_list: Array[SearchParameters], default_angle_rad = null, default_power_rad = null) -> Array[HoningRadii]:
	var final_array: Array[HoningRadii] = []
	for params in search_params_list:
		final_array.append(from_search_param_steps(params, default_angle_rad, default_power_rad))
	return final_array
