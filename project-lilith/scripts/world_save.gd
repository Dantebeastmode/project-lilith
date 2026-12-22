extends RefCounted
## Independent world snapshots. Test instances never touch user://.
const SLOTS := {1: "user://adventure.json", 2: "user://endless.json"}
const MAX_BYTES := 4 * 1024 * 1024
const COUNTERS := ["wood", "stone", "need_wood", "need_stone", "health", "max_health"]

var testing := false
var _memory := {}

func load_slot(mode: int) -> Dictionary:
	if not SLOTS.has(mode):
		return {}
	if testing:
		return _memory.get(mode, {}).duplicate(true)
	var path: String = SLOTS[mode]
	var data := _read(path)
	return _read(path + ".bak") if data.is_empty() else data

func save_slot(mode: int, data: Dictionary) -> bool:
	if not SLOTS.has(mode):
		return false
	var snapshot := _validate(data)
	if snapshot.is_empty():
		return false
	if testing:
		_memory[mode] = snapshot
		return true
	var path: String = SLOTS[mode]
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(snapshot, "", true, true))
	file.flush()
	var ok := file.get_error() == OK
	file.close()
	if not ok or _read(temp).is_empty():
		return false
	# A damaged primary must never replace the last good backup.
	if not _read(path).is_empty():
		if DirAccess.rename_absolute(path, path + ".bak") != OK:
			return false
	return DirAccess.rename_absolute(temp, path) == OK

func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() > MAX_BYTES:
		return {}
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK or not parser.data is Dictionary:
		return {}
	return _validate(parser.data)

func _integer(value: Variant, low: int, high: int) -> bool:
	return (value is int or value is float) and value >= low and value <= high and value == floorf(value)

func _validate(raw: Dictionary) -> Dictionary:
	# JSON numbers load as floats. Only restore integral IDs and counters.
	if not _integer(raw.get("seed"), 1, 999999999):
		return {}
	if not _integer(raw.get("stage"), 0, 4) or not _integer(raw.get("perk"), 0, 3):
		return {}
	var result := {"seed": int(raw.seed), "stage": int(raw.stage), "perk": int(raw.perk)}
	for key in ["cave", "exploring"]:
		if not raw.get(key) is bool:
			return {}
		result[key] = raw[key]
	for key in COUNTERS:
		if not _integer(raw.get(key), 0, 2147483647):
			return {}
		result[key] = int(raw[key])
	if result.max_health == 0 or result.max_health > 15 or result.health > result.max_health:
		return {}
	if not raw.get("pos") is Array or raw.pos.size() != 2:
		return {}
	for coord in raw.pos:
		if not (coord is float or coord is int) or not is_finite(coord) or absf(coord) > 100000:
			return {}
	result.pos = raw.pos.duplicate()
	for key in ["removed", "relics", "defeated"]:
		if not raw.get(key) is Array:
			return {}
		result[key] = []
		for item in raw[key]:
			if key == "removed":
				if not item is String or item.is_empty() or item.length() > 128:
					return {}
				result[key].append(item)
			elif _integer(item, 0, 2147483647):
				result[key].append(int(item))
			else:
				return {}
	return result
