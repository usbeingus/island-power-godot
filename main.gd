extends Node3D

const DayNight = preload("res://scripts/world/day_night.gd")
const Grass = preload("res://scripts/world/grass_chunk.gd")
const Quality = preload("res://scripts/world/quality.gd")
const Cable = preload("res://scripts/world/cable_mesh.gd")
const Wash = preload("res://scripts/world/solar_wash.gd")
const SHOP = {"pole": [30, 0.0], "bigpole": [80, 0.0], "solar": [120, 30.0], "turbine": [250, 40.0], "bigturbine": [700, 120.0], "battery": [200, 40.0], "bigbattery": [600, 120.0], "generator": [350, 60.0], "hydro": [450, 50.0], "reactor": [2500, 250.0], "sixpole": [160, 0.0]}
const NAMES = {"pole": "Single pole", "bigpole": "Triple pole", "solar": "Solar panel", "turbine": "Small windmill", "bigturbine": "Big windmill", "battery": "Small battery", "bigbattery": "Big battery", "generator": "Fuel generator", "hydro": "Hydro pump", "reactor": "Microreactor", "sixpole": "6-pole"}
# cost, needs, description, short name, column, row
const SKILLS = {"pedal1": [50, "", "Pedal +15 kW", "Chain", 0, 0], "pedal2": [120, "pedal1", "Pedal +15 kW", "Flywheel", 0, 1], "pedal3": [250, "pedal2", "Pedal +25 kW", "Pro bike", 0, 2], "solar1": [200, "", "Solar +30%", "Cells", 1, 0], "solar2": [350, "solar1", "Dirt builds 70% slower", "Coating", 1, 1], "wind1": [300, "", "Windmills +30%", "Blades", 2, 0], "wind2": [600, "wind1", "Windmills another +30%", "Gearbox", 2, 1], "batt1": [250, "", "Battery storage x2", "Deep cell", 3, 0], "batt2": [450, "batt1", "Battery power +50%", "Inverter", 3, 1], "cable1": [150, "", "Cables reach 22 m", "Cable", 4, 0], "fuel1": [300, "", "Generator uses half the fuel", "Injector", 5, 0], "grid1": [500, "cable1", "Cables carry 400 kW", "Thick grid", 4, 1], "grid2": [1500, "grid1", "Cables carry 1000 kW", "Super grid", 4, 2], "hydro1": [400, "", "Hydro +40%", "Turbine", 5, 1]}
# walls of the house: centre x, centre z, half width, half depth
const WALLS = [[-11.5, 6.5, 0.1, 3.0], [-4.5, 6.5, 0.1, 3.0], [-8.0, 3.5, 3.5, 0.1], [-9.6, 9.5, 1.9, 0.1], [-5.4, 9.5, 0.9, 0.1]]
const PARTS = {"solar": [["Tracker", "out"], ["Cells", "out"], ["Coating", "care"]], "turbine": [["Blades", "out"], ["Generator", "out"], ["Gearbox", "care"]], "battery": [["Cells", "cap"], ["Inverter", "rate"]], "generator": [["Engine", "out"], ["Fuel tank", "care"]], "hydro": [["Generator", "out"], ["Bearings", "out"]], "reactor": [["Output", "out"], ["Fuel core", "care"]]}
const NEW_SKILLS = {"build1": [200, "", "Build limit 12", "Land I"], "build2": [600, "build1", "Build limit 20", "Land II"], "build3": [1500, "build2", "Build limit 30", "Land III"], "build4": [4000, "build3", "Build limit 45", "Land IV"], "pedal4": [450, "pedal3", "Pedal +30 kW", "Dynamo"], "solar3": [600, "solar2", "Solar +30%", "Lenses"], "solar4": [900, "solar3", "Clouds matter half as much", "Cloud cells"], "wind3": [1100, "wind2", "Windmills +30%", "Carbon"], "batt3": [900, "batt2", "Storage +50%", "Mega cell"], "cable2": [600, "cable1", "Cables reach 28 m", "Long span"], "tough1": [400, "cable2", "Wires break half as often", "Armour"], "hydro2": [800, "hydro1", "Hydro +40%", "Big wheel"], "fuel2": [700, "fuel1", "Generator fuel halved again", "Hybrid"], "reac1": [2000, "fuel2", "Reactor +30%", "Core"], "reac2": [3000, "reac1", "Reactor fuel halved", "Breeder"], "work1": [350, "", "Worker walks faster", "Boots"], "work2": [700, "work1", "Worker wage halved", "Loyalty"], "pay1": [500, "", "City pays 15% more", "Deal"], "pay2": [1200, "pay1", "City pays 15% more again", "Big deal"]}
const BRANCHES = [["build1", "build2", "build3", "build4"], ["pedal1", "pedal2", "pedal3", "pedal4"], ["solar1", "solar2", "solar3", "solar4"], ["wind1", "wind2", "wind3"], ["batt1", "batt2", "batt3"], ["cable1", "cable2", "tough1", "grid1", "grid2"], ["hydro1", "hydro2"], ["fuel1", "fuel2", "reac1", "reac2"], ["work1", "work2"], ["pay1", "pay2"]]
const CABLES = [["Thin", 150.0, 40, "cable_stock"], ["Thick", 400.0, 150, "thick_stock"], ["Super", 1500.0, 450, "super_stock"]]
# text, reward
const GOALS = [["Connect your first machine", 40], ["Own a battery", 80], ["Finish the first contract", 150], ["Have 6 live machines", 200], ["Hire a worker", 150], ["Reach contract level 4", 800]]
const BAY = 1.33 # angle of the sheltered bay with the jetty
const PATHS = [[Vector2(-7, 11), Vector2(4, 20), Vector2(9, 34), Vector2(13, 49)], [Vector2(-3, 10), Vector2(-16, -6), Vector2(-32, -20)], [Vector2(0, 8), Vector2(9, -14), Vector2(3, -38)]]
const ISLAND = "res://models/island.glb"
# waterline and cliff circles measured from island.glb
const ISLAND_SHORE = [54.0, 54.5, 54.5, 54.5, 54.5, 54.5, 54.5, 54.0, 53.5, 52.5, 51.5, 50.5, 49.0, 49.0, 49.0, 50.5, 51.5, 52.0, 52.5, 53.0, 53.5, 54.0, 54.0, 54.0, 54.0, 54.0, 54.5, 54.0, 53.5, 53.5, 54.0, 54.0, 53.5, 53.0, 52.0, 52.0, 52.0, 52.0, 52.5, 53.0, 53.5, 54.0, 54.0, 53.5, 54.0, 54.5, 54.5, 54.0, 54.0, 54.0, 53.5, 53.0, 52.5, 52.5, 53.0, 53.5, 53.5, 53.0, 52.5, 52.5, 52.5, 53.0, 53.0, 53.5]
const ISLAND_ROCKS = [[-56.3, -42.0, 1.8], [-57.0, -37.4, 2.2], [-55.8, -32.7, 2.5], [-56.3, 3.5, 2.1], [-57.2, 6.8, 2.7], [-58.3, 12.7, 2.7], [-56.5, 17.0, 2.5], [-58.1, 22.4, 2.7], [-57.2, 28.1, 2.8], [-56.7, 32.5, 2.5], [-56.9, 37.0, 3.0], [-56.2, 41.4, 1.2], [-52.2, -42.4, 2.4], [-52.1, -36.7, 3.1], [-52.5, -33.0, 2.9], [-52.1, -28.8, 2.8], [-52.5, 2.7, 2.6], [-52.4, 7.3, 2.7], [-52.2, 12.3, 2.7], [-54.2, 17.9, 2.5], [-52.2, 22.4, 2.5], [-52.5, 28.2, 3.2], [-52.3, 32.5, 2.6], [-52.7, 36.7, 3.0], [-53.2, 41.7, 1.7], [-49.6, -37.3, 2.1], [-49.1, -32.2, 2.6], [-49.4, -29.4, 0.5], [-48.9, 2.9, 2.9], [-48.9, 7.1, 2.8], [49.5, -36.4, 2.0], [49.3, -33.0, 2.5], [49.7, -21.7, 1.4], [49.7, -17.2, 2.1], [49.3, -12.0, 2.5], [49.5, -8.7, 0.7], [49.0, 23.6, 1.2], [48.4, 27.4, 2.2], [49.6, 31.3, 1.9], [53.4, -40.5, 1.6], [52.1, -37.2, 2.7], [52.1, -32.5, 2.6], [52.5, -27.8, 2.7], [52.4, -22.3, 2.4], [52.5, -17.2, 2.8], [52.0, -12.4, 2.9], [52.7, -7.6, 2.5], [52.3, 23.1, 2.3], [52.6, 28.2, 2.7], [52.6, 32.6, 2.6], [53.5, 36.8, 2.8], [56.9, -37.2, 2.7], [57.4, -32.9, 2.7], [56.7, -27.4, 2.6], [57.2, -22.0, 2.2], [57.3, -17.5, 2.5], [57.5, -12.4, 2.6], [56.5, -8.7, 1.9], [55.9, 28.0, 3.0], [56.5, 32.8, 2.8], [57.4, 37.7, 2.7], [56.5, 40.3, 1.2]]
const BED = Vector2(-10.2, 5.0)
const GRID = Vector3(-4.3, 1.2, 6)

var sky_ctl
var cam: Camera3D
var money = 120.0
var cable_stock = 60.0
var level = 0
var streak = 0.0
var store = 0.0
var items = [] # {k, x, z, dirt}
var nodes = {}
var cables = [[-2, -1]] # -1 grid box, -2 bicycle, others are item ids
var skills = []
var next_id = 0
var live = {-1: true}
var mode = "walk" # walk, place, cable, phone
var tab = "shop"
var quality: Node
var gfx = 1
var sound = true
var speaker: AudioStreamPlayer
var tool_hand: Node3D
var history = []
var tick = 0.0
var earned = 0.0
var pop_t = 0.0
var confirm_reset = false
var bob = 0.0
var sel = ""
var placing = ""
var ghost: MeshInstance3D
var first = -3
var unfirst = -3
var wire_ends = []
var wire_nodes = []
var red = {}
var aimed_wire = -1
var wire_mark: Label3D
var sel_item = -1
var thick_stock = 0.0
var super_stock = 0.0
var kind = 0
var ports = [] # [world position, id, port]
var aim_port = -1
var first_port = -1
var tree_pan = Vector2.ZERO
var hired = false
var sparkle: ShaderMaterial
var amps = {} # wire index -> [kW, true if flowing from its first end]
var pulses: MultiMeshInstance3D
var pulse_t = 0.0
var tree_zoom = 1.0
var diff = 1
var claimed = []
var place_rot = 0.0
var worker: Node3D
var job_time = 0.0
var aim = -3
var cable_root: Node3D
var yaw = 0.0
var pitch = 0.0
var move_id = -1
var look_id = -1
var pedal_id = -1
var move_start = Vector2.ZERO
var move = Vector2.ZERO
var near = -1
var layer: CanvasLayer
var note = "You have $150. Tap PHONE to shop, or PEDAL at the bicycle."
var hud: Label
var board: Label3D
var buttons = {}
var save_t = 0.0

var mats = {}
var blocks = [] # [x, z, radius] solid outcrops

## Photo textures are downloaded by the build into res://assets. Falls back if missing.
func photo(n: String, fallback: Texture2D = null) -> Texture2D:
	return fallback # anime style uses flat painted colours, not photos

func apply_photo(m: StandardMaterial3D, n: String, tint: Color, size: float) -> void:
	var t = photo(n + "_color")
	if t == null:
		return
	m.albedo_texture = t
	m.albedo_color = tint
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE / size
	var nm = photo(n + "_normal")
	if nm:
		m.normal_enabled = true
		m.normal_texture = nm

func mat(c: Color, rough = 0.8, metal = 0.0) -> StandardMaterial3D:
	var key = "%s %s %s" % [c.to_html(), rough, metal]
	if not mats.has(key):
		var m = StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = rough
		m.metallic = metal
		m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
		m.specular_mode = BaseMaterial3D.SPECULAR_TOON
		m.rim_enabled = true
		m.rim = 0.3
		var hex = c.to_html(false)
		if hex in ["5d5a55", "46433f", "6e675c", "8c8478"]:
			apply_photo(m, "rock", c.lightened(0.45), 2.5)
		elif hex in ["7a5a38", "5a4330", "4e3524", "8a5f3a", "5a3b26", "6b4a30", "8a7760"]:
			apply_photo(m, "wood", c.lightened(0.4), 1.5)
		elif hex == "7a2a24":
			apply_photo(m, "wood", Color("c2463c"), 2.0)
		mats[key] = m
	return mats[key]

func shader(path: String, params = {}) -> ShaderMaterial:
	var m = ShaderMaterial.new()
	m.shader = load(path)
	for k in params:
		m.set_shader_parameter(k, params[k])
	return m

func noise(a: Color, b: Color, freq = 0.03, normal = false) -> NoiseTexture2D:
	var n = FastNoiseLite.new()
	n.frequency = freq
	var t = NoiseTexture2D.new()
	t.noise = n
	t.seamless = true
	t.width = 256
	t.height = 256
	t.as_normal_map = normal
	if not normal:
		var g = Gradient.new()
		g.set_color(0, a)
		g.set_color(1, b)
		t.color_ramp = g
	return t

func mesh(m: Mesh, material: Material, pos: Vector3, parent: Node3D = null) -> MeshInstance3D:
	var n = MeshInstance3D.new()
	n.mesh = m
	n.material_override = material
	n.position = pos
	(parent if parent else self).add_child(n)
	return n

func box(size: Vector3, c: Color, pos: Vector3, parent: Node3D = null) -> MeshInstance3D:
	var b = BoxMesh.new()
	b.size = size
	return mesh(b, mat(c), pos, parent)

