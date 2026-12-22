extends MeshInstance3D
## All weather runs independently of the world seed and movement grid.
const PERIOD := 4.6
const DURATION := 2.8
const STEPS := 18

var gust := ImmediateMesh.new()
var clock := 0.0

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
	if position.x == 0:
		add_cloud_shade()

func add_cloud_shade():
	# One soft moving pattern over both banks, below the player and props.
	var shade := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(110, 80)
	shade.mesh = plane
	shade.position = Vector3(11, 0.016, 0)
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = Shader.new()
	material.shader.code = """
		shader_type spatial;
		render_mode unshaded, depth_draw_never;
		varying vec2 ground;
		void vertex(){
			ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
		}
		void fragment(){
			vec2 p = ground - TIME * vec2(0.83, 0.19);
			float cover = sin(p.x * 0.38 + 0.8 * cos(p.y * 0.55))
				+ cos(p.y * 0.51) + 0.48 * sin(p.x * 0.81 + p.y * 0.62)
				+ 0.15 * sin(p.y * 1.45 - p.x * 1.12);
			ALBEDO = vec3(0.09, 0.20, 0.34);
			ALPHA = 0.15 * smoothstep(0.38, 1.48, cover);
		}
	"""
	shade.material_override = material
	add_child(shade)

func _process(delta: float):
	clock += delta
	gust.clear_surfaces()
	var outer := -21.0 if position.x == 0 else 21.0
	for bank in [0.0, outer]:
		for lane in range(-1, 2):
			var phase := clock + lane * 1.61 + absf(bank) * 0.11
			var t := fposmod(phase, PERIOD) / DURATION
			if t >= 1.0:
				continue
			var z := lane * 17.0 + sin(floorf(phase / PERIOD) * 2.4 + 0.8) * 5.0
			var sweep := Vector3(bank + lerpf(-10.5, 11.0, t), 1.65, z)
			var alpha := 0.60 * sin(PI * t)
			ribbon(sweep, alpha, 2.6)
			ribbon(sweep + Vector3(-0.45, -0.12, 0.25), alpha * 0.7, 1.5)
	drift_leaves(outer * 0.5)

func drift_leaves(center: float):
	gust.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 32:
		var t := fposmod(clock * (0.058 + 0.004 * (i % 4)) + i * 0.618, 1.0)
		var phase := clock * 3.4 + i * 4.1
		var p := Vector3(center + lerpf(-22, 22, t), 1.25 + 0.42 * sin(phase), (i * 19 % 53) - 26)
		p.z += 0.63 * sin(phase * 0.48)
		var tip := Vector3(0.12, 0.06 * cos(phase), 0.07 * sin(phase))
		var width := Vector3(0, 0.06 * sin(phase), 0.07 * cos(phase))
		var tint := Color("ffe28a") if i % 2 else Color("dafa74")
		tint.a = 0.85 * smoothstep(0, 0.14, minf(t, 1.0 - t))
		gust.surface_set_color(tint)
		for offset in [-tip, width, tip, tip, -width, -tip]:
			gust.surface_add_vertex(p + offset)
	gust.surface_end()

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
