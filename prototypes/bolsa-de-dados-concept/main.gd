# PROTOTYPE - NOT FOR PRODUCTION
# Question: Montar a bolsa de dados entre batalhas cria escolhas de sinergia com dono?
# Date: 2026-11-10
extends Control

# ---------------- tuning (hardcoded on purpose) ----------------
const HAND_SIZE := 6
const PLAY_COUNT := 4
const DISCARDS_PER_TURN := 1
const PLAYER_MAX_HP := 50
const HEAL_BETWEEN := 10
const ENEMY_HP := [30, 45, 65, 90, 120]
const ENEMY_ATK := [5, 6, 7, 9, 11]
const ENEMY_NAMES := ["Rato Gigante", "Esqueleto", "Ogro", "Cavaleiro Sombrio", "Lich"]
const MULT_PAIR := 1.0      # por grupo repetido (+1 por cópia extra)
const MULT_SEQ := 1.0       # sequência de 3; +1 por dado extra na sequência
const MULT_TAG := 0.5       # por dado extra da mesma classe / raça
const REWARD_CHOICES := 3

const CLASS_COLOR := {"Guerreiro": Color(0.85, 0.3, 0.3), "Mago": Color(0.45, 0.45, 0.95), "Ladino": Color(0.35, 0.8, 0.4), "—": Color(0.6, 0.6, 0.6)}

# Every bag carries these 4 base dice, whatever the party. Neutral: no class/race.
const BASE_DICE := [
	["Dado Base", 6, "—", "—"],
	["Dado Base", 6, "—", "—"],
	["Dado Base", 6, "—", "—"],
	["Dado Base", 6, "—", "—"],
]

const STARTING_PARTY := [
	["Escudeiro", 6, "Guerreiro", "Humano"],
	["Aprendiz", 6, "Mago", "Espírito"],
	["Lobo Ladrão", 6, "Ladino", "Fera"],
	["Javali", 4, "Guerreiro", "Fera"],
	["Clérigo", 4, "Mago", "Humano"],
	["Vulto", 4, "Ladino", "Espírito"],
]

const POOL := [
	["Cavaleiro", 10, "Guerreiro", "Humano"],
	["Bárbaro", 20, "Guerreiro", "Fera"],
	["Fantasma Guardião", 6, "Guerreiro", "Espírito"],
	["Lanceiro", 4, "Guerreiro", "Humano"],
	["Urso de Guerra", 10, "Guerreiro", "Fera"],
	["Arquimago", 20, "Mago", "Humano"],
	["Coruja Arcana", 4, "Mago", "Fera"],
	["Espectro Sábio", 10, "Mago", "Espírito"],
	["Fogo-Fátuo", 4, "Mago", "Espírito"],
	["Xamã", 6, "Mago", "Fera"],
	["Gatuno", 4, "Ladino", "Humano"],
	["Assassino", 20, "Ladino", "Humano"],
	["Sombra", 6, "Ladino", "Espírito"],
	["Raposa", 4, "Ladino", "Fera"],
	["Bandido Errante", 10, "Ladino", "Espírito"],
]

# ---------------- state ----------------
var rng := RandomNumberGenerator.new()
var run_number := 0
var bag: Array = []          # every die the player owns (dicts)
var draw_pile: Array = []
var discard_pile: Array = []
var hand: Array = []
var selected: Array = []     # indexes into hand
var discards_left := 0
var player_hp := PLAYER_MAX_HP
var battle := 0
var enemy_hp := 0
var turn_log: Array = []
var run_log: Array = []
var removing := false
var reward_offer: Array = []

var root_box: VBoxContainer
var status_label: Label
var info_label: RichTextLabel
var hand_box: HBoxContainer
var action_box: HBoxContainer


func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.12, 0.1, 0.09)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	add_child(margin)
	root_box = VBoxContainer.new()
	root_box.add_theme_constant_override("separation", 14)
	margin.add_child(root_box)
	status_label = Label.new()
	status_label.add_theme_font_size_override("font_size", 22)
	root_box.add_child(status_label)
	info_label = RichTextLabel.new()
	info_label.bbcode_enabled = true
	info_label.fit_content = false
	info_label.custom_minimum_size = Vector2(0, 300)
	info_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info_label.add_theme_font_size_override("normal_font_size", 17)
	info_label.add_theme_font_size_override("bold_font_size", 17)
	root_box.add_child(info_label)
	hand_box = HBoxContainer.new()
	hand_box.add_theme_constant_override("separation", 10)
	root_box.add_child(hand_box)
	action_box = HBoxContainer.new()
	action_box.add_theme_constant_override("separation", 10)
	root_box.add_child(action_box)
	start_run()


