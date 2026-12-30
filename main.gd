extends Node3D

const DayNight = preload("res://scripts/world/day_night.gd")
const Grass = preload("res://scripts/world/grass_chunk.gd")
const Quality = preload("res://scripts/world/quality.gd")
const Cable = preload("res://scripts/world/cable_mesh.gd")
const Wash = preload("res://scripts/world/solar_wash.gd")
const SHOP = {"pole": [30, 0.0], "solar": [120, 30.0], "turbine": [250, 40.0], "battery": [200, 40.0]}
const SKILLS = {"pedal1": [50, "", "Better chain: pedal +15 kW"], "pedal2": [120, "pedal1", "Flywheel: pedal +15 kW"], "pedal3": [250, "pedal2", "Pro generator: pedal +25 kW"], "solar1": [200, "", "Solar cells: +30% output"], "solar2": [350, "solar1", "Dust coating: dirt builds 70% slower"], "wind1": [300, "", "Long blades: turbines +30%"], "batt1": [250, "", "Deep cells: battery storage x2"], "cable1": [150, "", "Thick cable: 22 m reach"]}
const GRID = Vector3(-4.3, 1.2, 6)

var sky_ctl
var cam: Camera3D
var money = 150.0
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
var placing = ""
var ghost: MeshInstance3D
var first = -3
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
	cable_root = Node3D.new()
	add_child(cable_root)
	for it in items:
		spawn(it)
	redraw()
	build_hud()
	if DisplayServer.get_name() == "headless":
		selftest.call_deferred()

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

func spawn(it: Dictionary) -> void:
	var root = Node3D.new()
	root.position = Vector3(it.x, 0, it.z)
	add_child(root)
	var data = {"root": root}
	if it.k == "pole":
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
	nodes[it.id] = data


func item(id: int):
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
	return Vector3(it.x, 2.9 if it.k == "pole" else 1.0, it.z)

func title(id: int) -> String:
	if id == -1:
		return "Grid box"
	if id == -2:
		return "Bicycle"
	var it = item(id)
	return "%s Lv%d" % [it.k.capitalize(), it.lvl]

## Which things have a cable path to the grid box, then draw every cable.
func redraw() -> void:
	live = {-1: true}
	for pass_no in cables.size():
		for c in cables:
			if live.has(c[0]) or live.has(c[1]):
				live[c[0]] = true
				live[c[1]] = true
	for n in cable_root.get_children():
		n.queue_free()
	for c in cables:
		var m = Cable.build(spot(c[0]), spot(c[1]))
		if m:
			var mi = mesh(m, shader("res://shaders/cable.gdshader"), Vector3.ZERO, cable_root)
			mi.set_instance_shader_parameter("powered", 1.0 if live.has(c[0]) else 0.0)

func reach() -> float:
	return 22.0 if "cable1" in skills else 15.0

func ahead() -> Vector3:
	return cam.position + Vector3(-sin(yaw), 0, -cos(yaw)) * 6.0

func can_place() -> bool:
	var p = ahead()
	if Vector2(p.x, p.z).length() > 53 or Vector2(p.x + 7, p.z - 6).length() < 4.5:
		return false
	for it in items:
		if Vector2(it.x - p.x, it.z - p.z).length() < 2.5:
			return false
	return true

func start_place(k: String) -> void:
	if money < SHOP[k][0]:
		note = "You need $%d for that." % SHOP[k][0]
		return
	placing = k
	mode = "place"
	var b = BoxMesh.new()
	b.size = Vector3(0.4, 3, 0.4) if k == "pole" else Vector3(2.4, 1.4, 2.0)
	ghost = mesh(b, shader("res://shaders/placement_ghost.gdshader"), Vector3.ZERO)
	note = "Look where you want it, then tap PLACE."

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
	var it = {"id": next_id, "k": placing, "x": p.x, "z": p.z, "dirt": 0.0, "lvl": 1}
	next_id += 1
	items.append(it)
	spawn(it)
	note = "Placed. Now tap CABLE and link it towards the grid box."
	end_place()
	save_game()

func link() -> void:
	if aim == -3:
		note = "Point the + at a pole, machine or the grid box."
		return
	if first == -3:
		first = aim
		note = "From %s. Walk to the other end and tap LINK." % title(first)
		return
	var a = spot(first)
	var b = spot(aim)
	if first == aim:
		note = "Pick a different second end."
	elif Vector2(a.x - b.x, a.z - b.z).length() > reach():
		note = "Too far: max %d m. Put a pole in between." % int(reach())
	else:
		cables.append([first, aim])
		redraw()
		note = "Connected and LIVE." if live.has(aim) else "Linked, but no path to the grid box yet."
		save_game()
	first = -3

func cut() -> void:
	cables = cables.filter(func(c): return c[0] != aim and c[1] != aim)
	first = -3
	redraw()
	note = "Cables removed."

