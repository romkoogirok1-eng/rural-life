extends Reference
# Спільні функції для створення моделей

static func mat(color, noise = 0.0, scale = 0.25):
	var m = SpatialMaterial.new()
	m.roughness = 0.9
	if noise <= 0.0:
		m.albedo_color = color
		return m
	var img = Image.new()
	img.create(64, 64, false, Image.FORMAT_RGB8)
	img.lock()
	for x in 64:
		for y in 64:
			img.set_pixel(x, y, color.darkened(randf() * noise))
	img.unlock()
	img.generate_mipmaps()
	var t = ImageTexture.new()
	t.create_from_image(img)
	m.albedo_texture = t
	m.uv1_triplanar = true
	m.flags_world_triplanar = true
	m.uv1_scale = Vector3.ONE * scale
	return m

static func mesh(parent, m, material, pos, rot = Vector3.ZERO):
	var mi = MeshInstance.new()
	mi.mesh = m
	mi.material_override = material
	mi.translation = pos
	mi.rotation_degrees = rot
	parent.add_child(mi)
	return mi

static func box(parent, size, pos, material, rot = Vector3.ZERO):
	var m = CubeMesh.new()
	m.size = size
	return mesh(parent, m, material, pos, rot)

static func cyl(parent, r, h, pos, material, rot = Vector3.ZERO, top = -1.0, seg = 12):
	var m = CylinderMesh.new()
	m.bottom_radius = r
	m.top_radius = r if top < 0 else top
	m.height = h
	m.radial_segments = seg
	m.rings = 1
	return mesh(parent, m, material, pos, rot)

static func collider(body, size, pos):
	var c = CollisionShape.new()
	var s = BoxShape.new()
	s.extents = size / 2
	c.shape = s
	c.translation = pos
	body.add_child(c)
	return c

static func solid(parent, size, pos):
	var b = StaticBody.new()
	b.translation = pos
	parent.add_child(b)
	collider(b, size, Vector3.ZERO)
	return b