# ---------------- run flow ----------------
func make_die(d: Array) -> Dictionary:
	return {"name": d[0], "sides": d[1], "cls": d[2], "race": d[3]}


func die_label(d: Dictionary) -> String:
	return "%s\nD%d %s/%s" % [d.name, d.sides, d.cls, d.race]


func start_run() -> void:
	rng.randomize()
	run_number += 1
	bag.clear()
	for d in STARTING_PARTY + BASE_DICE:
		bag.append(make_die(d))
	player_hp = PLAYER_MAX_HP
	battle = 0
	run_log = ["=== RUN %d (seed %d) ===" % [run_number, rng.seed]]
	run_log.append("Party inicial: " + bag_summary_line())
	start_battle()


func start_battle() -> void:
	enemy_hp = ENEMY_HP[battle]
	draw_pile = bag.duplicate()
	shuffle(draw_pile)
	discard_pile.clear()
	hand.clear()
	turn_log = ["[b]Batalha %d/%d: %s[/b] (HP %d, ataca %d por turno)" % [battle + 1, ENEMY_HP.size(), ENEMY_NAMES[battle], enemy_hp, ENEMY_ATK[battle]]]
	start_turn()


func start_turn() -> void:
	discard_pile.append_array(hand)
	hand.clear()
	selected.clear()
	draw(HAND_SIZE)
	discards_left = DISCARDS_PER_TURN
	show_turn()


func shuffle(arr: Array) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = arr[i]
		arr[i] = arr[j]
		arr[j] = t


func draw(n: int) -> void:
	for i in n:
		if draw_pile.is_empty():
			if discard_pile.is_empty():
				return
			draw_pile = discard_pile.duplicate()
			discard_pile.clear()
			shuffle(draw_pile)
		hand.append(draw_pile.pop_back())


# ---------------- turn UI ----------------
func clear_box(box: Container) -> void:
	for c in box.get_children():
		c.queue_free()


func add_action(text: String, cb: Callable, disabled := false) -> void:
	var b := Button.new()
	b.text = text
	b.disabled = disabled
	b.custom_minimum_size = Vector2(180, 48)
	b.pressed.connect(cb)
	action_box.add_child(b)


func header() -> String:
	return "Run %d · Batalha %d/%d · Você: %d/%d HP · %s: %d HP · Bolsa: %d dados (pilha %d / descarte %d)" % [
		run_number, battle + 1, ENEMY_HP.size(), player_hp, PLAYER_MAX_HP, ENEMY_NAMES[battle], enemy_hp,
		bag.size(), draw_pile.size(), discard_pile.size()]


func show_turn() -> void:
	status_label.text = header()
	info_label.text = "\n".join(turn_log.slice(max(0, turn_log.size() - 14)))
	info_label.append_text("\n\n[color=gray]Selecione dados. Descarte (%d restante) troca os selecionados por novos da bolsa. Jogar usa exatamente %d.[/color]" % [discards_left, min(PLAY_COUNT, hand.size())])
	clear_box(hand_box)
	for i in hand.size():
		var d: Dictionary = hand[i]
		var b := Button.new()
		b.text = die_label(d)
		b.toggle_mode = true
		b.button_pressed = i in selected
		b.custom_minimum_size = Vector2(170, 90)
		if i in selected:
			b.text = "✔ " + b.text
		b.add_theme_color_override("font_color", Color.WHITE)
		b.add_theme_color_override("font_pressed_color", Color.WHITE)
		b.add_theme_color_override("font_hover_color", Color.WHITE)
		b.add_theme_color_override("font_hover_pressed_color", Color.WHITE)
		b.self_modulate = CLASS_COLOR[d.cls].lightened(0.5) if i in selected else CLASS_COLOR[d.cls].lightened(0.15)
		b.toggled.connect(_on_die_toggled.bind(i))
		hand_box.add_child(b)
	clear_box(action_box)
	add_action("Descartar selecionados", _on_discard, discards_left <= 0 or selected.is_empty())
	add_action("Jogar %d" % min(PLAY_COUNT, hand.size()), _on_play, selected.size() != min(PLAY_COUNT, hand.size()))


func _on_die_toggled(on: bool, i: int) -> void:
	if on and not i in selected:
		selected.append(i)
	elif not on:
		selected.erase(i)
	show_turn()


