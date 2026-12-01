extends SceneTree
## Headless test of the language setup: locale/translations.csv is well formed (header, unique keys,
## pt_BR = key, the placeholders of every filled cell match its key, in order), every tr("...") in the
## game code is a key of the CSV, empty cells fall back to the Portuguese, and switching to a fake
## "en" translation reaches tr(), GameState.say(), item names and the packed notes / call log.
## Run: godot-4 --headless --path . --script res://tests/i18n_test.gd

const CSV := "res://locale/translations.csv"
const COLUMNS := ["keys", "pt_BR", "en", "es", "fr", "ru", "zh_CN", "ar", "ja"]
const SKIP_DIRS := ["res://tests", "res://tools", "res://scns", "res://.godot", "res://.claude", "res://addons", "res://build", "res://builds"]

var _failures := 0
var _frame := 0
var _keys := {}
var _toast := ""


func _check(ok: bool, what: String) -> void:
	if ok:
		print("  ok   ", what)
	else:
		_failures += 1
		printerr("  FAIL ", what)


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == 2:
		_run()
		if _failures > 0:
			printerr("I18N TEST FAILED (%d)" % _failures)
			quit(1)
		else:
			print("I18N TEST PASSED")
			quit(0)
	return false


func _run() -> void:
	_check_csv()
	_check_code_keys()
	_check_switch()


func _placeholders(text: String) -> Array[String]:
	var found: Array[String] = []
	var re := RegEx.create_from_string("%[-+ 0#]*[0-9]*(?:\\.[0-9]+)?[sdifxXc%]")
	for m in re.search_all(text):
		found.append(m.get_string())
	return found


func _check_csv() -> void:
	var file := FileAccess.open(CSV, FileAccess.READ)
	_check(file != null, "the CSV opens")
	if file == null:
		return
	var header := file.get_csv_line()
	_check(Array(header) == COLUMNS, "header is %s" % ",".join(COLUMNS))
	var settings := root.get_node("Settings")
	var codes: Array = settings.LOCALES.map(func(entry: Array) -> String: return entry[0])
	_check(codes == COLUMNS.slice(1), "Options offers exactly the CSV languages")
	var rows := 0
	var duplicates := 0
	var bad_pt := 0
	var bad_format := 0
	while not file.eof_reached():
		var line := file.get_csv_line()
		if line.size() == 1 and line[0] == "":
			continue
		rows += 1
		if line.size() != COLUMNS.size():
			_check(false, "row %d has %d columns" % [rows, line.size()])
			continue
		var key := line[0]
		if key.is_empty() or _keys.has(key):
			duplicates += 1
			if duplicates <= 5:
				printerr("    duplicate or empty key: ", key.c_escape())
		_keys[key] = true
		if line[1] != key:
			bad_pt += 1
		var wanted := _placeholders(key)
		for i in range(2, line.size()):
			var cell := line[i].c_unescape()
			if not cell.is_empty() and _placeholders(cell) != wanted:
				bad_format += 1
				if bad_format <= 5:
					printerr("    %s: placeholders %s != %s in \"%s\"" % [COLUMNS[i], _placeholders(cell), wanted, key.c_escape()])
	_check(rows > 0, "the CSV has %d keys" % rows)
	_check(duplicates == 0, "keys are unique and non-empty")
	_check(bad_pt == 0, "the pt_BR column repeats the key")
	_check(bad_format == 0, "filled cells keep the key's placeholders, in order")
	_check(TranslationServer.get_loaded_locales().has("pt_BR"), "the imported pt_BR translation is loaded")


