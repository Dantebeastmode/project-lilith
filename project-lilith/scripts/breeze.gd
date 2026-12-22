extends MeshInstance3D
## One reusable, unlit mesh per island. The breeze is independent of world generation.
const PERIOD := 4.6
const DURATION := 2.8
const STEPS := 18

var gust := ImmediateMesh.new()
var clock := 0.0
var pass_index := 0

func _ready():
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	material_override = mat
	mesh = gust
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	clock = 0.6 if position.x == 0 else PERIOD * 0.6

func _process(delta: float):
	clock += delta
	if clock >= PERIOD:
		clock -= PERIOD
		pass_index += 1
	gust.clear_surfaces()
	if clock >= DURATION:
		return
	var t := clock / DURATION
	var sweep := Vector3(lerpf(-8.5, 9.0, t), 1.65, sin(pass_index * 2.4 + 0.8) * 4.0)
	var alpha := 0.68 * sin(PI * t)
	ribbon(sweep, alpha, 2.6)
	ribbon(sweep + Vector3(-0.45, -0.12, 0.25), alpha * 0.7, 1.5)

func ribbon(head: Vector3, opacity: float, length: float):
	gust.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in STEPS + 1:
		var u := float(i) / STEPS
		var p := head - Vector3.RIGHT * length * u
		p.y += 0.23 * sin(p.x * 1.6 + clock) + 0.18 * cos(p.x * 0.8)
		var half_width := Vector3.UP * 0.034 * sin(PI * u)
		gust.surface_set_color(Color(1, 1, 0.95, opacity))
		gust.surface_add_vertex(p - half_width)
		gust.surface_add_vertex(p + half_width)
	gust.surface_end()