func cyl(r: float, h: float, c: Color, pos: Vector3, parent: Node3D = null) -> MeshInstance3D:
	var m = CylinderMesh.new()
	m.top_radius = r
	m.bottom_radius = r
	m.height = h
	m.radial_segments = 16
	return mesh(m, mat(c), pos, parent)

func _ready() -> void:
	build_world()
	load_game()
	cable_root = Node3D.new()
	add_child(cable_root)
	for it in items:
		# move machines from an older island back onto land, and pumps into water
		var at = Vector2(it.x, it.z)
		var edge = shore(at.angle())
		if it.k == "hydro":
			at = at.normalized() * (edge + 3.0)
		else:
			at = at.limit_length(edge - 5.0)
		it.x = at.x
		it.z = at.y
		spawn(it)
	redraw()
	build_hud()
	extras()
	if DisplayServer.get_name() == "headless":
		selftest.call_deferred()

func build_world() -> void:
	var we = WorldEnvironment.new()
	we.environment = Environment.new()
	var sun = DirectionalLight3D.new()
	var porch = OmniLight3D.new()
	porch.light_color = Color("ffb866")
	porch.omni_range = 9
	porch.position = Vector3(-8, 2.6, 6.5)
	var glow = OmniLight3D.new()
	glow.light_color = Color("66ffd0")
	glow.omni_range = 3
	glow.position = GRID + Vector3(0.5, 0.3, 0)
	cam = Camera3D.new()
	cam.position = Vector3(0, 1.7, 10)
	cam.far = 800
	var lamp = SpotLight3D.new()
	lamp.spot_range = 16
	lamp.spot_angle = 40
	cam.add_child(lamp)
	for n in [we, sun, porch, glow, cam]:
		add_child(n)
	var blank = Color.BLACK
	sky_ctl = DayNight.new()
	sky_ctl.world_env = we
	sky_ctl.sun = sun
	sky_ctl.porch = porch
	sky_ctl.grid_light = glow
	sky_ctl.lantern = lamp
	sky_ctl.day_length_sec = 240.0
	var paint = Shader.new()
	paint.code = """shader_type sky;
uniform float day = 1.0;
uniform float cloud = 0.2;
uniform float cloud_time = 0.0;
uniform sampler2D noise : repeat_enable;
float hash(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
void sky() {
	float h = clamp(EYEDIR.y, 0.0, 1.0);
	float dusk = clamp(1.0 - abs(day - 0.5) * 2.0, 0.0, 1.0);
	vec3 top = mix(vec3(0.03, 0.02, 0.14), vec3(0.08, 0.38, 0.9), day);
	vec3 low = mix(vec3(0.17, 0.09, 0.3), vec3(0.62, 0.86, 1.0), day);
	low = mix(low, vec3(1.0, 0.52, 0.5), dusk);
	vec3 col = mix(low, top, pow(h, 0.55));
	col += step(0.994, hash(floor(EYEDIR * 160.0))) * (1.0 - day) * h;
	vec2 uv = EYEDIR.xz / (h + 0.22) * 0.28 + vec2(cloud_time);
	float n = texture(noise, uv).r * 0.7 + texture(noise, uv * 3.1).r * 0.3;
	float edge = 0.64 - cloud * 0.2;
	float puff = smoothstep(edge, edge + 0.015, n) * smoothstep(0.02, 0.14, EYEDIR.y);
	float lit = smoothstep(edge + 0.07, edge + 0.085, n);
	vec3 shade = mix(vec3(0.2, 0.14, 0.36), vec3(0.72, 0.8, 0.98), day);
	vec3 white = mix(vec3(0.34, 0.27, 0.52), vec3(1.0, 0.98, 0.95), day);
	col = mix(col, mix(shade, white, lit), puff);
	if (LIGHT0_ENABLED) {
		float d = max(dot(EYEDIR, LIGHT0_DIRECTION), 0.0);
		col += LIGHT0_COLOR * LIGHT0_ENERGY * (smoothstep(0.9993, 0.9995, d) * 2.0 + pow(d, 20.0) * 0.25) * (1.0 - puff);
	}
	COLOR = col;
}"""
	var painted = ShaderMaterial.new()
	painted.shader = paint
	painted.set_shader_parameter("noise", noise(blank, Color.WHITE, 0.012))
	sky_ctl.sky_mat = painted
	add_child(sky_ctl)
	var look = we.environment
	look.adjustment_enabled = true
	look.adjustment_saturation = 1.3
	look.adjustment_contrast = 1.05
	look.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	look.glow_enabled = true
	look.glow_intensity = 0.6
	look.glow_bloom = 0.08

	# ground disc with painted grass patches
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var patch = FastNoiseLite.new()
	patch.frequency = 0.06
	for x in range(-66, 66, 2):
		for z in range(-66, 66, 2):
			if Vector2(x + 1, z + 1).length() > shore_at(x + 1, z + 1) - 3.0:
				continue
			for o in [Vector2(0, 0), Vector2(2, 0), Vector2(0, 2), Vector2(2, 0), Vector2(2, 2), Vector2(0, 2)]:
				var p = Vector2(x, z) + o
				st.set_color(Color(0.0 if near_path(p) else clampf(0.5 + patch.get_noise_2d(p.x, p.y), 0, 1), 0, 0))
				st.set_normal(Vector3.UP)
				st.add_vertex(Vector3(p.x, 0, p.y))
	var ground = Shader.new()
	ground.code = """shader_type spatial;
uniform sampler2D soil : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D grass : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D soil_n : hint_normal, repeat_enable;
uniform sampler2D grass_n : hint_normal, repeat_enable;
uniform sampler2D noise : repeat_enable;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; TANGENT = vec3(1.0, 0.0, 0.0); BINORMAL = vec3(0.0, 0.0, 1.0); }
void fragment() {
	float n = texture(noise, wp.xz * 0.03).r;
	float g = smoothstep(0.35, 0.65, COLOR.r + (n - 0.5) * 0.7);
	vec2 uv = wp.xz * 0.3;
	vec3 col = mix(texture(soil, uv).rgb, texture(grass, uv).rgb, g);
	ALBEDO = col * (0.75 + texture(noise, wp.xz * 0.011).r * 0.5);
	NORMAL_MAP = mix(texture(soil_n, uv).rgb, texture(grass_n, uv).rgb, g);
	ROUGHNESS = 0.93;
}"""
	var gm = ShaderMaterial.new()
	gm.shader = ground
	gm.set_shader_parameter("soil", photo("soil_color", noise(Color("c99a66"), Color("e6c38a"), 0.02)))
	gm.set_shader_parameter("grass", photo("grass_color", noise(Color("55b53f"), Color("93de50"), 0.02)))
	gm.set_shader_parameter("soil_n", photo("soil_normal"))
	gm.set_shader_parameter("grass_n", photo("grass_normal"))
	gm.set_shader_parameter("noise", noise(blank, Color.WHITE))
	var flat_ground = mesh(st.commit(), gm, Vector3.ZERO)
	flat_ground.visible = not ResourceLoader.exists(ISLAND)
	var sea = Shader.new()
	sea.code = load("res://shaders/ocean.gdshader").code.replace("float d = length(wp.xz) - shore_radius;", "float a = atan(wp.z, wp.x); float b = atan(sin(a - 1.33), cos(a - 1.33)); float d = length(wp.xz) - (60.7 + 2.5 * sin(3.0 * a + 1.0) + 1.5 * sin(7.0 * a) - 10.0 * exp(-pow(b / 0.28, 2.0)));")
	sea.code = sea.code.replace("vec3(0.04, 0.2, 0.22), vec3(0.01, 0.07, 0.1)", "vec3(0.1, 0.72, 0.72), vec3(0.03, 0.3, 0.62)").replace("vec3(0.25, 0.35, 0.42)", "vec3(0.7, 0.86, 1.0)")
	if ResourceLoader.exists(ISLAND):
		sea.code = load("res://shaders/ocean.gdshader").code.replace("uniform float shore_radius = 57.0;", "uniform float edge[64];").replace("float d = length(wp.xz) - shore_radius;", "float f = fract(atan(wp.z, wp.x) / 6.2831853) * 64.0; int i = int(f); float d = length(wp.xz) - mix(edge[i % 64], edge[(i + 1) % 64], fract(f));").replace("vec3(0.04, 0.2, 0.22), vec3(0.01, 0.07, 0.1)", "vec3(0.1, 0.72, 0.72), vec3(0.03, 0.3, 0.62)").replace("vec3(0.25, 0.35, 0.42)", "vec3(0.7, 0.86, 1.0)")
	var water = ShaderMaterial.new()
	water.shader = sea
	water.set_shader_parameter("edge", PackedFloat32Array(ISLAND_SHORE))
	water.set_shader_parameter("noise", noise(blank, Color.WHITE))
	water.set_shader_parameter("wave_normal", noise(blank, Color.WHITE, 0.03, true))
	var ocean = mesh(PlaneMesh.new(), water, Vector3(0, -0.5, 0))
	var foliage = shader("res://shaders/foliage.gdshader", {"base_color": Color("3c9a3a"), "tip_color": Color("c4f26a")})
	for x in range(-48, 49, 16):
		for z in range(-48, 49, 16):
			var g = Grass.new()
			g.material = foliage
			g.position = Vector3(x, 0, z)
			g.add_to_group("grass")
			add_child(g)
			for i in g.multimesh.instance_count:
				var t = g.multimesh.get_instance_transform(i)
				var at = Vector2(g.position.x + t.origin.x, g.position.z + t.origin.z)
				if near_path(at) or at.length() > shore(at.angle()) - 5.0:
					g.multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 0.001), t.origin))
	var q = Quality.new()
	q.sun = sun
	q.world_env = we
	q.ocean = ocean
	add_child(q)
	quality = q

	for w in WALLS:
		box(Vector3(w[2] * 2, 3, w[3] * 2), Color("7a2a24"), Vector3(w[0], 1.5, w[1]))
	box(Vector3(7, 0.04, 6), Color("6b4a30"), Vector3(-8, 0.03, 6.5))
	box(Vector3(1.6, 0.6, 0.2), Color("7a2a24"), Vector3(-7, 2.7, 9.5))
	var roof = PrismMesh.new()
	roof.size = Vector3(7.8, 1.8, 6.8)
	mesh(roof, mat(Color("4a4f55"), 0.45, 0.8), Vector3(-8, 3.9, 6.5))
	for dx in [-9.8, -5.6]:
		box(Vector3(1.1, 0.9, 0.24), Color("bcd6e6"), Vector3(dx, 1.7, 9.5))
	box(Vector3(1.6, 0.4, 2.4), Color("5a3b26"), Vector3(BED.x, 0.3, BED.y))
	box(Vector3(1.5, 0.22, 2.3), Color("e8e4da"), Vector3(BED.x, 0.6, BED.y))
	box(Vector3(1.52, 0.1, 1.5), Color("a8322c"), Vector3(BED.x, 0.74, BED.y + 0.4))
	box(Vector3(1.0, 0.18, 0.45), Color("ffffff"), Vector3(BED.x, 0.8, BED.y - 0.85))
	box(Vector3(1.6, 1.0, 0.12), Color("5a3b26"), Vector3(BED.x, 0.6, BED.y - 1.25))
	box(Vector3(1.4, 0.08, 0.8), Color("8a5f3a"), Vector3(-5.6, 0.85, 4.4))
	for dx in [-6.2, -5.0]:
		box(Vector3(0.08, 0.85, 0.7), Color("5a3b26"), Vector3(dx, 0.42, 4.4))
	nature()
	magic()
	box(Vector3(0.3, 0.8, 0.6), Color("9aa0a4"), GRID)
	board = Label3D.new()
	board.position = Vector3(-4.35, 2.4, 6)
	board.rotation.y = PI / 2
	board.pixel_size = 0.006
	add_child(board)
	bicycle()
	# city skyline
	for i in 26:
		var h = 10.0 + (i * 17) % 30
		var tower = box(Vector3(6, h, 6), Color("5b7488"), Vector3(-90 + i * 7, h / 2 - 1, -170 - i % 3 * 9))
		tower.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

func beam(a: Vector3, b: Vector3, r: float, c: Color, parent: Node3D) -> void:
	var m = CylinderMesh.new()
	m.top_radius = r
	m.bottom_radius = r
	m.height = a.distance_to(b)
	m.radial_segments = 6
	m.rings = 1
	var n = mesh(m, mat(c, 0.45, 0.6), (a + b) / 2, parent)
	var d = (b - a).normalized()
	if absf(d.y) < 0.999:
		n.basis = Basis(Quaternion(Vector3.UP, d))

## Merge a node's plain parts into one mesh per material, to keep draw calls low.
func bake(node: Node3D) -> void:
	var groups = {}
	for c in node.get_children():
		if c is MeshInstance3D and c.get_child_count() == 0 and c.material_override is StandardMaterial3D:
			var m = c.material_override
			if not groups.has(m):
				groups[m] = SurfaceTool.new()
			groups[m].append_from(c.mesh, 0, c.transform)
			node.remove_child(c)
			c.queue_free()
	for m in groups:
		mesh(groups[m].commit(), m, Vector3.ZERO, node)

func blade(length: float) -> ArrayMesh:
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows = [[0.0, -0.12, 0.12, 0.0], [0.18, -0.16, 0.42, 0.05], [0.55, -0.12, 0.24, 0.02], [1.0, -0.03, 0.05, 0.0]]
	for i in 3:
		var a = rows[i]
		var b = rows[i + 1]
		var p = [Vector3(a[1], a[0] * length, a[3]), Vector3(a[2], a[0] * length, -a[3]), Vector3(b[1], b[0] * length, b[3]), Vector3(b[2], b[0] * length, -b[3])]
		for k in [0, 2, 1, 1, 2, 3]:
			st.add_vertex(p[k])
	st.generate_normals()
	return st.commit()

