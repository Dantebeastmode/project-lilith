extends SceneTree

var demo
var failed := false
const START := Vector2(255, 459)

func _initialize():
	run.call_deferred()

func check(ok: bool, reason: String):
	if not ok:
		push_error(reason)
		failed = true

func finger(index: int, down: bool, cancel := false):
	var event := InputEventScreenTouch.new()
	event.position = START
	event.index = index
	event.pressed = down
	event.canceled = cancel
	root.push_input(event, true)

func drag(v: Vector2, index := 3):
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = START+v
	root.push_input(event, true)

func run():
	demo = preload("res://scenes/pixel_touch.tscn").instantiate()
	root.add_child(demo)
	await physics_frame
	finger(3,true)
	drag(Vector2.RIGHT*10)
	check(demo.direction==Vector2.ZERO,"Dead zone")
	for i in 8:
		var expected := Vector2.from_angle(i*PI/4)
		drag(expected*120)
		var before: Vector2 = demo.location
		for step in 30:
			await physics_frame
		var motion: Vector2 = demo.location-before
		check(demo.heading==i and motion.distance_to(expected*135)<0.01,"Heading/speed %d"%i)
	finger(4,true)
	drag(Vector2.DOWN*110,4)
	finger(4,false)
	check(demo.heading==7,"Secondary finger interference")
	drag(Vector2.ZERO)
	check(demo.heading==-1,"Return to center")
	drag(Vector2.RIGHT*110)
	drag(Vector2.from_angle(deg_to_rad(24))*110)
	check(demo.heading==0,"Boundary jitter")
	finger(3,false)
	var stopped: Vector2 = demo.location
	await physics_frame
	check(demo.location==stopped and demo.owner_id==-1,"Release stops immediately")
	finger(3,true)
	drag(Vector2.UP*100)
	finger(3,false,true)
	check(demo.direction==Vector2.ZERO,"Cancel")
	finger(3,true)
	drag(Vector2.UP*100)
	demo.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(demo.direction==Vector2.ZERO and demo.owner_id==-1,"Focus loss")
	if not failed:
		print("PASS: eight directions, 135 px per half-second, turns, release, centering, cancellation, multitouch and focus")
	quit(1 if failed else 0)
