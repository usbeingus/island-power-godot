class_name SolarWash
extends RefCounted

static func set_dirt(panel: GeometryInstance3D, value: float) -> void:
	if not is_instance_valid(panel):
		return
	var d := clampf(value, 0.0, 1.0)
	panel.set_meta("dirt", d)
	panel.set_instance_shader_parameter("dirt", d)

## Call every frame while the sprayer hits the panel. Returns the dirt left.
static func spray(panel: GeometryInstance3D, delta: float, rate := 0.4) -> float:
	if not is_instance_valid(panel):
		return 0.0
	set_dirt(panel, move_toward(float(panel.get_meta("dirt", 0.0)), 0.0, delta * rate))
	return float(panel.get_meta("dirt", 0.0))
