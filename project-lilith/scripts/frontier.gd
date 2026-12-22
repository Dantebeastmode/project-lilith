extends RefCounted
## Shared tile coordinates keep shores, cave walls and collision in sync.
const MOUTH := Vector3(0,0,-14)
const EXIT := Vector3(0,0,-94)
const HEART := Vector3(-12,0,-106)
const SHRINES := [HEART,Vector3(-18,0,12),Vector3(38,0,-12),Vector3(34,0,14)]
var relics := {}
var rng := RandomNumberGenerator.new()

func generate(world, run_seed: int, cave: bool):
	rng.seed = run_seed
	if cave:
		cavern(world)
		shrine(world,HEART)
	else:
		ridge(world)
		for point in SHRINES.slice(1):
			shrine(world,point)

func ridge(world):
	var a = world.art

	# Rocky ridge above the northern trail, with a timber-framed opening.
	for i in range(-4,5):
		var h := 4.2+cos(i*1.7)
		a.gem(Vector3(i*1.72,0,-19),Vector3(5,h*2,8),Color("637184"))
		a.gem(Vector3(i*1.72,h*0.65,-19),Vector3(3.8,h,5.6),Color("518369"))
	a.gem(MOUTH+Vector3(0,0,-0.95),Vector3(3.75,5.4,1.6),Color("16132a"))
	door(a,MOUTH)
	a.finish(world)

func door(a, portal: Vector3):
	for s in [-1,1]:
		a.box(portal+Vector3(s*1.46,1.14,-0.4),Vector3(0.4,2.55,0.42),Color("80472c"))
		a.gem(portal+Vector3(s*1.46,1.48,-0.1),Vector3(0.33,0.54,0.33),Color("ffcc50"))
	if portal == MOUTH:
		a.box(portal+Vector3(0,2.44,-0.4),Vector3(3.75,0.42,0.49),Color("b57947"))

func cavern(world):
	var a = world.art
	door(a,EXIT)

	a.box(Vector3(0,-0.64,-102),Vector3(72,0.5,54),Color("111328"))
	var floor_cells := {}
	var alcove := Vector2i(rng.randi_range(-4,4),-5)
	var spur := Vector2i(rng.randi_range(-4,4),2)
	for x in range(-9,8):
		for z in range(-7,4):
			var c := Vector2i(x,z)
			if c.distance_to(alcove)>2.2 and c.distance_to(spur)>2.1 and c.length()>3.6 and c.distance_to(Vector2i(-6,-3))>3.15 and c.distance_to(Vector2i(5,-4))>2.9 and not (abs(x)<=5 and z in [-2,-1]):
				continue
			floor_cells[c+Vector2i(0,-50)] = true
	for c: Vector2i in floor_cells:
		world.land[c] = true
		var p := Vector3(c.x*2,0,c.y*2)
		a.box(p-Vector3.UP*0.2,Vector3(2,0.4,2),Color("454264").lightened(rng.randf_range(0,0.09)))
		for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			if floor_cells.has(c+d):
				continue
			var at := p+Vector3(d.x,0,d.y)*1.42
			var height := rng.randf_range(1.5,3.7) if d.y<0 else 0.85
			a.pole(at,2.22,height*2,Color("343254"),0.71)
			if rng.randf()<0.48:
				for i in 3:
					a.pole(at+Vector3(i*0.31-0.3,height,0),0.46,1.7-i*0.32,Color("4ed1ee"),0.05,Vector3(0,0,0.35-i*0.35))
	a.finish(world)
	for at in [Vector3(2,0,-100),Vector3(-4,0,-100),Vector3(-10,0,-108),Vector3(10,0,-108),Vector3(12,0,-106),Vector3(8,0,-110)]:
		world.rock(at)
	light(world,Vector3(0,3,-99),Color("6bdfff"))
	light(world,Vector3(10,3,-106),Color("ac75ff"))

func light(world, p: Vector3, tint: Color):
	var glow := OmniLight3D.new()
	world.add_child(glow)
	glow.position = p
	glow.light_color = tint
	glow.light_energy = 5
	glow.omni_range = 8

func shrine(world, p: Vector3):
	var a = world.art
	a.pole(Vector3.UP*0.2,1.6,0.4,Color("585875"))
	a.pole(Vector3.UP*0.45,1.1,0.18,Color("ffd863"))
	a.finish(world,p)
	a.gem(Vector3.ZERO,Vector3(0.72,1.31,0.72),Color("ffb23c"))
	var shard = a.finish(world,p+Vector3.UP*1.5)
	shard.create_tween().set_loops().tween_property(shard,"rotation:y",TAU,3).from(0.0)
	relics[p] = shard
	light(world,p+Vector3.UP*2,Color("ffb854"))
