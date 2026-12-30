extends KinematicBody
const B = preload("res://scripts/Build.gd")
var speed = 0.0
var fall = 0.0
var wheels = []
var front = []

func _ready():
	B.collider(self, Vector3(2.2, 2.0, 3.4), Vector3(0, 1.0, 0))
	var green = B.mat(Color(0.12, 0.38, 0.14))
	green.metallic = 0.4
	green.roughness = 0.45
	var black = B.mat(Color(0.05, 0.05, 0.05))
	var rim = B.mat(Color(0.90, 0.72, 0.10))
	var glass = B.mat(Color(0.55, 0.75, 0.85, 0.35))
	glass.flags_transparent = true
	# перед трактора дивиться в -Z
	B.box(self, Vector3(1.0, 0.7, 1.7), Vector3(0, 1.25, -0.85), green)
	B.box(self, Vector3(0.9, 0.55, 0.08), Vector3(0, 1.25, -1.73), black)
	B.box(self, Vector3(0.7, 0.45, 2.6), Vector3(0, 0.8, -0.2), black)
	B.box(self, Vector3(1.5, 0.25, 1.4), Vector3(0, 1.1, 0.65), green)
	for x in [-0.7, 0.7]:
		for z in [0.0, 1.3]:
			B.box(self, Vector3(0.08, 1.45, 0.08), Vector3(x, 1.95, z), black)
		B.box(self, Vector3(0.03, 1.2, 1.2), Vector3(x, 2.0, 0.65), glass)
		B.box(self, Vector3(0.55, 0.1, 1.3), Vector3(x * 1.5, 1.68, 0.8), green)
		B.cyl(self, 0.11, 0.08, Vector3(x * 0.45, 1.4, -1.76), rim, Vector3(90, 0, 0))
	B.box(self, Vector3(1.4, 1.2, 0.03), Vector3(0, 2.0, 0), glass)
	B.box(self, Vector3(1.65, 0.14, 1.6), Vector3(0, 2.72, 0.65), green)
	B.box(self, Vector3(0.5, 0.6, 0.4), Vector3(0, 1.5, 0.95), black)
	B.cyl(self, 0.07, 1.3, Vector3(0.35, 2.1, -0.5), black)
	for w in [[-1.05, 0.8, 0.8], [1.05, 0.8, 0.8], [-0.85, 0.48, -1.15], [0.85, 0.48, -1.15]]:
		var steer = Spatial.new()
		steer.translation = Vector3(w[0], w[1], w[2])
		add_child(steer)
		var spin = Spatial.new()
		steer.add_child(spin)
		var r = w[1]
		B.cyl(spin, r, r * 0.6, Vector3.ZERO, black, Vector3(0, 0, 90), -1.0, 18)
		B.cyl(spin, r * 0.55, r * 0.62, Vector3.ZERO, rim, Vector3(0, 0, 90))
		for i in 8: # протектор
			var t = Spatial.new()
			t.rotation_degrees.x = i * 45
			spin.add_child(t)
			B.box(t, Vector3(r * 0.64, 0.07, 0.14), Vector3(0, r, 0), black)
		wheels.append(spin)
		if w[2] < 0:
			front.append(steer)

func drive(gas, brake, turn, delta):
	if gas:
		speed = move_toward(speed, 9.0, 4.0 * delta)
	elif brake:
		speed = move_toward(speed, -3.5, (12.0 if speed > 0 else 3.0) * delta)
	else:
		speed = move_toward(speed, 0.0, 3.0 * delta)
	rotate_y(-turn * clamp(speed / 4.0, -1.0, 1.0) * 1.3 * delta)
	fall -= 20.0 * delta
	var v = -global_transform.basis.z * speed
	v.y = fall
	var res = move_and_slide(v, Vector3.UP, true)
	fall = res.y
	if is_on_wall():
		speed = -res.dot(global_transform.basis.z)
	for w in wheels:
		w.rotate_x(-speed * delta / w.get_parent().translation.y)
	for f in front:
		f.rotation.y = -turn * 0.45