func turbine(root: Node3D, big: bool) -> Node3D:
	var white = Color("e8ecee")
	var h = 15.0 if big else 8.0
	var tower = cyl(0.55 if big else 0.25, h, white, Vector3(0, h / 2, 0), root)
	tower.mesh.top_radius = 0.28 if big else 0.12
	cyl(1.3 if big else 0.6, 0.3, Color("8b8f8c"), Vector3(0, 0.15, 0), root)
	var s = 1.6 if big else 0.8
	box(Vector3(0.8, 0.8, 1.9) * s, white, Vector3(0, h + 0.2, -0.2), root)
	box(Vector3(0.82, 0.12, 1.2) * s, Color("c0392b"), Vector3(0, h + 0.2, -0.3), root)
	beam(Vector3(0, h + 0.4, -s), Vector3(0, h + 1.4, -s), 0.03, Color("555555"), root)
	if big:
		box(Vector3(0.5, 1.2, 0.1), Color("3c4a52"), Vector3(0, 0.9, 0.55), root)
		cyl(0.9, 0.1, Color("6d747a"), Vector3(0, h - 1.2, 0), root)
		for i in 8:
			var d = Vector3(cos(i * PI / 4), 0, sin(i * PI / 4)) * 0.85
			beam(d + Vector3(0, h - 1.2, 0), d + Vector3(0, h - 0.5, 0), 0.025, Color("6d747a"), root)
	else:
		for i in 3:
			var d = Vector3(cos(i * TAU / 3), 0, sin(i * TAU / 3)) * 2.2
			beam(d, Vector3(0, h * 0.6, 0), 0.015, Color("777777"), root)
	var rotor = Node3D.new()
	rotor.position = Vector3(0, h + 0.2, 0.95 * s)
	root.add_child(rotor)
	var hub = SphereMesh.new()
	hub.radius = 0.32 * s
	hub.height = 0.95 * s
	mesh(hub, mat(white, 0.35, 0.3), Vector3.ZERO, rotor).rotation.x = PI / 2
	var m = mat(Color("f7f9fa"), 0.35, 0.2)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in 3:
		var n = mesh(blade(7.0 if big else 3.2), m, Vector3.ZERO, rotor)
		n.rotation.z = i * TAU / 3
	bake(rotor)
	return rotor

## "Windmill" by Ahmed Ishaq Alizai (HardWireStudio), CC BY 4.0. Returns the part that spins.
func windmill_model(root: Node3D) -> Node3D:
	var path = "res://models/turbine.glb"
	if not ResourceLoader.exists(path):
		return null
	var model: Node3D = load(path).instantiate()
	var fan = model.find_child("Fan", true, false)
	if fan == null:
		model.free()
		return null
	# move the wheel onto a pivot at its centre so it can turn
	var offset: Transform3D = fan.transform
	var up = fan.get_parent()
	while up != model:
		offset = up.transform * offset
		up = up.get_parent()
	var pivot = Node3D.new()
	pivot.position = Vector3(0, 134.4, 8)
	model.add_child(pivot)
	fan.get_parent().remove_child(fan)
	fan.owner = null
	pivot.add_child(fan)
	fan.transform = pivot.transform.affine_inverse() * offset
	model.scale = Vector3.ONE * 0.053
	root.add_child(model)
	return pivot

## "Windmill, Low-Poly" by FLAREMEDIA, CC BY 4.0. Returns the part that spins.
func big_windmill(root: Node3D) -> Node3D:
	var path = "res://models/bigturbine.glb"
	if not ResourceLoader.exists(path):
		return null
	var model: Node3D = load(path).instantiate()
	var turn = model.find_child("Turn", true, false)
	if turn == null:
		model.free()
		return null
	var offset: Transform3D = turn.transform
	var up = turn.get_parent()
	while up != model:
		offset = up.transform * offset
		up = up.get_parent()
	var pivot = Node3D.new()
	pivot.position = Vector3(9.2, 756.1, 6.0)
	model.add_child(pivot)
	turn.get_parent().remove_child(turn)
	turn.owner = null
	pivot.add_child(turn)
	turn.transform = pivot.transform.affine_inverse() * offset
	var size = 0.018
	model.scale = Vector3.ONE * size
	model.position = Vector3(-8.4, 184.8, 76.8) * size
	root.add_child(model)
	return pivot

func spawn(it: Dictionary) -> void:
	var root = Node3D.new()
	root.position = Vector3(it.x, 0, it.z)
	root.rotation.y = it.get("rot", 0.0)
	add_child(root)
	var data = {"root": root}
	var dark = Color("23292f")
	var steel = Color("aeb6bc")
	var wood = Color("5a4330")
	if it.k.ends_with("pole") and ResourceLoader.exists("res://models/pole_mast.glb"):
		# 'Electricity Pole' by Helindu, CC BY 4.0, simplified
		root.add_child(load("res://models/pole_mast.glb").instantiate())
		var levels = [] if it.k == "pole" else ([0.0] if it.k == "bigpole" else [0.0, -0.9])
		for y in levels:
			var arm = load("res://models/pole_arm.glb").instantiate()
			arm.position.y = y
			root.add_child(arm)
			for x in [-0.65, 0.0, 0.65]:
				cyl(0.06, 0.22, Color("7fc4cc"), Vector3(x, 2.94 + y, 0), root)
		if levels.is_empty():
			cyl(0.08, 0.2, Color("7fc4cc"), Vector3(0, 3.1, 0), root)
	elif it.k.ends_with("pole"):
		var p = cyl(0.14, 3.2, wood, Vector3(0, 1.6, 0), root)
		p.mesh.top_radius = 0.09
		var arms = [-0.65, 0.0, 0.65] if it.k == "bigpole" else [0.0]
		if it.k == "bigpole":
			box(Vector3(1.6, 0.12, 0.14), wood, Vector3(0, 2.85, 0), root)
			for x in [-0.55, 0.55]:
				beam(Vector3(x, 2.82, 0), Vector3(0, 2.3, 0), 0.025, steel, root)
			box(Vector3(0.3, 0.45, 0.22), Color("7d868c"), Vector3(0, 1.7, 0.18), root)
		for x in arms:
			for j in 3:
				cyl(0.09 - j * 0.015, 0.05, Color("7fc4cc"), Vector3(x, 2.96 + j * 0.07, 0), root)
	elif it.k == "solar":
		cyl(0.3, 0.12, Color("8b8f8c"), Vector3(0, 0.06, 0), root)
		if ResourceLoader.exists("res://models/solar_stand.glb"):
			# stand from 'Solar Panel' by MrAkitoto, CC BY 4.0, simplified
			var stand = load("res://models/solar_stand.glb").instantiate()
			root.add_child(stand)
			beam(Vector3(0, 1.2, 0), Vector3(0, 1.4, 0), 0.08, steel, root)
		else:
			beam(Vector3.ZERO, Vector3(0, 1.3, 0), 0.08, steel, root)
		var p = PlaneMesh.new()
		p.size = Vector2(3.2, 2.1)
		var cells = noise(Color("0a1634"), Color("17347a"), 0.2)
		data.panel = mesh(p, shader("res://shaders/solar_glass.gdshader", {"cells": cells, "noise": noise(Color.BLACK, Color.WHITE)}), Vector3(0, 1.4, 0), root)
		data.panel.rotation.x = 0.55
		for i in 7:
			box(Vector3(0.05 if i % 6 == 0 else 0.018, 0.03, 2.14), steel, Vector3(-1.6 + i * 3.2 / 6, 0.01, 0), data.panel)
		for i in 4:
			box(Vector3(3.24, 0.03, 0.05 if i % 3 == 0 else 0.018), steel, Vector3(0, 0.01, -1.05 + i * 0.7), data.panel)
		box(Vector3(3.2, 0.06, 2.1), dark, Vector3(0, -0.04, 0), data.panel)
		bake(data.panel)
		Wash.set_dirt(data.panel, it.dirt)
	elif it.k.ends_with("turbine"):
		var spin = windmill_model(root) if it.k == "turbine" else big_windmill(root)
		data.rotor = spin if spin else turbine(root, it.k == "bigturbine")
	elif it.k.ends_with("battery") and ResourceLoader.exists("res://models/%s.glb" % it.k):
		var cell = load("res://models/%s.glb" % it.k).instantiate()
		if it.k == "bigbattery":
			cell.position = Vector3(-1.6, 0, -0.55)
		root.add_child(cell)
		var l = Label3D.new()
		l.position = Vector3(0, 1.45 if it.k == "bigbattery" else 0.9, 0.6 if it.k == "bigbattery" else 0.56)
		l.pixel_size = 0.004
		root.add_child(l)
		data.label = l
	elif it.k.ends_with("battery"):
		var big = it.k == "bigbattery"
		var w = 3.2 if big else 0.9
		var h = 2.0 if big else 1.35
		var body = Color("d9dee2") if big else dark
		box(Vector3(w + 0.3, 0.18, 1.3), Color("8b8f8c"), Vector3(0, 0.09, 0), root)
		box(Vector3(w, h, 0.95), body, Vector3(0, 0.18 + h / 2, 0), root)
		box(Vector3(w + 0.1, 0.1, 1.05), steel, Vector3(0, 0.23 + h, 0), root)
		var doors = 3 if big else 1
		for i in doors:
			var x = (i - (doors - 1) / 2.0) * w / doors
			box(Vector3(w / doors - 0.08, h - 0.16, 0.03), body.darkened(0.12), Vector3(x, 0.18 + h / 2, 0.485), root)
			box(Vector3(0.04, 0.3, 0.05), steel, Vector3(x + w / doors * 0.35, 0.8, 0.52), root)
			for j in 5:
				box(Vector3(w / doors * 0.6, 0.025, 0.02), dark.darkened(0.4), Vector3(x, 0.4 + j * 0.07, 0.505), root)
		if big:
			for i in 3:
				cyl(0.33, 0.08, dark, Vector3((i - 1) * 1.0, h + 0.32, 0), root)
				box(Vector3(0.55, 0.02, 0.05), steel, Vector3((i - 1) * 1.0, h + 0.37, 0), root)
			for i in 14:
				box(Vector3(0.06, h - 0.2, 0.03), body.darkened(0.2), Vector3(-1.45 + i * 0.22, 0.18 + h / 2, -0.49), root)
		else:
			for x in [-0.22, 0.22]:
				cyl(0.07, 0.2, Color("c0392b") if x > 0 else Color("111111"), Vector3(x, h + 0.36, 0), root)
		for i in 4:
			box(Vector3(0.09, 0.06, 0.02), Color("2fd08a"), Vector3(-0.2 + i * 0.13, h - 0.25, 0.51), root)
		var l = Label3D.new()
		l.position = Vector3(0, h, 0.53)
		l.pixel_size = 0.004
		root.add_child(l)
		data.label = l
	elif it.k == "generator" and ResourceLoader.exists("res://models/generator.glb"):
		# Old Fuel Generator by Rigdhi, CC BY-NC 4.0, simplified
		root.add_child(load("res://models/generator.glb").instantiate())
	elif it.k == "generator":
		var red = Color("b8332a")
		for z in [-0.45, 0.45]:
			for x in [-0.85, 0.85]:
				beam(Vector3(x, 0.15, z), Vector3(x, 1.25, z), 0.04, dark, root)
			for y in [0.25, 1.25]:
				beam(Vector3(-0.85, y, z), Vector3(0.85, y, z), 0.04, dark, root)
		box(Vector3(0.7, 0.55, 0.6), Color("4d5358"), Vector3(-0.35, 0.6, 0), root)
		for i in 6:
			box(Vector3(0.76, 0.02, 0.66), steel, Vector3(-0.35, 0.45 + i * 0.07, 0), root)
		cyl(0.3, 0.55, Color("e0a126"), Vector3(0.45, 0.6, 0), root).rotation.z = PI / 2
		box(Vector3(1.4, 0.32, 0.7), red, Vector3(0, 1.08, 0), root)
		cyl(0.09, 0.08, dark, Vector3(0.3, 1.28, 0), root)
		box(Vector3(0.4, 0.3, 0.04), steel, Vector3(0.45, 0.6, 0.45), root)
		beam(Vector3(-0.75, 0.6, -0.2), Vector3(-1.1, 1.5, -0.2), 0.07, dark, root)
		for x in [-0.6, 0.6]:
			cyl(0.16, 1.1, Color("111111"), Vector3(x, 0.16, 0), root).rotation.x = PI / 2
	elif it.k == "reactor":
		var body = Color("8f969b")
		box(Vector3(2.6, 0.2, 1.5), dark, Vector3(0, 0.1, 0), root)
		box(Vector3(2.4, 1.5, 1.3), body, Vector3(0, 0.95, 0), root)
		for i in 9:
			box(Vector3(0.95, 0.05, 0.05), dark, Vector3(-0.6, 0.5 + i * 0.11, 0.68), root)
		box(Vector3(0.9, 0.5, 0.05), dark, Vector3(0.6, 0.8, 0.67), root)
		cyl(0.2, 0.05, Color("f2f2f2"), Vector3(0.6, 1.35, 0.67), root).rotation.x = PI / 2
		for z in [-0.4, 0.4]:
			beam(Vector3(-1.1, 1.9, z), Vector3(1.1, 1.9, z), 0.08, Color("b8332a"), root)
			for x in [-1.1, 1.1]:
				beam(Vector3(x, 1.7, z), Vector3(x, 1.9, z), 0.08, Color("b8332a"), root)
		var l = Label3D.new()
		l.position = Vector3(0.6, 0.8, 0.71)
		l.pixel_size = 0.004
		root.add_child(l)
		data.label = l
	else:
		root.position.y = -0.3
		for z in [-0.9, 0.9]:
			cyl(0.28, 2.6, Color("e0a126"), Vector3(0, 0, z), root).rotation.z = PI / 2
			for x in [-1.3, 1.3]:
				var cap = SphereMesh.new()
				cap.radius = 0.28
				cap.height = 0.56
				mesh(cap, mat(Color("b8332a")), Vector3(x, 0, z), root)
		for x in [-0.8, 0.0]:
			beam(Vector3(x, 0.25, -0.9), Vector3(x, 0.25, 0.9), 0.06, steel, root)
		box(Vector3(1.0, 0.65, 1.1), Color("2e6f8e"), Vector3(-0.6, 0.6, 0), root)
		box(Vector3(1.15, 0.1, 1.25), steel, Vector3(-0.6, 0.98, 0), root)
		var wheel = Node3D.new()
		wheel.position = Vector3(0.7, 0.25, 0)
		root.add_child(wheel)
		for i in 10:
			var a = i * TAU / 10
			var v = Vector3(-sin(a), cos(a), 0)
			beam(Vector3.ZERO, v * 0.75, 0.025, steel, wheel)
			box(Vector3(0.06, 0.28, 1.0), Color("7a5a38"), v * 0.72, wheel).rotation.z = a
		bake(wheel)
		data.rotor = wheel
	bake(root)
	nodes[it.id] = data

