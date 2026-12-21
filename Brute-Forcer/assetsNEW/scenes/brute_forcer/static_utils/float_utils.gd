## Utility functions for single precision floating point numbers in godot
class_name FloatUtils
extends Node

## Bit mask for the sign bit in IEEE 754 float32
const _SIGN_BIT := 0x80000000
## Infinity magnitude in IEEE 754 float32
const _MAX_MAGNITUDE := 0x7F800000

## Converts the float value into 32-bit single precision.
## Godot floats are by default double precision, this throws away any extra precision from that.
static func to_single_precision(value: float) -> float:
	if is_nan(value) or value == INF:
		return value
	var bytes := PackedByteArray()
	bytes.resize(4)
	bytes.encode_float(0, value)
	return bytes.decode_float(0)

## Moves a 32-bit float a certain number of steps, either in the positive or negative direction.
## Can be used to essentially "increment" a float number to the very next possible value.
## This function was made with AI help.
static func move_float(value: float, steps: int) -> float:
	if is_nan(value) or steps == 0:
		return value
	if is_inf(value):
		# Keep INF if moving further in the same direction; otherwise step off INF
		if (value > 0.0 and steps > 0) or (value < 0.0 and steps < 0):
			return value

	var bytes := PackedByteArray()
	bytes.resize(4)
	bytes.encode_float(0, value)
	#print("Before: ", bytes.hex_encode())

	var raw: int = bytes.decode_u32(0)
	var is_negative := (raw & _SIGN_BIT) != 0
	var magnitude := raw & ~_SIGN_BIT

	# Normalize -0.0 magnitude to 0 so crossing zero is consistent
	if magnitude == 0:
		magnitude = 0
		is_negative = false

	var remaining := absi(steps)
	# Positive steps move toward +INF (increase magnitude if positive, decrease if negative)
	# Negative steps move toward -INF (increase magnitude if negative, decrease if positive)
	var toward_same_sign := (steps > 0 and not is_negative) or (steps < 0 and is_negative)

	while remaining > 0:
		if toward_same_sign:
			var space_to_inf := _MAX_MAGNITUDE - magnitude
			if remaining <= space_to_inf:
				magnitude += remaining
				remaining = 0
			else:
				magnitude = _MAX_MAGNITUDE
				remaining = 0
		else:
			if remaining < magnitude:
				magnitude -= remaining
				remaining = 0
			elif remaining == magnitude:
				# Land cleanly on +0.0
				magnitude = 0
				is_negative = false
				remaining = 0
			else:
				# Cross zero and flip sign for the remaining steps
				remaining -= magnitude + 1
				magnitude = 1
				is_negative = not is_negative
				toward_same_sign = not toward_same_sign

	var out_bits := magnitude | (_SIGN_BIT if is_negative else 0)
	bytes.encode_u32(0, out_bits)
	#print("After: ", bytes.hex_encode())
	return bytes.decode_float(0)

## Turns the float value into its decimal representation with no lost accuracy.
## Can make very long strings
## This function was made with AI help.
static func to_exact_string(value: float) -> String:
	if is_nan(value):
		return "NaN"
	if value == INF:
		return "Infinity"
	if value == -INF:
		return "-Infinity"

	var bytes := PackedByteArray()
	bytes.resize(4)
	bytes.encode_float(0, value)
	var bits: int = bytes.decode_u32(0)

	var sign_str: String = "-" if (bits >> 31) != 0 else ""

	if value == 0.0:
		return sign_str + "0.0"

	var exp_bits: int = (bits >> 23) & 0xFF
	var mantissa: int = bits & 0x7FFFFF

	var exponent: int
	if exp_bits == 0:
		exponent = -149
	else:
		mantissa |= 0x800000
		exponent = (exp_bits - 127) - 23

	if exponent >= 0:
		return sign_str + str(mantissa << exponent) + ".0"

	var shift: int = -exponent
	var int_part: int = 0
	var rem: int = mantissa

	# Safe check: never evaluate (1 << shift) when shift >= 63
	if shift < 63:
		int_part = mantissa >> shift
		rem = mantissa & ((1 << shift) - 1)

	if rem == 0:
		return sign_str + str(int_part) + ".0"

	var num_bits := PackedByteArray()
	num_bits.resize(shift)
	# mantissa only ever has at most 24 significant bits
	for i in range(mini(shift, 24)):
		num_bits[i] = (rem >> i) & 1

	var frac_str := ""
	for step in range(shift):
		var carry: int = 0
		for i in range(shift):
			var val: int = num_bits[i] * 10 + carry
			num_bits[i] = val & 1
			carry = val >> 1
		frac_str += str(carry)
	
	return (sign_str + str(int_part) + "." + frac_str).rstrip("0")

## Encodes a float as a 32-bit IEEE 754 hex string (8 hex chars, e.g. "0000803f").
## This function was made with AI help.
static func as_hex_string(value: float) -> String:
	var bytes := PackedByteArray()
	bytes.resize(4)
	bytes.encode_float(0, value)
	return bytes.hex_encode()


## Decodes an 8-character (or up to 8-character) hex string into a 32-bit float.
## Returns NAN if the string is invalid hex or longer than 4 bytes (8 hex digits).
## This function was made with AI help.
static func from_hex_string(hex: String) -> float:
	var cleaned := hex.strip_edges()
	if cleaned.begins_with("0x") or cleaned.begins_with("0X"):
		cleaned = cleaned.substr(2)

	# A 32-bit float is 4 bytes = 8 hex characters max
	if cleaned.is_empty() or cleaned.length() > 8 or not cleaned.is_valid_hex_number(false):
		return NAN

	# Left-pad with zeros if fewer than 8 hex digits were given
	cleaned = cleaned.lpad(8, "0")

	var bytes := cleaned.hex_decode()
	if bytes.size() != 4:
		return NAN

	return bytes.decode_float(0)

## Encodes a float as a 64-bit hex string.
## This function was made with AI help.
static func as_double_hex_string(value: float) -> String:
	var bytes := PackedByteArray()
	bytes.resize(8)
	bytes.encode_double(0, value)
	return bytes.hex_encode()


## Decodes a 16-character (or up to 16-character) hex string into a 64-bit float.
## Returns NAN if the string is invalid hex or longer than 4 bytes (8 hex digits).
## This function was made with AI help.
static func from_double_hex_string(hex: String) -> float:
	var cleaned := hex.strip_edges()
	if cleaned.begins_with("0x") or cleaned.begins_with("0X"):
		cleaned = cleaned.substr(2)

	# A 64-bit float is 8 bytes = 16 hex characters max
	if cleaned.is_empty() or cleaned.length() > 16 or not cleaned.is_valid_hex_number(false):
		return NAN

	# Left-pad with zeros if fewer than 16 hex digits were given
	cleaned = cleaned.lpad(16, "0")

	var bytes := cleaned.hex_decode()
	if bytes.size() != 8:
		return NAN

	return bytes.decode_double(0)
