extends RefCounted
## Stateless tile sampling lets adjacent chunks agree without keeping them loaded.

enum Mode { EXPEDITION, ADVENTURE, ENDLESS }
const PALETTE := {
	"meadow": Color("86bd63"),
	"grove": Color("529965"),
	"heath": Color("c6af61"),
	"highland": Color("819c89"),
	"water": Color("43b9bd"),
}
const START_WOOD := [Vector2i(-2,-1),Vector2i(-1,1),Vector2i(1,-1),Vector2i(2,1),Vector2i(3,-2)]
const EAST_STONE := [Vector2i(9,-1),Vector2i(10,1),Vector2i(11,-2),Vector2i(12,2)]
const RELICS := [Vector2i(-9,6),Vector2i(19,-6),Vector2i(17,7)]

var mode := Mode.EXPEDITION
var run_seed := 0
var phase := 0.0
var climate := FastNoiseLite.new()

func configure(seed_value: int, mode_value: int):
	run_seed = seed_value
	mode = mode_value
	phase = (hash(seed_value) % 65536) * TAU / 65536.0
	climate.seed = seed_value
	climate.frequency = 0.067
	climate.fractal_octaves = 2

func terrain(c: Vector2i) -> String:
	# Bounded slope keeps adjacent two-tile river segments connected.
	var bend := maxf(0.0,absf(c.y)-1.0) * signi(c.y)
	var river := 5 + roundi(1.95*sin(bend*0.29)*cos(phase+bend*0.13))
	if c.x == river or c.x == river+1:
		return "water"
	if mode != Mode.ENDLESS:
		var bounds := Vector2(20,12.5) if mode == Mode.EXPEDITION else Vector2(55.5,48.5)
		var center := 5.5 if mode == Mode.EXPEDITION else 5.0
		var u := absf(c.x-center)/bounds.x
		var v := absf(c.y)/bounds.y
		if u>=1 or v>=1:
			return "water"
		# Fade the coastal variation near the trail to keep it clear end to end.
		var slope := 0.13*sin(c.x*0.61+phase)+0.11*cos(c.y*0.52-phase)
		if c.y!=0 and pow(u,4)+pow(v,4)+slope*minf(v*4,1)>1:
			return "water"
	var humidity := climate.get_noise_2d(c.x,c.y)
	# Distant lakes leave the starting valley and main compass routes open.
	if (absi(c.x)>23 or absi(c.y)>13) and absi(c.y)>1 and absi(c.x)>1 and humidity>0.49:
		return "water"
	if humidity > 0.23:
		return "grove"
	if humidity < -0.44:
		return "highland"
	if humidity < -0.15:
		return "heath"
	return "meadow"

func color_at(c: Vector2i) -> Color:
	var base: Color = PALETTE[terrain(c)]
	return base.lightened((hash(c) % 64)*0.0009)

func deposit(c: Vector2i) -> String:
	if c.y==0 or (c.x==0 and c.y>=-7 and c.y<0):
		return ""
	if c in RELICS or (c.x in [12,13] and c.y in [-1,-2]):
		return ""
	if absi(c.x)<=1 and absi(c.y+7)<=1:
		return ""
	if c in START_WOOD:
		return "wood"
	if c in EAST_STONE:
		return "stone"
	var biome := terrain(c)
	if biome=="water" or (absi(c.x-4)<=1 and absi(c.y)<=1) or (c.x==0 and c.y==1):
		return ""
	var roll := hash(Vector3i(c.x,c.y,run_seed)) % 100
	var density := 36 if biome=="grove" else 21
	if roll>=density:
		return ""
	if biome=="highland" or roll<5:
		return "stone"
	return "wood"