func sell() -> void:
	if aim < 0:
		note = "Point the + at a machine or pole to sell it."
		return
	var it = item(aim)
	money += SHOP[it.k][0] * 0.7
	var id = aim
	cut()
	nodes[id].root.queue_free()
	nodes.erase(id)
	items.erase(it)
	aim = -3
	note = "Sold for 70%."
	save_game()

func upgrade() -> void:
	var it = item(near) if near >= 0 else null
	if it == null:
		return
	var cost = int(SHOP[it.k][0] * it.lvl * 0.8)
	if it.lvl >= 5:
		note = "Already level 5."
	elif money < cost:
		note = "Upgrade costs $%d." % cost
	else:
		money -= cost
		it.lvl += 1
		note = "%s is now level %d." % [it.k.capitalize(), it.lvl]
		save_game()

func learn(k: String) -> void:
	var sk = SKILLS[k]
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
	b.add_theme_font_size_override("font_size", 24)
	layer.add_child(b)
	buttons[id] = b

func build_hud() -> void:
	layer = CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(20, 14)
	hud.add_theme_font_size_override("font_size", 26)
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
	if mode == "phone":
		var bg = ColorRect.new()
		bg.color = Color(0.04, 0.1, 0.13, 0.96)
		bg.position = Vector2(size.x / 2 - 420, 110)
		bg.size = Vector2(840, 590)
		layer.add_child(bg)
		var left = bg.position.x + 20
		var i = 0
		for t in ["shop", "skills", "stats", "close"]:
			button("tab:" + t, t.to_upper(), left + i * 202, 130, 192, 70)
			i += 1
		i = 0
		if tab == "shop":
			for k in SHOP:
				button("buy:" + k, "%s  $%d" % [k.capitalize(), SHOP[k][0]], left, 220 + i * 92, 800, 80)
				i += 1
		elif tab == "skills":
			for k in SKILLS:
				var sk = SKILLS[k]
				var state = "DONE" if k in skills else ("LOCKED" if sk[1] != "" and not sk[1] in skills else "$%d" % sk[0])
				button("skill:" + k, "%s  [%s]" % [sk[2], state], left, 212 + i * 60, 800, 54)
				i += 1
		else:
			var count = 0
			for it in items:
				count += 1 if live.has(it.id) else 0
			button("tab:stats", "Contract level %d\nDevices %d (%d live)\nBattery %d kWh\nWind %d%%   Cloud %d%%" % [level + 1, items.size(), count, int(store), int(sky_ctl.wind * 100), int(sky_ctl.cloud * 100)], left, 220, 800, 300)
		return
	var plus = Label.new()
	plus.text = "+"
	plus.add_theme_font_size_override("font_size", 40)
	plus.position = size / 2 - Vector2(12, 28)
	layer.add_child(plus)
	var list = {"walk": ["act", "upg", "cable", "phone", "lamp"], "place": ["place", "cancel"], "cable": ["link", "cut", "sell", "done"]}[mode]
	var n = 0
	for id in list:
		button(id, id.to_upper(), x, 130 + n * 110, 240, 95)
		n += 1

func press(k: String, id: int) -> void:
	if k.begins_with("buy:"):
		mode = "walk"
		start_place(k.substr(4))
	elif k.begins_with("skill:"):
		learn(k.substr(6))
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
		note = "Point + at one end and tap LINK."
	elif k == "done":
		mode = "walk"
	elif k == "link":
		link()
		return
	elif k == "cut":
		cut()
		return
	elif k == "sell":
		sell()
		return
	elif k == "place":
		place()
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
		elif near >= 0:
			item(near).dirt = 0.0
			note = "Cleaned." if item(near).k == "solar" else "Repaired."
		return
	rebuild()

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed:
			for k in buttons:
				if buttons[k].visible and buttons[k].get_global_rect().has_point(e.position):
					press(k, e.index)
					return
			if mode == "phone":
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
	elif e is InputEventScreenDrag and mode != "phone":
		if e.index == move_id:
			move = ((e.position - move_start) / 90.0).limit_length(1.0)
		elif e.index == look_id:
			yaw -= e.relative.x * 0.005
			pitch = clampf(pitch - e.relative.y * 0.004, -1.2, 1.2)

