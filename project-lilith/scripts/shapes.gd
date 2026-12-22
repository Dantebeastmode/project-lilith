extends RefCounted
## Batch flat-shaded primitives into one mesh per moving object or scenery group.

var surface := SurfaceTool.new()
var material := StandardMaterial3D.new()
var cube := BoxMesh.new()
var sphere := SphereMesh.new()
var cylinders := {}

func _init():
	material.vertex_color_use_as_albedo = true
	material.roughness = 1
	sphere.radial_segments = 8
	sphere.rings = 3
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)

func finish(parent: Node3D, at := Vector3.ZERO) -> MeshInstance3D:
	var obj := MeshInstance3D.new()
	obj.mesh = surface.commit()
	obj.material_override = material
	parent.add_child(obj)
	obj.position = at
	surface.clear()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	return obj

func add(shape: Mesh, pos: Vector3, size: Vector3, color: Color, rot: Vector3):
	var basis := Basis.from_euler(rot).scaled_local(size)
	var points := shape.get_faces()
	for i in range(0, points.size(), 3):
		var a := basis * points[i]
		var b := basis * points[i+1]
		var c := basis * points[i+2]
		surface.set_normal((c-a).cross(b-a).normalized())
		surface.set_color(color.lerp(color.srgb_to_linear(),0.57))
		surface.add_vertex(pos + a)
		surface.add_vertex(pos + b)
		surface.add_vertex(pos + c)

func box(pos: Vector3, size: Vector3, color: Color, rot := Vector3.ZERO):
	add(cube, pos, size, color, rot)

func gem(pos: Vector3, size: Vector3, color: Color, rot := Vector3.ZERO):
	add(sphere, pos, size, color, rot)

func pole(pos: Vector3, width: float, height: float, color: Color, taper := 1.0, rot := Vector3.ZERO):
	if not cylinders.has(taper):
		var mesh := CylinderMesh.new()
		mesh.radial_segments = 8
		mesh.rings = 0
		mesh.height = 1.0
		mesh.top_radius = 0.5*taper
		cylinders[taper] = mesh
	add(cylinders[taper], pos, Vector3(width,height,width), color, rot)
