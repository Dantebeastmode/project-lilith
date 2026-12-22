extends RefCounted
const Shapes = preload("res://scripts/shapes.gd")
const COAT := Color("da3931")
const DARK := Color("312237")
const LEATHER := Color("994e2c")
var art := Shapes.new()
var body: Node3D
var axe: Node3D
var feet := []
var pack: Node3D
var stride := 0.0

func make_player(parent: Node3D) -> Node3D:
	var root := Node3D.new()
	parent.add_child(root)
	art.gem(Vector3(0,0.035,0),Vector3(1.02,0.035,0.72),Color("406734"))
	art.finish(root)
	art.pole(Vector3.UP*0.65,0.79,0.67,Color("253657"),0.74)
	art.pole(Vector3.UP*0.52,0.79,0.12,LEATHER)
	art.box(Vector3(0,0.52,0.39),Vector3(0.2,0.14,0.07),Color.GOLD)
	art.gem(Vector3(0,1.25,-0.07),Vector3(1.14,1.14,1.04),COAT)
	art.gem(Vector3(0,1.2,0.24),Vector3(0.95,0.88,0.62),Color("fa5842"))
	art.gem(Vector3(0,1.2,0.34),Vector3(0.85,0.73,0.56),DARK)
	art.pole(Vector3.UP*0.9,0.91,0.17,Color("ffb31b"))
	art.box(Vector3(0,0.76,-0.46),Vector3(0.79,0.63,0.4),LEATHER)
	for s in [-1,1]:
		art.gem(Vector3(0.16*s,1.24,0.6),Vector3(0.09,0.19,0.075),Color("ffeb9b"))
		art.gem(Vector3(0.41*s,0.7,0.1),Vector3.ONE*0.31,Color("f5ac67"))
	body = art.finish(root)
	for s in [-1,1]:
		art.box(Vector3.ZERO,Vector3(0.26,0.34,0.4),DARK)
		feet.append(art.finish(body,Vector3(s*0.18,0.21,0)))
	art.pole(Vector3.UP*0.29,0.09,1.05,LEATHER)
	art.box(Vector3(0,0.65,0.13),Vector3(0.16,0.28,0.48),Color("8da4b9"))
	art.box(Vector3(0,0.65,0.39),Vector3(0.18,0.38,0.13),Color("e9f3fc"))
	axe = art.finish(body,Vector3(0.54,0.68,0.16))
	axe.rotation.z = -0.36
	return root

func cargo(wood: int, stone: int):
	if pack:
		pack.queue_free()
		pack = null
	if wood+stone == 0:
		return
	for i in mini(wood,6):
		var p := Vector3(0,0.99+i*0.165,-0.63)
		art.pole(p,0.21,1.13,LEATHER,1,Vector3(0,0,PI/2))
		art.pole(p,0.15,1.15,Color("ffcb80"),1,Vector3(0,0,PI/2))
	for i in mini(stone,4):
		art.gem(Vector3(i%2*0.41-0.2,1.1+mini(wood,6)*0.165+floori(i/2.0)*0.28,-0.63),Vector3(0.49,0.39,0.39),Color("9eafc4"))
	pack = art.finish(body)

func animate(delta: float, direction: Vector3, swing: float, hurt: float):
	if direction.length_squared()>0:
		body.rotation.y = lerp_angle(body.rotation.y,atan2(direction.x,direction.z),minf(1,delta*18))
		stride += delta*15
	else:
		stride = 0
	body.position.y = abs(sin(stride))*0.1
	feet[0].position.z = sin(stride)*0.18
	feet[1].position.z = -feet[0].position.z
	axe.rotation.x = 0.42+sin(swing*PI)*1.7
	body.visible = hurt<0.01 or int(hurt*12)%2==0

func slime(parent: Node3D, at: Vector3) -> Node3D:
	art.gem(Vector3.UP*0.49,Vector3(1.21,1.15,1.16),Color("6b399b"))
	for s in [-1,1]:
		art.pole(Vector3(s*0.34,0.95,0),0.27,0.55,DARK,0.04,Vector3(0,0,-s*0.51))
		art.box(Vector3(s*0.18,0.57,0.53),Vector3(0.18,0.09,0.08),Color("ffed57"),Vector3(0,0,s*0.4))
	return art.finish(parent,at)
