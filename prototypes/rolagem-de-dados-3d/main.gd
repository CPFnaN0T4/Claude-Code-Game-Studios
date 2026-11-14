# PROTOTYPE - NOT FOR PRODUCTION
# Question: Uma rolagem de ~1,5 s, decidida antes da animacao, com foco de luz quente e dados que
#   caem exatamente na face sorteada, e tensa nas primeiras rolagens e agradavel depois de 20?
# Date: 2026-11-12
#
# Tecnica E: o resultado vem do RNG ("faces") ANTES de qualquer animacao. Uma mini-fisica propria
# (gravidade, quiques, atrito, giro) e pre-calculada a partir de um RNG cosmetico; ela diz qual face
# do corpo fica para cima. O MODELO do dado e girado por dentro do corpo (uma simetria do solido),
# desde o primeiro quadro, para que a face sorteada ocupe exatamente aquele lugar. Nada e corrigido
# no fim. 1x/2x/3x so muda a velocidade de reproducao.
extends Node3D

# ---------------------------------------------------------------- tuning (hardcoded, prototipo)
const SEED := 20261112
const DT := 1.0 / 200.0
const GRAVITY := 30.0
const RESTITUTION := 0.32
const BOUNCE_MIN_VN := 1.2          # abaixo disso o contato nao quica (mata micro-quiques)
const FRICTION := 0.5
const ANG_DAMP_AIR := 0.3
const ANG_DAMP_CONTACT := 6.0
const LIN_DAMP_CONTACT := 2.4
const SETTLE_MIN := 1.15            # janela em que o ultimo quadro de cada dado deve cair (s, com atraso)
const SETTLE_MAX := 1.65
const LAUNCH_STAGGER := 0.05
const MAX_SIM_T := 2.4
const MAX_ATTEMPTS := 60
const WALL_X := 5.4
const WALL_Z := 4.1
const RIM_H := 0.8
const LANES := [-2.7, -0.9, 0.9, 2.7]      # colunas em X; arremesso de baixo (+Z) para cima (-Z)
const LAUNCH_Z := 5.8                        # abaixo da borda da tela: a "mao"
const TOP_WALL_H := 2.0
const TOP_Z := 3.4                           # a parede de cima fica mais perto do centro                      # parede de cima, contra a qual os dados batem
const WALL_RESTITUTION := 0.8
const SWEEP_T := 0.15                        # dados antigos saem pela base da tela antes do novo arremesso
const DIE_RESTITUTION := 0.45
const TIP_ACCEL := 260.0                     # rad/s2: dado parado inclinado tomba para a face
const DIE_TYPES := [4, 6, 10, 20]
const DIE_COLORS := [Color("9a6ad6"), Color("4a8fe0"), Color("2fb8a3"), Color("e6b23a")]
const HOLD_AFTER_STOP := 0.55       # s (escala com a velocidade) antes da luz voltar ao estavel

# ---------------------------------------------------------------- estado
var rng_faces := RandomNumberGenerator.new()   # stream "combate.faces" do prototipo
var rng_cosm := RandomNumberGenerator.new()    # stream cosmetico (trajetorias); nunca decide valor
var faces_pos := 0
var event_seq := 0
var roll_count := 0
var match_count := 0
var speed := 1.0

var dice: Array = []        # cada item: Dictionary com geometria, nos e plano da rolagem atual
var state := "idle"         # idle | rolling | hold
var roll_t := 0.0
var roll_end_t := 0.0
var hold_t := 0.0
var light_mix := 0.0        # 0 = luz estavel, 1 = vela
var flicker_t := 0.0
var noise := FastNoiseLite.new()
var focus := Vector3.INF

var sun: DirectionalLight3D
var candle: SpotLight3D
var env: Environment
var ui_info: Label
var ui_result: Label
var ui_log: Label
var speed_buttons: Array = []
var log_lines: Array = []
var rej := {"nao_assentou": 0, "curta": 0, "aceitas": 0, "longa": 0, "forcada": 0}

# modos de linha de comando
var shot_dir := ""
var shot_stage := 0


func _ready() -> void:
	rng_faces.seed = SEED
	rng_cosm.seed = hash(str(SEED) + ":cosmetico")
	noise.seed = 7
	noise.frequency = 1.0
	_build_world()
	for i in DIE_TYPES.size():
		dice.append(_build_die(DIE_TYPES[i], DIE_COLORS[i], i))
	_build_ui()
	_place_idle()
	_update_ui()

	var args := OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--verify="):
			_run_verify(int(a.get_slice("=", 1)))
			get_tree().quit()
			return
		if a.begins_with("--shot="):
			shot_dir = a.get_slice("=", 1)


