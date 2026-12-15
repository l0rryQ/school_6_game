class_name LobbyDoors
extends RefCounted
## Три интерактивные двери фойе: рамы, «комнаты за дверью» и полотна,
## которые приоткрываются при наведении и распахиваются при клике.

const ORDER := ["stairs", "locker", "medical"]


static func draw_all(ci: CanvasItem, time: float, angles: Dictionary, hovers: Dictionary, active_id: String, enter_k: float) -> void:
	for id in ORDER:
		_draw_door(ci, id, time, float(angles.get(id, 0.0)), float(hovers.get(id, 0.0)), enter_k if id == active_id else 0.0)


static func _draw_door(ci: CanvasItem, id: String, time: float, angle: float, hover: float, enter_k: float) -> void:
	var d: Dictionary = LobbyArt.DOORS[id]
	var frame: Rect2 = d["frame"]
	var opening: Rect2 = d["opening"]
	var accent: Color = d["accent"]
	var glow_amt: float = maxf(hover, enter_k * 0.95)

	# Мягкое сияние позади рамы.
	if glow_amt > 0.01:
		var pulse: float = 0.92 + 0.08 * sin(time * 2.8)
		Art.glow(ci, frame.get_center(), frame.size.x * 1.15, Color(accent, (0.17 * hover + 0.20 * enter_k) * pulse))

	_draw_frame(ci, id, frame)
	_draw_interior(ci, id, opening)

	if bool(d["double"]):
		var half: float = opening.size.x * 0.5
		var mid: float = opening.position.x + half
		var rl := Rect2(opening.position.x + 1.5, opening.position.y + 1.5, half - 3.0, opening.size.y - 3.0)
		var rr := Rect2(mid + 1.5, opening.position.y + 1.5, half - 3.0, opening.size.y - 3.0)
		# Левая створка (петли слева), правая створка (петли справа).
		var ql: Array = _leaf_quad(Rect2(opening.position.x + 1.5, opening.position.y + 1.5, half - 1.5, opening.size.y - 3.0), true, angle)
		_draw_leaf(ci, id, ql[0], ql[1], ql[2], ql[3], angle)
		var qr: Array = _leaf_quad(Rect2(mid, opening.position.y + 1.5, half - 1.5, opening.size.y - 3.0), false, angle)
		_draw_leaf(ci, id, qr[0], qr[1], qr[2], qr[3], -angle)
	else:
		var hinge_left: bool = str(d["hinge"]) == "left"
		var leaf_rect := opening.grow(-1.5)
		var q: Array = _leaf_quad(leaf_rect, hinge_left, angle)
		_draw_leaf(ci, id, q[0], q[1], q[2], q[3], angle if hinge_left else -angle)
	# Забытые переменные rl/rr используются только для наглядности геометрии.

	# Внутренняя тень по краю проёма и блик наличника.
	Art.rrect_outline(ci, opening.grow(1.2), Color(0.06, 0.035, 0.02, 0.42), 2.2, 4.0)
	ci.draw_line(Vector2(frame.position.x + 3.0, frame.position.y + 3.2), Vector2(frame.end.x - 3.0, frame.position.y + 3.2), Color(1.0, 0.96, 0.9, 0.32), 1.5)
	ci.draw_line(Vector2(frame.position.x + 3.0, frame.position.y + 12.0), Vector2(frame.position.x + 3.0, frame.end.y - 6.0), Color(1.0, 0.96, 0.9, 0.18), 1.4)

	# Тёплый свет, выплёскивающийся на пол.
	var spill_a: float = 0.06 * hover + 0.30 * enter_k
	if spill_a > 0.005:
		var o: Rect2 = opening
		var spread: float = 22.0 + 42.0 * enter_k + 8.0 * hover
		var y0: float = o.end.y
		var y1: float = minf(722.0, y0 + 128.0)
		Art.grad_poly(ci, PackedVector2Array([
			Vector2(o.position.x + o.size.x * 0.18, y0), Vector2(o.end.x - o.size.x * 0.18, y0),
			Vector2(o.end.x + spread, y1), Vector2(o.position.x - spread, y1),
		]), PackedColorArray([
			Color(1.0, 0.85, 0.58, spill_a), Color(1.0, 0.85, 0.58, spill_a),
			Color(1.0, 0.85, 0.58, 0.0), Color(1.0, 0.85, 0.58, 0.0),
		]))
		Art.glow(ci, Vector2(o.get_center().x, y0 + 28.0), 145.0, Color(1.0, 0.84, 0.56, 0.12 * hover + 0.22 * enter_k))

	# Порог.
	var th_col := Color(0.23, 0.15, 0.11) if id != "medical" else Color(0.62, 0.55, 0.45)
	Art.rrect(ci, Rect2(opening.position.x - 5.0, opening.end.y - 2.5, opening.size.x + 10.0, 8.0), th_col, 3.0)
	ci.draw_line(Vector2(opening.position.x, opening.end.y - 1.2), Vector2(opening.end.x, opening.end.y - 1.2), Color(0.90, 0.72, 0.44, 0.5), 1.2)

	# Подсветка-рамка при наведении и во время входа.
	if glow_amt > 0.01:
		var pulse2: float = 0.5 + 0.5 * sin(time * 3.0)
		var ring: Rect2 = frame.grow(10.0 + 2.0 * pulse2 * hover + 4.0 * enter_k)
		var ring_a: float = 0.86 * hover + 0.30 * enter_k
		Art.rrect_outline(ci, ring, Color(accent, ring_a), 2.2 + 1.4 * enter_k, 14.0, 8)
		if hover > 0.02:
			Art.rrect_outline(ci, frame.grow(18.0 + 4.0 * pulse2), Color(accent, 0.24 * hover * (1.0 - 0.5 * pulse2)), 1.3, 18.0, 8)
			_corners(ci, frame.grow(12.0), 21.0, Color(1.0, 0.95, 0.84, 0.88 * hover), 3.2)