## Every tr("...") / TranslationServer.translate("...") literal in the game scripts must be a key.
func _check_code_keys() -> void:
	var call := RegEx.create_from_string("(?:\\btr|TranslationServer\\.translate)\\(")
	var literal := RegEx.create_from_string("\"((?:[^\"\\\\\\n]|\\\\.)*)\"")
	var missing := 0
	var checked := 0
	for path in _scripts("res://"):
		var text := FileAccess.get_file_as_string(path)
		for m in call.search_all(text):
			var inner := _call_args(text, m.get_end())
			for lit in literal.search_all(inner):
				var before := inner.left(lit.get_start()).strip_edges(false, true)
				if before.ends_with("[") or before.ends_with("get("):
					continue # a dictionary key (fate["title"], item.get("name", ...)), not text
				var key := lit.get_string(1).c_unescape()
				if not RegEx.create_from_string("\\p{L}").search(key):
					continue # "?", "" and other placeholders without words
				checked += 1
				if not _keys.has(key):
					missing += 1
					if missing <= 8:
						printerr("    not in the CSV (%s): %s" % [path, key.c_escape()])
	_check(checked > 50, "found %d translated literals in the code" % checked)
	_check(missing == 0, "every tr() literal is a CSV key")


## The text between the parenthesis at `from` and its matching close.
func _call_args(text: String, from: int) -> String:
	var depth := 1
	var i := from
	var quoted := false
	while i < text.length() and depth > 0:
		var c := text[i]
		if quoted:
			if c == "\\":
				i += 1
			elif c == "\"":
				quoted = false
		elif c == "\"":
			quoted = true
		elif c == "(":
			depth += 1
		elif c == ")":
			depth -= 1
		i += 1
	return text.substr(from, i - from - 1)


func _scripts(dir: String) -> Array[String]:
	var found: Array[String] = []
	for sub in DirAccess.get_directories_at(dir):
		var path := dir.path_join(sub)
		if not SKIP_DIRS.has(path):
			found.append_array(_scripts(path))
	for file in DirAccess.get_files_at(dir):
		if file.ends_with(".gd"):
			found.append(dir.path_join(file))
	return found


func _check_switch() -> void:
	var state := root.get_node("GameState")
	var before := TranslationServer.get_locale()
	TranslationServer.set_locale("en")
	_check(tr("Novo jogo") != "Novo jogo", "the shipped English translation is loaded")
	# German has no column: it falls back to the Portuguese key, then takes the fake below.
	TranslationServer.set_locale("de")
	_check(tr("Novo jogo") == "Novo jogo", "a missing translation falls back to the Portuguese key")
	var fake := Translation.new()
	fake.locale = "de"
	fake.add_message("Novo jogo", "New game")
	fake.add_message("Lanterna", "Flashlight")
	fake.add_message("Inventário cheio: %s ficou no chão.", "Inventory full: %s left on the ground.")
	fake.add_message("- %s: perdida", "- %s: lost")
	fake.add_message("café", "coffee")
	fake.add_message("CARGA %s", "CARGO %s")
	TranslationServer.add_translation(fake)
	_check(tr("Novo jogo") == "New game", "tr() follows the locale")
	_check(state.INVENTORY.item_name("flashlight") == "Flashlight", "item names are translated")
	state.toast.connect(func(text: String) -> void: _toast = text)
	state.say(tr("Inventário cheio: %s ficou no chão.") % state.INVENTORY.item_name("flashlight"))
	_check(_toast == "Inventory full: Flashlight left on the ground.", "say() of a formatted line: %s" % _toast)
	state.say("Novo jogo")
	_check(_toast == "New game", "say() translates a plain key")
	var entry: String = state.packed("- %s: perdida", ["Marlin"])
	_check(state.unpacked(entry) == "- Marlin: lost", "packed log lines translate when shown")
	_check(state.unpacked(state.packed("CARGA %s", ["café"])) == "CARGO coffee", "string arguments of a packed line translate too")
	_check(state.unpacked("Novo jogo") == "New game", "plain notes translate when shown")
	TranslationServer.remove_translation(fake)
	TranslationServer.set_locale(before)
	_check(tr("Novo jogo") == "Novo jogo", "back to the Portuguese")