# ================================================================ geometria dos dados
func _poly_for_normal(verts: Array, n: Vector3) -> Array:
	var best := -INF
	for v in verts:
		best = max(best, (v as Vector3).dot(n))
	var idx: Array = []
	for i in verts.size():
		if (verts[i] as Vector3).dot(n) > best - 1e-4:
			idx.append(i)
	var c := Vector3.ZERO
	for i in idx:
		c += verts[i]
	c /= idx.size()
	var ax := ((verts[idx[0]] as Vector3) - c).normalized()
	var ay := n.cross(ax)
	idx.sort_custom(func(a, b):
		var da: Vector3 = verts[a] - c
		var db: Vector3 = verts[b] - c
		return atan2(da.dot(ay), da.dot(ax)) < atan2(db.dot(ay), db.dot(ax)))
	return idx


func _poly_centroid(verts: Array, idx: Array) -> Vector3:
	# centroide de area (importa para a pipa do D10)
	var o: Vector3 = verts[idx[0]]
	var acc := Vector3.ZERO
	var area := 0.0
	for k in range(1, idx.size() - 1):
		var a: Vector3 = verts[idx[k]]
		var b: Vector3 = verts[idx[k + 1]]
		var ar := (a - o).cross(b - o).length() * 0.5
		acc += (o + a + b) / 3.0 * ar
		area += ar
	return acc / area


func _assign_opposites(normals: Array, n: int, order: Array) -> Array:
	var vals: Array = []
	vals.resize(normals.size())
	var k := 0
	for i in normals.size():
		if vals[i] != null:
			continue
		var opp := -1
		for j in normals.size():
			if j != i and (normals[j] as Vector3).dot(normals[i]) < -0.999:
				opp = j
		vals[i] = order[k]
		vals[opp] = n + 1 - order[k]
		k += 1
	return vals


func _build_die(sides: int, color: Color, lane: int) -> Dictionary:
	var verts: Array = []
	var normals: Array = []      # normais das faces (para malha)
	var res_dirs: Array = []     # direcoes "de leitura" (o que aponta para cima = resultado)
	var res_vals: Array = []
	var labels: Array = []       # {pos, n, up, text, res}
	var label_px := 0.003
	match sides:
		4:
			for v in [Vector3(1, 1, 1), Vector3(1, -1, -1), Vector3(-1, 1, -1), Vector3(-1, -1, 1)]:
				verts.append(v.normalized() * 0.9)
			for i in 4:
				normals.append(-(verts[i] as Vector3).normalized())
				res_dirs.append((verts[i] as Vector3).normalized())
				res_vals.append(i + 1)
			label_px = 0.0024
		6:
			for x in [-1, 1]:
				for y in [-1, 1]:
					for z in [-1, 1]:
						verts.append(Vector3(x, y, z) * 0.5)
			normals = [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN, Vector3.BACK, Vector3.FORWARD]
			res_dirs = normals.duplicate()
			res_vals = [1, 6, 2, 5, 3, 4]
			label_px = 0.0040
		10:
			var r := 0.62
			var h := 0.74
			var c := cos(deg_to_rad(36.0))
			var e := h * (1.0 - c) / (1.0 + c)
			verts.append(Vector3(0, h, 0))
			verts.append(Vector3(0, -h, 0))
			for k in 10:
				var ang := deg_to_rad(36.0 * k)
				verts.append(Vector3(cos(ang) * r, e if k % 2 == 0 else -e, sin(ang) * r))
			for k in range(0, 10, 2):   # pipas de cima: apice, R_k, R_k+1, R_k+2
				var a: Vector3 = verts[0]
				var p0: Vector3 = verts[2 + k]
				var p2: Vector3 = verts[2 + (k + 2) % 10]
				var nn := (p0 - a).cross(p2 - a).normalized()
				if nn.dot(a + p0 + p2) < 0:
					nn = -nn
				normals.append(nn)
				normals.append(-nn)    # pipa de baixo oposta (solido centralmente simetrico)
			res_dirs = normals.duplicate()
			res_vals = _assign_opposites(normals, 10, [1, 7, 3, 9, 5])
			label_px = 0.0031
		20:
			var phi := (1.0 + sqrt(5.0)) / 2.0
			for a in [-1, 1]:
				for b in [-1, 1]:
					verts.append(Vector3(0, a, b * phi))
					verts.append(Vector3(a, b * phi, 0))
					verts.append(Vector3(b * phi, 0, a))
			for i in verts.size():
				verts[i] = (verts[i] as Vector3).normalized() * 0.78
			# normais das faces: triangulos cujas 3 arestas tem o comprimento da aresta
			var edge := 2.0 / sqrt(1.0 + phi * phi) * 0.78
			for i in 12:
				for j in range(i + 1, 12):
					for k in range(j + 1, 12):
						var A: Vector3 = verts[i]
						var B: Vector3 = verts[j]
						var C: Vector3 = verts[k]
						if absf(A.distance_to(B) - edge) < 1e-3 and absf(A.distance_to(C) - edge) < 1e-3 \
								and absf(B.distance_to(C) - edge) < 1e-3:
							normals.append(((A + B + C) / 3.0).normalized())
			res_dirs = normals.duplicate()
			res_vals = _assign_opposites(normals, 20, [20, 8, 14, 2, 17, 11, 5, 13, 7, 15])
			label_px = 0.0023

	# poligonos e rotulos
	var polys: Array = []
	for fi in normals.size():
		polys.append(_poly_for_normal(verts, normals[fi]))
	for fi in normals.size():
		var idx: Array = polys[fi]
		var n: Vector3 = normals[fi]
		var cen := _poly_centroid(verts, idx)
		if sides == 4:
			# D4: cada face mostra, junto de cada vertice, o numero daquele vertice; le-se o de cima
			for vi in idx:
				var vtx: Vector3 = verts[vi]
				labels.append({"pos": cen.lerp(vtx, 0.52), "n": n, "up": vtx - cen,
					"text": str(vi + 1), "res": vi})
		else:
			var far := -1.0
			var up := Vector3.ZERO
			for vi in idx:
				var d := ((verts[vi] as Vector3) - cen).length()
				if d > far + 1e-3:
					far = d
					up = (verts[vi] as Vector3) - cen
			if sides == 6:
				up = Vector3.UP if absf(n.y) < 0.5 else Vector3.FORWARD
			var v: int = res_vals[fi]
			var t := str(v)
			if v == 6 or v == 9:
				t += "."
			var lp := cen
			if sides == 10:
				lp = cen.lerp(cen + up, 0.12)
			labels.append({"pos": lp, "n": n, "up": up, "text": t, "res": fi})

	# grupo de rotacao do solido (mapeia o conjunto de direcoes de leitura nele mesmo)
	var group := _symmetry_group(res_dirs)

	# raio medio p/ inercia
	var rr := 0.0
	for v in verts:
		rr += (v as Vector3).length()
	rr /= verts.size()

	# ---- nos
	var body := Node3D.new()
	add_child(body)
	var mesh_inst := MeshInstance3D.new()
	body.add_child(mesh_inst)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for fi in normals.size():
		var idx: Array = polys[fi]
		var n: Vector3 = normals[fi]
		for k in range(1, idx.size() - 1):
			for vi in [idx[0], idx[k], idx[k + 1]]:
				st.set_normal(n)
				st.add_vertex(verts[vi])
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.55
	mat.metallic = 0.0
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh_inst.mesh = st.commit()
	mesh_inst.material_override = mat
	for L in labels:
		var lab := Label3D.new()
		lab.text = L["text"]
		lab.font_size = 128
		lab.pixel_size = label_px
		lab.outline_size = 22
		lab.modulate = Color("f6ecd6")
		lab.outline_modulate = Color(0.08, 0.05, 0.03)
		lab.double_sided = false
		lab.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS
		var z: Vector3 = (L["n"] as Vector3).normalized()
		var y: Vector3 = (L["up"] as Vector3)
		y = (y - z * y.dot(z)).normalized()
		var x := y.cross(z)
		lab.transform = Transform3D(Basis(x, y, z), (L["pos"] as Vector3) + z * 0.006)
		mesh_inst.add_child(lab)

	return {
		"sides": sides, "lane": lane, "verts": verts, "res_dirs": res_dirs, "res_vals": res_vals,
		"labels": labels, "group": group, "inv_i": 1.0 / (0.4 * rr * rr), "roll_damp": {4: 0.9, 6: 1.6, 10: 3.2, 20: 4.6}[sides], "body": body,
		"mesh": mesh_inst, "frames_p": PackedVector3Array(), "frames_q": [], "delay": 0.0,
		"settle_t": 0.0, "drawn": 0, "drawn_idx": 0, "shown": 0,
	}