func bicycle() -> void:
	var root = Node3D.new()
	root.position = Vector3(0, 0, 4)
	add_child(root)
	var frame = Color("c9a227")
	var black = Color("151515")
	for x in [-0.65, 0.65]:
		var tyre = TorusMesh.new()
		tyre.inner_radius = 0.37
		tyre.outer_radius = 0.45
		mesh(tyre, mat(black), Vector3(x, 0.5, 0), root).rotation.x = PI / 2
		for i in 6:
			var v = Vector3(cos(i * PI / 6), sin(i * PI / 6), 0) * 0.38
			beam(Vector3(x, 0.5, 0) - v, Vector3(x, 0.5, 0) + v, 0.006, Color("cccccc"), root)
	var rear = Vector3(-0.65, 0.5, 0)
	var crank = Vector3(-0.1, 0.45, 0)
	var seat = Vector3(-0.25, 1.05, 0)
	var head = Vector3(0.45, 1.0, 0)
	for s in [[rear, crank], [rear, seat], [crank, seat], [crank, head], [seat, head], [head, Vector3(0.65, 0.5, 0)], [head, Vector3(0.42, 1.2, 0)]]:
		beam(s[0], s[1], 0.028, frame, root)
	box(Vector3(0.32, 0.07, 0.14), black, seat + Vector3(-0.03, 0.08, 0), root)
	beam(Vector3(0.42, 1.2, -0.28), Vector3(0.42, 1.2, 0.28), 0.025, black, root)
	beam(crank + Vector3(0, -0.18, -0.18), crank + Vector3(0, 0.18, 0.18), 0.02, black, root)
	box(Vector3(0.5, 0.3, 0.4), Color("3b6ea5"), Vector3(-1.35, 0.17, 0), root)
	for z in [-0.35, 0.35]:
		beam(Vector3(-0.95, 0.04, z), rear, 0.03, Color("555b60"), root)
	bake(root)

func scatter(m: Mesh, c: Color, points: Array) -> void:
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = points.size()
	for i in points.size():
		mm.set_instance_transform(i, points[i])
	var n = MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = mat(c, 0.95)
	add_child(n)

func rock_mesh(seed_no: int) -> ArrayMesh:
	var base = SphereMesh.new()
	base.radius = 1.0
	base.height = 2.0
	base.radial_segments = 11
	base.rings = 7
	var arr = base.get_mesh_arrays()
	var fn = FastNoiseLite.new()
	fn.seed = seed_no
	fn.frequency = 0.9
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for i in arr[Mesh.ARRAY_INDEX]:
		var v = arr[Mesh.ARRAY_VERTEX][i]
		st.add_vertex(v * (1.0 + fn.get_noise_3dv(v) * 0.7))
	st.generate_normals()
	return st.commit()

## Distance from the centre to the waterline in direction a.
func shore(a: float) -> float:
	if ResourceLoader.exists(ISLAND):
		var f = fposmod(a / TAU, 1.0) * 64.0
		var i = int(f)
		return lerpf(ISLAND_SHORE[i % 64], ISLAND_SHORE[(i + 1) % 64], f - i)
	var d = atan2(sin(a - BAY), cos(a - BAY))
	return 61.0 + 2.5 * sin(3.0 * a + 1.0) + 1.5 * sin(7.0 * a) - 10.0 * exp(-pow(d / 0.28, 2.0))

func shore_at(x: float, z: float) -> float:
	return shore(atan2(z, x))

func near_path(p: Vector2) -> bool:
	for path in PATHS:
		for i in path.size() - 1:
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p, path[i], path[i + 1])) < 1.5:
				return true
	return false

func beach() -> void:
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 128:
		var a = i * TAU / 128
		var b = (i + 1) * TAU / 128
		var sa = shore(a)
		var sb = shore(b)
		var rings = [[sa - 5.0, sb - 5.0, -0.03, Color("7b6544")], [sa - 1.5, sb - 1.5, -0.3, Color("d9c28f")], [sa, sb, -0.55, Color("a58c63")], [sa + 6.0, sb + 6.0, -1.7, Color("4f5a4a")]]
		for j in 3:
			var p = rings[j]
			var q = rings[j + 1]
			var v = [[Vector3(cos(a), 0, sin(a)) * p[0] + Vector3(0, p[2], 0), p[3]], [Vector3(cos(b), 0, sin(b)) * p[1] + Vector3(0, p[2], 0), p[3]], [Vector3(cos(a), 0, sin(a)) * q[0] + Vector3(0, q[2], 0), q[3]], [Vector3(cos(b), 0, sin(b)) * q[1] + Vector3(0, q[2], 0), q[3]]]
			for k in [0, 1, 2, 1, 3, 2]:
				st.set_color(v[k][1])
				st.set_normal(Vector3.UP)
				st.add_vertex(v[k][0])
	var m = StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = noise(Color("c8c8c8"), Color.WHITE, 0.2)
	m.uv1_triplanar = true
	m.roughness = 0.9
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	apply_photo(m, "sand", Color.WHITE, 3.0)
	mesh(st.commit(), m, Vector3.ZERO)

func nature() -> void:
	var rng = RandomNumberGenerator.new()
	rng.seed = 7
	var custom = ResourceLoader.exists(ISLAND)
	if custom:
		add_child(load(ISLAND).instantiate())
		blocks.append_array(ISLAND_ROCKS.duplicate(true))
	else:
		beach()
	var rocks = [[], [], []]
	for i in 90: # boulders along the shore
		var a = rng.randf() * TAU
		var p = Vector3(cos(a), 0, sin(a)) * (shore(a) + rng.randf_range(-2.0, 2.5))
		p.y = -0.4
		var s = rng.randf_range(0.3, 1.5)
		rocks[i % 3].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.5, 0.9), s)), p))
	for c in [Vector2(-38, -30), Vector2(40, -22), Vector2(-30, 40)]: # outcrops
		blocks.append([c.x, c.y, 6.5])
		for i in 9:
			var p = Vector3(c.x + rng.randf_range(-4, 4), rng.randf_range(0, 1.5), c.y + rng.randf_range(-4, 4))
			var s = rng.randf_range(1.5, 3.5)
			rocks[i % 3].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.7, 1.4), s)), p))
	for arc in ([] if custom else [[2.4, 3.9], [-0.6, 0.4]]): # tall cliffs on the west and east
		var a = arc[0]
		var k = 0
		while a < arc[1]:
			var r = shore(a) - 1.0
			var p = Vector3(cos(a) * r, 0.5, sin(a) * r)
			var s = rng.randf_range(2.8, 4.5)
			rocks[k % 3].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(1.2, 2.4), s)), p))
			blocks.append([p.x, p.z, 3.5])
			a += 0.075
			k += 1
	var shades = [Color("5d5a55"), Color("46433f"), Color("6e675c")]
	for i in 3:
		scatter(rock_mesh(i + 3), shades[i], rocks[i])
	var pebbles = []
	var wood = []
	var flowers = [[], []]
	var reeds = []
	for i in 420:
		var a = rng.randf() * TAU
		var p = Vector3(cos(a), 0, sin(a)) * (shore(a) - rng.randf_range(0.5, 4.0))
		p.y = -0.25
		pebbles.append(Transform3D(Basis().scaled(Vector3.ONE * rng.randf_range(0.05, 0.18)), p))
		var g = Vector3(rng.randf_range(-42, 42), 0.18, rng.randf_range(-42, 42))
		if not near_path(Vector2(g.x, g.z)):
			flowers[i % 2].append(Transform3D(Basis(), g))
		if i < 14:
			wood.append(Transform3D(Basis(Vector3.UP, a * 3) * Basis(Vector3.RIGHT, PI / 2), p))
		if i < 160:
			var r = Vector3(cos(a), 0, sin(a)) * (shore(a) - rng.randf_range(4.5, 7.5))
			reeds.append(Transform3D(Basis(Vector3(cos(a), 0, sin(a)), rng.randf_range(-0.3, 0.3)).scaled(Vector3.ONE * rng.randf_range(0.6, 1.3)), r + Vector3(0, 0.4, 0)))
	scatter(rock_mesh(9), Color("8c8478"), pebbles)
	var log_mesh = CylinderMesh.new()
	log_mesh.top_radius = 0.12
	log_mesh.bottom_radius = 0.2
	log_mesh.height = 2.2
	log_mesh.radial_segments = 6
	scatter(log_mesh, Color("8a7760"), wood)
	var reed = CylinderMesh.new()
	reed.top_radius = 0.0
	reed.bottom_radius = 0.07
	reed.height = 0.9
	reed.radial_segments = 4
	scatter(reed, Color("8d9a4a"), reeds)
	var f = SphereMesh.new()
	f.radial_segments = 5
	f.rings = 2
	f.radius = 0.08
	f.height = 0.12
	scatter(f, Color("e8d24a"), flowers[0])
	scatter(f, Color("d9d2f0"), flowers[1])
	var trunks = []
	var leaves = []
	for i in 30:
		var a = i * 2.399
		var p = Vector3(cos(a), 0, sin(a)) 
		p *= minf(rng.randf_range(34, 50), shore(atan2(p.z, p.x)) - 8.0)
		trunks.append(Transform3D(Basis(), p + Vector3(0, 1.2, 0)))
		for j in 5:
			var o = Vector3(rng.randf_range(-1, 1), rng.randf_range(2.4, 4.0), rng.randf_range(-1, 1))
			leaves.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.3)), p + o))
	var trunk = CylinderMesh.new()
	trunk.top_radius = 0.16
	trunk.bottom_radius = 0.34
	trunk.height = 2.4
	trunk.radial_segments = 7
	scatter(trunk, Color("4e3524"), trunks)
	var green = []
	var pink = []
	for i in leaves.size():
		(pink if (i / 5) % 3 == 0 else green).append(leaves[i])
	scatter(rock_mesh(21), Color("4fae45"), green)
	scatter(rock_mesh(22), Color("ff9ec4"), pink)
	var pier = Node3D.new() # wooden jetty
	add_child(pier)
	var out = Vector3(cos(BAY), 0, sin(BAY))
	var across = Vector3(-out.z, 0, out.x)
	for i in 20:
		var at = out * (shore(BAY) - 3.0 + i * 0.62)
		box(Vector3(2.0, 0.12, 0.55), Color("7a5a38"), at + Vector3(0, -0.05, 0), pier).rotation.y = PI / 2 - BAY
		if i % 4 == 0:
			for side in [-0.9, 0.9]:
				cyl(0.13, 1.8, wood_color(), at + across * side + Vector3(0, -0.7, 0), pier)
	bake(pier)

func wood_color() -> Color:
	return Color("4e3524")

func item(id: int) -> Variant:
	for it in items:
		if it.id == id:
			return it
	return null

func spot(id: int) -> Vector3:
	if id == -1:
		return GRID
	if id == -2:
		return Vector3(0, 0.6, 4)
	var it = item(id)
	return Vector3(it.x, 3.0 if it.k.ends_with("pole") else 1.0, it.z)

func title(id: int) -> String:
	if id == -1:
		return "Grid box"
	if id == -2:
		return "Bicycle"
	var it = item(id)
	return "%s Lv%d" % [NAMES[it.k], it.lvl]

func sockets(id: int) -> int:
	if id == -1:
		return 8
	if id == -2:
		return 1
	var k = item(id).k
	if k.ends_with("battery"):
		return 10
	return 30 if k == "sixpole" else 15 if k == "bigpole" else (8 if k == "pole" else 1)

func used(id: int) -> int:
	return cables.filter(func(c): return c[0] == id or c[1] == id).size()

## Which things have a cable path to the grid box, then draw every cable.
func redraw() -> void:
	live = {-1: true}
	for pass_no in cables.size():
		for c in cables:
			if not field(c, 5, false) and (live.has(c[0]) or live.has(c[1])):
				live[c[0]] = true
				live[c[1]] = true
	for n in cable_root.get_children():
		n.queue_free()
	wire_ends = []
	wire_nodes = []
	aimed_wire = -1
	var taken = {}
	var pairs = {}
	for c in cables:
		var ends = []
		for e in 2:
			var id = c[e]
			var at = spot(id)
			var it = item(id) if id >= 0 else null
			if it and points(id) > 0:
				var port = field(c, 3 + e, -1)
				if port < 0:
					port = taken.get(id, 0) % points(id)
					taken[id] = taken.get(id, 0) + 1
				at += offset(id, port)
			ends.append(at)
		var pair = "%d:%d" % [min(c[0], c[1]), max(c[0], c[1])]
		var same = pairs.get(pair, 0)
		pairs[pair] = same + 1
		if same > 0:
			var side = (ends[1] - ends[0]).cross(Vector3.UP).normalized() * 0.16 * ((same + 1) / 2) * (1 if same % 2 else -1)
			ends[0] += side
			ends[1] += side
		wire_ends.append(ends)
		wire_nodes.append(null)
		var m = Cable.build(ends[0], ends[1])
		if m:
			var mi = mesh(m, shader("res://shaders/cable.gdshader"), Vector3.ZERO, cable_root)
			mi.set_instance_shader_parameter("powered", 1.0 if live.has(c[0]) else 0.0)
			wire_nodes[-1] = mi
			if field(c, 5, false):
				mi.material_override = mat(Color("ff8c1a"))
			elif field(c, 2, 0) > 0:
				mi.material_override = mat(Color("1f9d55") if field(c, 2, 0) == 1 else Color("8e44ad"), 0.5)
			mi.set_meta("normal", mi.material_override)
	markers()

