extends Node2D
## One finger owns the stick until release, cancellation or focus loss.
const BuildInfo = preload("res://scripts/systems/BuildInfo.gd")
const SPEED := 270.0
const RADIUS := 90.0
const START := 19.0
const STOP := 13.0
const TURN_MARGIN := 0.065
const SECTOR := TAU / 8
const HEADINGS := ["E", "SE", "S", "SW", "W", "NW", "N", "NE"]
const INK := Color("232323")
const WHITE := Color("fafafa")
const MOUSE := -2

var owner_id := -1
var anchor := Vector2.ZERO
var offset := Vector2.ZERO
var heading := -1
var direction := Vector2.ZERO
var location := Vector2.ZERO
var camera := Vector2.ZERO
var stride := 0.0
var moved := false

func stop():
	owner_id = -1
	offset = Vector2.ZERO
	heading = -1
	direction = Vector2.ZERO

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		stop()

func _ready():
	get_viewport().size_changed.connect(stop)

func _input(event):
	if event is InputEventScreenTouch:
		touch(event.index, event.position, event.pressed and not event.canceled)
	elif event is InputEventScreenDrag and event.index == owner_id:
		steer(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		touch(MOUSE, event.position, event.pressed)
	elif event is InputEventMouseMotion and owner_id == MOUSE:
		steer(event.position)

func touch(id: int, point: Vector2, pressed: bool):
	if pressed and owner_id == -1:
		owner_id = id
		anchor = point
	elif not pressed and id == owner_id:
		stop()

func steer(point: Vector2):
	offset = (point-anchor).limit_length(RADIUS)
	if offset.length() < (STOP if heading >= 0 else START):
		heading = -1
		direction = Vector2.ZERO
		return
	# A little hysteresis keeps thumb jitter from toggling adjacent headings.
	if heading >= 0 and absf(direction.angle_to(offset)) <= SECTOR/2 + TURN_MARGIN:
		return
	heading = posmod(roundi(offset.angle()/SECTOR),8)
	direction = Vector2.from_angle(heading*SECTOR)
	moved = true

func _physics_process(delta):
	location += direction*SPEED*delta
	if heading >= 0:
		stride += delta*13.0
	else:
		stride = 0
	# The camera follows only once the blob leaves the central clearing.
	var margin := get_viewport_rect().size * Vector2(0.22,0.18)
	camera = location - (location-camera).clamp(-margin,margin)
	queue_redraw()

func caption(at: Vector2, value: String, size: int, tint: Color):
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	draw_string(font,at-Vector2(width*0.5,0),value,HORIZONTAL_ALIGNMENT_LEFT,-1,size,tint)

func pill(at: Vector2, width: float, height: float, tint: Color):
	var half := Vector2((width-height)/2,0)
	draw_line(at-half,at+half,tint,height)
	for side in [-1,1]:
		draw_circle(at+half*side,height/2,tint,true,-1,true)

func _draw():
	var size := get_viewport_rect().size
	var center := size/2
	draw_rect(Rect2(Vector2.ZERO,size),Color("dcdcdc"))
	# Repeating field marks make distance and sliding after release easy to judge.
	var origin := center-camera
	for i in range(floori(-origin.x/96),ceili((size.x-origin.x)/96)+1):
		for j in range(floori(-origin.y/96),ceili((size.y-origin.y)/96)+1):
			var at := origin+Vector2(i,j)*96
			draw_circle(at,3,Color("b4b4b4"),true,-1,true)
			var id := hash(Vector2i(i,j))
			if id%4 == 0:
				var base := at+Vector2(20+id%46,24+id%39)
				for blade in [-1,0,1]:
					draw_line(base+Vector2(blade*3,0),base+Vector2(blade*7,-10+abs(blade)*4),Color("bababa"),3,true)
	for i in 8:
		var axis := Vector2.from_angle(i*SECTOR)
		draw_line(origin+axis*95,origin+axis*122,Color("bcbcbc"),3,true)
		draw_circle(origin+axis*192,11,Color("aaaaaa"),false,2,true)
	draw_arc(origin,76,0,TAU,80,Color("c5c5c5"),3,true)
	var p := origin+location
	var hop := absf(sin(stride))
	pill(p+Vector2(0,31),76,18,Color("aaaaaa"))
	p -= Vector2(0,hop*6)
	pill(p,87-hop*6,72+hop*5,INK)
	for side in [-1,1]:
		pill(p+Vector2(side*14,-4)+direction*10,10,10,WHITE)
	if heading>=0:
		var tip := p+direction*62
		var tail := tip-direction*11
		draw_colored_polygon(PackedVector2Array([tip,tail+direction.orthogonal()*8,tail-direction.orthogonal()*8]),INK)
	var state: String = "Stopped" if heading<0 else HEADINGS[heading]+"    /    %d px/s"%SPEED
	pill(Vector2(center.x,54),240,54,INK)
	caption(Vector2(center.x,62),state,23,WHITE)
	if not moved:
		caption(Vector2(center.x,size.y-104),"Touch anywhere and drag to move. Lift to stop.",25,INK)
	caption(Vector2(center.x,size.y-47),"PROJECT LILITH    /    "+BuildInfo.BUILD_ID,16,Color("555555"))
	if owner_id!=-1:
		draw_circle(anchor,RADIUS,Color(0,0,0,0.22),true,-1,true)
		draw_arc(anchor,RADIUS,0,TAU,64,WHITE,3,true)
		for i in 8:
			draw_circle(anchor+Vector2.from_angle(i*SECTOR)*74,8 if heading==i else 4,INK if heading==i else WHITE)
		draw_circle(anchor+offset,32,INK,true,-1,true)
		draw_circle(anchor+offset,28,WHITE,true,-1,true)