static func _corners(ci: CanvasItem, rect: Rect2, length: float, color: Color, width: float) -> void:
	var l: float = rect.position.x
	var t: float = rect.position.y
	var r: float = rect.end.x
	var b: float = rect.end.y
	ci.draw_line(Vector2(l, t + length), Vector2(l, t), color, width, true)
	ci.draw_line(Vector2(l, t), Vector2(l + length, t), color, width, true)
	ci.draw_line(Vector2(r - length, t), Vector2(r, t), color, width, true)
	ci.draw_line(Vector2(r, t), Vector2(r, t + length), color, width, true)
	ci.draw_line(Vector2(l, b - length), Vector2(l, b), color, width, true)
	ci.draw_line(Vector2(l, b), Vector2(l + length, b), color, width, true)
	ci.draw_line(Vector2(r - length, b), Vector2(r, b), color, width, true)
	ci.draw_line(Vector2(r, b), Vector2(r, b - length), color, width, true)


static func _frame_colors(id: String) -> Array:
	if id == "stairs":
		return [Color(0.30, 0.19, 0.135), Color(0.50, 0.35, 0.26), Color(0.17, 0.10, 0.07), Color(0.80, 0.60, 0.35)]
	if id == "locker":
		return [Color(0.41, 0.26, 0.17), Color(0.60, 0.41, 0.29), Color(0.24, 0.14, 0.09), Color(0.84, 0.64, 0.38)]
	return [Color(0.91, 0.87, 0.79), Color(0.99, 0.97, 0.93), Color(0.62, 0.56, 0.47), Color(0.35, 0.56, 0.50)]