func _frame_of(a: Vector3, b: Vector3) -> Basis:
	var x := a.normalized()
	var y := (b - x * b.dot(x)).normalized()
	return Basis(x, y, x.cross(y))


func _symmetry_group(dirs: Array) -> Array:
	var a: Vector3 = dirs[0]
	var b := Vector3.ZERO
	for d in dirs:
		if absf((d as Vector3).dot(a)) < 0.99:
			b = d
			break
	var ab := a.dot(b)
	var f0 := _frame_of(a, b)
	var out: Array = []
	for a2 in dirs:
		for b2 in dirs:
			if absf((a2 as Vector3).dot(b2) - ab) > 1e-3:
				continue
			var R := _frame_of(a2, b2) * f0.transposed()
			var ok := true
			for d in dirs:
				var m := R * (d as Vector3)
				var hit := false
				for d2 in dirs:
					if m.dot(d2) > 0.999:
						hit = true
						break
				if not hit:
					ok = false
					break
			if ok:
				out.append(R)
	return out


# ================================================================ mini-fisica (pre-calculada, 4 dados juntos)
func _new_body(die: Dictionary, delay: float) -> Dictionary:
	# arremesso da "mao" (abaixo da tela) para cima, contra a parede do fundo
	var lane_x: float = LANES[die["lane"]]
	var p := Vector3(lane_x + rng_cosm.randf_range(-0.3, 0.3), rng_cosm.randf_range(1.6, 2.2), LAUNCH_Z)
	var v := Vector3(rng_cosm.randf_range(-0.8, 0.8) - lane_x * 0.05, rng_cosm.randf_range(4.0, 6.0),
		-rng_cosm.randf_range(12.0, 15.0))
	# giro de arremesso: tomba no sentido da viagem (eixo ~ -X), com desvio aleatorio
	var axis := Vector3(-1.0, rng_cosm.randf_range(-0.8, 0.8), rng_cosm.randf_range(-0.8, 0.8))
	var w := axis.normalized() * rng_cosm.randf_range(14.0, 26.0)
	var q := Quaternion(Vector3(rng_cosm.randf_range(-1, 1), 1, rng_cosm.randf_range(-1, 1)).normalized(),
		rng_cosm.randf_range(0, TAU))
	var rr := 0.0
	for lv in die["verts"]:
		rr += (lv as Vector3).length()
	rr /= (die["verts"] as Array).size()
	return {"die": die, "p": p, "v": v, "q": q, "w": w, "fp": PackedVector3Array([p]), "fq": [q],
		"start": int(round(delay / DT)), "delay": delay, "done": false, "calm": 0, "inside": false,
		"contact": false, "t": 0.0, "up": 0, "rc": rr * 0.82, "forced": false}