func _process(delta: float) -> void:
	cam.rotation = Vector3(pitch, yaw, 0)
	var p = cam.position + Basis(Vector3.UP, yaw) * Vector3(move.x, 0, move.y) * 6.0 * delta
	if absf(p.x + 7) < 3 and absf(p.z - 6) < 2.5:
		p = cam.position
	var flat = Vector2(p.x, p.z).limit_length(55.0)
	cam.position = Vector3(flat.x, 1.7, flat.y)

	var facing = Vector2(-sin(yaw), -cos(yaw))
	aim = -3
	var best = 0.8
	for id in [-1, -2] + items.map(func(i): return i.id):
		var to = Vector2(spot(id).x - cam.position.x, spot(id).z - cam.position.z)
		if to.length() < 9.0 and facing.dot(to.normalized()) > best:
			best = facing.dot(to.normalized())
			aim = id
	near = -2 if Vector2(cam.position.x, cam.position.z - 4).length() < 3.0 else -1
	if near == -1:
		for it in items:
			if it.k != "pole" and Vector2(it.x - cam.position.x, it.z - cam.position.z).length() < 3.5:
				near = it.id
	if near != -2:
		pedal_id = -1
	if ghost:
		ghost.position = Vector3(ahead().x, 1.0, ahead().z)
		ghost.set_instance_shader_parameter("valid", 1.0 if can_place() else 0.0)

	var dh = delta * 24.0 / sky_ctl.day_length_sec
	sky_ctl.wind = clampf(sky_ctl.wind + randf_range(-0.2, 0.2) * delta, 0.35, 1.0)
	sky_ctl.cloud = clampf(sky_ctl.cloud + randf_range(-0.1, 0.1) * delta, 0.0, 0.8)
	var sun_power = maxf(0.0, sin((sky_ctl.hour - 6.0) / 24.0 * TAU)) * (1.0 - sky_ctl.cloud * 0.5)
	var gen = 0.0
	if pedal_id >= 0 and live.has(-2):
		gen = 45.0 + (15 if "pedal1" in skills else 0) + (15 if "pedal2" in skills else 0) + (25 if "pedal3" in skills else 0)
	var capacity = 0.0
	var rate = 0.0
	for it in items:
		var boost = 1.0 + 0.4 * (it.lvl - 1)
		var on = live.has(it.id)
		if it.k == "solar":
			it.dirt = minf(1.0, it.dirt + dh * (0.0025 if "solar2" in skills else 0.008))
			Wash.set_dirt(nodes[it.id].panel, it.dirt)
			if on:
				gen += SHOP.solar[1] * boost * sun_power * (1.0 - it.dirt * 0.6) * (1.3 if "solar1" in skills else 1.0)
		elif it.k == "turbine":
			it.dirt = minf(1.0, it.dirt + dh * 0.003)
			nodes[it.id].rotor.rotation.z += delta * sky_ctl.wind * 4.0
			if on:
				gen += SHOP.turbine[1] * boost * sky_ctl.wind * (1.0 - it.dirt * 0.5) * (1.3 if "wind1" in skills else 1.0)
		elif it.k == "battery" and on:
			capacity += 400.0 * boost * (2.0 if "batt1" in skills else 1.0)
			rate += SHOP.battery[1] * boost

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

	for it in items:
		if it.k == "battery":
			nodes[it.id].label.text = "%d%%" % int(100 * store / maxf(capacity, 1.0))
	board.text = "CITY CONTRACT %d\n%.0f / %.0f kW\n%.1f / 24 h" % [level + 1, supply, need, streak]
	var seen = ""
	if aim != -3:
		seen = "Looking at: %s (%s)" % [title(aim), "live" if live.has(aim) else "not connected"]
	hud.text = "$%d   %02d:00\nContract: %.0f / %.0f kW for %.1f / 24 h\n%s\n%s" % [int(money), int(sky_ctl.hour), supply, need, streak, note, seen]
	if buttons.has("act"):
		buttons.act.visible = near != -1
		buttons.upg.visible = near >= 0
		if near == -2:
			buttons.act.text = "PEDAL (hold)"
		elif near >= 0:
			var it = item(near)
			buttons.act.text = "WASH %d%%" % int(it.dirt * 100) if it.k == "solar" else ("REPAIR %d%%" % int(it.dirt * 100) if it.k == "turbine" else "CHECK")
			buttons.upg.text = "UPGRADE $%d" % int(SHOP[it.k][0] * it.lvl * 0.8)

	save_t += delta
	if save_t > 10.0:
		save_game()

## Runs only in the headless build check, to surface script errors.
func selftest() -> void:
	money = 9999.0
	for t in ["shop", "skills", "stats"]:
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
	learn("pedal1")
	_process(0.1)
	sell()
	items = []
	nodes = {}
	cables = [[-2, -1]]
	print("SELFTEST DONE")

const KEYS = ["money", "level", "streak", "store", "items", "cables", "skills", "next_id"]

func save_game() -> void:
	save_t = 0.0
	if DisplayServer.get_name() == "headless":
		return
	var f = ConfigFile.new()
	for k in KEYS:
		f.set_value("game", k, get(k))
	f.save("user://save2.cfg")

func load_game() -> void:
	var f = ConfigFile.new()
	if DisplayServer.get_name() != "headless" and f.load("user://save2.cfg") == OK:
		for k in KEYS:
			set(k, f.get_value("game", k, get(k)))

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		pedal_id = -1
		save_game()