static func _draw_frame(ci: CanvasItem, id: String, frame: Rect2) -> void:
	var cols: Array = _frame_colors(id)
	var base: Color = cols[0]
	var hi: Color = cols[1]
	var dark: Color = cols[2]
	var trim: Color = cols[3]

	# Тень рамы на стене.
	Art.rrect(ci, frame.translated(Vector2(6.0, 8.0)), Color(0.08, 0.05, 0.03, 0.25), 10.0)
	# Верхний карниз-наличник.
	var cap := Rect2(frame.position.x - 8.0, frame.position.y - 9.0, frame.size.x + 16.0, 17.0)
	Art.rrect(ci, cap.translated(Vector2(0.0, 4.0)), Color(0.08, 0.05, 0.03, 0.22), 4.5)
	Art.rrect_grad(ci, cap, base.lightened(0.10), base.darkened(0.10), 4.5)
	ci.draw_line(Vector2(cap.position.x + 7.0, cap.position.y + 3.0), Vector2(cap.end.x - 7.0, cap.position.y + 3.0), Color(hi, 0.55), 1.5)
	ci.draw_line(Vector2(cap.position.x + 5.0, cap.end.y - 2.5), Vector2(cap.end.x - 5.0, cap.end.y - 2.5), Color(dark, 0.7), 1.6)
	# Основная рама.
	Art.rrect_grad(ci, frame, base.lightened(0.06), base.darkened(0.14), 9.0)
	Art.rrect_outline(ci, frame, Color(dark, 0.65), 1.5, 9.0)
	Art.rrect_outline(ci, frame.grow(-5.5), Color(trim, 0.50), 1.2, 6.0)
	# Боковые блики.
	ci.draw_line(Vector2(frame.position.x + 8.5, frame.position.y + 18.0), Vector2(frame.position.x + 8.5, frame.end.y - 9.0), Color(hi, 0.34), 2.0)
	ci.draw_line(Vector2(frame.end.x - 8.5, frame.position.y + 18.0), Vector2(frame.end.x - 8.5, frame.end.y - 9.0), Color(dark, 0.32), 2.0)


# ---------------------------------------------------------------------------
#  Комнаты за дверями
# ---------------------------------------------------------------------------