func _planes() -> Array:
	# [normal, offset, altura da parede (0 = chao), restituicao]
	return [
		[Vector3.UP, 0.0, 0.0, RESTITUTION],
		[Vector3.RIGHT, -WALL_X, RIM_H, WALL_RESTITUTION], [Vector3.LEFT, -WALL_X, RIM_H, WALL_RESTITUTION],
		[Vector3.BACK, -TOP_Z, TOP_WALL_H, WALL_RESTITUTION],
		[Vector3.FORWARD, -WALL_Z, RIM_H, WALL_RESTITUTION],   # parede de baixo: so depois de entrar
	]


func _integrate(b: Dictionary, planes: Array) -> void:
	var die: Dictionary = b["die"]
	var verts: Array = die["verts"]
	var inv_i: float = die["inv_i"]
	var rdamp: float = die["roll_damp"]
	var p: Vector3 = b["p"]
	var v: Vector3 = b["v"]
	var q: Quaternion = b["q"]
	var w: Vector3 = b["w"]
	v.y -= GRAVITY * DT
	p += v * DT
	var wl := w.length()
	if wl > 1e-6:
		q = (Quaternion(w / wl, wl * DT) * q).normalized()
	var basis := Basis(q)
	var contact := false
	var push := Vector3.ZERO
	if not b["inside"] and p.z < WALL_Z - 0.9:
		b["inside"] = true
	for pl in planes:
		var n: Vector3 = pl[0]
		var c: float = pl[1]
		var wall_h: float = pl[2]
		var rest_e: float = pl[3]
		var is_wall := wall_h > 0.0
		if n == Vector3.FORWARD and not b["inside"]:
			continue
		var max_pen := 0.0
		for lv in verts:
			var r: Vector3 = basis * (lv as Vector3)
			var wp := p + r
			if is_wall and wp.y > wall_h:
				continue
			var pen := c - wp.dot(n)
			if pen <= 0.0:
				continue
			contact = true
			max_pen = maxf(max_pen, pen)
			var vp := v + w.cross(r)
			var vn := vp.dot(n)
			if vn >= 0.0:
				continue
			var rn := r.cross(n)
			var kn := 1.0 + inv_i * rn.length_squared()
			var e := rest_e if -vn > BOUNCE_MIN_VN else 0.0
			var j := -(1.0 + e) * vn / kn
			v += n * j
			w += inv_i * r.cross(n * j)
			vp = v + w.cross(r)
			var vt := vp - n * vp.dot(n)
			var vtl := vt.length()
			if vtl > 1e-5:
				var tt := vt / vtl
				var rt := r.cross(tt)
				var kt := 1.0 + inv_i * rt.length_squared()
				var jt := clampf(-vtl / kt, -FRICTION * j, FRICTION * j)
				v += tt * jt
				w += inv_i * r.cross(tt * jt)
		push += n * max_pen
	p += push
	if contact:
		w *= maxf(0.0, 1.0 - ANG_DAMP_CONTACT * rdamp * DT)
		v.x *= maxf(0.0, 1.0 - LIN_DAMP_CONTACT * DT)
		v.z *= maxf(0.0, 1.0 - LIN_DAMP_CONTACT * DT)
	else:
		w *= maxf(0.0, 1.0 - ANG_DAMP_AIR * DT)
	b["p"] = p
	b["v"] = v
	b["q"] = q
	b["w"] = w
	b["contact"] = contact


