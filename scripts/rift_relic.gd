extends Sprite2D
## A small transparent 3D viewport keeps the crystal in the 2D world camera.
const SITE := Vector2(2390, 1240)
const RADIUS := 150.0
var gem := Node3D.new()
var view := SubViewport.new()

func _ready() -> void:
	position = SITE + Vector2(0, -44)
	view.size = Vector2i(96, 96)
	view.transparent_bg = true
	view.own_world_3d = true
	add_child(view)
	view.add_child(gem)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("65dafb")
	material.metallic = 0.35
	material.roughness = 0.26
	for top in [true, false]:
		var cone := CylinderMesh.new()
		cone.radial_segments = 6
		cone.rings = 0
		cone.height = 0.95 if top else 0.65
		cone.top_radius = 0.0 if top else 0.54
		cone.bottom_radius = 0.54 if top else 0.0
		var face := MeshInstance3D.new()
		face.mesh = cone
		face.material_override = material
		face.position.y = cone.height * (0.5 if top else -0.5)
		gem.add_child(face)
	var camera := Camera3D.new()
	view.add_child(camera)
	camera.position = Vector3(0, 0.85, 3.1)
	camera.look_at(Vector3.ZERO)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 2.35
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-35, -35, 0)
	view.add_child(light)
	texture = view.get_texture()
	view.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE

func _process(delta: float) -> void:
	if visible:
		gem.rotate_y(delta * 1.25)
