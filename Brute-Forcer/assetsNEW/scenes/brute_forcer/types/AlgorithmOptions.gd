class_name AlgorithmOptions
extends Node

## How many unique local maxima to return. 
var _maxima: int = 3

## How many rounds of honing to perform. Each round of honing gets the final resulting tases closer to their maxima.
## If this value is negative, honing goes until it's naturally finished (maxima are found, within bounds).
var _honing_rounds: int = 10

## For honing, the default radius to have for the angle if the radius passed in was 0.
var _default_angle_radius: float = 0.1
## For honing, the default radius to have for the power if the radius passed in was 0.
var _default_power_radius: float = 1.0

var _honing_angle_granularity: int = 11
var _honing_power_granularity: int = 11
var _honing_force_no_delay: bool = false

var _float_honing_rad := 10
var _float_honing_step := 1

func honing_rounds(rounds: int) -> AlgorithmOptions:
	_honing_rounds = rounds
	return self

func maxima(num: int) -> AlgorithmOptions:
	_maxima = num
	return self

func default_honing_radii(angle: float, power: float) -> AlgorithmOptions:
	_default_angle_radius = angle
	_default_power_radius = power
	return self

func honing_gran(angle: int, power: int, no_delay: bool = false) -> AlgorithmOptions:
	_honing_angle_granularity = angle
	_honing_power_granularity = power
	_honing_force_no_delay = no_delay
	return self

func float_honing(rad: int, step: int) -> AlgorithmOptions:
	_float_honing_rad = rad
	_float_honing_step = step
	return self