func _collide_pair(a: Dictionary, b: Dictionary) -> void:
	# dado contra dado: esferas de contato (um dado ja parado vira obstaculo fixo)
	var pa: Vector3 = a["p"]
	var pb: Vector3 = b["p"]
	var d := pb - pa
	var dist := d.length()
	var rsum: float = a["rc"] + b["rc"]
	if dist >= rsum or dist < 1e-5:
		return
	var n := d / dist
	var ima := 0.0 if a["done"] else 1.0
	var imb := 0.0 if b["done"] else 1.0
	if ima + imb == 0.0:
		return
	var pen := rsum - dist
	a["p"] = pa - n * pen * ima / (ima + imb)
	b["p"] = pb + n * pen * imb / (ima + imb)
	var va: Vector3 = a["v"]
	var vb: Vector3 = b["v"]
	var vn := (vb - va).dot(n)
	if vn >= 0.0:
		return
	var j := -(1.0 + DIE_RESTITUTION) * vn / (ima + imb)
	a["v"] = va - n * j * ima
	b["v"] = vb + n * j * imb
	# o choque tambem gira os dados (atrito no ponto de contato)
	var vt := (vb - va) - n * (vb - va).dot(n)
	var spin := n.cross(vt) * 0.35
	a["w"] = (a["w"] as Vector3) + spin * ima
	b["w"] = (b["w"] as Vector3) + spin * imb


func _settle_check(b: Dictionary) -> void:
	var die: Dictionary = b["die"]
	var v: Vector3 = b["v"]
	var w: Vector3 = b["w"]
	var q: Quaternion = b["q"]
	if b["contact"] and v.length() < 0.15 and w.length() < 0.5:
		b["calm"] += 1
	else:
		b["calm"] = 0
	if b["contact"] and v.length() < 0.9 and w.length() < 3.0:
		b["slow"] = int(b.get("slow", 0)) + 1
	else:
		b["slow"] = 0
	if b["slow"] < 10:
		return
	var k := _up_index(die, Basis(q))
	var d: Vector3 = Basis(q) * (die["res_dirs"][k] as Vector3)
	if d.y < 0.995:
		# lento e apoiado numa aresta ou vertice: tomba para a face mais proxima, como a gravidade faria
		var ax := d.cross(Vector3.UP)
		if ax.length() > 1e-4:
			b["w"] = w + ax.normalized() * TIP_ACCEL * DT
		return
	if b["calm"] >= 8:
		_snap(b, k, d)


func _snap(b: Dictionary, k: int, d: Vector3) -> void:
	# assentar: alinhamento fino em 8 quadros (< 6 graus, ou forcado no fim do tempo). Isto e do CORPO,
	# antes de sabermos o resultado; nao e correcao para a face sorteada.
	var die: Dictionary = b["die"]
	var q: Quaternion = b["q"]
	var p: Vector3 = b["p"]
	var q_end := (Quaternion(d, Vector3.UP) * q).normalized()
	var b_end := Basis(q_end)
	var low := INF
	for lv in die["verts"]:
		low = minf(low, (b_end * (lv as Vector3)).y)
	var p_end := Vector3(p.x, -low, p.z)
	var fp: PackedVector3Array = b["fp"]
	var fq: Array = b["fq"]
	for s in range(1, 9):
		var f := s / 8.0
		fp.append(p.lerp(p_end, f))
		fq.append(q.slerp(q_end, f))
	b["fp"] = fp
	b["p"] = p_end
	b["q"] = q_end
	b["v"] = Vector3.ZERO
	b["w"] = Vector3.ZERO
	b["t"] = (fp.size() - 1) * DT
	b["up"] = k
	b["done"] = true


func _simulate_all(bodies: Array, max_t: float, force: bool) -> bool:
	var planes := _planes()
	var steps := int(max_t / DT)
	for step in steps:
		var live: Array = []
		var any_left := false
		for b in bodies:
			if b["done"]:
				live.append(b)
				continue
			any_left = true
			if step < b["start"]:
				continue
			_integrate(b, planes)
			live.append(b)
		if not any_left:
			return true
		for i in live.size():
			for j in range(i + 1, live.size()):
				_collide_pair(live[i], live[j])
		for b in live:
			if b["done"]:
				continue
			var fp: PackedVector3Array = b["fp"]
			fp.append(b["p"])
			b["fp"] = fp
			(b["fq"] as Array).append(b["q"])
			_settle_check(b)
	var all_done := true
	for b in bodies:
		if not b["done"]:
			all_done = false
			if force:
				var die: Dictionary = b["die"]
				var k := _up_index(die, Basis(b["q"]))
				b["forced"] = true
				_snap(b, k, Basis(b["q"]) * (die["res_dirs"][k] as Vector3))
	return all_done


func _launch_all() -> Array:
	var last: Array = []
	for attempt in MAX_ATTEMPTS:
		var bodies: Array = []
		for i in dice.size():
			bodies.append(_new_body(dice[i], i * LAUNCH_STAGGER))
		var ok := _simulate_all(bodies, SETTLE_MAX, false)
		if not ok:
			rej["nao_assentou"] += 1
			continue
		var end_t := 0.0
		for b in bodies:
			end_t = maxf(end_t, b["delay"] + b["t"])
		if end_t < SETTLE_MIN:
			rej["curta"] += 1
			last = bodies
			continue
		rej["aceitas"] += 1
		bodies[0]["attempts"] = attempt + 1
		return bodies
	if not last.is_empty():
		last[0]["attempts"] = MAX_ATTEMPTS
		return last
	# fallback: aceita uma rolagem mais longa; no limite, assenta a forca (registrado)
	rej["longa"] += 1
	var bodies: Array = []
	for i in dice.size():
		bodies.append(_new_body(dice[i], i * LAUNCH_STAGGER))
	_simulate_all(bodies, MAX_SIM_T, true)
	for b in bodies:
		if b["forced"]:
			rej["forcada"] += 1
	bodies[0]["attempts"] = MAX_ATTEMPTS + 1
	return bodies


