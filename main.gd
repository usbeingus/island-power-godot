extends Node3D

const DayNight = preload("res://scripts/world/day_night.gd")
const Grass = preload("res://scripts/world/grass_chunk.gd")
const Quality = preload("res://scripts/world/quality.gd")
const Cable = preload("res://scripts/world/cable_mesh.gd")
const Wash = preload("res://scripts/world/solar_wash.gd")
const SHOP = {"solar": [120, 30.0], "turbine": [250, 40.0], "battery": [200, 40.0], "pole": [30, 0.0]}
const GRID = Vector3(-4.3, 1.2, 6)

var sky_ctl
var cam: Camera3D
var money = 0.0
var level = 0
var streak = 0.0
var store = 0.0
var items = [] # {k, x, z, dirt}
var nodes = []
var yaw = 0.0
var pitch = 0.0
var move_id = -1
var look_id = -1
var pedal_id = -1
var move_start = Vector2.ZERO
var move = Vector2.ZERO
var near = -1
var note = "Stand by the bicycle and hold PEDAL."
var hud: Label
var board: Label3D
var buttons = {}
var save_t = 0.0

func mat(c: Color, rough = 0.8, metal = 0.0) -> StandardMaterial3D:
	var m = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m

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
	for it in items:
		spawn(it)
	build_hud()

func build_world() -> void:
	var we = WorldEnvironment.new()
	we.environment = Environment.new()
	var sun = DirectionalLight3D.new()
	var porch = OmniLight3D.new()
	porch.light_color = Color("ffb866")
	porch.omni_range = 9
	porch.position = Vector3(-6, 3, 9)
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
	sky_ctl.sky_mat = shader("res://shaders/sky.gdshader", {"noise": noise(blank, Color.WHITE, 0.012)})
	add_child(sky_ctl)

	# ground disc with painted grass patches
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var patch = FastNoiseLite.new()
	patch.frequency = 0.06
	for x in range(-56, 56, 2):
		for z in range(-56, 56, 2):
			if Vector2(x + 1, z + 1).length() > 56:
				continue
			for o in [Vector2(0, 0), Vector2(2, 0), Vector2(0, 2), Vector2(2, 0), Vector2(2, 2), Vector2(0, 2)]:
				var p = Vector2(x, z) + o
				st.set_color(Color(clampf(0.5 + patch.get_noise_2d(p.x, p.y), 0, 1), 0, 0))
				st.set_normal(Vector3.UP)
				st.add_vertex(Vector3(p.x, 0, p.y))
	mesh(st.commit(), shader("res://shaders/terrain.gdshader", {
		"soil": noise(Color("2b1d14"), Color("5a3f2b"), 0.05),
		"grass": noise(Color("27401a"), Color("5c7a2c"), 0.08),
		"noise": noise(blank, Color.WHITE)}), Vector3.ZERO)
	var beach = CylinderMesh.new()
	beach.top_radius = 57
	beach.bottom_radius = 62
	beach.height = 1.5
	mesh(beach, mat(Color("8a7656")), Vector3(0, -0.8, 0))
	var ocean = mesh(PlaneMesh.new(), shader("res://shaders/ocean.gdshader", {
		"noise": noise(blank, Color.WHITE), "wave_normal": noise(blank, Color.WHITE, 0.03, true)}), Vector3(0, -0.5, 0))
	var foliage = shader("res://shaders/foliage.gdshader")
	for x in range(-48, 49, 16):
		for z in range(-48, 49, 16):
			var g = Grass.new()
			g.material = foliage
			g.position = Vector3(x, 0, z)
			g.add_to_group("grass")
			add_child(g)
	var q = Quality.new()
	q.sun = sun
	q.world_env = we
	q.ocean = ocean
	add_child(q)

	# cabin, grid box, contract board
	box(Vector3(5, 3, 4), Color("7a2a24"), Vector3(-7, 1.5, 6))
	var roof = PrismMesh.new()
	roof.size = Vector3(5.6, 1.6, 4.6)
	mesh(roof, mat(Color("4a4f55"), 0.45, 0.8), Vector3(-7, 3.8, 6))
	box(Vector3(0.1, 2.1, 1), Color("d8d2c4"), Vector3(-4.48, 1.05, 7.2))
	box(Vector3(0.3, 0.8, 0.6), Color("9aa0a4"), GRID)
	board = Label3D.new()
	board.position = Vector3(-4.45, 2.5, 5.6)
	board.rotation.y = PI / 2
	board.pixel_size = 0.006
	add_child(board)
	# bicycle generator
	for dx in [-0.6, 0.6]:
		var wheel = TorusMesh.new()
		wheel.inner_radius = 0.38
		wheel.outer_radius = 0.45
		mesh(wheel, mat(Color("151515")), Vector3(dx, 0.5, 4)).rotation.x = PI / 2
	box(Vector3(1.2, 0.07, 0.07), Color("c9a227"), Vector3(0, 0.75, 4))
	box(Vector3(0.07, 0.6, 0.07), Color("c9a227"), Vector3(-0.2, 0.85, 4))
	box(Vector3(0.35, 0.08, 0.15), Color("151515"), Vector3(-0.2, 1.17, 4))
	box(Vector3(0.07, 0.6, 0.5), Color("c9a227"), Vector3(0.6, 0.85, 4))
	cable(Vector3(0, 0.6, 4), GRID)
	# rocks and city
	for i in 24:
		var a = i * 2.4
		var r = 30.0 + (i * 7) % 24
		var rock = SphereMesh.new()
		rock.radial_segments = 7
		rock.rings = 4
		mesh(rock, mat(Color("3b3836"), 0.95), Vector3(cos(a) * r, 0.2, sin(a) * r)).scale = Vector3(1 + i % 3, 0.8 + i % 4 * 0.4, 1 + i % 2)
	for i in 26:
		var h = 10.0 + (i * 17) % 30
		var tower = box(Vector3(6, h, 6), Color("5b7488"), Vector3(-90 + i * 7, h / 2 - 1, -170 - i % 3 * 9))
		tower.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