static func _draw_interior(ci: CanvasItem, id: String, r: Rect2) -> void:
	var x: float = r.position.x
	var y: float = r.position.y
	var w: float = r.size.x
	var h: float = r.size.y
	var rt: float = r.end.x
	var b: float = r.end.y

	if id == "stairs":
		# Тёплый лестничный пролёт с окном наверху.
		Art.vgrad(ci, r, Color(0.97, 0.85, 0.64), Color(0.62, 0.38, 0.26))
		Art.glow(ci, Vector2(x + w * 0.65, y + 72.0), 80.0, Color(1.0, 0.9, 0.65, 0.35))
		# Окно на площадке.
		var wr := Rect2(x + w * 0.47, y + 30.0, w * 0.40, 88.0)
		Art.rrect(ci, wr.grow(4.0), Color(0.42, 0.28, 0.20), 4.0)
		Art.vgrad(ci, wr, Color(1.0, 0.95, 0.80), Color(0.97, 0.80, 0.58))
		ci.draw_line(Vector2(wr.get_center().x, wr.position.y + 2.0), Vector2(wr.get_center().x, wr.end.y - 2.0), Color(0.45, 0.30, 0.20), 3.0)
		ci.draw_line(Vector2(wr.position.x + 2.0, wr.get_center().y), Vector2(wr.end.x - 2.0, wr.get_center().y), Color(0.45, 0.30, 0.20), 3.0)
		# Пол внизу.
		Art.vgrad(ci, Rect2(x, b - 54.0, w, 54.0), Color(0.52, 0.32, 0.22), Color(0.33, 0.20, 0.14))
		# Ступени, уходящие вверх и вдаль.
		for i in range(6):
			var inset: float = 18.0 + float(i) * 10.0
			var top: float = b - 46.0 - float(i + 1) * 34.0
			var left: float = x + inset
			var right: float = rt - inset - 8.0
			if right - left < 14.0:
				continue
			Art.vgrad(ci, Rect2(left, top, right - left, 34.0), Color(0.78, 0.55, 0.38), Color(0.56, 0.36, 0.25))
			Art.vgrad(ci, Rect2(left, top, right - left, 12.0), Color(0.97, 0.86, 0.67), Color(0.87, 0.71, 0.50))
			ci.draw_line(Vector2(left, top), Vector2(left, top + 34.0), Color(0.24, 0.14, 0.09, 0.32), 2.0)
			ci.draw_line(Vector2(left, top + 12.0), Vector2(right, top + 12.0), Color(0.24, 0.14, 0.09, 0.28), 1.5)
		# Перила слева и справа.
		for side in [0, 1]:
			var xa: float = x + 13.0 if side == 0 else rt - 13.0
			var xb: float = x + 13.0 + 84.0 if side == 0 else rt - 13.0 - 84.0
			var ya: float = b - 152.0
			var yb: float = b - 284.0
			for j in 4:
				var t: float = (float(j) + 0.5) / 4.0
				var px: float = lerpf(xa, xb, t)
				var py: float = lerpf(ya, yb, t)
				ci.draw_line(Vector2(px, py), Vector2(px, py + 56.0), Color(0.22, 0.15, 0.11, 0.82), 2.6)
			ci.draw_line(Vector2(xa, ya), Vector2(xb, yb), Color(0.24, 0.15, 0.10), 7.0, true)
			ci.draw_line(Vector2(xa, ya - 2.0), Vector2(xb, yb - 2.0), Color(0.78, 0.54, 0.35), 2.4, true)
		# Верхняя световая дымка и тень у порога.
		Art.vgrad(ci, Rect2(x, y, w, 85.0), Color(1.0, 0.90, 0.66, 0.30), Color(1.0, 0.90, 0.66, 0.0))
		Art.vgrad(ci, Rect2(x, b - 30.0, w, 30.0), Color(0.08, 0.04, 0.02, 0.0), Color(0.08, 0.04, 0.02, 0.38))

	elif id == "locker":
		# Гардероб: тёплая стена, ряд пальто на вешалках и скамейка.
		Art.vgrad(ci, r, Color(0.88, 0.69, 0.47), Color(0.55, 0.34, 0.23))
		Art.vgrad(ci, Rect2(x, y, w, 110.0), Color(1.0, 0.89, 0.67, 0.34), Color(1.0, 0.89, 0.67, 0.0))
		Art.vgrad(ci, Rect2(x, b - 60.0, w, 60.0), Color(0.43, 0.28, 0.19), Color(0.29, 0.18, 0.12))
		# Перекладина.
		ci.draw_rect(Rect2(x + 10.0, y + 88.0, w - 20.0, 8.0), Color(0.39, 0.24, 0.15))
		ci.draw_line(Vector2(x + 12.0, y + 89.5), Vector2(rt - 12.0, y + 89.5), Color(0.82, 0.60, 0.38), 1.6)
		var cols: Array = [
			[Color(0.19, 0.31, 0.42), Color(0.12, 0.21, 0.30)],
			[Color(0.79, 0.56, 0.24), Color(0.60, 0.40, 0.16)],
			[Color(0.52, 0.22, 0.24), Color(0.37, 0.14, 0.17)],
			[Color(0.37, 0.44, 0.29), Color(0.25, 0.32, 0.20)],
			[Color(0.27, 0.38, 0.50), Color(0.18, 0.27, 0.38)],
			[Color(0.67, 0.36, 0.38), Color(0.50, 0.24, 0.27)],
			[Color(0.50, 0.44, 0.40), Color(0.36, 0.30, 0.27)],
			[Color(0.78, 0.62, 0.32), Color(0.58, 0.43, 0.21)],
		]
		var n: int = cols.size()
		for i in n:
			var frac: float = 0.09 + 0.82 * float(i) / float(n - 1)
			var cx: float = x + w * frac
			var cw: float = w * 0.145
			var top: float = y + 98.0
			var bot: float = b - 72.0 - 6.0 * sin(float(i) * 1.9)
			var pair: Array = cols[i]
			var c1: Color = pair[0]
			var c2: Color = pair[1]
			# Крючок.
			ci.draw_line(Vector2(cx, y + 90.0), Vector2(cx, top + 4.0), Color(0.24, 0.17, 0.12), 3.0)
			ci.draw_arc(Vector2(cx, top + 3.0), 4.0, 0.0, PI, 6, Color(0.24, 0.17, 0.12), 2.4, true)
			# Пальто.
			var pts := PackedVector2Array([
				Vector2(cx - cw * 0.16, top), Vector2(cx - cw * 0.52, top + 18.0),
				Vector2(cx - cw * 0.56, bot), Vector2(cx + cw * 0.56, bot),
				Vector2(cx + cw * 0.52, top + 18.0), Vector2(cx + cw * 0.16, top),
			])
			Art.grad_poly(ci, pts, PackedColorArray([c1, c1.lightened(0.06), c2, c2, c1.lightened(0.06), c1]))
			Art.outline(ci, pts, Color(c2, 0.75), 1.3)
			# Воротник и лацканы.
			Art.poly(ci, PackedVector2Array([Vector2(cx - cw * 0.2, top + 2.0), Vector2(cx, top + 24.0), Vector2(cx + cw * 0.2, top + 2.0), Vector2(cx, top + 10.0)]), c2.darkened(0.12))
			ci.draw_line(Vector2(cx, top + 24.0), Vector2(cx, bot - 4.0), Color(0.0, 0.0, 0.0, 0.18), 1.4)
			# Пуговицы.
			for j in 3:
				ci.draw_circle(Vector2(cx + 2.5, top + 44.0 + float(j) * 24.0), 2.0, Color(0.95, 0.82, 0.55, 0.7))
			# Рукав-блик.
			ci.draw_line(Vector2(cx - cw * 0.38, top + 26.0), Vector2(cx - cw * 0.42, bot - 12.0), Color(1.0, 1.0, 1.0, 0.10), 3.0)
		# Скамейка.
		Art.rrect_grad(ci, Rect2(x + 12.0, b - 48.0, w - 24.0, 12.0), Color(0.69, 0.47, 0.30), Color(0.45, 0.29, 0.19), 4.0)
		ci.draw_line(Vector2(x + 16.0, b - 45.5), Vector2(rt - 16.0, b - 45.5), Color(0.95, 0.75, 0.52, 0.45), 1.3)
		for xx in [x + 26.0, rt - 26.0]:
			ci.draw_line(Vector2(xx, b - 37.0), Vector2(xx, b - 4.0), Color(0.25, 0.16, 0.11), 4.0)
		# Лёгкая тень у входа.
		Art.hgrad(ci, Rect2(x, y, 26.0, h), Color(0.06, 0.03, 0.02, 0.35), Color(0.06, 0.03, 0.02, 0.0))

	else:
		# Медблок: светлый коридор и дверь кабинета с зелёным крестом.
		Art.vgrad(ci, r, Color(0.93, 0.97, 0.94), Color(0.66, 0.82, 0.77))
		Art.glow(ci, Vector2(x + w * 0.56, y + 28.0), 80.0, Color(0.95, 1.0, 0.97, 0.45))
		# Потолочный светильник.
		Art.rrect(ci, Rect2(x + w * 0.46, y + 12.0, w * 0.28, 6.0), Color(1.0, 1.0, 0.98, 0.9), 3.0)
		# Пол.
		Art.vgrad(ci, Rect2(x, b - 58.0, w, 58.0), Color(0.82, 0.91, 0.87), Color(0.60, 0.76, 0.70))
		ci.draw_line(Vector2(x, b - 58.0), Vector2(rt, b - 58.0), Color(0.33, 0.50, 0.45, 0.4), 1.5)
		# Дверь кабинета (смещена вправо — её видно, когда полотно открыто).
		var dx: float = x + w * 0.42
		var dw: float = w * 0.40
		var dy: float = y + 44.0
		var dh: float = h - 44.0 - 52.0
		Art.rrect(ci, Rect2(dx - 4.0, dy - 4.0, dw + 8.0, dh + 6.0), Color(0.55, 0.72, 0.66), 4.0)
		Art.vgrad(ci, Rect2(dx, dy, dw, dh), Color(0.98, 0.99, 0.98), Color(0.87, 0.93, 0.90))
		ci.draw_line(Vector2(dx + 2.0, dy + 2.0), Vector2(dx + 2.0, dy + dh - 2.0), Color(1.0, 1.0, 1.0, 0.7), 2.0)
		# Стекло с крестом.
		var gl := Rect2(dx + 9.0, dy + 11.0, dw - 18.0, dh * 0.40)
		Art.rrect(ci, gl, Color(0.79, 0.90, 0.86), 3.0)
		Art.rrect_outline(ci, gl, Color(0.48, 0.67, 0.60), 1.5, 3.0)
		Art.cross_icon(ci, gl.get_center(), 10.0, Color(0.25, 0.55, 0.46), 0.42)
		ci.draw_line(Vector2(gl.position.x + 7.0, gl.position.y + 8.0), Vector2(gl.position.x + 16.0, gl.position.y + 8.0), Color(1.0, 1.0, 1.0, 0.45), 1.6)
		# Ручка.
		Art.rrect(ci, Rect2(dx + dw - 12.0, dy + dh * 0.60, 5.0, 22.0), Color(0.55, 0.47, 0.35), 2.5)
		# Ростомер на стене слева (частично виден при открытии).
		Art.rrect_grad(ci, Rect2(x + 14.0, y + 42.0, 22.0, h - 92.0), Color(0.99, 0.98, 0.95), Color(0.86, 0.92, 0.88), 5.0)
		for j in 6:
			var ty: float = y + 66.0 + float(j) * 22.0
			ci.draw_line(Vector2(x + 18.0, ty), Vector2(x + 28.0 - (4.0 if j % 2 == 0 else 0.0), ty), Color(0.30, 0.50, 0.44, 0.65), 1.4)
		# Лёгкая тень у входа.
		Art.hgrad(ci, Rect2(x, y, 24.0, h), Color(0.05, 0.09, 0.08, 0.32), Color(0.05, 0.09, 0.08, 0.0))
		Art.vgrad(ci, Rect2(x, b - 20.0, w, 20.0), Color(0.06, 0.10, 0.08, 0.0), Color(0.06, 0.10, 0.08, 0.35))