func _up_index(die: Dictionary, b: Basis) -> int:
	var best := -INF
	var bi := 0
	var dirs: Array = die["res_dirs"]
	for i in dirs.size():
		var y := (b * (dirs[i] as Vector3)).y
		if y > best:
			best = y
			bi = i
	return bi


# ================================================================ rolagem
func roll() -> void:
	if state == "rolling":
		return
	roll_count += 1
	# 1) a simulacao decide: sorteio no stream "faces" ANTES de qualquer animacao (regras 12/14)
	for die in dice:
		var n: int = die["sides"]
		var idx := rng_faces.randi_range(0, n - 1)
		faces_pos += 1
		event_seq += 1
		die["drawn_idx"] = idx
		die["drawn"] = die["res_vals"][idx]
		print("[evento %d] stream=faces pos=%d dado=D%d resultado=%d" % [event_seq, faces_pos, n, die["drawn"]])
	# 2) a apresentacao encena: trajetoria do RNG cosmetico + modelo pre-rotacionado
	var t0 := Time.get_ticks_usec()
	var bodies := _launch_all()
	var attempts: int = bodies[0]["attempts"]
	for i in dice.size():
		var die: Dictionary = dice[i]
		var res: Dictionary = bodies[i]
		die["frames_p"] = res["fp"]
		die["frames_q"] = res["fq"]
		die["delay"] = res["delay"]
		die["settle_t"] = res["t"]
		die["attempts"] = attempts
		var body_up: int = res["up"]
		var q_end: Quaternion = (res["fq"] as Array).back()
		die["fix_new"] = _pick_fix(die, die["drawn_idx"], body_up, Basis(q_end))
		die["old_xf"] = (die["body"] as Node3D).transform
	var ms := (Time.get_ticks_usec() - t0) / 1000.0
	roll_end_t = 0.0
	for die in dice:
		roll_end_t = maxf(roll_end_t, die["delay"] + die["settle_t"])
	print("  pre-calculo %.1f ms, tentativas %d, fim %.2f s" % [ms, attempts, roll_end_t])
	roll_t = -SWEEP_T
	state = "rolling"
	_apply_frames()
	_update_ui()


func _pick_fix(die: Dictionary, target: int, body_up: int, b_end: Basis) -> Basis:
	# simetria R do solido com R * dir[target] = dir[body_up]; entre as candidatas (D6 tem 4, D4 3),
	# a que deixa o numero de cima mais "em pe" para a camera.
	var dirs: Array = die["res_dirs"]
	var best := -INF
	var best_r := Basis.IDENTITY
	for R in die["group"]:
		var m: Vector3 = (R as Basis) * (dirs[target] as Vector3)
		if m.dot(dirs[body_up]) < 0.999:
			continue
		var score := 0.0
		for L in die["labels"]:
			if L["res"] == target and die["sides"] != 4:
				var up_w: Vector3 = b_end * ((R as Basis) * (L["up"] as Vector3))
				score = up_w.normalized().dot(Vector3.FORWARD)
		if score > best:
			best = score
			best_r = R
	return best_r


func _sample(die: Dictionary, t: float) -> Transform3D:
	var fp: PackedVector3Array = die["frames_p"]
	var fq: Array = die["frames_q"]
	var lt := t - (die["delay"] as float)
	var f := clampf(lt / DT, 0.0, fp.size() - 1.0)
	var i := int(floor(f))
	var j := mini(i + 1, fp.size() - 1)
	var a := f - i
	var q: Quaternion = (fq[i] as Quaternion).slerp(fq[j], a)
	return Transform3D(Basis(q), fp[i].lerp(fp[j], a))


func _apply_frames() -> void:
	for die in dice:
		var body: Node3D = die["body"]
		var lt: float = roll_t - die["delay"]
		if lt < 0.0:
			# antes do arremesso: os dados da rolagem anterior saem pela base da tela (a "mao")
			if roll_t < 0.0 and die.has("old_xf"):
				var f := clampf(1.0 + roll_t / SWEEP_T, 0.0, 1.0)
				var xf: Transform3D = die["old_xf"]
				body.visible = true
				body.transform = Transform3D(xf.basis, xf.origin.lerp(Vector3(xf.origin.x, 1.5, LAUNCH_Z + 1.0), f * f))
			else:
				body.visible = false
			continue
		body.visible = true
		(die["mesh"] as MeshInstance3D).basis = die["fix_new"]
		body.transform = _sample(die, roll_t)


func _read_shown(die: Dictionary) -> int:
	# leitura "honesta": olha o no renderizado, nao a conta
	var mesh: MeshInstance3D = die["mesh"]
	var gb := mesh.global_transform.basis
	return die["res_vals"][_up_index(die, gb)]