func cable(a: Vector3, b: Vector3) -> void:
	var m = Cable.build(a, b)
	if m:
		mesh(m, shader("res://shaders/cable.gdshader"), Vector3.ZERO)

## Nearest connection point within 15 m: the grid box or a pole.
func hookup(pos: Vector3):
	var best = null
	var dist = 15.0
	var points = [GRID]
	for it in items:
		if it.k == "pole":
			points.append(Vector3(it.x, 2.8, it.z))
	for p in points:
		var d = Vector2(p.x - pos.x, p.z - pos.z).length()
		if d < dist and d > 0.5:
			dist = d
			best = p
	return best

func spawn(it: Dictionary) -> void:
	var root = Node3D.new()
	root.position = Vector3(it.x, 0, it.z)
	add_child(root)
	var data = {"root": root}
	var top = 1.0
	if it.k == "pole":
		top = 2.8
		cyl(0.09, 3.0, Color("5a4330"), Vector3(0, 1.5, 0), root)
	elif it.k == "solar":
		cyl(0.07, 1.2, Color("777777"), Vector3(0, 0.6, 0), root)
		var p = PlaneMesh.new()
		p.size = Vector2(3, 2)
		var cells = noise(Color("0b1838"), Color("14306b"), 0.2)
		data.panel = mesh(p, shader("res://shaders/solar_glass.gdshader", {"cells": cells, "noise": noise(Color.BLACK, Color.WHITE)}), Vector3(0, 1.3, 0), root)
		data.panel.rotation.x = 0.5
		Wash.set_dirt(data.panel, it.dirt)
	elif it.k == "turbine":
		cyl(0.2, 9.0, Color("e8ecee"), Vector3(0, 4.5, 0), root)
		var rotor = Node3D.new()
		rotor.position = Vector3(0, 9, 0.4)
		root.add_child(rotor)
		for i in 3:
			var arm = Node3D.new()
			arm.rotation.z = i * TAU / 3
			rotor.add_child(arm)
			box(Vector3(0.35, 4, 0.08), Color("f4f6f7"), Vector3(0, 2, 0), arm)
		data.rotor = rotor
	else:
		box(Vector3(1.2, 1.6, 0.8), Color("20252b"), Vector3(0, 0.8, 0), root)
		var l = Label3D.new()
		l.position = Vector3(0, 1.0, 0.42)
		l.pixel_size = 0.006
		root.add_child(l)
		data.label = l
	var hook = hookup(Vector3(it.x, 0, it.z))
	if hook != null:
		cable(Vector3(it.x, top, it.z), hook)
	nodes.append(data)

func buy(k: String) -> void:
	var cost = SHOP[k][0]
	var ahead = cam.position + Vector3(-sin(yaw), 0, -cos(yaw)) * 6.0
	if money < cost:
		note = "You need $%d." % cost
		return
	if Vector2(ahead.x, ahead.z).length() > 53 or ahead.distance_to(Vector3(-7, 1.7, 6)) < 5:
		note = "No room there."
		return
	for it in items:
		if Vector2(it.x - ahead.x, it.z - ahead.z).length() < 2.5:
			note = "Too close to another device."
			return
	if hookup(Vector3(ahead.x, 0, ahead.z)) == null:
		note = "Over 15 m from power. Place a POLE closer first."
		return
	money -= cost
	var it = {"k": k, "x": ahead.x, "z": ahead.z, "dirt": 0.0}
	spawn(it)
	items.append(it)
	note = k.capitalize() + " connected."
	save_game()

func build_hud() -> void:
	var layer = CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(20, 14)
	hud.add_theme_font_size_override("font_size", 28)
	hud.add_theme_constant_override("outline_size", 8)
	hud.add_theme_color_override("font_outline_color", Color.BLACK)
	layer.add_child(hud)
	var i = 0
	for k in ["act", "solar", "turbine", "battery", "pole", "lamp"]:
		var b = Button.new()
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		b.offset_left = -270
		b.offset_right = -20
		b.offset_top = 20 + i * 112
		b.offset_bottom = 115 + i * 112
		b.add_theme_font_size_override("font_size", 28)
		b.text = k.to_upper() + (" $%d" % SHOP[k][0] if SHOP.has(k) else "")
		layer.add_child(b)
		buttons[k] = b
		i += 1