func field(c: Array, i: int, d):
	return c[i] if c.size() > i else d

## Number of separate wire points a pole has.
func points(id: int) -> int:
	if id < 0:
		return 0
	var k = item(id).k
	return 6 if k == "sixpole" else (3 if k == "bigpole" else 0)

## Where one wire point sits: 0-2 on the top arm, 3-5 on the middle arm.
func offset(id: int, port: int) -> Vector3:
	var at = Vector3((port % 3 - 1) * 0.65, -0.9 if port >= 3 else 0.0, 0)
	return at.rotated(Vector3.UP, item(id).get("rot", 0.0))

func port_pos(id: int, port: int) -> Vector3:
	var p = spot(id)
	if points(id) > 0:
		p += offset(id, port)
	return p

func port_used(id: int, port: int) -> int:
	var n = 0
	for c in cables:
		if (c[0] == id and field(c, 3, -1) == port) or (c[1] == id and field(c, 4, -1) == port):
			n += 1
	return n

func free_port(id: int) -> int:
	if points(id) == 0:
		return -1
	var best = 0
	for p in points(id):
		if port_used(id, p) < port_used(id, best):
			best = p
	return best

func markers() -> void:
	ports = []
	for id in [-1, -2] + items.map(func(i): return i.id):
		var big = points(id) > 0
		for p in (points(id) if big else 1):
			var at = port_pos(id, p if big else 1) + Vector3(0, 0.3, 0)
			ports.append([at, id, p if big else -1])
			if mode != "cable":
				continue
			var full = port_used(id, p) >= 5 if big else used(id) >= sockets(id)
			var l = Label3D.new()
			l.text = "O\n%d/%d" % ([port_used(id, p), 5] if big else [used(id), sockets(id)])
			l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			l.no_depth_test = true
			l.font_size = 96
			l.pixel_size = 0.004
			l.modulate = Color("ff6a5a") if full else Color("6dffb0")
			l.position = at
			cable_root.add_child(l)

## The wire point closest to a screen position.
func port_at(screen: Vector2, limit: float) -> Array:
	var found = []
	for p in ports:
		if p[0].distance_to(cam.position) > 30.0 or cam.is_position_behind(p[0]):
			continue
		var d = cam.unproject_position(p[0]).distance_to(screen)
		if d < limit:
			limit = d
			found = p
	return found

func refund(c: Array) -> void:
	var stock = CABLES[field(c, 2, 0)][3]
	set(stock, get(stock) + span(c))

func span(c: Array) -> float:
	var a = spot(c[0])
	var b = spot(c[1])
	return Vector2(a.x - b.x, a.z - b.z).length()

func reach() -> float:
	return 28.0 if "cable2" in skills else (22.0 if "cable1" in skills else 15.0)

func ahead() -> Vector3:
	return cam.position + Vector3(-sin(yaw), 0, -cos(yaw)) * 6.0

func can_place() -> bool:
	var p = ahead()
	var r = Vector2(p.x, p.z).length()
	if placing == "hydro":
		if r < shore_at(p.x, p.z) + 1.0 or r > shore_at(p.x, p.z) + 8.0:
			return false
	elif r > minf(53.0, shore_at(p.x, p.z) - 4.0):
		return false
	if p.x > -13.5 and p.x < -3 and p.z > 1.5 and p.z < 11.5:
		return false
	for b in blocks:
		if Vector2(p.x - b[0], p.z - b[1]).length() < b[2]:
			return false
	for it in items:
		if Vector2(it.x - p.x, it.z - p.z).length() < 2.5:
			return false
	return true

func build_limit() -> int:
	var limit = 6
	for pair in [["build1", 12], ["build2", 20], ["build3", 30], ["build4", 45]]:
		if pair[0] in skills:
			limit = pair[1]
	return limit

## Machines count towards the limit. Poles are free to place.
func built() -> int:
	return items.filter(func(i): return not i.k.ends_with("pole")).size()

func start_place(k: String) -> void:
	if not k.ends_with("pole") and built() >= build_limit():
		note = "Build limit %d reached. Buy Land in Skills." % build_limit()
		return
	if money < SHOP[k][0]:
		note = "You need $%d for that." % SHOP[k][0]
		return
	placing = k
	mode = "place"
	place_rot = 0.0
	var b = BoxMesh.new()
	b.size = Vector3(0.4, 3, 0.4) if k.ends_with("pole") else Vector3(2.4, 1.4, 2.0)
	ghost = mesh(b, shader("res://shaders/placement_ghost.gdshader"), Vector3.ZERO)
	var area = PlaneMesh.new()
	area.size = Vector2(16, 16)
	mesh(area, shader("res://shaders/placement_ghost.gdshader"), Vector3(0, -(1.5 if k.ends_with("pole") else 0.7) + 0.06, 0), ghost)
	var taken = StandardMaterial3D.new()
	taken.albedo_color = Color(1.0, 0.75, 0.1, 0.35)
	taken.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	taken.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for it in items:
		var foot = PlaneMesh.new()
		foot.size = Vector2(2.4, 2.4)
		var f = mesh(foot, taken, Vector3(it.x, 0.09, it.z), ghost)
		f.top_level = true
		f.position = Vector3(it.x, 0.09, it.z)
	var yellow = Color("ffd23f")
	var base_y = 0.9 if not k.ends_with("pole") else 1.5
	box(Vector3(0.16, 0.16, 2.6), yellow, Vector3(0, base_y, 0.5), ghost)
	for side in [-1, 1]:
		box(Vector3(0.14, 0.14, 0.8), yellow, Vector3(side * 0.25, base_y, 1.6), ghost).rotation.y = -side * 0.7
	if k.ends_with("pole"):
		box(Vector3(1.8, 0.14, 0.14), yellow, Vector3(0, base_y, 0), ghost)
	note = "Stand at the shore, face the sea, tap PLACE." if k == "hydro" else "Look where you want it, then tap PLACE."