# ---------------------------------------------------------------------------
#  Дверное полотно в лёгкой псевдо-перспективе
# ---------------------------------------------------------------------------

static func _leaf_quad(r: Rect2, hinge_left: bool, angle: float) -> Array:
	## Возвращает [TL, TR, BR, BL], где TL/BL — сторона петель, TR/BR — свободный край.
	## При открытии внутрь свободный край «уезжает» в глубину проёма и слегка сжимается.
	var length: float = r.size.x
	var top: float = r.position.y
	var bot: float = r.end.y
	var yvp: float = 372.0
	var c: float = cos(angle)
	var s: float = sin(angle)
	var k: float = 1.0 - 0.145 * s
	if hinge_left:
		var hx: float = r.position.x
		var fx: float = hx + length * c
		return [
			Vector2(hx, top),
			Vector2(fx, yvp + (top - yvp) * k),
			Vector2(fx, yvp + (bot - yvp) * k),
			Vector2(hx, bot),
		]
	var hx2: float = r.end.x
	var fx2: float = hx2 - length * c
	return [
		Vector2(hx2, top),
		Vector2(fx2, yvp + (top - yvp) * k),
		Vector2(fx2, yvp + (bot - yvp) * k),
		Vector2(hx2, bot),
	]


static func _q(tl: Vector2, tr: Vector2, br: Vector2, bl: Vector2, u: float, v: float) -> Vector2:
	var top_p: Vector2 = tl.lerp(tr, u)
	var bot_p: Vector2 = bl.lerp(br, u)
	return top_p.lerp(bot_p, v)


