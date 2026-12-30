extends Node3D
## Add to the island scene for testing only. Spawns 30 devices and cables.
@export var cable_material: ShaderMaterial
var _times: PackedFloat32Array = []
var _elapsed := 0.0
var _draws := 0
var _prims := 0

func _ready() -> void:
	var defs := DeviceSpawner.load_defs()
	var ids := ["turbine", "solar_panel", "battery", "pole"]
	for i in 30:
		var d := DeviceSpawner.spawn(ids[i % ids.size()], defs)
		add_child(d)
		var p := Vector3((i % 6) * 5.0 - 12.5, d.position.y, floorf(i / 6.0) * 5.0 - 25.0)
		d.position = p
		var mesh := CableMesh.build(Vector3(p.x, 1.2, p.z), Vector3(0, 1.5, 0))
		if mesh:
			var c := MeshInstance3D.new()
			c.mesh = mesh
			c.material_override = cable_material
			c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(c)

func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed < 5.0: # warm-up
		return
	_times.append(delta * 1000.0)
	_draws = maxi(_draws, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	_prims = maxi(_prims, int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
	if _elapsed >= 65.0:
		_times.sort()
		var p95 := _times[int(_times.size() * 0.95)]
		var ok := p95 <= 17.5 and _draws < 150 and _prims < 150000
		var text := "%s  p95 %.1f ms  draws %d  prims %d" % ["PASS" if ok else "FAIL", p95, _draws, _prims]
		print(text)
		var label := Label.new()
		label.text = text
		label.position = Vector2(20, 20)
		add_child(label)
		set_process(false)