## A drone lowers a newly bought machine from the sky, then flies away.
func deliver(it: Dictionary) -> void:
	var root: Node3D = nodes[it.id].root
	var ground = root.position.y
	var heights = {"turbine": 10.5, "bigturbine": 24.0, "pole": 4.2, "bigpole": 4.2, "sixpole": 4.2}
	var top = heights.get(it.k, 3.2)
	var drone = Node3D.new()
	drone.position = Vector3(0, top, 0)
	drone.scale = Vector3.ONE / root.scale.x
	root.add_child(drone)
	var dark = Color("23292f")
	box(Vector3(0.6, 0.22, 0.6), Color("e0a126"), Vector3.ZERO, drone)
	box(Vector3(0.16, 0.1, 0.05), Color("2fd08a"), Vector3(0, 0, 0.32), drone)
	for x in [-0.75, 0.75]:
		for z in [-0.75, 0.75]:
			beam(Vector3.ZERO, Vector3(x, 0.05, z), 0.035, dark, drone)
			var prop = Node3D.new()
			prop.position = Vector3(x, 0.16, z)
			drone.add_child(prop)
			box(Vector3(0.75, 0.015, 0.07), dark, Vector3.ZERO, prop)
			prop.create_tween().set_loops().tween_property(prop, "rotation:y", TAU, 0.12).from(0.0)
	var ropes = Node3D.new()
	drone.add_child(ropes)
	for x in [-0.4, 0.4]:
		beam(Vector3.ZERO, Vector3(x, -1.4, 0), 0.012, dark, ropes)
	root.position.y = ground + 20.0
	var down = root.create_tween()
	down.tween_property(root, "position:y", ground, 3.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	down.tween_callback(func():
		ropes.queue_free()
		chirp(420.0, 0.3)
		var away = drone.create_tween()
		away.tween_property(drone, "position", Vector3(14, top + 22.0, -10), 2.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
		away.tween_callback(drone.queue_free))

func end_place() -> void:
	ghost.queue_free()
	ghost = null
	mode = "walk"

func place() -> void:
	if not can_place():
		note = "Red means blocked. Try another spot."
		return
	var p = ahead()
	money -= SHOP[placing][0]
	var it = {"id": next_id, "k": placing, "x": p.x, "z": p.z, "dirt": 0.0, "lvl": 1, "rot": place_rot}
	next_id += 1
	items.append(it)
	spawn(it)
	deliver(it)
	chirp(300.0, 0.2)
	note = "Drone delivery on the way. Then tap CABLE and link it."
	end_place()
	save_game()

func link() -> void:
	if aim == -3:
		note = "Point the + at a pole, machine or the grid box."
		return
	if first == -3:
		first = aim
		first_port = aim_port
		note = "From %s. Now tap the other end (tap this one again to cancel)." % title(first)
		return
	var a = spot(first)
	var b = spot(aim)
	if first == aim and (first_port < 0 or first_port == aim_port):
		note = "Cancelled."
		first = -3
		return
	elif used(first) >= sockets(first) or used(aim) >= sockets(aim) or (first_port >= 0 and port_used(first, first_port) >= 5) or (aim_port >= 0 and port_used(aim, aim_port) >= 5):
		note = "No free socket there. Single pole 8, triple pole 5 per point, battery 10, machine 1."
	elif Vector2(a.x - b.x, a.z - b.z).length() > reach():
		note = "Too far: max %d m. Put a pole in between." % int(reach())
	elif span([first, aim]) > get(CABLES[kind][3]):
		note = "Not enough %s cable. Buy a roll in the shop." % CABLES[kind][0]
	else:
		set(CABLES[kind][3], get(CABLES[kind][3]) - span([first, aim]))
		cables.append([first, aim, kind, first_port if first_port >= 0 else free_port(first), aim_port if aim_port >= 0 else free_port(aim), false])
		redraw()
		chirp(880.0, 0.25)
		note = "Connected and LIVE." if live.has(aim) else "Linked, but no path to the grid box yet."
		save_game()
		first = -3

func remove_all(id: int) -> void:
	for c in cables:
		if c[0] == id or c[1] == id:
			refund(c)
	cables = cables.filter(func(c): return c[0] != id and c[1] != id)
	first = -3
	unfirst = -3
	redraw()

## Removes one cable: the only one on an object, or the one between two picks.
func unlink() -> void:
	if aim == -3:
		note = "Point the + at one end of the cable and tap UNLINK."
		return
	if unfirst == -3 or unfirst == aim:
		var mine = cables.filter(func(c): return c[0] == aim or c[1] == aim)
		if mine.size() == 0:
			note = "No cable here."
			unfirst = -3
			return
		if mine.size() > 1:
			unfirst = aim
			note = "%d cables here. Point at the OTHER end and tap UNLINK." % mine.size()
			return
		refund(mine[0])
		cables.erase(mine[0])
	else:
		var found = cables.filter(func(c): return (c[0] == unfirst and c[1] == aim) or (c[0] == aim and c[1] == unfirst))
		if found.size() == 0:
			note = "Those two are not connected. Pick another end."
			return
		refund(found[0])
		cables.erase(found[0])
	unfirst = -3
	first = -3
	redraw()
	chirp(180.0, 0.2)
	note = "Cable disconnected."
	save_game()

func sell() -> void:
	if aim < 0:
		note = "Point the + at a machine or pole to sell it."
		return
	var it = item(aim)
	money += SHOP[it.k][0] * 0.7
	var id = aim
	remove_all(id)
	nodes[id].root.queue_free()
	nodes.erase(id)
	items.erase(it)
	aim = -3
	redraw()
	note = "Sold for 70%."
	save_game()

func upgrade() -> void:
	if near < 0 or not PARTS.has(item(near).k.replace("big", "")):
		return
	sel_item = near
	mode = "phone"
	tab = "parts"
	move = Vector2.ZERO
	move_id = -1
	rebuild()

func part(it: Dictionary, n: String) -> int:
	return it.get("parts", {}).get(n, 0)

func part_cost(it: Dictionary, lv: int) -> int:
	return int(SHOP[it.k][0] * 0.35 * (lv + 1))

## Total part levels on a machine that give one kind of effect.
func bonus(it: Dictionary, effect: String) -> int:
	var total = 0
	for p in PARTS.get(it.k.replace("big", ""), []):
		if p[1] == effect:
			total += part(it, p[0])
	return total

func buy_part(j: int) -> void:
	var it = item(sel_item)
	if it == null or not PARTS.has(it.k.replace("big", "")):
		return
	var n = PARTS[it.k.replace("big", "")][j][0]
	var lv = part(it, n)
	if lv >= 5:
		note = "That part is already at level 5."
	elif money < part_cost(it, lv):
		note = "You need $%d." % part_cost(it, lv)
	else:
		money -= part_cost(it, lv)
		var parts = it.get("parts", {})
		parts[n] = lv + 1
		it.merge({"parts": parts}, true)
		note = "%s upgraded to level %d." % [n, lv + 1]
		chirp(700.0, 0.2)
		save_game()

func cut_wire() -> void:
	if aimed_wire < 0 or aimed_wire >= cables.size():
		note = "Point the + straight at a wire, then tap CUT WIRE."
		return
	var c = cables[aimed_wire]
	if field(c, 5, false):
		c[5] = false
		redraw()
		note = "Wire repaired."
		save_game()
		return
	refund(c)
	cables.remove_at(aimed_wire)
	first = -3
	unfirst = -3
	redraw()
	chirp(180.0, 0.2)
	note = "Wire cut between %s and %s." % [title(c[0]), title(c[1])]
	save_game()

## Finds the wire nearest the + on screen.
func pick_wire() -> void:
	aimed_wire = -1
	var spot_at = Vector3.ZERO
	if mode == "cable":
		var centre = get_viewport().get_visible_rect().size / 2
		var best = 70.0
		for i in wire_ends.size():
			for step in 25:
				var t = step / 24.0
				var p = wire_ends[i][0].lerp(wire_ends[i][1], t) + Vector3.DOWN * 1.4 * t * (1.0 - t)
				if p.distance_to(cam.position) > 25.0 or cam.is_position_behind(p):
					continue
				var d = cam.unproject_position(p).distance_to(centre)
				if d < best:
					best = d
					aimed_wire = i
					spot_at = p
	if wire_mark == null:
		wire_mark = Label3D.new()
		wire_mark.text = "X"
		wire_mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		wire_mark.no_depth_test = true
		wire_mark.font_size = 96
		wire_mark.pixel_size = 0.004
		wire_mark.modulate = Color("ffd23f")
		add_child(wire_mark)
	wire_mark.visible = aimed_wire >= 0
	wire_mark.position = spot_at
	if aimed_wire >= 0 and aimed_wire < cables.size():
		wire_mark.text = "FIX" if field(cables[aimed_wire], 5, false) else "X  %d kW" % int(amps.get(aimed_wire, [0])[0])

## Sends each machine's power along the wires to the grid box. A wire over its
## limit turns red and the extra is lost.
func flow(made: Dictionary) -> float:
	var boost = 2.0 if "grid2" in skills else (1.5 if "grid1" in skills else 1.0)
	var order = [-1]
	var dist = {-1: 0}
	var head = 0
	while head < order.size():
		var id = order[head]
		head += 1
		for c in cables:
			if field(c, 5, false) or (c[0] != id and c[1] != id):
				continue
			var other = c[1] if c[0] == id else c[0]
			if not dist.has(other):
				dist[other] = dist[id] + 1
				order.append(other)
	var loads = {}
	var now = {}
	amps = {}
	for k in range(order.size() - 1, 0, -1):
		var id = order[k]
		var total = loads.get(id, 0.0) + made.get(id, 0.0)
		var ways = []
		for n in cables.size():
			var c = cables[n]
			if field(c, 5, false) or (c[0] != id and c[1] != id):
				continue
			var other = c[1] if c[0] == id else c[0]
			if dist.get(other, 9999) == dist[id] - 1:
				ways.append([n, other])
		for w in ways:
			var share = total / ways.size()
			var limit = CABLES[field(cables[w[0]], 2, 0)][1] * boost
			if share > limit:
				now[w[0]] = true
				share = limit
			loads[w[1]] = loads.get(w[1], 0.0) + share
			if share > 0.1:
				amps[w[0]] = [share, cables[w[0]][0] == id]
	if now != red:
		red = now
	for i in wire_nodes.size():
		if wire_nodes[i]:
			wire_nodes[i].material_override = mat(Color("d8261c")) if red.has(i) else wire_nodes[i].get_meta("normal", wire_nodes[i].material_override)
	return loads.get(-1, 0.0)

func learn(k: String) -> void:
	var sk = skill(k)
	if k in skills:
		note = "Already researched."
	elif sk[1] != "" and not sk[1] in skills:
		note = "Research the earlier skill first."
	elif money < sk[0]:
		note = "Research costs $%d." % sk[0]
	else:
		money -= sk[0]
		skills.append(k)
		note = "Researched: " + sk[2]
		save_game()

func button(id: String, text: String, x: float, y: float, w: float, h: float) -> void:
	var b = Button.new()
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.position = Vector2(x, y)
	b.size = Vector2(w, h)
	b.text = text
	b.clip_text = true
	b.add_theme_font_size_override("font_size", 22)
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.22, 0.27, 0.92)
	style.border_color = Color("35c2a8")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	b.add_theme_stylebox_override("normal", style)
	layer.add_child(b)
	buttons[id] = b

func build_hud() -> void:
	layer = CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(20, 14)
	hud.add_theme_font_size_override("font_size", 21)
	var panel = StyleBoxFlat.new()
	panel.bg_color = Color(0.03, 0.09, 0.12, 0.7)
	panel.set_corner_radius_all(10)
	panel.set_content_margin_all(10)
	hud.add_theme_stylebox_override("normal", panel)
	hud.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud.add_theme_constant_override("outline_size", 8)
	hud.add_theme_color_override("font_outline_color", Color.BLACK)
	layer.add_child(hud)
	rebuild()

func rebuild() -> void:
	for n in layer.get_children():
		if n != hud:
			n.queue_free()
	buttons = {}
	var size = get_viewport().get_visible_rect().size
	var x = size.x - 260
	hud.size = Vector2(size.x - 300, 0)
	hud.self_modulate.a = 0.0 if mode == "phone" else 1.0
	if mode == "phone":
		var bg = ColorRect.new()
		bg.color = Color(0.04, 0.1, 0.13, 0.96)
		bg.position = Vector2(size.x / 2 - 420, 110)
		bg.size = Vector2(840, 590)
		layer.add_child(bg)
		var left = bg.position.x + 20
		var i = 0
		for t in ["shop", "skills", "stats", "setup", "close"]:
			button("tab:" + t, t.to_upper(), left + i * 162, 130, 154, 70)
			i += 1
		i = 0
		if tab == "shop":
			for k in SHOP:
				button("buy:" + k, "%s  $%d" % [NAMES[k], SHOP[k][0]], left + (i % 2) * 405, 215 + (i / 2) * 66, 395, 60)
				i += 1
			for t in 3:
				button("roll:%d" % t, "%s 50 m $%d" % [CABLES[t][0], CABLES[t][2]], left + t * 201, 615, 195, 70)
			button("hire", "WORKER HIRED" if hired else "Hire worker  $400", left + 603, 615, 197, 70)
		elif tab == "skills":
			var centre = Vector2(size.x / 2, 390) + tree_pan
			var window = Rect2(left, 205, 800, 385)
			var colors = [Color("e0b04a"), Color("5fc96b"), Color("4aa8e8"), Color("9fd8ff"), Color("c77dff"), Color("ff8f5a"), Color("3fd6c0"), Color("ff6a6a"), Color("f2e15a"), Color("ff9ecb")]
			for br in BRANCHES.size():
				var dir = Vector2.from_angle(br * TAU / BRANCHES.size())
				var prev = centre
				for j in BRANCHES[br].size():
					var k = BRANCHES[br][j]
					var sk = skill(k)
					var at = centre + dir * (170.0 + j * 140.0) * tree_zoom
					var colour = colors[br % colors.size()]
					if window.has_point(prev) and window.has_point(at):
						var line = Line2D.new()
						line.width = 6 if k in skills else 3
						line.default_color = colour if k in skills else colour.darkened(0.55)
						line.points = PackedVector2Array([prev, at])
						layer.add_child(line)
					var half = Vector2(60, 38) * tree_zoom
					if window.grow(-30).has_point(at):
						button("skill:" + k, sk[3] + ("\nDONE" if k in skills else "\n$%d" % sk[0]), at.x - half.x, at.y - half.y, half.x * 2, half.y * 2)
						var open = sk[1] == "" or sk[1] in skills
						buttons["skill:" + k].modulate = colour if k in skills else (Color.WHITE if open else Color(0.4, 0.4, 0.45))
						buttons["skill:" + k].add_theme_font_size_override("font_size", int(21 * tree_zoom))
					prev = at
			button("zoom", "ZOOM", left + 700, 210, 100, 60)
			if sel != "":
				button("learn", "%s: %s  |  RESEARCH $%d" % [skill(sel)[3], skill(sel)[2], skill(sel)[0]], left, 600, 800, 85)
			else:
				button("none", "Drag to move the tree. Tap a skill.", left, 600, 800, 85)
		elif tab == "parts":
			var it = item(sel_item)
			if it and PARTS.has(it.k.replace("big", "")):
				var plist = PARTS[it.k.replace("big", "")]
				for j in plist.size():
					var lv = part(it, plist[j][0])
					var price = "MAX" if lv >= 5 else "$%d" % part_cost(it, lv)
					button("part:%d" % j, "%s: %s  Lv %d/5   %s" % [NAMES[it.k], plist[j][0], lv, price], left, 230 + j * 100, 800, 86)
		elif tab == "setup":
			var names = ["LOW", "MEDIUM", "HIGH"]
			for q in 3:
				button("q:%d" % q, ("> " if q == gfx else "") + names[q] + " GFX", left + q * 268, 230, 260, 80)
				button("diff:%d" % q, ("> " if q == diff else "") + ["EASY", "NORMAL", "HARD"][q], left + q * 268, 320, 260, 80)
			button("sound", "SOUND: " + ("ON" if sound else "OFF"), left, 410, 800, 80)
			button("tab:help", "HOW TO PLAY", left, 500, 800, 80)
			button("reset", "TAP AGAIN TO ERASE" if confirm_reset else "NEW GAME", left, 600, 800, 80)
		elif tab == "help":
			button("none", "1. Hold PEDAL at the bicycle to earn money.\n2. PHONE > Shop, buy a machine. ROTATE, then PLACE.\n3. CABLE: tap one green O, then another.\n4. Power must reach the grid box on the house.\n5. Supply the city for 24 h without a break.\n6. Wash, repair and refuel. Orange wire = broken.\n7. Easy mode has no broken wires.\n\nModel: 'Windmill' by Ahmed Ishaq Alizai (HardWireStudio),\nCC BY 4.0. 'Windmill, Low-Poly' by FLAREMEDIA, CC BY 4.0.\nSolar stand from 'Solar Panel' by MrAkitoto, CC BY 4.0.\nAll from sketchfab.com; resized or simplified.", left, 215, 800, 420)
		else:
			graph(left, 540)
			var count = 0
			for it in items:
				count += 1 if live.has(it.id) else 0
			button("tab:stats", "Contract level %d\nDevices %d (%d live)\nBattery %d kWh\nWind %d%%   Cloud %d%%" % [level + 1, items.size(), count, int(store), int(sky_ctl.wind * 100), int(sky_ctl.cloud * 100)], left, 210, 800, 220)
		return
	var plus = Label.new()
	plus.text = "+"
	plus.add_theme_font_size_override("font_size", 40)
	plus.position = size / 2 - Vector2(12, 28)
	layer.add_child(plus)
	var list = {"walk": ["act", "upg", "cable", "phone", "lamp"], "place": ["place", "rotate", "cancel"], "cable": ["link", "wire", "type", "unlink", "sell", "done"]}[mode]
	var n = 0
	for id in list:
		button(id, "CUT / FIX" if id == "wire" else (CABLES[kind][0].to_upper() + " CABLE" if id == "type" else id.to_upper()), x, 120 + n * 98, 240, 88)
		n += 1

func press(k: String, id: int) -> void:
	chirp(520.0, 0.05)
	if k != "reset":
		confirm_reset = false
	if k.begins_with("q:"):
		gfx = int(k.substr(2))
		quality.set_quality(gfx)
		save_game()
	elif k == "sound":
		sound = not sound
		save_game()
	elif k == "reset":
		if confirm_reset:
			DirAccess.remove_absolute("user://save3.cfg")
			set_process(false)
			get_tree().reload_current_scene()
			return
		confirm_reset = true
	elif k.begins_with("buy:"):
		mode = "walk"
		start_place(k.substr(4))
	elif k.begins_with("skill:"):
		sel = k.substr(6)
	elif k == "learn":
		learn(sel)
	elif k.begins_with("tab:"):
		tab = k.substr(4)
		if tab == "close":
			tab = "shop"
			mode = "walk"
	elif k == "phone":
		mode = "phone"
		move_id = -1
		move = Vector2.ZERO
		pedal_id = -1
	elif k == "cable":
		mode = "cable"
		first = -3
		unfirst = -3
		note = "Point + at one end and tap LINK."
		redraw()
	elif k == "done":
		mode = "walk"
		redraw()
	elif k == "zoom":
		tree_zoom = 0.6 if tree_zoom > 0.9 else 1.0
		tree_pan = Vector2.ZERO
	elif k == "type":
		kind = (kind + 1) % 3
		note = "%s cable: up to %d kW. You have %d m." % [CABLES[kind][0], int(CABLES[kind][1]), int(get(CABLES[kind][3]))]
	elif k.begins_with("roll:"):
		var t = int(k.substr(5))
		if money < CABLES[t][2]:
			note = "That roll costs $%d." % CABLES[t][2]
		else:
			money -= CABLES[t][2]
			set(CABLES[t][3], get(CABLES[t][3]) + 50.0)
			note = "Bought 50 m of %s cable." % CABLES[t][0]
			save_game()
	elif k == "hire":
		if not hired and money >= 400:
			money -= 400
			hired = true
			note = "Worker hired. He cleans, repairs, refuels and fixes wires."
			save_game()
		elif not hired:
			note = "Hiring costs $400."
	elif k == "wire":
		cut_wire()
		return
	elif k.begins_with("part:"):
		buy_part(int(k.substr(5)))
	elif k == "roll":
		if money < 40:
			note = "A cable roll costs $40."
		else:
			money -= 40
			cable_stock += 50.0
			note = "Bought 50 m of cable."
			save_game()
	elif k == "link":
		link()
		return
	elif k == "unlink":
		unlink()
		return
	elif k == "sell":
		sell()
		return
	elif k == "place":
		place()
	elif k == "rotate":
		place_rot = fposmod(place_rot + PI / 4, TAU)
		ghost.rotation.y = place_rot
		ghost.get_child(0).rotation.y = -place_rot
		note = "Rotated to %d degrees." % int(round(rad_to_deg(place_rot)))
		return
	elif k.begins_with("diff:"):
		diff = int(k.substr(5))
		save_game()
	elif k == "cancel":
		end_place()
	elif k == "lamp":
		sky_ctl.toggle_lantern()
		return
	elif k == "upg":
		upgrade()
		return
	elif k == "act":
		if near == -2:
			pedal_id = id
		elif near == -4:
			sleep()
		elif near >= 0:
			var it = item(near)
			var cost = int(60 * it.dirt) if it.k == "generator" else (int(150 * it.dirt) if it.k == "reactor" else 0)
			if money < cost:
				note = "Fuel costs $%d." % cost
			else:
				money -= cost
				it.dirt = 0.0
				note = "Done."
		return
	rebuild()

func night() -> bool:
	return sky_ctl.hour >= 19.0 or sky_ctl.hour < 5.0

func sleep() -> void:
	if not night():
		note = "You can only sleep at night (19:00 to 05:00)."
		return
	pedal_id = -1
	var before = money
	var hours = fposmod(6.0 - sky_ctl.hour, 24.0)
	for i in int(ceil(hours * 2.0)):
		_process(sky_ctl.day_length_sec / 48.0)
		sky_ctl.hour = fposmod(sky_ctl.hour + 0.5, 24.0)
	sky_ctl.hour = 6.0
	sky_ctl.apply()
	note = "You slept %d h and earned $%d." % [int(round(hours)), int(money - before)]
	save_game()

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed:
			for k in buttons:
				if buttons[k].visible and buttons[k].get_global_rect().has_point(e.position):
					press(k, e.index)
					return
			if mode == "phone":
				if tab == "skills":
					look_id = e.index
				return
			if mode == "cable":
				var hit = port_at(e.position, 55.0)
				if hit.size() > 0:
					aim = hit[1]
					aim_port = hit[2]
					link()
					return
			if e.position.x < get_viewport().get_visible_rect().size.x / 2:
				move_id = e.index
				move_start = e.position
			else:
				look_id = e.index
		else:
			if e.index == move_id:
				move_id = -1
				move = Vector2.ZERO
			if e.index == look_id:
				look_id = -1
			if e.index == pedal_id:
				pedal_id = -1
	elif e is InputEventScreenDrag and mode == "phone":
		if tab == "skills" and e.index == look_id:
			tree_pan += e.relative
			rebuild()
	elif e is InputEventScreenDrag:
		if e.index == move_id:
			move = ((e.position - move_start) / 90.0).limit_length(1.0)
		elif e.index == look_id:
			yaw -= e.relative.x * 0.005
			pitch = clampf(pitch - e.relative.y * 0.004, -1.2, 1.2)

func _process(delta: float) -> void:
	cam.rotation = Vector3(pitch, yaw, 0)
	var p = cam.position + Basis(Vector3.UP, yaw) * Vector3(move.x, 0, move.y) * 6.0 * delta
	for w in WALLS:
		if absf(p.x - w[0]) < w[2] + 0.3 and absf(p.z - w[1]) < w[3] + 0.3:
			p = cam.position
	for b in blocks:
		if Vector2(p.x - b[0], p.z - b[1]).length() < b[2]:
			p = cam.position
	var edge = shore_at(p.x, p.z)
	var flat = Vector2(p.x, p.z).limit_length(edge + 5.0)
	cam.position = Vector3(flat.x, 1.7 - clampf((flat.length() - (edge - 4.0)) * 0.14, 0.0, 0.9), flat.y)

	var facing = Vector2(-sin(yaw), -cos(yaw))
	var aimed = port_at(get_viewport().get_visible_rect().size / 2, 110.0) if mode == "cable" else []
	aim = -3
	var best = 0.8
	for id in [-1, -2] + items.map(func(i): return i.id):
		var to = Vector2(spot(id).x - cam.position.x, spot(id).z - cam.position.z)
		if to.length() < 9.0 and facing.dot(to.normalized()) > best:
			best = facing.dot(to.normalized())
			aim = id
	aim_port = -1
	if aimed.size() > 0:
		aim = aimed[1]
		aim_port = aimed[2]
	near = -2 if Vector2(cam.position.x, cam.position.z - 4).length() < 3.0 else -1
	if Vector2(cam.position.x, cam.position.z).distance_to(BED) < 2.3:
		near = -4
	if near == -1:
		for it in items:
			if not it.k.ends_with("pole") and Vector2(it.x - cam.position.x, it.z - cam.position.z).length() < (5.5 if it.k == "hydro" else 3.5):
				near = it.id
	if near != -2:
		pedal_id = -1
	if ghost:
		ghost.position = Vector3(ahead().x, 1.5 if placing.ends_with("pole") else 0.7, ahead().z)
		ghost.set_instance_shader_parameter("valid", 1.0 if can_place() else 0.0)

	var dh = delta * 24.0 / sky_ctl.day_length_sec
	sky_ctl.wind = clampf(sky_ctl.wind + randf_range(-0.2, 0.2) * delta, 0.35, 1.0)
	sky_ctl.cloud = clampf(sky_ctl.cloud + randf_range(-0.1, 0.1) * delta, 0.0, 0.8)
	var sun_power = maxf(0.0, sin((sky_ctl.hour - 6.0) / 24.0 * TAU)) * (1.0 - sky_ctl.cloud * (0.25 if "solar4" in skills else 0.5))
	var gen = 0.0
	if pedal_id >= 0 and live.has(-2):
		gen = 45.0 + (15 if "pedal1" in skills else 0) + (15 if "pedal2" in skills else 0) + (25 if "pedal3" in skills else 0) + (30 if "pedal4" in skills else 0)
	var made = {-2: gen}
	for it in items:
		var before = gen
		var boost = (1.0 + 0.4 * (it.lvl - 1)) * (1.0 + 0.15 * bonus(it, "out"))
		var care = (1.0 - 0.2 * bonus(it, "care")) * [0.6, 1.4, 2.0][diff]
		var on = live.has(it.id)
		if it.k == "solar":
			it.dirt = minf(1.0, it.dirt + dh * care * (0.004 if "solar2" in skills else 0.014))
			Wash.set_dirt(nodes[it.id].panel, it.dirt)
			aim_panel(it, delta)
			if on:
				gen += SHOP.solar[1] * boost * pow(sun_power, 1.0 / (1.0 + 0.4 * part(it, "Tracker"))) * (1.0 - it.dirt * 0.6) * (1.3 if "solar1" in skills else 1.0) * (1.3 if "solar3" in skills else 1.0)
		elif it.k.ends_with("turbine"):
			it.dirt = minf(1.0, it.dirt + dh * care * 0.007)
			nodes[it.id].rotor.rotation.z += delta * sky_ctl.wind * 4.0
			if on:
				gen += SHOP[it.k][1] * boost * sky_ctl.wind * (1.0 - it.dirt * 0.5) * (1.3 if "wind1" in skills else 1.0) * (1.3 if "wind2" in skills else 1.0) * (1.3 if "wind3" in skills else 1.0)
		elif it.k == "generator" and on and it.dirt < 1.0:
			it.dirt = minf(1.0, it.dirt + dh * care * (0.02 if "fuel1" in skills else 0.04) * (0.5 if "fuel2" in skills else 1.0))
			gen += SHOP.generator[1] * boost
		elif it.k == "hydro":
			nodes[it.id].rotor.rotation.z -= delta * 2.0
			if on:
				gen += SHOP.hydro[1] * boost * (1.4 if "hydro1" in skills else 1.0) * (1.4 if "hydro2" in skills else 1.0)
		made[it.id] = gen - before

	# a microreactor needs 20 kW from other sources to start, then runs on its own
	var outside = gen
	for it in items:
		if it.k != "reactor":
			continue
		if not live.has(it.id) or it.dirt >= 1.0:
			it["start"] = 0.0
		elif it.get("start", 0.0) >= 1.0:
			it.dirt = minf(1.0, it.dirt + dh * 0.02 * (1.0 - 0.2 * bonus(it, "care")) * (0.5 if "reac2" in skills else 1.0))
			made[it.id] = SHOP.reactor[1] * (1.0 + 0.4 * (it.lvl - 1)) * (1.0 + 0.15 * bonus(it, "out"))
			if "reac1" in skills:
				made[it.id] *= 1.3
			gen += made[it.id]
		elif outside >= 20.0:
			it["start"] = it.get("start", 0.0) + dh * 0.5

	if cables.size() > 2 and randf() < dh * [0.0, 1.5, 3.0][diff] * (0.03 if "tough1" in skills else 0.06):
		var pick = randi_range(1, cables.size() - 1)
		var c = cables[pick]
		while c.size() < 6:
			c.append([0, -1, -1, false][c.size() - 2])
		if not c[5]:
			c[5] = true
			redraw()
			note = "A wire broke! Fix the orange wire."
			chirp(150.0, 0.5)
	work(delta, dh)
	gen = flow(made)
	pick_wire()
	show_current(delta)

	var need = 40.0 * pow(2, level)
	var supply = minf(gen, need)
	# Each battery keeps its own charge. They fill and drain one at a time, in the order placed.
	var cells = items.filter(func(c): return c.k.ends_with("battery"))
	if cells.size() > 0 and store > 0.0 and not cells[0].has("charge"):
		cells[0]["charge"] = minf(store, battery_cap(cells[0])) # carry over an old save
	for c in cells:
		c["charge"] = minf(c.get("charge", 0.0), battery_cap(c))
	var on_cells = cells.filter(func(c): return live.has(c.id))
	if gen > need:
		var spare = (gen - need) * dh
		for c in on_cells:
			var put = minf(spare, minf(battery_rate(c) * dh, battery_cap(c) - c.charge))
			c.charge += put
			spare -= put
	elif gen < need:
		var want = (need - gen) * dh
		var can = 0.0
		for c in on_cells:
			can += minf(c.charge, battery_rate(c) * dh)
		if can >= want - 0.0001:
			for c in on_cells:
				var take = minf(want, minf(c.charge, battery_rate(c) * dh))
				c.charge -= take
				want -= take
			supply = need
		else:
			# the contract is broken anyway, so half the power goes into batteries
			var spare = gen * 0.5 * dh
			for c in on_cells:
				var put = minf(spare, minf(battery_rate(c) * dh, battery_cap(c) - c.charge))
				c.charge += put
				spare -= put
				supply -= put / dh
	store = 0.0
	for c in cells:
		store += c.charge
	money += supply * dh * 0.35 * [1.5, 0.8, 0.55][diff] * (1.15 if "pay1" in skills else 1.0) * (1.15 if "pay2" in skills else 1.0)
	if supply >= need - 0.01:
		streak += dh
		if streak >= 24.0:
			money += need * 3
			level += 1
			streak = 0.0
			note = "Contract complete! Demand has doubled."
			chirp(1200.0, 0.8)
			save_game()
	else:
		if streak >= 1.0 and diff > 0:
			var fine = minf(money, need * 0.5 * diff)
			money -= fine
			note = "Power cut! The city fined you $%d." % int(fine)
			chirp(140.0, 0.5)
		streak = 0.0

	for it in items:
		if it.k.ends_with("battery"):
			nodes[it.id].label.text = "%d%%\n%d / %d kWh" % [int(100.0 * it.get("charge", 0.0) / battery_cap(it)), int(it.get("charge", 0.0)), int(battery_cap(it))]
		elif it.k == "reactor":
			var st = it.get("start", 0.0)
			var state = "NO FUEL" if it.dirt >= 1.0 else ("RUNNING" if st >= 1.0 else ("STARTUP %d%%" % int(st * 100) if st > 0.0 else "OFFLINE"))
			nodes[it.id].label.text = "%s\nFuel %d%%" % [state, int(100 * (1.0 - it.dirt))]
	board.text = "CITY CONTRACT %d\n%.0f / %.0f kW\n%.1f / 24 h" % [level + 1, supply, need, streak]
	var seen = ""
	if aim != -3:
		seen = "Looking at: %s (%s)" % [title(aim), "live" if live.has(aim) else "not connected"]
	hud.text = "$%d   %02d:00\nContract: %.0f / %.0f kW for %.1f / 24 h\nBuilt %d/%d | Cable %d m | NEXT: %s\n%s\n%s" % [int(money), int(sky_ctl.hour), supply, need, streak, built(), build_limit(), int(get(CABLES[kind][3])), goal(supply, need) + "\nMission: " + mission(), note, seen]
	if buttons.has("act"):
		buttons.act.visible = near != -1
		buttons.upg.visible = near >= 0
		if near == -2:
			buttons.act.text = "PEDAL (hold)"
		elif near == -4:
			buttons.act.text = "SLEEP" if night() else "SLEEP (night)"
		elif near >= 0:
			var it = item(near)
			if it.k == "solar":
				buttons.act.text = "WASH %d%%" % int(it.dirt * 100)
			elif it.k.ends_with("turbine"):
				buttons.act.text = "REPAIR %d%%" % int(it.dirt * 100)
			elif it.k == "generator":
				buttons.act.text = "REFUEL $%d" % int(60 * it.dirt)
			elif it.k == "reactor":
				buttons.act.text = "FUEL $%d" % int(150 * it.dirt)
			else:
				buttons.act.text = "CHECK"
			buttons.upg.text = "UPGRADE"

	feedback(delta, supply, need, dh)
	save_t += delta
	if save_t > 10.0:
		save_game()

func extras() -> void:
	quality.set_quality.call_deferred(gfx)
	speaker = AudioStreamPlayer.new()
	speaker.max_polyphony = 4
	add_child(speaker)
	tool_hand = Node3D.new()
	tool_hand.position = Vector3(0.32, -0.3, -0.6)
	cam.add_child(tool_hand)
	box(Vector3(0.09, 0.09, 0.45), Color("e3b08a"), Vector3(0.05, -0.05, 0.25), tool_hand)
	box(Vector3(0.1, 0.12, 0.16), Color("e3b08a"), Vector3.ZERO, tool_hand)
	box(Vector3(0.05, 0.3, 0.05), Color("222222"), Vector3(0, 0.1, -0.03), tool_hand)
	box(Vector3(0.11, 0.07, 0.06), Color("e0a126"), Vector3(0, 0.27, -0.03), tool_hand)

func chirp(freq: float, length: float) -> void:
	if not sound or speaker == null:
		return
	var rate = 22050
	var data = PackedByteArray()
	var count = int(rate * length)
	data.resize(count * 2)
	for i in count:
		data.encode_s16(i * 2, int(sin(TAU * freq * i / rate) * 7000.0 * (1.0 - float(i) / count)))
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	speaker.stream = wav
	speaker.play()

func feedback(delta: float, supply: float, need: float, dh: float) -> void:
	earned += supply * dh * 0.5
	tick += delta
	if tick >= 1.0:
		tick = 0.0
		check_goals()
		sparkle.set_shader_parameter("night", 1.0 - sky_ctl.day)
		history.append(Vector2(supply, need))
		if history.size() > 60:
			history.pop_front()
		if pedal_id >= 0:
			chirp(110.0, 0.12)
	pop_t += delta
	if pop_t >= 5.0:
		pop_t = 0.0
		if earned >= 1.0:
			var l = Label.new()
			l.text = "+$%d" % int(earned)
			l.add_theme_font_size_override("font_size", 44)
			l.add_theme_color_override("font_color", Color("8dffb0"))
			l.position = Vector2(get_viewport().get_visible_rect().size.x / 2 - 40, 60)
			hud.add_child(l)
			var t = create_tween()
			t.tween_property(l, "position:y", 10.0, 1.2)
			t.tween_callback(l.queue_free)
		earned = 0.0
	tool_hand.visible = mode == "cable" or (mode == "walk" and near >= 0)
	bob += delta * (9.0 if move.length() > 0.1 else 1.6)
	tool_hand.position.y = -0.3 + sin(bob) * (0.018 if move.length() > 0.1 else 0.004)

func battery_cap(it: Dictionary) -> float:
	var base = 1600.0 if it.k == "bigbattery" else 400.0
	return base * (1.5 if "batt3" in skills else 1.0) * (1.0 + 0.4 * (it.lvl - 1)) * (1.0 + 0.3 * bonus(it, "cap")) * (2.0 if "batt1" in skills else 1.0)

func battery_rate(it: Dictionary) -> float:
	return SHOP[it.k][1] * (1.0 + 0.4 * (it.lvl - 1)) * (1.0 + 0.3 * bonus(it, "rate")) * (1.5 if "batt2" in skills else 1.0)

## Glowing dots travel along every wire that is carrying power.
func show_current(delta: float) -> void:
	if pulses == null:
		var ball = SphereMesh.new()
		ball.radius = 0.09
		ball.height = 0.18
		ball.radial_segments = 6
		ball.rings = 3
		var mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = ball
		mm.instance_count = 600
		pulses = MultiMeshInstance3D.new()
		pulses.multimesh = mm
		var m = StandardMaterial3D.new()
		m.albedo_color = Color("ffe23a")
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		pulses.material_override = m
		add_child(pulses)
	pulse_t = fposmod(pulse_t + delta * 0.45, 1.0)
	var n = 0
	for i in amps:
		if i >= wire_ends.size():
			continue
		for j in 4:
			if n >= 600:
				break
			var t = fposmod(pulse_t + j * 0.25, 1.0)
			if not amps[i][1]:
				t = 1.0 - t
			var p = wire_ends[i][0].lerp(wire_ends[i][1], t) + Vector3.DOWN * 1.4 * t * (1.0 - t)
			pulses.multimesh.set_instance_transform(n, Transform3D(Basis(), p))
			n += 1
	pulses.multimesh.visible_instance_count = n

## Tracker Lv 1-2 turns east to west. Lv 3+ also tilts to face the sun directly.
func aim_panel(it: Dictionary, delta: float) -> void:
	var lv = part(it, "Tracker")
	if lv == 0:
		return
	var panel: Node3D = nodes[it.id].panel
	var rest = Vector3.UP.rotated(Vector3.RIGHT, 0.55)
	var want = rest
	var a = (sky_ctl.hour - 6.0) / 24.0 * TAU
	if sin(a) > 0.0:
		var sun_dir = Vector3(cos(a), sin(a), 0.35).normalized().rotated(Vector3.UP, -it.get("rot", 0.0))
		if lv < 3:
			var side = Vector3(cos(a), maxf(sin(a), 0.0), 0.0).rotated(Vector3.UP, -it.get("rot", 0.0))
			want = Vector3(side.x, maxf(side.y, 0.55), rest.z * 0.6 + side.z).normalized()
		else:
			want = Vector3(sun_dir.x, maxf(sun_dir.y, 0.55), sun_dir.z).normalized()
	var turn = Basis(Quaternion(Vector3.UP, want))
	panel.basis = panel.basis.orthonormalized().slerp(turn, minf(1.0, delta * 0.6 * lv))

func magic() -> void:
	var glow = Shader.new()
	glow.code = """shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
uniform float night = 0.0;
varying float seed;
void vertex() {
	seed = fract(float(INSTANCE_ID) * 0.6180339);
	vec3 p = MODEL_MATRIX[3].xyz;
	float t = TIME * (0.15 + seed * 0.2) + seed * 40.0;
	vec3 move = vec3(sin(t * 2.0 + seed * 9.0), mix(-fract(t * 0.2) * 3.0 + 1.5, sin(t * 3.0) * 0.4, night), cos(t * 1.6)) * 1.2;
	float size = mix(1.0, 0.7 + 0.5 * sin(TIME * 3.0 + seed * 30.0), night);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(INV_VIEW_MATRIX[0].xyz, 0.0), vec4(INV_VIEW_MATRIX[1].xyz, 0.0), vec4(INV_VIEW_MATRIX[2].xyz, 0.0), vec4(p + move, 1.0));
	VERTEX *= size;
}
void fragment() {
	float d = length((UV - 0.5) * vec2(1.0, mix(1.7, 1.0, night)));
	vec3 col = mix(vec3(1.0, 0.62, 0.78), vec3(1.0, 0.95, 0.4), night);
	ALBEDO = col * (1.0 + night * 1.5);
	ALPHA = mix(step(d, 0.42), smoothstep(0.5, 0.05, d), night);
}"""
	sparkle = ShaderMaterial.new()
	sparkle.shader = glow
	var quad = QuadMesh.new()
	quad.size = Vector2(0.13, 0.13)
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = quad
	mm.instance_count = 260
	for i in 260:
		var r = sqrt(randf()) * 45.0
		var a = randf() * TAU
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(cos(a) * r, randf_range(0.5, 4.0), sin(a) * r)))
	var cloud_of = MultiMeshInstance3D.new()
	cloud_of.multimesh = mm
	cloud_of.material_override = sparkle
	cloud_of.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cloud_of)