static func _quad_pts(tl: Vector2, tr: Vector2, br: Vector2, bl: Vector2, u0: float, v0: float, u1: float, v1: float) -> PackedVector2Array:
	return PackedVector2Array([
		_q(tl, tr, br, bl, u0, v0), _q(tl, tr, br, bl, u1, v0),
		_q(tl, tr, br, bl, u1, v1), _q(tl, tr, br, bl, u0, v1),
	])


static func _panel(ci: CanvasItem, tl: Vector2, tr: Vector2, br: Vector2, bl: Vector2, u0: float, v0: float, u1: float, v1: float, fill: Color, line: Color, lw: float, line_a: float = 1.0) -> PackedVector2Array:
	var pts: PackedVector2Array = _quad_pts(tl, tr, br, bl, u0, v0, u1, v1)
	ci.draw_colored_polygon(pts, fill)
	Art.outline(ci, pts, Color(line, line_a), lw)
	return pts


static func _leaf_palette(id: String) -> Dictionary:
	if id == "stairs":
		return {
			"a": Color(0.24, 0.44, 0.48), "b": Color(0.13, 0.29, 0.33),
			"glass_hi": Color(0.58, 0.75, 0.74), "glass_lo": Color(0.28, 0.48, 0.51),
			"glass_frame": Color(0.11, 0.23, 0.26), "glass_light": Color(0.87, 0.96, 0.93, 0.34),
			"panel": Color(0.13, 0.29, 0.33), "panel_line": Color(0.37, 0.61, 0.64),
			"handle": Color(0.94, 0.79, 0.49), "handle_dark": Color(0.53, 0.38, 0.19),
			"plate": Color(0.85, 0.68, 0.40),
		}
	if id == "locker":
		return {
			"a": Color(0.69, 0.45, 0.29), "b": Color(0.48, 0.29, 0.18),
			"glass_hi": Color(0.90, 0.77, 0.57), "glass_lo": Color(0.74, 0.55, 0.35),
			"glass_frame": Color(0.40, 0.25, 0.15), "glass_light": Color(1.0, 0.95, 0.82, 0.34),
			"panel": Color(0.53, 0.33, 0.19), "panel_line": Color(0.83, 0.61, 0.42),
			"handle": Color(0.95, 0.81, 0.53), "handle_dark": Color(0.52, 0.34, 0.18),
			"plate": Color(0.86, 0.67, 0.38),
		}
	return {
		"a": Color(0.52, 0.73, 0.67), "b": Color(0.33, 0.55, 0.49),
		"glass_hi": Color(0.90, 0.96, 0.93), "glass_lo": Color(0.69, 0.84, 0.79),
		"glass_frame": Color(0.30, 0.51, 0.46), "glass_light": Color(1.0, 1.0, 1.0, 0.45),
		"panel": Color(0.35, 0.57, 0.51), "panel_line": Color(0.67, 0.83, 0.77),
		"handle": Color(0.95, 0.89, 0.76), "handle_dark": Color(0.32, 0.48, 0.43),
		"plate": Color(0.91, 0.86, 0.75),
	}


