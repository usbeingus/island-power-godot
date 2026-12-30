class_name DeviceSpawner
extends RefCounted

static func load_defs(path := "res://data/devices.json") -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("Missing " + path)
		return {}
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return data if data is Dictionary else {}

## Uses the final art scene if it exists, otherwise a placeholder box.
static func spawn(id: String, defs: Dictionary) -> Node3D:
	var def: Dictionary = defs.get(id, {})
	var path: String = def.get("scene", "")
	if path != "" and ResourceLoader.exists(path):
		var packed := load(path) as PackedScene
		if packed:
			var node := packed.instantiate()
			if node is Node3D:
				return node
			node.free()
	var box := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1, 1.5, 1)
	box.mesh = mesh
	box.position.y = 0.75
	var holder := Node3D.new()
	holder.name = id
	holder.add_child(box)
	return holder