func check_goals() -> void:
	var on = items.filter(func(i): return live.has(i.id) and not i.k.ends_with("pole")).size()
	var met = [on >= 1, items.any(func(i): return i.k.ends_with("battery")), level >= 1, on >= 6, hired, level >= 3]
	for g in GOALS.size():
		if met[g] and not g in claimed:
			claimed.append(g)
			money += GOALS[g][1]
			note = "Mission done: %s. +$%d" % GOALS[g]
			chirp(1000.0, 0.4)

func mission() -> String:
	for g in GOALS.size():
		if not g in claimed:
			return "%s (+$%d)" % GOALS[g]
	return "All done!"

func skill(k: String) -> Array:
	return NEW_SKILLS[k] if NEW_SKILLS.has(k) else SKILLS[k]

## The hired worker walks to the next job and does it.
func work(delta: float, dh: float) -> void:
	if not hired:
		return
	if worker == null:
		worker = Node3D.new()
		worker.position = Vector3(-3, 0, 9)
		add_child(worker)
		box(Vector3(0.45, 0.65, 0.28), Color("f08a24"), Vector3(0, 1.05, 0), worker)
		box(Vector3(0.3, 0.3, 0.28), Color("c98f68"), Vector3(0, 1.55, 0), worker)
		cyl(0.22, 0.14, Color("ffd23f"), Vector3(0, 1.75, 0), worker)
		for x in [-0.13, 0.13]:
			box(Vector3(0.16, 0.72, 0.18), Color("2b3a4a"), Vector3(x, 0.36, 0), worker)
	money = maxf(0.0, money - dh * (0.75 if "work2" in skills else 1.5))
	var broken = -1
	for i in cables.size():
		if field(cables[i], 5, false):
			broken = i
			break
	var target = null
	var todo = null
	if broken >= 0:
		target = (spot(cables[broken][0]) + spot(cables[broken][1])) / 2
	else:
		for it in items:
			var limit = 0.8 if it.k in ["generator", "reactor"] else 0.3
			if not it.k.ends_with("pole") and not it.k.ends_with("battery") and it.k != "hydro" and it.dirt > limit:
				todo = it
				target = Vector3(it.x + 1.4, 0, it.z + 1.4)
				break
	if target == null:
		return
	var to = Vector2(target.x - worker.position.x, target.z - worker.position.z)
	if to.length() > 0.4:
		var step = to.normalized() * minf(to.length(), delta * (6.0 if "work1" in skills else 3.5))
		worker.position += Vector3(step.x, 0, step.y)
		worker.rotation.y = atan2(to.x, to.y)
		job_time = 0.0
		return
	job_time += delta
	if job_time < 3.0:
		return
	job_time = 0.0
	if broken >= 0:
		cables[broken][5] = false
		redraw()
		note = "Your worker fixed a wire."
	else:
		var cost = (60.0 if todo.k == "generator" else (150.0 if todo.k == "reactor" else 0.0)) * todo.dirt
		if money >= cost:
			money -= cost
			todo.dirt = 0.0

