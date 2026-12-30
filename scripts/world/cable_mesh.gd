class_name CableMesh
extends RefCounted

## Parabolic approximation of a catenary. Points are in the parent's space.
## Returns null if the ends are too close.
static func build(a: Vector3, b: Vector3, sag := 0.35, segs := 10) -> ArrayMesh:
	var length := a.distance_to(b)
	if length < 0.05:
		return null
	var dir := (b - a) / length
	var ref := Vector3.RIGHT if absf(dir.dot(Vector3.UP)) > 0.99 else Vector3.UP
	var side := dir.cross(ref).normalized()
	var up := side.cross(dir).normalized()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in segs + 1:
		var t := float(i) / segs
		var p := a.lerp(b, t) + Vector3.DOWN * sag * 4.0 * t * (1.0 - t)
		for j in 5:
			var ang := TAU * j / 4.0
			var n := side * cos(ang) + up * sin(ang)
			st.set_normal(n)
			st.set_uv(Vector2(t * length, j / 4.0))
			st.add_vertex(p + n * 0.035)
	for i in segs:
		for j in 4:
			var k := i * 5 + j
			for idx: int in [k, k + 1, k + 5, k + 1, k + 6, k + 5]: # clockwise = front face
				st.add_index(idx)
	return st.commit()
