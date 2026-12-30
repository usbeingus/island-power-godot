extends Node
@export var sun: DirectionalLight3D
@export var world_env: WorldEnvironment
@export var ocean: MeshInstance3D
var _planes: Array[PlaneMesh] = []

func _ready() -> void:
	for sub: int in [32, 64, 96]:
		var m := PlaneMesh.new()
		m.size = Vector2(600, 600)
		m.subdivide_width = sub
		m.subdivide_depth = sub
		_planes.append(m)
	set_quality.call_deferred(1)

func set_quality(q: int) -> void:
	q = clampi(q, 0, 2)
	var vp := get_viewport()
	vp.scaling_3d_scale = [0.65, 0.8, 1.0][q]
	vp.msaa_3d = Viewport.MSAA_DISABLED if q == 0 else Viewport.MSAA_2X
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if q == 0 else Viewport.SCREEN_SPACE_AA_DISABLED
	if sun:
		sun.shadow_enabled = q > 0
		sun.directional_shadow_max_distance = [20.0, 30.0, 40.0][q]
	if world_env and world_env.environment:
		world_env.environment.fog_aerial_perspective = [0.0, 0.3, 0.4][q]
	if ocean and _planes.size() == 3:
		ocean.mesh = _planes[q] # set the ocean material as Material Override
	for node in get_tree().get_nodes_in_group("grass"):
		var chunk := node as MultiMeshInstance3D
		if chunk and chunk.multimesh:
			chunk.multimesh.visible_instance_count = int(chunk.multimesh.instance_count * [0.3, 0.6, 1.0][q])
