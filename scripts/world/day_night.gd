extends Node3D
## Attach to the island root. Assign the nodes in the Inspector.

@export var world_env: WorldEnvironment
@export var sun: DirectionalLight3D
@export var sky_mat: ShaderMaterial
@export var porch: OmniLight3D
@export var grid_light: OmniLight3D
@export var lantern: SpotLight3D
@export var day_length_sec := 480.0
@export_range(0.0, 24.0) var hour := 8.0
@export_range(0.0, 1.0) var cloud := 0.2
@export_range(0.0, 1.0) var wind := 0.5

var day := 1.0
var lantern_on := true
var _acc := 0.0
var _cloud_time := 0.0
var _env: Environment

func _ready() -> void:
	if world_env:
		_env = world_env.environment
	if _env:
		_env.background_mode = Environment.BG_SKY
		if _env.sky == null:
			_env.sky = Sky.new()
		if sky_mat:
			_env.sky.sky_material = sky_mat
		_env.sky.radiance_size = Sky.RADIANCE_SIZE_64
		_env.sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
		_env.tonemap_mode = Environment.TONE_MAPPER_ACES
		_env.tonemap_white = 6.0
		_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		_env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
		_env.volumetric_fog_enabled = false
		_env.fog_enabled = true
		_env.fog_sky_affect = 0.15
	if sun:
		sun.shadow_enabled = true
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		sun.directional_shadow_max_distance = 30.0
		sun.shadow_bias = 0.05
		sun.shadow_normal_bias = 1.5
	for l: Light3D in [porch, grid_light, lantern]:
		if l:
			l.shadow_enabled = false
			l.distance_fade_enabled = true
			l.distance_fade_begin = 30.0
			l.distance_fade_length = 10.0
	apply()

func _process(delta: float) -> void:
	_acc += delta
	if _acc < 0.5:
		return
	hour = fposmod(hour + _acc * 24.0 / maxf(day_length_sec, 1.0), 24.0)
	_cloud_time = fposmod(_cloud_time + _acc * (0.001 + wind * 0.003), 1.0)
	_acc = 0.0
	apply()

func toggle_lantern() -> void:
	lantern_on = not lantern_on
	apply()

func _mix(night: Color, clear: Color, overcast: Color) -> Color:
	return night.lerp(clear.lerp(overcast, cloud), day)

func apply() -> void:
	var a := (hour - 6.0) / 24.0 * TAU
	var s := sin(a)
	day = smoothstep(-0.1, 0.25, s)
	if sun:
		var dir := Vector3(cos(a), s, 0.35).normalized()
		if s < 0.0:
			dir = Vector3(-dir.x, -dir.y, dir.z) # moon
		var up := Vector3.RIGHT if absf(dir.dot(Vector3.UP)) > 0.99 else Vector3.UP
		sun.global_basis = Basis.looking_at(-dir, up)
		# Fade through the horizon so the sun/moon swap does not pop.
		var horizon := smoothstep(0.0, 0.15, absf(s))
		sun.light_energy = lerpf(0.08, lerpf(1.2, 0.35, cloud), day) * horizon
		sun.light_color = _mix(Color("7f97c9"), Color("fff1d6"), Color("cfd6de"))
	if _env:
		_env.ambient_light_color = _mix(Color("18233a"), Color("9db6cc"), Color("8d979f"))
		_env.ambient_light_energy = lerpf(0.35, lerpf(0.7, 0.85, cloud), day)
		_env.fog_light_color = _mix(Color("0a1020"), Color("b8cedd"), Color("9aa3aa"))
		_env.fog_density = lerpf(0.0025, lerpf(0.0018, 0.0035, cloud), day)
		_env.tonemap_exposure = lerpf(0.9, lerpf(1.0, 1.05, cloud), day)
	if sky_mat:
		sky_mat.set_shader_parameter("day", day)
		sky_mat.set_shader_parameter("cloud", cloud)
		sky_mat.set_shader_parameter("cloud_time", _cloud_time)
	var night := 1.0 - day
	_light(porch, 1.4 * night)
	_light(grid_light, 0.5 * night)
	_light(lantern, 1.6 * night if lantern_on else 0.0)
	RenderingServer.global_shader_parameter_set("wind_strength", wind)

func _light(l: Light3D, energy: float) -> void:
	if l:
		l.light_energy = energy
		l.visible = energy > 0.01
