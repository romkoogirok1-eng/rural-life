extends Spatial
var world = preload("res://scripts/World.gd").new()
var player = preload("res://scripts/Player.gd").new()
var tractor = preload("res://scripts/Tractor.gd").new()
var hud = preload("res://scripts/Hud.gd").new()
var cam = Camera.new()
var driving = false
var carried = null
const OFFSET = Vector3(8, 11, 13) # кут камери

func _ready():
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.62, 0.77, 0.90)
	env.ambient_light_color = Color(0.70, 0.76, 0.85)
	env.ambient_light_energy = 0.55
	var we = WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun = DirectionalLight.new()
	sun.rotation_degrees = Vector3(-50, -35, 0)
	sun.light_color = Color(1.0, 0.94, 0.82)
	sun.shadow_enabled = true # вимкніть (false), якщо гальмує
	sun.directional_shadow_mode = DirectionalLight.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 45
	add_child(sun)
	add_child(world)
	player.translation = Vector3(0, 0.1, 2)
	add_child(player)
	tractor.translation = Vector3(-5, 0.1, 3)
	add_child(tractor)
	cam.fov = 45
	add_child(cam)
	cam.translation = player.translation + OFFSET
	cam.look_at(player.translation, Vector3.UP)
	cam.current = true
	var layer = CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.connect("pressed_button", self, "on_button")

func on_button(id):
	if id == "use":
		toggle_vehicle()
	elif id == "act" and not driving:
		toggle_bale()

func toggle_vehicle():
	if not driving:
		if carried or player.translation.distance_to(tractor.translation) > 3.5:
			return
		driving = true
		player.visible = false
		player.shape.disabled = true
	else:
		if abs(tractor.speed) > 1.0:
			return
		var from = tractor.translation + Vector3.UP
		for side in [-1, 1]:
			var to = from + tractor.global_transform.basis.x * side * 2.0
			if get_world().direct_space_state.intersect_ray(from, to + (to - from) * 0.25, [tractor, player]).empty():
				player.translation = Vector3(to.x, tractor.translation.y + 0.1, to.z)
				player.shape.disabled = false
				player.visible = true
				driving = false
				tractor.speed = 0.0
				break
	hud.driving = driving
	hud.held.clear()

func toggle_bale():
	var fwd = -player.model.global_transform.basis.z
	if carried:
		var p = player.translation + fwd * 1.4
		carried.translation = Vector3(p.x, 0.6, p.z)
		carried.get_child(0).disabled = false
		carried = null
		return
	for b in world.bales:
		if b.translation.distance_to(player.translation) < 2.2:
			carried = b
			b.get_child(0).disabled = true
			return

func _unhandled_key_input(e):
	if e.pressed and not e.echo:
		if e.scancode == KEY_E:
			on_button("use")
		elif e.scancode == KEY_F:
			on_button("act")

func key(a, b):
	return Input.is_key_pressed(a) or Input.is_key_pressed(b)

func _physics_process(delta):
	var k = Vector2(int(key(KEY_D, KEY_RIGHT)) - int(key(KEY_A, KEY_LEFT)), int(key(KEY_S, KEY_DOWN)) - int(key(KEY_W, KEY_UP)))
	var v = (k + hud.stick).clamped(1)
	if driving:
		tractor.drive(key(KEY_W, KEY_UP) or hud.is_held("gas"), key(KEY_S, KEY_DOWN) or hud.is_held("brake"), v.x, delta)
		player.translation = tractor.translation
	else:
		var right = cam.global_transform.basis.x
		var back = Vector3(right.x, 0, right.z).normalized().cross(Vector3.UP)
		player.move(right * v.x + back * v.y, delta)
		tractor.drive(false, false, 0.0, delta)
		if carried:
			carried.translation = player.translation - player.model.global_transform.basis.z * 0.9 + Vector3(0, 1.2, 0)
	var target = tractor.translation if driving else player.translation
	cam.translation = cam.translation.linear_interpolate(target + OFFSET * (1.35 if driving else 1.0), min(1.0, 6.0 * delta))