func goal(supply: float, need: float) -> String:
	if items.is_empty():
		return "Open PHONE, buy a solar panel or windmill."
	for it in items:
		if not it.k.ends_with("pole") and not live.has(it.id):
			return "Cable your %s to the grid box." % NAMES[it.k]
	if supply < need:
		if sky_ctl.hour >= 18.0 or sky_ctl.hour < 6.0:
			return "Night: use a battery, windmill, hydro or generator."
		return "Add %d kW more power." % int(ceil(need - supply))
	return "A red wire is overloaded: use more wires to the grid box." if red.size() > 0 else "Keep the power steady until 24 h."

## Delivered (green) against demand (orange) for the last minute.
func graph(x: float, y: float) -> void:
	var top = 1.0
	for h in history:
		top = maxf(top, maxf(h.x, h.y))
	for series in 2:
		var line = Line2D.new()
		line.width = 4
		line.default_color = Color("35d07f") if series == 0 else Color("e8a33d")
		for i in history.size():
			line.add_point(Vector2(x + i * 13.3, y + 130 - history[i][series] / top * 120))
		layer.add_child(line)

## Runs only in the headless build check, to surface script errors.
func selftest() -> void:
	money = 9999.0
	skills = ["build1", "build2", "build3", "build4"]
	cable_stock = 999.0
	press("roll:1", 0)
	press("hire", 0)
	hired = true
	press("type", 0)
	start_place("sixpole")
	cam.position = Vector3(-20, 1.7, -20)
	place()
	if mode == "place":
		end_place()
	mode = "cable"
	redraw()
	press("diff:1", 0)
	mode = "phone"
	press("tab:skills", 0)
	press("zoom", 0)
	show_current(0.1)
	press("tab:help", 0)
	press("tab:setup", 0)
	start_place("bigpole")
	press("rotate", 0)
	press("cancel", 0)
	mode = "walk"
	check_goals()
	press("cable", 0)
	press("done", 0)
	for t in ["shop", "skills", "stats", "setup"]:
		mode = "phone"
		tab = t
		rebuild()
	mode = "walk"
	cam.position = Vector3(20, 1.7, 0)
	var turn = 0
	for k in SHOP:
		yaw = turn * PI / 2
		turn += 1
		start_place(k)
		rebuild()
		if can_place():
			place()
		else:
			end_place()
	aim = -1
	link()
	aim = items[0].id
	link()
	near = items[1].id
	upgrade()
	press("skill:pedal1", 0)
	press("learn", 0)
	near = -4
	press("act", 0)
	_process(0.1)
	aim = items[1].id
	unlink()
	aim = items[0].id
	sell()
	for it in items:
		if it.k != "pole" and it.k != "bigpole":
			near = it.id
			upgrade()
			press("part:0", 0)
			press("tab:close", 0)
	press("cable", 0)
	_process(0.1)
	aimed_wire = 0
	cut_wire()
	press("done", 0)
	sky_ctl.hour = 22.0
	sleep()
	items = []
	nodes = {}
	cables = [[-2, -1]]
	for k in ["q:0", "q:2", "sound", "tab:stats", "tab:close"]:
		press(k, 0)
	feedback(9.0, 10.0, 40.0, 1.0)
	print("SELFTEST DONE")

const KEYS = ["diff", "claimed", "thick_stock", "super_stock", "hired", "cable_stock", "gfx", "sound", "money", "level", "streak", "store", "items", "cables", "skills", "next_id"]

func save_game() -> void:
	save_t = 0.0
	if DisplayServer.get_name() == "headless":
		return
	var f = ConfigFile.new()
	for k in KEYS:
		f.set_value("game", k, get(k))
	f.save("user://save3.cfg")

func load_game() -> void:
	var f = ConfigFile.new()
	if DisplayServer.get_name() != "headless" and f.load("user://save3.cfg") == OK:
		for k in KEYS:
			set(k, f.get_value("game", k, get(k)))

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		pedal_id = -1
		save_game()