func _on_discard() -> void:
	selected.sort()
	selected.reverse()
	var names: Array = []
	var tossed: Array = []
	for i in selected:
		names.append(hand[i].name)
		tossed.append(hand[i])
		hand.remove_at(i)
	var n := selected.size()
	selected.clear()
	draw(n)
	# discarded dice go to the discard pile only after the redraw, so a swap never returns them
	discard_pile.append_array(tossed)
	discards_left -= 1
	turn_log.append("Descartou: %s" % ", ".join(names))
	show_turn()


func _on_play() -> void:
	var played: Array = []
	for i in selected:
		played.append(hand[i])
	var result := resolve(played)
	enemy_hp -= result.damage
	turn_log.append_array(result.lines)
	selected.clear()
	if enemy_hp <= 0:
		turn_log.append("[color=gold]%s derrotado![/color]" % ENEMY_NAMES[battle])
		run_log.append("Batalha %d vencida (HP %d)." % [battle + 1, player_hp])
		discard_pile.append_array(hand)
		hand.clear()
		end_battle()
		return
	player_hp -= ENEMY_ATK[battle]
	turn_log.append("[color=salmon]%s ataca: -%d HP (você: %d)[/color]" % [ENEMY_NAMES[battle], ENEMY_ATK[battle], player_hp])
	if player_hp <= 0:
		run_log.append("DERROTA na batalha %d." % [battle + 1])
		show_end(false)
		return
	start_turn()


# ---------------- scoring (the "cascade" as text) ----------------
func resolve(played: Array) -> Dictionary:
	var values: Array = []
	var parts: Array = []
	for d in played:
		var v := rng.randi_range(1, d.sides)
		values.append(v)
		parts.append("%s(D%d)=%d" % [d.name, d.sides, v])
	var base := 0
	for v in values:
		base += v
	var lines: Array = ["Rolou: " + ", ".join(parts) + "  → soma %d" % base]
	var mult := 1.0
	# pairs / repeats
	var counts := {}
	for v in values:
		counts[v] = counts.get(v, 0) + 1
	for v in counts:
		if counts[v] >= 2:
			var add: float = MULT_PAIR * (counts[v] - 1)
			mult += add
			lines.append("  ✦ %dx o número %d: +%.1f mult" % [counts[v], v, add])
	# sequence
	var uniq: Array = counts.keys()
	uniq.sort()
	var best := 1
	var run_len := 1
	for k in range(1, uniq.size()):
		run_len = run_len + 1 if uniq[k] == uniq[k - 1] + 1 else 1
		best = max(best, run_len)
	if best >= 3:
		var add_s: float = MULT_SEQ * (best - 2)
		mult += add_s
		lines.append("  ✦ sequência de %d: +%.1f mult" % [best, add_s])
	# classes and races
	for key in ["cls", "race"]:
		var tag_counts := {}
		for d in played:
			if d[key] == "—":
				continue
			tag_counts[d[key]] = tag_counts.get(d[key], 0) + 1
		for t in tag_counts:
			if tag_counts[t] >= 2:
				var add_t: float = MULT_TAG * (tag_counts[t] - 1)
				mult += add_t
				lines.append("  ✦ %d %s: +%.1f mult" % [tag_counts[t], t, add_t])
	var damage := int(round(base * mult))
	lines.append("[b]  = %d × %.1f = %d de dano[/b]" % [base, mult, damage])
	return {"damage": damage, "lines": lines}


# ---------------- between battles: the bag decision ----------------
func end_battle() -> void:
	battle += 1
	if battle >= ENEMY_HP.size():
		show_end(true)
		return
	player_hp = min(PLAYER_MAX_HP, player_hp + HEAL_BETWEEN)
	reward_offer.clear()
	var pool_idx: Array = range(POOL.size())
	shuffle(pool_idx)
	for k in REWARD_CHOICES:
		reward_offer.append(make_die(POOL[pool_idx[k]]))
	removing = false
	show_reward()


func bag_summary_line() -> String:
	var names: Array = []
	for d in bag:
		names.append("%s(D%d %s/%s)" % [d.name, d.sides, d.cls, d.race])
	return ", ".join(names)


func bag_breakdown() -> String:
	var by := {"cls": {}, "race": {}, "sides": {}}
	for d in bag:
		for key in ["cls", "race", "sides"]:
			by[key][d[key]] = by[key].get(d[key], 0) + 1
	var out: Array = []
	for key in ["cls", "race", "sides"]:
		var parts: Array = []
		for t in by[key]:
			parts.append("%s%s: %d" % ["D" if key == "sides" else "", t, by[key][t]])
		out.append(" · ".join(parts))
	return "\n".join(out)


