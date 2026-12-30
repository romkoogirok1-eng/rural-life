extends Control
signal pressed_button(id)
var stick = Vector2.ZERO
var stick_id = -1
var held = {}
var driving = false

func _ready():
	anchor_right = 1
	anchor_bottom = 1
	mouse_filter = MOUSE_FILTER_IGNORE

func buttons():
	var s = get_viewport_rect().size
	var b = {"use": [Vector2(s.x - 100, s.y - 280), 55, "IN/OUT"]}
	if driving:
		b["gas"] = [Vector2(s.x - 100, s.y - 110), 75, "GAS"]
		b["brake"] = [Vector2(s.x - 265, s.y - 90), 65, "BRAKE"]
	else:
		b["act"] = [Vector2(s.x - 110, s.y - 120), 70, "ACT"]
	return b

func center():
	return Vector2(150, get_viewport_rect().size.y - 140)

func _input(e):
	if e is InputEventScreenTouch:
		if not e.pressed:
			held.erase(e.index)
			if e.index == stick_id:
				stick_id = -1
				stick = Vector2.ZERO
			return
		var b = buttons()
		for id in b:
			if e.position.distance_to(b[id][0]) <= b[id][1]:
				held[e.index] = id
				emit_signal("pressed_button", id)
				return
		if e.position.distance_to(center()) < 160:
			stick_id = e.index
			stick = ((e.position - center()) / 90).clamped(1)
	elif e is InputEventScreenDrag and e.index == stick_id:
		stick = ((e.position - center()) / 90).clamped(1)

func is_held(id):
	return id in held.values()

func _process(_d):
	update()

func _draw():
	draw_circle(center(), 100, Color(0, 0, 0, 0.3))
	draw_circle(center() + stick * 75, 45, Color(1, 1, 1, 0.55))
	var f = get_font("font")
	var b = buttons()
	for id in b:
		draw_circle(b[id][0], b[id][1], Color(0, 0, 0, 0.6 if is_held(id) else 0.35))
		draw_string(f, b[id][0] - f.get_string_size(b[id][2]) / 2 + Vector2(0, 10), b[id][2])