func press(k: String, id: int) -> void:
	if SHOP.has(k):
		buy(k)
	elif k == "lamp":
		sky_ctl.toggle_lantern()
	elif near == -2:
		pedal_id = id
	elif near >= 0:
		items[near].dirt = 0.0
		if nodes[near].has("panel"):
			Wash.set_dirt(nodes[near].panel, 0.0)
		note = "Cleaned." if items[near].k == "solar" else "Repaired."

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed:
			for k in buttons:
				if buttons[k].visible and buttons[k].get_global_rect().has_point(e.position):
					press(k, e.index)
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
	elif e is InputEventScreenDrag:
		if e.index == move_id:
			move = ((e.position - move_start) / 90.0).limit_length(1.0)
		elif e.index == look_id:
			yaw -= e.relative.x * 0.005
			pitch = clampf(pitch - e.relative.y * 0.004, -1.2, 1.2)

func _process(delta: float) -> void:
	cam.rotation = Vector3(pitch, yaw, 0)
	var dir = Basis(Vector3.UP, yaw) * Vector3(move.x, 0, move.y)
	var p = cam.position + dir * 6.0 * delta
	if absf(p.x + 7) < 3 and absf(p.z - 6) < 2.5:
		p = cam.position
	var flat = Vector2(p.x, p.z).limit_length(55.0)
	cam.position = Vector3(flat.x, 1.7, flat.y)

	near = -2 if Vector2(cam.position.x, cam.position.z - 4).length() < 3.0 else -1
	if near == -1:
		for i in items.size():
			if items[i].k in ["solar", "turbine"] and Vector2(items[i].x - cam.position.x, items[i].z - cam.position.z).length() < 3.5:
				near = i
	if near != -2:
		pedal_id = -1

	var dh = delta * 24.0 / sky_ctl.day_length_sec
	sky_ctl.wind = clampf(sky_ctl.wind + randf_range(-0.2, 0.2) * delta, 0.35, 1.0)
	sky_ctl.cloud = clampf(sky_ctl.cloud + randf_range(-0.1, 0.1) * delta, 0.0, 0.8)
	var sun_power = maxf(0.0, sin((sky_ctl.hour - 6.0) / 24.0 * TAU)) * (1.0 - sky_ctl.cloud * 0.5)
	var gen = 45.0 if pedal_id >= 0 else 0.0
	var capacity = 0.0
	var rate = 0.0
	for i in items.size():
		var it = items[i]
		if it.k == "solar":
			it.dirt = minf(1.0, it.dirt + dh * 0.008)
			gen += SHOP.solar[1] * sun_power * (1.0 - it.dirt * 0.6)
			Wash.set_dirt(nodes[i].panel, it.dirt)
		elif it.k == "turbine":
			it.dirt = minf(1.0, it.dirt + dh * 0.003)
			gen += SHOP.turbine[1] * sky_ctl.wind * (1.0 - it.dirt * 0.5)
			nodes[i].rotor.rotation.z += delta * sky_ctl.wind * 4.0
		elif it.k == "battery":
			capacity += 400.0
			rate += SHOP.battery[1]

	var need = 40.0 * pow(2, level)
	var supply = minf(gen, need)
	if gen > need:
		store = minf(capacity, store + minf(gen - need, rate) * dh)
	elif need - gen <= rate and store >= (need - gen) * dh:
		store -= (need - gen) * dh
		supply = need
	money += supply * dh * 0.5
	if supply >= need - 0.01:
		streak += dh
		if streak >= 24.0:
			money += need * 3
			level += 1
			streak = 0.0
			note = "Contract complete! Demand has doubled."
			save_game()
	else:
		streak = 0.0

	for i in items.size():
		if nodes[i].has("label"):
			nodes[i].label.text = "%d%%" % int(100 * store / maxf(capacity, 1.0))
	board.text = "CITY CONTRACT %d\n%.0f / %.0f kW\n%.1f / 24 h" % [level + 1, supply, need, streak]
	hud.text = "$%d   %02d:00\nContract: %.0f / %.0f kW for %.1f / 24 h\n%s" % [int(money), int(sky_ctl.hour), supply, need, streak, note]
	buttons.act.visible = near != -1
	if near == -2:
		buttons.act.text = "PEDAL (hold)"
	elif near >= 0:
		buttons.act.text = ("WASH " if items[near].k == "solar" else "REPAIR ") + "%d%%" % int(items[near].dirt * 100)

	save_t += delta
	if save_t > 10.0:
		save_game()

func save_game() -> void:
	save_t = 0.0
	var f = ConfigFile.new()
	for k in ["money", "level", "streak", "store", "items"]:
		f.set_value("game", k, get(k))
	f.save("user://save.cfg")

func load_game() -> void:
	var f = ConfigFile.new()
	if f.load("user://save.cfg") == OK:
		for k in ["money", "level", "streak", "store", "items"]:
			set(k, f.get_value("game", k, get(k)))

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		pedal_id = -1
		save_game()