func _on_stopped() -> void:
	var all_ok := true
	for die in dice:
		die["shown"] = _read_shown(die)
		if die["shown"] != die["drawn"]:
			all_ok = false
	if all_ok:
		match_count += 1
	var parts: Array = []
	for die in dice:
		parts.append("D%d=%d" % [die["sides"], die["drawn"]])
	log_lines.push_front("#%d  %s  %s" % [roll_count, "  ".join(parts), "ok" if all_ok else "DIVERGE"])
	if log_lines.size() > 8:
		log_lines.pop_back()
	state = "hold"
	hold_t = 0.0
	_update_ui()


func _place_idle() -> void:
	# pose inicial: dados parados na mesa, sem rolagem ainda
	for i in dice.size():
		var die: Dictionary = dice[i]
		var b := Basis.IDENTITY
		var dirs: Array = die["res_dirs"]
		var d: Vector3 = dirs[0]
		b = Basis(Quaternion(d, Vector3.UP))
		var low := INF
		for lv in die["verts"]:
			low = minf(low, (b * (lv as Vector3)).y)
		(die["body"] as Node3D).transform = Transform3D(b, Vector3(LANES[i], -low, 0.0))


# ================================================================ loop
func _process(delta: float) -> void:
	flicker_t += delta
	match state:
		"rolling":
			roll_t += delta * speed
			light_mix = minf(1.0, light_mix + delta * speed / 0.15)
			if roll_t >= roll_end_t:
				roll_t = roll_end_t
				_apply_frames()
				_on_stopped()
			else:
				_apply_frames()
		"hold":
			hold_t += delta * speed
			if hold_t > HOLD_AFTER_STOP:
				light_mix = maxf(0.0, light_mix - delta * speed / 0.45)
				if light_mix <= 0.0:
					state = "idle"
		"idle":
			light_mix = maxf(0.0, light_mix - delta / 0.45)
	_apply_light()
	_shot_driver(delta)


func _apply_light() -> void:
	var fl := noise.get_noise_1d(flicker_t * 9.0) * 0.6 + noise.get_noise_1d(flicker_t * 23.0 + 100.0) * 0.4
	sun.light_energy = lerpf(1.15, 0.12, light_mix)
	env.ambient_light_energy = lerpf(0.55, 0.22, light_mix)
	candle.light_energy = light_mix * (14.0 + fl * 3.5)
	var target := Vector3.ZERO
	for die in dice:
		target += (die["body"] as Node3D).position
	target /= dice.size()
	target.y = 0.0
	focus = focus.lerp(target, 0.08) if focus != Vector3.INF else target
	candle.position = focus + Vector3(fl * 0.06, 7.5, 0.6 + noise.get_noise_1d(flicker_t * 5.0 + 50.0) * 0.06)
	candle.look_at(focus)
	candle.visible = light_mix > 0.001


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE, KEY_ENTER:
				roll()
			KEY_1:
				_set_speed(1.0)
			KEY_2:
				_set_speed(2.0)
			KEY_3:
				_set_speed(3.0)


func _set_speed(s: float) -> void:
	speed = s
	_update_ui()


# ================================================================ mundo e UI
func _build_world() -> void:
	var we := WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("221a14")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d9c3a0")
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	we.environment = env
	add_child(we)

	var cam := Camera3D.new()
	cam.fov = 36.0
	add_child(cam)
	cam.position = Vector3(1.7, 13.0, 3.6)
	cam.look_at(Vector3(1.7, 0.0, -1.1))

	sun = DirectionalLight3D.new()
	sun.light_color = Color("fff1dc")
	sun.shadow_enabled = true
	add_child(sun)
	sun.rotation_degrees = Vector3(-62, -25, 0)

	candle = SpotLight3D.new()
	candle.light_color = Color(1.0, 0.6, 0.28)
	candle.spot_angle = 34.0
	candle.spot_angle_attenuation = 1.6
	candle.spot_range = 16.0
	candle.shadow_enabled = true
	add_child(candle)

	# bandeja de madeira escura (sem feltro verde; ritual, nao cassino)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color("5a4130")
	wood.roughness = 0.85
	var floor_mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(WALL_X * 2.0, 0.4, WALL_Z * 2.0)
	floor_mi.mesh = bm
	floor_mi.material_override = wood
	floor_mi.position = Vector3(0, -0.2, 0)
	add_child(floor_mi)
	var rim := StandardMaterial3D.new()
	rim.albedo_color = Color("3b2a1e")
	rim.roughness = 0.8
	for spec in [[Vector3(0, TOP_WALL_H / 2, -TOP_Z - 0.2), Vector3(WALL_X * 2 + 0.8, TOP_WALL_H, 0.4)],
			[Vector3(0, RIM_H / 2, WALL_Z + 0.2), Vector3(WALL_X * 2 + 0.8, RIM_H, 0.4)],
			[Vector3(-WALL_X - 0.2, RIM_H / 2, 0), Vector3(0.4, RIM_H, WALL_Z * 2)],
			[Vector3(WALL_X + 0.2, RIM_H / 2, 0), Vector3(0.4, RIM_H, WALL_Z * 2)]]:
		var mi := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = spec[1]
		mi.mesh = b
		mi.material_override = rim
		mi.position = spec[0]
		add_child(mi)


