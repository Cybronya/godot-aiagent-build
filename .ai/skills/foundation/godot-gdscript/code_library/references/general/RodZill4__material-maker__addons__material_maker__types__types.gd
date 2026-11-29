# Source:  https://github.com/RodZill4/material-maker/blob/7d6daae3c74c09720afe4138ce09699ab3591ce1/addons/material_maker/types/types.gd
# Repo:    RodZill4/material-maker (star 6030) | License: MIT | Collected: 2026-10-28
# Commit:  7d6daae3c74c
extends Node
class_name MMType

static func serialize_value(value):
	if typeof(value) == TYPE_COLOR:
		return { type="Color", r=value.r, g=value.g, b=value.b, a=value.a }
	elif typeof(value) == TYPE_OBJECT and value.has_method("serialize"):
		return value.serialize()
	return value

static func deserialize_value(data):
	if typeof(data) == TYPE_DICTIONARY:
		if data.has("type"):
			if data.type == "Color":
				return Color(data.r, data.g, data.b, data.a)
			elif data.type == "Gradient":
				var gradient = MMGradient.new()
				gradient.deserialize(data)
				return gradient
			elif data.type == "Curve":
				var curve = MMCurve.new()
				curve.deserialize(data)
				return curve
			elif data.type == "Polygon":
				var polygon = MMPolygon.new()
				polygon.deserialize(data)
				return polygon
			elif data.type == "Splines":
				var splines = MMSplines.new()
				splines.deserialize(data)
				return splines
			elif data.type == "Pixels":
				var splines = MMPixels.new()
				splines.deserialize(data)
				return splines
			elif data.type == "Lattice":
				var lattice = MMLattice.new()
				lattice.deserialize(data)
				return lattice
		elif data.has("r") and data.has("g") and data.has("b") and data.has("a"):
			return Color(data.r, data.g, data.b, data.a)
	# in previous releases, Gradients were serialized as arrays
	elif typeof(data) == TYPE_ARRAY:
		var gradient = MMGradient.new()
		gradient.deserialize(data)
		return gradient
	return data
