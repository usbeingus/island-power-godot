extends MultiMeshInstance3D
## Place several on a 16 m grid and add each to the group "grass".
@export var material: ShaderMaterial
@export var count := 400
@export var size := 16.0
@export var island_radius := 55.0

func _ready() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v: Array in [[Vector3(-0.05, 0, 0), Vector2(0, 1)], [Vector3(0, 0.45, 0), Vector2(0.5, 0)], [Vector3(0.05, 0, 0), Vector2(1, 1)]]:
		st.set_normal(Vector3.UP)
		st.set_uv(v[1])
		st.add_vertex(v[0])
	var points: Array[Transform3D] = []
	for i in count:
		var p := Vector3(randf_range(-0.5, 0.5) * size, 0, randf_range(-0.5, 0.5) * size)
		var w := global_transform * p
		if Vector2(w.x, w.z).length() < island_radius - 1.0:
			var b := Basis(Vector3.UP, randf() * TAU).scaled(Vector3.ONE * randf_range(0.6, 1.4))
			points.append(Transform3D(b, p))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = st.commit()
	mm.instance_count = points.size()
	for i in points.size():
		mm.set_instance_transform(i, points[i])
	multimesh = mm
	material_override = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visibility_range_end = 40.0