func _mk_label(size: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color("f3e6cc"))
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	l.add_theme_constant_override("outline_size", 6)
	return l


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	ui_info = _mk_label(18)
	ui_info.position = Vector2(16, 10)
	layer.add_child(ui_info)

	var hb := HBoxContainer.new()
	hb.position = Vector2(16, 64)
	layer.add_child(hb)
	for s in [1.0, 2.0, 3.0]:
		var b := Button.new()
		b.text = "%dx" % int(s)
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(52, 34)
		b.pressed.connect(_set_speed.bind(s))
		hb.add_child(b)
		speed_buttons.append(b)

	var rb := Button.new()
	rb.text = "ROLAR  (espaco)"
	rb.focus_mode = Control.FOCUS_NONE
	rb.add_theme_font_size_override("font_size", 24)
	rb.custom_minimum_size = Vector2(260, 54)
	rb.position = Vector2(640 - 130, 650)
	rb.pressed.connect(roll)
	layer.add_child(rb)

	var panel := ColorRect.new()
	panel.color = Color(0.07, 0.05, 0.04, 0.78)
	panel.position = Vector2(962, 4)
	panel.size = Vector2(314, 230)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(panel)
	ui_result = _mk_label(19)
	ui_result.position = Vector2(972, 10)
	layer.add_child(ui_result)

	ui_log = _mk_label(15)
	ui_log.position = Vector2(16, 110)
	ui_log.modulate = Color(1, 1, 1, 0.75)
	layer.add_child(ui_log)


func _update_ui() -> void:
	ui_info.text = "Rolagem n. %d   |   seed %d   |   stream faces pos %d\nVelocidade: %dx   (teclas 1 / 2 / 3)" % [
		roll_count, SEED, faces_pos, int(speed)]
	for b in speed_buttons:
		(b as Button).modulate = Color(1, 0.8, 0.4) if b.text == "%dx" % int(speed) else Color(1, 1, 1)
	var t := ""
	if state == "rolling":
		t = "rolando...\n"
		for die in dice:
			t += "D%-3d  sorteado  ?   mostra  ?\n" % die["sides"]
	elif roll_count == 0:
		t = "Aperte ROLAR\n"
	else:
		for die in dice:
			var ok: bool = die["shown"] == die["drawn"]
			t += "D%-3d  sorteado %2d   mostra %2d  %s\n" % [die["sides"], die["drawn"], die["shown"], "ok" if ok else "X"]
		t += "\nduracao %.2f s\nconferencia %d/%d batem" % [roll_end_t, match_count, roll_count]
	ui_result.text = t
	ui_log.text = "\n".join(log_lines)


# ================================================================ modos de linha de comando
func _run_verify(n: int) -> void:
	# headless: N rolagens, confere sorteado x mostrado lendo o no, e o custo do pre-calculo
	var mismatch := 0
	var outside := 0
	var durs: Array = []
	var max_ms := 0.0
	var drawn_seq: Array = []
	for r in n:
		var t0 := Time.get_ticks_usec()
		roll()
		max_ms = maxf(max_ms, (Time.get_ticks_usec() - t0) / 1000.0)
		roll_t = roll_end_t
		_apply_frames()
		_on_stopped()
		state = "idle"
		durs.append(roll_end_t)
		if roll_end_t < SETTLE_MIN - 0.001 or roll_end_t > SETTLE_MAX + 0.001:
			outside += 1
		for die in dice:
			drawn_seq.append(die["drawn"])
			if die["shown"] != die["drawn"]:
				mismatch += 1
	durs.sort()
	print("VERIFY rolagens=%d divergencias=%d fora_da_janela=%d dur_min=%.2f dur_med=%.2f dur_p90=%.2f dur_max=%.2f pior_precalc_ms=%.1f" % [
		n, mismatch, outside, durs[0], durs[durs.size() / 2], durs[int(durs.size() * 0.9)], durs.back(), max_ms])
	print("VERIFY primeiros sorteios: ", drawn_seq.slice(0, 12))
	print("VERIFY tentativas: ", rej)


func _shot_driver(delta: float) -> void:
	if shot_dir == "":
		return
	match shot_stage:
		0:
			shot_stage = 1
			roll()
		1:
			if state == "rolling" and roll_t > 0.62:
				_save_shot("rolagem-de-dados-3d-rolando.png")
				shot_stage = 2
		2:
			if state == "hold" and hold_t > 0.1:
				_save_shot("rolagem-de-dados-3d-parado.png")
				shot_stage = 3
		3:
			if state == "idle":
				_save_shot("rolagem-de-dados-3d-estavel.png")
				get_tree().quit()


func _save_shot(name: String) -> void:
	var img := get_viewport().get_texture().get_image()
	var path := shot_dir.path_join(name)
	img.save_png(path)
	print("screenshot: ", path)