static func _draw_leaf(ci: CanvasItem, id: String, tl: Vector2, tr: Vector2, br: Vector2, bl: Vector2, angle: float) -> void:
	var p: Dictionary = _leaf_palette(id)
	var a: Color = p["a"]
	var b: Color = p["b"]
	var g_hi: Color = p["glass_hi"]
	var g_lo: Color = p["glass_lo"]
	var g_frame: Color = p["glass_frame"]
	var g_light: Color = p["glass_light"]
	var panel_c: Color = p["panel"]
	var panel_l: Color = p["panel_line"]
	var handle_c: Color = p["handle"]
	var handle_d: Color = p["handle_dark"]
	var plate_c: Color = p["plate"]

	# Основа полотна с мягким градиентом от петель к свободному краю.
	ci.draw_polygon(PackedVector2Array([tl, tr, br, bl]), PackedColorArray([a, b, b.darkened(0.10), a.darkened(0.06)]))
	# Торец полотна (виден при открытии).
	if absf(angle) > 0.04:
		var th: float = 2.2 + 3.0 * sin(minf(absf(angle), 1.2))
		var edge_c := Color(b.darkened(0.35), 0.85)
		ci.draw_line(tr, br, edge_c, th, true)

	# Тонкая рамка-филёнка по периметру.
	Art.outline(ci, _quad_pts(tl, tr, br, bl, 0.045, 0.022, 0.955, 0.978), Color(a.lightened(0.28), 0.34), 1.3)

	# Верхняя стеклянная филёнка.
	var gu0: float = 0.16
	var gv0: float = 0.065
	var gu1: float = 0.84
	var gv1: float = 0.43
	_panel(ci, tl, tr, br, bl, gu0, gv0, gu1, gv1, g_lo, g_frame, 2.8)
	# Блик-«клин» на стекле.
	Art.poly(ci, PackedVector2Array([
		_q(tl, tr, br, bl, gu0 + 0.035, gv0 + 0.024),
		_q(tl, tr, br, bl, gu0 + 0.30, gv0 + 0.024),
		_q(tl, tr, br, bl, gu0 + 0.035, gv1 - 0.05),
	]), Color(g_hi, 0.52))
	Art.poly(ci, PackedVector2Array([
		_q(tl, tr, br, bl, gu1 - 0.26, gv0 + 0.03),
		_q(tl, tr, br, bl, gu1 - 0.035, gv0 + 0.03),
		_q(tl, tr, br, bl, gu1 - 0.035, gv1 - 0.055),
	]), Color(g_light, 0.55))
	Art.outline(ci, _quad_pts(tl, tr, br, bl, gu0 + 0.03, gv0 + 0.022, gu1 - 0.03, gv1 - 0.026), Color(g_frame.lightened(0.2), 0.35), 1.1)

	if id == "medical":
		# Зелёный крест на стекле.
		var cc := Color(0.22, 0.52, 0.43, 0.92)
		var arm: float = 0.105
		var cv: float = 0.2475
		ci.draw_line(_q(tl, tr, br, bl, 0.5 - arm, cv), _q(tl, tr, br, bl, 0.5 + arm, cv), cc, 4.6, true)
		ci.draw_line(_q(tl, tr, br, bl, 0.5, cv - 0.085), _q(tl, tr, br, bl, 0.5, cv + 0.085), cc, 4.6, true)
	elif id == "locker":
		# Маленькая морозная звёздочка-гравировка.
		var sc := _q(tl, tr, br, bl, 0.5, 0.25)
		Art.sparkle(ci, sc, 7.0, Color(1.0, 0.96, 0.85, 0.55))

	# Две нижние филёнки.
	_panel(ci, tl, tr, br, bl, 0.16, 0.505, 0.84, 0.665, panel_c, Color(panel_l, 0.85), 1.6)
	_panel(ci, tl, tr, br, bl, 0.16, 0.715, 0.84, 0.925, panel_c, Color(panel_l, 0.85), 1.6)
	# Внутренние блики филёнок.
	ci.draw_line(_q(tl, tr, br, bl, 0.18, 0.52), _q(tl, tr, br, bl, 0.82, 0.52), Color(panel_l, 0.28), 1.2, true)
	ci.draw_line(_q(tl, tr, br, bl, 0.18, 0.73), _q(tl, tr, br, bl, 0.82, 0.73), Color(panel_l, 0.28), 1.2, true)
	# Блик на нижней части полотна.
	Art.poly(ci, PackedVector2Array([
		_q(tl, tr, br, bl, 0.06, 0.06), _q(tl, tr, br, bl, 0.10, 0.06),
		_q(tl, tr, br, bl, 0.10, 0.94), _q(tl, tr, br, bl, 0.06, 0.94),
	]), Color(1.0, 1.0, 1.0, 0.07))

	# Латунная накладка на нижней филёнке.
	var pu0: float = 0.35
	var pu1: float = 0.65
	var pv0: float = 0.765
	var pv1: float = 0.825
	_panel(ci, tl, tr, br, bl, pu0, pv0, pu1, pv1, plate_c, plate_c.darkened(0.35), 1.2)
	var slot0 := _q(tl, tr, br, bl, pu0 + 0.04, (pv0 + pv1) * 0.5)
	var slot1 := _q(tl, tr, br, bl, pu1 - 0.04, (pv0 + pv1) * 0.5)
	ci.draw_line(slot0, slot1, Color(plate_c.darkened(0.48), 0.7), 1.6, true)

	# Ручка и замочная скважина у свободного края.
	var hu: float = 0.86
	var hp0 := _q(tl, tr, br, bl, hu, 0.485)
	var hp1 := _q(tl, tr, br, bl, hu, 0.575)
	ci.draw_line(hp0 + Vector2(2.0, 2.0), hp1 + Vector2(2.0, 2.0), Color(0.0, 0.0, 0.0, 0.28), 5.2, true)
	Art.rounded_line(ci, hp0, hp1, handle_d, 5.2)
	Art.rounded_line(ci, hp0, hp1, handle_c, 3.4)
	ci.draw_circle(hp0, 3.2, handle_c.lightened(0.18))
	ci.draw_arc(hp0, 3.2, PI * 0.2, PI * 1.1, 8, Color(handle_d, 0.6), 1.2, true)
	var kc := _q(tl, tr, br, bl, hu, 0.628)
	ci.draw_circle(kc, 3.4, handle_d.darkened(0.08))
	ci.draw_circle(kc, 1.3, handle_c.darkened(0.05))

	# Тень у пола на полотне.
	Art.poly(ci, PackedVector2Array([
		_q(tl, tr, br, bl, 0.0, 0.955), _q(tl, tr, br, bl, 1.0, 0.955),
		_q(tl, tr, br, bl, 1.0, 1.0), _q(tl, tr, br, bl, 0.0, 1.0),
	]), Color(0.06, 0.03, 0.02, 0.22))