func show_reward() -> void:
	status_label.text = "Entre batalhas · Você: %d/%d HP (curou %d) · Próxima: %s" % [player_hp, PLAYER_MAX_HP, HEAL_BETWEEN, ENEMY_NAMES[battle]]
	info_label.text = "\n".join(turn_log.slice(max(0, turn_log.size() - 6)))
	info_label.append_text("\n\n[b]Sua bolsa (%d dados):[/b]\n%s\n\n%s\n\n" % [bag.size(), bag_summary_line(), bag_breakdown()])
	clear_box(hand_box)
	clear_box(action_box)
	if removing:
		info_label.append_text("[color=gold]Escolha um dado para REMOVER da bolsa.[/color]")
		for i in bag.size():
			var d: Dictionary = bag[i]
			var b := Button.new()
			b.text = die_label(d)
			b.custom_minimum_size = Vector2(150, 80)
			b.self_modulate = CLASS_COLOR[d.cls].lightened(0.15)
			b.add_theme_color_override("font_color", Color.WHITE)
			b.pressed.connect(_on_remove.bind(i))
			hand_box.add_child(b)
		add_action("Voltar", _on_remove_mode.bind(false))
		return
	info_label.append_text("[color=gold]Escolha UMA: adicionar um dado, remover um dado, ou pular.[/color]")
	for d in reward_offer:
		var b := Button.new()
		b.text = "+ " + die_label(d)
		b.custom_minimum_size = Vector2(190, 90)
		b.self_modulate = CLASS_COLOR[d.cls].lightened(0.15)
		b.add_theme_color_override("font_color", Color.WHITE)
		b.pressed.connect(_on_add.bind(d))
		hand_box.add_child(b)
	add_action("Remover um dado", _on_remove_mode.bind(true), bag.size() <= PLAY_COUNT)
	add_action("Pular", _on_skip)


func _on_remove_mode(on: bool) -> void:
	removing = on
	show_reward()


func offer_names() -> String:
	var n: Array = []
	for d in reward_offer:
		n.append(d.name)
	return ", ".join(n)


func _on_add(d: Dictionary) -> void:
	bag.append(d)
	run_log.append("Após batalha %d: ADICIONOU %s (D%d %s/%s) | ofertas: %s" % [battle, d.name, d.sides, d.cls, d.race, offer_names()])
	start_battle()


func _on_remove(i: int) -> void:
	var d: Dictionary = bag[i]
	bag.remove_at(i)
	run_log.append("Após batalha %d: REMOVEU %s (D%d %s/%s) | recusou: %s" % [battle, d.name, d.sides, d.cls, d.race, offer_names()])
	start_battle()


func _on_skip() -> void:
	run_log.append("Após batalha %d: PULOU | recusou: %s" % [battle, offer_names()])
	start_battle()


# ---------------- end of run ----------------
func show_end(won: bool) -> void:
	if won:
		run_log.append("VITÓRIA com %d HP." % player_hp)
	run_log.append("Bolsa final (%d): %s" % [bag.size(), bag_summary_line()])
	run_log.append(bag_breakdown().replace("\n", " | "))
	write_log()
	status_label.text = "VITÓRIA!" if won else "DERROTA"
	info_label.text = "[b]Run %d terminou.[/b]\n\n[b]Bolsa final:[/b]\n%s\n\n%s\n\n[b]Decisões da run:[/b]\n%s\n\n[color=gray]Log salvo em %s[/color]\n\n[color=gold]Antes de clicar: que estratégia de bolsa você estava seguindo?[/color]" % [
		run_number, bag_summary_line(), bag_breakdown(), "\n".join(run_log.slice(2)), ProjectSettings.globalize_path("user://run_log.txt")]
	clear_box(hand_box)
	clear_box(action_box)
	add_action("Nova run (mesma party)", start_run)


func write_log() -> void:
	var path := "user://run_log.txt"
	var f: FileAccess
	if FileAccess.file_exists(path):
		f = FileAccess.open(path, FileAccess.READ_WRITE)
		f.seek_end()
	else:
		f = FileAccess.open(path, FileAccess.WRITE)
	for line in run_log:
		f.store_line(line)
	f.store_line("")
	f.close()
	print("\n".join(run_log))
