class_name IntUtils
extends Node

## Returns the given int number as a hex string
static func as_hex_string(num: int) -> String:
	return "%x" % num

## Converts a hex string back into an int value
static func from_hex_string(hex_string: String) -> int:
	return hex_string.hex_to_int()
