class_name LobbyArt
extends RefCounted
## Статичная «отрисовка» школьного фойе: стены, пол, окна, декор, таблички.
## Двери и анимация открытия живут в LobbyDoors.

const DOORS := {
	"stairs": {
		"frame": Rect2(110.0, 212.0, 214.0, 330.0),
		"opening": Rect2(126.0, 228.0, 182.0, 310.0),
		"sign": Rect2(113.0, 152.0, 208.0, 44.0),
		"text": "ЛЕСТНИЦА",
		"font_size": 17,
		"icon": "stairs",
		"hinge": "left",
		"double": false,
		"angle": 1.24,
		"accent": Color(0.98, 0.81, 0.50),
		"hint_title": "Лестница",
		"hint_text": "Наверх, к учебным кабинетам",
		"swatch": Color(0.25, 0.43, 0.47),
	},
	"locker": {
		"frame": Rect2(518.0, 234.0, 254.0, 308.0),
		"opening": Rect2(533.0, 250.0, 224.0, 288.0),
		"sign": Rect2(517.0, 170.0, 256.0, 44.0),
		"text": "РАЗДЕВАЛКА",
		"font_size": 17,
		"icon": "hanger",
		"hinge": "double",
		"double": true,
		"angle": 1.3,
		"accent": Color(0.98, 0.78, 0.47),
		"hint_title": "Раздевалка",
		"hint_text": "Оставить пальто и переобуться",
		"swatch": Color(0.62, 0.39, 0.24),
	},
	"medical": {
		"frame": Rect2(960.0, 212.0, 222.0, 330.0),
		"opening": Rect2(976.0, 228.0, 190.0, 310.0),
		"sign": Rect2(941.0, 152.0, 260.0, 44.0),
		"text": "МЕДИЦИНСКИЙ БЛОК",
		"font_size": 16,
		"icon": "cross",
		"hinge": "right",
		"double": false,
		"angle": 1.24,
		"accent": Color(0.72, 0.93, 0.82),
		"hint_title": "Мед. блок",
		"hint_text": "Медпункт и кабинет врача",
		"swatch": Color(0.39, 0.62, 0.55),
	},
}
const DOOR_ORDER := ["stairs", "locker", "medical"]

const WINDOWS := [Rect2(337.0, 166.0, 156.0, 248.0), Rect2(788.0, 166.0, 156.0, 248.0)]
const FLOOR_Y := 532.0
const WAINSCOT_Y := 418.0
const VP := Vector2(645.0, 452.0)


static func draw_room(ci: CanvasItem, time: float, hovers: Dictionary) -> void:
	_draw_wall(ci)
	_draw_floor(ci)
	_draw_windows(ci)
	_draw_light_rays(ci)
	_draw_lamp_glows(ci, time)
	_draw_decor(ci, time)
	_draw_mats(ci)
	_draw_signs(ci, time, hovers)


# ---------------------------------------------------------------------------
#  Стена, плинтус, паркет
# ---------------------------------------------------------------------------

static func _draw_wall(ci: CanvasItem) -> void:
	# Потолок.
	Art.vgrad(ci, Rect2(0.0, 0.0, 1280.0, 84.0), Color(0.70, 0.61, 0.50), Color(0.89, 0.82, 0.71))
	ci.draw_line(Vector2(0.0, 28.0), Vector2(1280.0, 28.0), Color(0.2, 0.15, 0.1, 0.10), 1.0)
	for x in range(0, 1280, 160):
		ci.draw_line(Vector2(float(x) + 40.0, 0.0), Vector2(float(x) + 40.0, 28.0), Color(0.2, 0.15, 0.1, 0.07), 1.0)

	# Карниз с дентилями.
	Art.vgrad(ci, Rect2(0.0, 70.0, 1280.0, 14.0), Color(0.25, 0.17, 0.12), Color(0.25, 0.17, 0.12, 0.0))
	Art.vgrad(ci, Rect2(0.0, 80.0, 1280.0, 17.0), Color(0.99, 0.95, 0.89), Color(0.89, 0.81, 0.70))
	for x in range(8, 1280, 26):
		ci.draw_rect(Rect2(float(x), 84.0, 12.0, 8.0), Color(0.80, 0.71, 0.59, 0.55))
	Art.vgrad(ci, Rect2(0.0, 97.0, 1280.0, 13.0), Color(0.20, 0.13, 0.09, 0.28), Color(0.20, 0.13, 0.09, 0.0))

	# Основная стена.
	Art.vgrad(ci, Rect2(0.0, 108.0, 1280.0, 312.0), Color(0.957, 0.914, 0.843), Color(0.914, 0.847, 0.745))
	for x in range(18, 1280, 38):
		ci.draw_line(Vector2(float(x), 110.0), Vector2(float(x), 418.0), Color(0.45, 0.32, 0.20, 0.032), 1.0)
	# Тёплые блики от окон на стене.
	Art.hgrad(ci, Rect2(300.0, 110.0, 280.0, 308.0), Color(1.0, 0.86, 0.65, 0.0), Color(1.0, 0.86, 0.65, 0.10))
	Art.hgrad(ci, Rect2(750.0, 110.0, 280.0, 308.0), Color(1.0, 0.86, 0.65, 0.0), Color(1.0, 0.86, 0.65, 0.10))
	# Боковые затемнения.
	Art.hgrad(ci, Rect2(0.0, 108.0, 90.0, 424.0), Color(0.10, 0.06, 0.04, 0.24), Color(0.10, 0.06, 0.04, 0.0))
	Art.hgrad(ci, Rect2(1190.0, 108.0, 90.0, 424.0), Color(0.10, 0.06, 0.04, 0.0), Color(0.10, 0.06, 0.04, 0.24))

	# Панели-филёнки на стене (тонкие, почти незаметные).
	for panel in [Rect2(334.0, 126.0, 162.0, 286.0), Rect2(785.0, 126.0, 162.0, 286.0), Rect2(16.0, 126.0, 78.0, 286.0), Rect2(1186.0, 126.0, 78.0, 286.0)]:
		Art.rrect_outline(ci, panel, Color(0.48, 0.34, 0.22, 0.13), 1.2, 6.0)
		Art.rrect_outline(ci, panel.grow(-4.0), Color(1.0, 0.97, 0.91, 0.26), 1.0, 5.0)

	# Деревянная панель-вагонка.
	Art.vgrad(ci, Rect2(0.0, WAINSCOT_Y, 1280.0, 114.0), Color(0.71, 0.38, 0.25), Color(0.58, 0.28, 0.18))
	for x in range(22, 1280, 78):
		ci.draw_line(Vector2(float(x), WAINSCOT_Y + 18.0), Vector2(float(x), 524.0), Color(0.20, 0.08, 0.04, 0.20), 1.6)
		ci.draw_line(Vector2(float(x) + 2.0, WAINSCOT_Y + 18.0), Vector2(float(x) + 2.0, 524.0), Color(1.0, 0.78, 0.62, 0.08), 1.0)
	# Верхний поручень вагонки.
	Art.vgrad(ci, Rect2(0.0, WAINSCOT_Y - 7.0, 1280.0, 12.0), Color(0.90, 0.64, 0.46), Color(0.78, 0.47, 0.31))
	ci.draw_line(Vector2(0.0, WAINSCOT_Y - 5.0), Vector2(1280.0, WAINSCOT_Y - 5.0), Color(1.0, 0.86, 0.72, 0.5), 1.2)
	Art.vgrad(ci, Rect2(0.0, WAINSCOT_Y + 5.0, 1280.0, 15.0), Color(0.14, 0.06, 0.03, 0.30), Color(0.14, 0.06, 0.03, 0.0))

	# Плинтус.
	Art.vgrad(ci, Rect2(0.0, 523.0, 1280.0, 13.0), Color(0.36, 0.23, 0.16), Color(0.24, 0.14, 0.09))
	ci.draw_line(Vector2(0.0, 524.0), Vector2(1280.0, 524.0), Color(0.72, 0.50, 0.36, 0.55), 1.2)


static func _floor_x(col: float, y: float) -> float:
	return VP.x + col * 104.0 * ((y - VP.y) / (720.0 - VP.y))


static func _draw_floor(ci: CanvasItem) -> void:
	var rows: Array[float] = [534.0, 547.0, 563.5, 583.5, 607.5, 636.0, 671.5, 720.0]
	for row in range(rows.size() - 1):
		var yt: float = rows[row]
		var yb: float = rows[row + 1]
		for col in range(-18, 18):
			var light: bool = posmod(row + col, 2) == 0
			var base: Color = Color(0.855, 0.745, 0.60) if light else Color(0.655, 0.36, 0.25)
			var n: float = sin(float(row) * 12.9898 + float(col) * 78.233) * 0.5 + 0.5
			var c: Color = base.lightened(0.035 * n).darkened(0.045 * (1.0 - n))
			var pts := PackedVector2Array([
				Vector2(_floor_x(float(col), yt), yt),
				Vector2(_floor_x(float(col + 1), yt), yt),
				Vector2(_floor_x(float(col + 1), yb), yb),
				Vector2(_floor_x(float(col), yb), yb),
			])
			if pts[1].x < -20.0 or pts[0].x > 1300.0:
				continue
			ci.draw_colored_polygon(pts, c)
	# Лёгкие блики и глубина.
	Art.vgrad(ci, Rect2(0.0, 534.0, 1280.0, 186.0), Color(0.12, 0.07, 0.04, 0.0), Color(0.08, 0.045, 0.03, 0.30))
	Art.glow(ci, Vector2(415.0, 590.0), 190.0, Color(1.0, 0.80, 0.52, 0.11))
	Art.glow(ci, Vector2(866.0, 590.0), 190.0, Color(1.0, 0.80, 0.52, 0.11))
	Art.glow(ci, Vector2(645.0, 570.0), 230.0, Color(1.0, 0.78, 0.50, 0.07))
	# Горизонтальные швы чуть заметнее.
	for y in rows:
		ci.draw_line(Vector2(0.0, y), Vector2(1280.0, y), Color(0.2, 0.1, 0.06, 0.12), 1.0)


# ---------------------------------------------------------------------------
#  Окна с вечерним небом
# ---------------------------------------------------------------------------

static func _draw_windows(ci: CanvasItem) -> void:
	for w in WINDOWS:
		_draw_one_window(ci, w)


static func _draw_one_window(ci: CanvasItem, outer: Rect2) -> void:
	var rr: float = outer.size.x * 0.5
	var inner := Rect2(outer.position.x + 10.0, outer.position.y + 13.0, outer.size.x - 20.0, outer.size.y - 24.0)
	var icx: float = inner.get_center().x

	# Тень от наличника.
	Art.top_arch_grad(ci, outer.translated(Vector2(6.0, 7.0)), Color(0.16, 0.10, 0.06, 0.28), Color(0.16, 0.10, 0.06, 0.18), rr)
	# Наличник.
	Art.top_arch_grad(ci, outer, Color(0.99, 0.95, 0.88), Color(0.87, 0.78, 0.65), rr)
	Art.outline(ci, Art.top_arch_points(outer, rr), Color(0.40, 0.27, 0.17, 0.45), 1.6)
	Art.outline(ci, Art.top_arch_points(outer.grow(-4.0), rr - 4.0), Color(0.62, 0.48, 0.34, 0.35), 1.1)

	# Небо в стекле.
	Art.top_arch_grad(ci, inner, Color(0.95, 0.72, 0.56), Color(0.97, 0.88, 0.76), rr - 10.0)
	# Дымка у горизонта.
	Art.vgrad(ci, Rect2(inner.position.x + 2.0, inner.position.y + 104.0, inner.size.x - 4.0, inner.size.y - 104.0), Color(0.76, 0.83, 0.84, 0.0), Color(0.72, 0.82, 0.84, 0.62))

	# Облака.
	var c1 := Color(1.0, 0.88, 0.82, 0.62)
	var c2 := Color(1.0, 0.79, 0.70, 0.44)
	Art.ellipse(ci, Vector2(icx - 22.0, inner.position.y + 82.0), 34.0, 10.0, c1)
	Art.ellipse(ci, Vector2(icx - 2.0, inner.position.y + 75.0), 26.0, 11.0, c1)
	Art.ellipse(ci, Vector2(icx + 25.0, inner.position.y + 90.0), 32.0, 9.0, c2)
	Art.ellipse(ci, Vector2(icx + 14.0, inner.position.y + 50.0), 20.0, 6.0, Color(1.0, 0.90, 0.86, 0.38))

	# Солнце у горизонта.
	var sun_c := Vector2(icx + 24.0, inner.position.y + 118.0)
	Art.glow(ci, sun_c, 52.0, Color(1.0, 0.86, 0.62, 0.65))
	ci.draw_circle(sun_c, 9.0, Color(1.0, 0.95, 0.82, 0.92))

	# Деревья за окном (строго в границах стекла).
	var gy: float = inner.end.y
	var bx0: float = inner.position.x
	var bx1: float = inner.end.x
	Art.ellipse(ci, Vector2(bx0 + 30.0, gy - 28.0), 26.0, 40.0, Color(0.24, 0.35, 0.30))
	Art.ellipse(ci, Vector2(bx0 + 55.0, gy - 16.0), 25.0, 32.0, Color(0.30, 0.43, 0.36))
	Art.ellipse(ci, Vector2(bx1 - 32.0, gy - 24.0), 28.0, 38.0, Color(0.21, 0.32, 0.28))
	Art.ellipse(ci, Vector2(bx1 - 60.0, gy - 12.0), 24.0, 26.0, Color(0.33, 0.45, 0.37))
	Art.ellipse(ci, Vector2(icx + 6.0, gy - 8.0), 20.0, 20.0, Color(0.36, 0.46, 0.37, 0.9))
	Art.ellipse(ci, Vector2(bx0 + 40.0, gy - 42.0), 11.0, 20.0, Color(0.44, 0.58, 0.46, 0.65))
	Art.ellipse(ci, Vector2(bx1 - 40.0, gy - 38.0), 12.0, 22.0, Color(0.42, 0.56, 0.44, 0.55))

	# Створки и переплёты.
	var bar := Color(0.95, 0.90, 0.81)
	var bar_sh := Color(0.25, 0.16, 0.10, 0.30)
	var y1: float = inner.position.y + 112.0
	var y2: float = inner.position.y + 160.0
	ci.draw_line(Vector2(inner.position.x, y1 + 2.0), Vector2(inner.end.x, y1 + 2.0), bar_sh, 7.0)
	ci.draw_line(Vector2(inner.position.x, y1), Vector2(inner.end.x, y1), bar, 6.0)
	ci.draw_line(Vector2(inner.position.x, y2 + 2.0), Vector2(inner.end.x, y2 + 2.0), bar_sh, 6.0)
	ci.draw_line(Vector2(inner.position.x, y2), Vector2(inner.end.x, y2), bar, 5.0)
	ci.draw_line(Vector2(icx + 2.0, inner.position.y + 4.0), Vector2(icx + 2.0, gy), bar_sh, 7.0)
	ci.draw_line(Vector2(icx, inner.position.y + 4.0), Vector2(icx, gy), bar, 6.0)
	ci.draw_line(Vector2(icx - 2.0, inner.position.y + 8.0), Vector2(icx - 2.0, gy - 2.0), Color(1.0, 0.97, 0.9, 0.5), 1.2)

	# Лёгкие занавески по краям стекла.
	var curt := Color(1.0, 0.95, 0.86, 0.60)
	var curt_d := Color(0.72, 0.58, 0.44, 0.22)
	Art.poly(ci, PackedVector2Array([
		Vector2(bx0, gy), Vector2(bx0, inner.position.y + 48.0),
		Vector2(bx0 + 26.0, inner.position.y + 70.0), Vector2(bx0 + 16.0, inner.position.y + 128.0),
		Vector2(bx0 + 28.0, gy),
	]), curt)
	ci.draw_line(Vector2(bx0 + 12.0, inner.position.y + 66.0), Vector2(bx0 + 8.0, inner.position.y + 126.0), curt_d, 1.6)
	Art.poly(ci, PackedVector2Array([
		Vector2(bx1, gy), Vector2(bx1, inner.position.y + 48.0),
		Vector2(bx1 - 26.0, inner.position.y + 70.0), Vector2(bx1 - 16.0, inner.position.y + 128.0),
		Vector2(bx1 - 28.0, gy),
	]), curt)
	ci.draw_line(Vector2(bx1 - 12.0, inner.position.y + 66.0), Vector2(bx1 - 8.0, inner.position.y + 126.0), curt_d, 1.6)

	# Блик на стекле.
	ci.draw_line(Vector2(inner.position.x + 22.0, inner.position.y + 74.0), Vector2(inner.position.x + 42.0, inner.position.y + 46.0), Color(1.0, 1.0, 1.0, 0.11), 3.0, true)

	# Подоконник.
	Art.vgrad(ci, Rect2(outer.position.x - 13.0, 417.0, outer.size.x + 26.0, 10.0), Color(0.12, 0.07, 0.04, 0.34), Color(0.12, 0.07, 0.04, 0.0))
	Art.vgrad(ci, Rect2(outer.position.x - 11.0, 407.0, outer.size.x + 22.0, 12.0), Color(0.99, 0.95, 0.88), Color(0.84, 0.74, 0.62))
	Art.rrect_outline(ci, Rect2(outer.position.x - 11.0, 407.0, outer.size.x + 22.0, 12.0), Color(0.40, 0.27, 0.17, 0.35), 1.0, 3.0)
	ci.draw_line(Vector2(outer.position.x - 6.0, 409.0), Vector2(outer.end.x + 6.0, 409.0), Color(1.0, 0.98, 0.94, 0.6), 1.2)


static func _draw_light_rays(ci: CanvasItem) -> void:
	for w in WINDOWS:
		var x0: float = w.position.x
		var x1: float = w.end.x
		Art.grad_poly(ci, PackedVector2Array([
			Vector2(x0 + 18.0, 402.0), Vector2(x1 - 18.0, 402.0),
			Vector2(x1 + 150.0, 720.0), Vector2(x0 + 20.0, 720.0),
		]), PackedColorArray([
			Color(1.0, 0.86, 0.62, 0.085), Color(1.0, 0.86, 0.62, 0.085),
			Color(1.0, 0.86, 0.62, 0.0), Color(1.0, 0.86, 0.62, 0.0),
		]))


# ---------------------------------------------------------------------------
#  Светильники, часы, растения, скамейка с котом, радиатор
# ---------------------------------------------------------------------------

static func _draw_lamp_glows(ci: CanvasItem, time: float) -> void:
	for x in [415.0, 866.0]:
		var pulse: float = 0.88 + 0.12 * sin(time * 1.35 + x * 0.013)
		Art.glow(ci, Vector2(x, 158.0), 205.0, Color(1.0, 0.80, 0.50, 0.30 * pulse))
		Art.glow(ci, Vector2(x, 146.0), 82.0, Color(1.0, 0.88, 0.64, 0.26 * pulse))


static func _draw_decor(ci: CanvasItem, time: float) -> void:
	_draw_lamps(ci)
	_draw_clock(ci, Vector2(645.0, 134.0), time)
	_draw_plant(ci, Vector2(58.0, 549.0), 0.95, time, 0)
	_draw_plant(ci, Vector2(1222.0, 549.0), 0.95, time, 1)
	_draw_bench_and_cat(ci, time)
	_draw_radiator(ci)


static func _draw_lamps(ci: CanvasItem) -> void:
	for x in [415.0, 866.0]:
		Art.ellipse(ci, Vector2(x, 84.0), 15.0, 5.0, Color(0.28, 0.21, 0.16, 0.85))
		ci.draw_line(Vector2(x, 84.0), Vector2(x, 117.0), Color(0.20, 0.16, 0.13), 2.2, true)
		Art.poly(ci, PackedVector2Array([
			Vector2(x, 114.0), Vector2(x + 22.0, 121.0), Vector2(x + 38.0, 134.0),
			Vector2(x + 45.0, 146.0), Vector2(x - 45.0, 146.0), Vector2(x - 38.0, 134.0),
			Vector2(x - 22.0, 121.0),
		]), Color(0.17, 0.34, 0.33))
		ci.draw_polyline(PackedVector2Array([
			Vector2(x - 3.0, 117.5), Vector2(x - 21.0, 123.0), Vector2(x - 35.0, 134.5), Vector2(x - 41.0, 143.0),
		]), Color(0.40, 0.62, 0.58, 0.8), 3.0, true)
		Art.rrect(ci, Rect2(x - 48.0, 143.5, 96.0, 6.5), Color(0.85, 0.65, 0.36), 3.0)
		ci.draw_line(Vector2(x - 41.0, 145.5), Vector2(x + 41.0, 145.5), Color(1.0, 0.89, 0.64, 0.7), 1.2)
		Art.glow(ci, Vector2(x, 155.0), 28.0, Color(1.0, 0.90, 0.66, 0.85))
		Art.ellipse(ci, Vector2(x, 153.0), 11.0, 7.0, Color(1.0, 0.95, 0.78))
		Art.rrect(ci, Rect2(x - 8.0, 81.5, 16.0, 7.0), Color(0.86, 0.66, 0.38), 2.5)
		ci.draw_line(Vector2(x - 5.0, 83.0), Vector2(x + 5.0, 83.0), Color(1.0, 0.9, 0.68, 0.65), 1.0)


static func _draw_clock(ci: CanvasItem, c: Vector2, time: float) -> void:
	Art.ellipse(ci, c + Vector2(4.0, 5.0), 29.0, 29.0, Color(0.10, 0.06, 0.04, 0.24))
	Art.glow(ci, c, 64.0, Color(1.0, 0.82, 0.54, 0.14))
	ci.draw_circle(c, 28.5, Color(0.27, 0.17, 0.12))
	ci.draw_circle(c, 26.5, Color(0.81, 0.61, 0.33))
	ci.draw_circle(c, 23.5, Color(0.97, 0.93, 0.85))
	Art.ellipse(ci, c + Vector2(0.0, 4.0), 16.0, 12.0, Color(0.75, 0.62, 0.48, 0.18))
	for i in 12:
		var a: float = float(i) * TAU / 12.0 - PI * 0.5
		var major: bool = i % 3 == 0
		var r0: float = 18.0 if major else 19.5
		var r1: float = 22.5
		ci.draw_line(c + Vector2(cos(a), sin(a)) * r0, c + Vector2(cos(a), sin(a)) * r1, Color(0.28, 0.20, 0.15, 0.9), 2.4 if major else 1.4, true)
	# 16:40 плюс идущие секунды — как «после уроков» на титульном экране.
	var secs: float = 16.0 * 3600.0 + 40.0 * 60.0 + 12.0 + time
	var ah: float = (secs / 43200.0) * TAU - PI * 0.5
	var am: float = fposmod(secs, 3600.0) / 3600.0 * TAU - PI * 0.5
	var asec: float = fposmod(secs, 60.0) / 60.0 * TAU - PI * 0.5
	ci.draw_line(c, c + Vector2(cos(ah), sin(ah)) * 12.0, Color(0.20, 0.14, 0.11), 3.6, true)
	ci.draw_line(c, c + Vector2(cos(am), sin(am)) * 17.0, Color(0.20, 0.14, 0.11), 2.4, true)
	ci.draw_line(c + Vector2(cos(ase), sin(ase)) * -3.0, c + Vector2(cos(ase), sin(ase)) * 19.0, Color(0.72, 0.30, 0.19), 1.3, true)
	ci.draw_circle(c, 3.2, Color(0.80, 0.60, 0.32))
	ci.draw_arc(c, 22.5, -2.55, -1.65, 12, Color(1.0, 1.0, 1.0, 0.4), 1.6, true)


static func _draw_plant(ci: CanvasItem, base: Vector2, s: float, time: float, variant: int) -> void:
	var dir: float = -1.0 if variant == 1 else 1.0
	Art.ellipse(ci, Vector2(base.x + 4.0, base.y + 1.0), 38.0 * s, 8.0 * s, Color(0.08, 0.04, 0.02, 0.28))
	var leaf_defs: Array = [
		[0.0, -226.0, 15.0, 32.0, 0.0, 2],
		[-30.0, -205.0, 15.0, 33.0, -0.65, 1], [28.0, -200.0, 15.0, 33.0, 0.6, 0],
		[-45.0, -164.0, 15.0, 32.0, -0.95, 0], [42.0, -158.0, 15.0, 32.0, 0.9, 2],
		[-20.0, -146.0, 16.0, 34.0, -0.35, 2], [18.0, -134.0, 16.0, 32.0, 0.3, 1],
		[-48.0, -112.0, 14.0, 29.0, -1.15, 1], [46.0, -104.0, 14.0, 29.0, 1.1, 0],
		[-10.0, -98.0, 15.0, 31.0, -0.12, 0], [30.0, -76.0, 13.0, 26.0, 0.65, 2],
	]
	var cols: Array[Color] = [Color(0.22, 0.39, 0.31), Color(0.16, 0.32, 0.25), Color(0.32, 0.49, 0.38)]
	var stem_base := Vector2(base.x, base.y - 58.0 * s)
	# Стебли.
	for i in leaf_defs.size():
		var d: Array = leaf_defs[i]
		var sway: float = sin(time * 0.85 + float(i) * 0.6 + float(variant) * 1.7) * 2.6 * s
		var center := Vector2(base.x + float(d[0]) * dir * s + sway, base.y + float(d[1]) * s)
		var toward := center - stem_base
		ci.draw_line(stem_base, stem_base + toward * 0.86, Color(0.26, 0.34, 0.20), 3.4 * s, true)
	# Листья.
	for i in leaf_defs.size():
		var d: Array = leaf_defs[i]
		var idx: int = int(d[5])
		var sway2: float = sin(time * 0.85 + float(i) * 0.6 + float(variant) * 1.7) * 2.6 * s
		var center2 := Vector2(base.x + float(d[0]) * dir * s + sway2, base.y + float(d[1]) * s)
		var rot: float = float(d[4]) * dir + sin(time * 0.7 + float(i) + float(variant)) * 0.025
		var rx: float = float(d[2]) * s
		var ry: float = float(d[3]) * s
		var col: Color = cols[idx]
		Art.ellipse_grad(ci, center2, rx, ry, col.lightened(0.16), col.darkened(0.24), rot)
		var vein_a := center2 + Vector2(0.0, -ry * 0.82).rotated(rot)
		var vein_b := center2 + Vector2(0.0, ry * 0.72).rotated(rot)
		ci.draw_line(vein_a, vein_b, Color(0.72, 0.84, 0.62, 0.28), 1.3 * s, true)
	# Горшок.
	var top_y: float = base.y - 58.0 * s
	Art.grad_poly(ci, PackedVector2Array([
		Vector2(base.x - 23.0 * s, top_y), Vector2(base.x + 23.0 * s, top_y),
		Vector2(base.x + 17.0 * s, base.y), Vector2(base.x - 17.0 * s, base.y),
	]), PackedColorArray([Color(0.79, 0.46, 0.29), Color(0.76, 0.43, 0.27), Color(0.49, 0.23, 0.15), Color(0.52, 0.25, 0.16)]))
	Art.rrect_grad(ci, Rect2(base.x - 26.0 * s, top_y - 8.0 * s, 52.0 * s, 12.0 * s), Color(0.86, 0.56, 0.37), Color(0.69, 0.37, 0.23), 4.0)
	ci.draw_line(Vector2(base.x - 20.0 * s, top_y - 5.0 * s), Vector2(base.x + 14.0 * s, top_y - 5.0 * s), Color(1.0, 0.82, 0.66, 0.42), 1.4)
	ci.draw_line(Vector2(base.x - 14.0 * s, top_y + 14.0 * s), Vector2(base.x - 11.0 * s, base.y - 12.0 * s), Color(1.0, 0.72, 0.52, 0.22), 2.4 * s, true)


static func _draw_bench_and_cat(ci: CanvasItem, time: float) -> void:
	Art.ellipse(ci, Vector2(416.0, 541.0), 90.0, 9.0, Color(0.08, 0.04, 0.02, 0.26))
	# Чугунные ножки-стойки.
	for x in [351.0, 481.0]:
		Art.rounded_line(ci, Vector2(x, 449.0), Vector2(x, 540.0), Color(0.22, 0.17, 0.14), 5.0)
		Art.rounded_line(ci, Vector2(x - 9.0, 540.0), Vector2(x + 9.0, 540.0), Color(0.20, 0.15, 0.12), 5.0)
	# Спинка.
	Art.rrect_grad(ci, Rect2(349.0, 446.0, 134.0, 10.0), Color(0.70, 0.47, 0.30), Color(0.55, 0.35, 0.22), 4.0)
	ci.draw_line(Vector2(354.0, 448.5), Vector2(478.0, 448.5), Color(0.94, 0.72, 0.50, 0.5), 1.3)
	Art.rrect_grad(ci, Rect2(349.0, 460.0, 134.0, 8.0), Color(0.64, 0.42, 0.26), Color(0.50, 0.31, 0.19), 4.0)
	# Сиденье.
	Art.rrect(ci, Rect2(340.0, 491.0, 152.0, 8.0), Color(0.31, 0.21, 0.14, 0.55), 4.0)
	Art.rrect_grad(ci, Rect2(336.0, 478.0, 160.0, 15.0), Color(0.72, 0.49, 0.31), Color(0.54, 0.34, 0.21), 6.0)
	ci.draw_line(Vector2(344.0, 480.2), Vector2(488.0, 480.2), Color(0.98, 0.77, 0.54, 0.55), 1.4)
	for x in [378.0, 416.0, 454.0]:
		ci.draw_line(Vector2(x, 483.0), Vector2(x, 491.0), Color(0.22, 0.12, 0.07, 0.28), 1.2)

	# Рыжий кот спит на скамейке.
	var breathe: float = sin(time * 1.7) * 0.65
	var bcol: Color = Color(0.0, 0.0, 0.0, 0.0)
	Art.ellipse(ci, Vector2(420.0, 480.0), 31.0, 4.5, Color(0.12, 0.06, 0.03, 0.28))
	# Хвост, обнимающий лапы.
	ci.draw_polyline(PackedVector2Array([
		Vector2(442.0, 471.0), Vector2(448.0, 476.0), Vector2(442.0, 482.0), Vector2(427.0, 484.0), Vector2(413.0, 483.5),
	]), Color(0.76, 0.45, 0.22), 5.4, true)
	ci.draw_line(Vector2(414.0, 483.5), Vector2(420.0, 483.5), Color(0.94, 0.74, 0.50), 2.0, true)
	# Тело.
	Art.ellipse_grad(ci, Vector2(419.0, 470.0 - breathe * 0.35), 27.0, 13.5 + breathe * 0.5, Color(0.93, 0.68, 0.41), Color(0.74, 0.45, 0.23))
	# Полоски на спине.
	for i in 3:
		var sx: float = 416.0 + float(i) * 8.0
		ci.draw_arc(Vector2(sx, 470.0), 6.5, -PI * 0.65, -PI * 0.12, 6, Color(0.62, 0.35, 0.16, 0.8), 2.0, true)
	# Лапки.
	Art.ellipse(ci, Vector2(407.0, 478.0), 6.0, 3.2, Color(0.95, 0.78, 0.56))
	Art.ellipse(ci, Vector2(420.0, 479.0), 5.5, 3.0, Color(0.92, 0.73, 0.50))
	# Голова.
	var hc := Vector2(397.0, 466.5 + breathe * 0.25)
	# Уши.
	Art.poly(ci, PackedVector2Array([hc + Vector2(-11.5, -4.0), hc + Vector2(-10.0, -15.0), hc + Vector2(-2.0, -8.5)]), Color(0.85, 0.56, 0.32))
	Art.poly(ci, PackedVector2Array([hc + Vector2(3.0, -9.5), hc + Vector2(10.0, -15.0), hc + Vector2(11.5, -4.0)]), Color(0.85, 0.56, 0.32))
	Art.poly(ci, PackedVector2Array([hc + Vector2(-9.0, -6.5), hc + Vector2(-8.2, -11.8), hc + Vector2(-4.6, -8.3)]), Color(0.91, 0.66, 0.58, 0.85))
	Art.poly(ci, PackedVector2Array([hc + Vector2(5.4, -8.8), hc + Vector2(8.4, -11.8), hc + Vector2(9.2, -6.5)]), Color(0.91, 0.66, 0.58, 0.85))
	Art.ellipse_grad(ci, hc, 12.5, 11.0, Color(0.94, 0.70, 0.44), Color(0.82, 0.54, 0.30))
	# Мордочка.
	Art.ellipse(ci, hc + Vector2(0.3, 3.6), 6.4, 4.4, Color(0.97, 0.86, 0.70))
	Art.poly(ci, PackedVector2Array([hc + Vector2(-1.6, 1.9), hc + Vector2(1.6, 1.9), hc + Vector2(0.0, 3.5)]), Color(0.72, 0.36, 0.30))
	# Закрытые глазки.
	ci.draw_arc(hc + Vector2(-5.0, -0.6), 2.8, 0.25, PI - 0.25, 7, Color(0.36, 0.22, 0.14), 1.5, true)
	ci.draw_arc(hc + Vector2(5.2, -0.6), 2.8, 0.25, PI - 0.25, 7, Color(0.36, 0.22, 0.14), 1.5, true)
	# Усы.
	for d2 in [-1.0, 1.0]:
		ci.draw_line(hc + Vector2(d2 * 4.5, 4.0), hc + Vector2(d2 * 12.0, 3.2), Color(0.98, 0.92, 0.82, 0.55), 1.0, true)
		ci.draw_line(hc + Vector2(d2 * 4.5, 5.0), hc + Vector2(d2 * 11.5, 6.0), Color(0.98, 0.92, 0.82, 0.45), 1.0, true)
	# Полоски на лбу.
	for dx in [-3.2, 0.0, 3.2]:
		ci.draw_line(hc + Vector2(dx, -9.6), hc + Vector2(dx * 0.8, -6.8), Color(0.65, 0.38, 0.18, 0.7), 1.5, true)


static func _draw_radiator(ci: CanvasItem) -> void:
	Art.ellipse(ci, Vector2(868.0, 529.0), 80.0, 7.0, Color(0.08, 0.04, 0.02, 0.24))
	# Труба.
	Art.rrect_grad(ci, Rect2(800.0, 440.0, 136.0, 8.0), Color(0.96, 0.92, 0.85), Color(0.74, 0.67, 0.57), 4.0)
	# Секции.
	for i in 13:
		var x: float = 798.0 + float(i) * 10.7
		Art.rrect_grad(ci, Rect2(x, 446.0, 8.5, 76.0), Color(0.96, 0.92, 0.85), Color(0.69, 0.62, 0.53), 4.2)
		ci.draw_line(Vector2(x + 2.2, 451.0), Vector2(x + 2.2, 517.0), Color(1.0, 0.98, 0.94, 0.5), 1.1)
	for x in [818.0, 920.0]:
		Art.rrect(ci, Rect2(x - 7.0, 518.0, 14.0, 12.0), Color(0.55, 0.48, 0.41), 4.0)


# ---------------------------------------------------------------------------
#  Коврики и таблички
# ---------------------------------------------------------------------------

static func _mat_quad(ci: CanvasItem, top_l: float, top_r: float, bot_l: float, bot_r: float, y_top: float, y_bot: float, top_c: Color, bot_c: Color, border: Color) -> void:
	var pts := PackedVector2Array([
		Vector2(top_l, y_top), Vector2(top_r, y_top), Vector2(bot_r, y_bot), Vector2(bot_l, y_bot),
	])
	# Тень под ковриком.
	Art.poly(ci, PackedVector2Array([
		Vector2(top_l - 3.0, y_top + 4.0), Vector2(top_r + 3.0, y_top + 4.0),
		Vector2(bot_r + 5.0, y_bot + 5.0), Vector2(bot_l - 5.0, y_bot + 5.0),
	]), Color(0.06, 0.035, 0.02, 0.22))
	Art.grad_poly(ci, pts, PackedColorArray([top_c, top_c, bot_c, bot_c]))
	Art.outline(ci, pts, border, 2.0)
	# Внутренняя рамка.
	var inset: float = 0.1
	var inner := PackedVector2Array([
		Vector2(lerpf(top_l, top_r, inset), y_top + (y_bot - y_top) * 0.16),
		Vector2(lerpf(top_l, top_r, 1.0 - inset), y_top + (y_bot - y_top) * 0.16),
		Vector2(lerpf(bot_l, bot_r, 1.0 - inset), y_top + (y_bot - y_top) * 0.84),
		Vector2(lerpf(bot_l, bot_r, inset), y_top + (y_bot - y_top) * 0.84),
	])
	Art.outline(ci, inner, Color(border, 0.55), 1.3)


static func _draw_mats(ci: CanvasItem) -> void:
	# Лестница: тёмно-бирюзовый коврик.
	_mat_quad(ci, 135.0, 299.0, 108.0, 326.0, 542.0, 594.0, Color(0.21, 0.36, 0.39), Color(0.12, 0.22, 0.25), Color(0.84, 0.67, 0.40, 0.85))
	for i in 5:
		var t: float = (float(i) + 0.5) / 5.0
		var y: float = lerpf(550.0, 584.0, t)
		var xl: float = lerpf(132.0, 114.0, t)
		var xr: float = lerpf(302.0, 320.0, t)
		ci.draw_line(Vector2(lerpf(xl, xr, 0.2), y), Vector2(lerpf(xl, xr, 0.8), y), Color(0.84, 0.67, 0.40, 0.18), 1.4, true)
	# Раздевалка: тёплый охристый коврик с ромбами.
	_mat_quad(ci, 545.0, 745.0, 514.0, 776.0, 542.0, 598.0, Color(0.42, 0.29, 0.20), Color(0.28, 0.18, 0.12), Color(0.86, 0.68, 0.41, 0.85))
	for i in 3:
		var cx: float = lerpf(575.0, 715.0, float(i) / 2.0)
		Art.diamond(ci, Vector2(cx, 570.0), 17.0, 9.0, Color(0.86, 0.68, 0.41, 0.24))
	# Медблок: мятный коврик с крестом.
	_mat_quad(ci, 986.0, 1156.0, 966.0, 1178.0, 542.0, 594.0, Color(0.35, 0.56, 0.50), Color(0.24, 0.41, 0.37), Color(0.92, 0.87, 0.76, 0.85))
	Art.cross_icon(ci, Vector2(1071.0, 568.0), 7.0, Color(0.94, 0.90, 0.80, 0.33), 0.36)


static func _draw_signs(ci: CanvasItem, time: float, hovers: Dictionary) -> void:
	for id in DOOR_ORDER:
		var d: Dictionary = DOORS[id]
		var base_rect: Rect2 = d["sign"]
		var hv: float = float(hovers.get(id, 0.0))
		var rect := Rect2(base_rect.position.x, base_rect.position.y - 2.5 * hv, base_rect.size.x, base_rect.size.y)
		var accent: Color = d["accent"]
		var center: Vector2 = rect.get_center()

		if hv > 0.01:
			var pulse: float = 0.9 + 0.1 * sin(time * 3.2)
			Art.glow(ci, center, 150.0, Color(accent, 0.26 * hv * pulse))

		# Тень и основа таблички.
		Art.rrect(ci, rect.translated(Vector2(0.0, 4.0)), Color(0.10, 0.06, 0.04, 0.28), 11.0)
		var top_c: Color
		var bot_c: Color
		var border_c: Color
		var text_c: Color
		var icon_c: Color
		if id == "stairs":
			top_c = Color(0.15, 0.31, 0.34).lerp(Color(0.17, 0.36, 0.39), hv)
			bot_c = Color(0.10, 0.23, 0.26).lerp(Color(0.13, 0.29, 0.32), hv)
			border_c = Color(0.84, 0.64, 0.36).lerp(Color(1.0, 0.88, 0.62), hv)
			text_c = Color(0.98, 0.93, 0.84)
			icon_c = Color(0.93, 0.75, 0.45)
		elif id == "locker":
			top_c = Color(0.46, 0.28, 0.17).lerp(Color(0.52, 0.32, 0.20), hv)
			bot_c = Color(0.35, 0.20, 0.12).lerp(Color(0.40, 0.24, 0.15), hv)
			border_c = Color(0.84, 0.64, 0.36).lerp(Color(1.0, 0.88, 0.62), hv)
			text_c = Color(0.98, 0.93, 0.84)
			icon_c = Color(0.95, 0.79, 0.51)
		else:
			top_c = Color(0.98, 0.95, 0.90).lerp(Color(1.0, 0.98, 0.94), hv)
			bot_c = Color(0.91, 0.87, 0.80).lerp(Color(0.95, 0.92, 0.86), hv)
			border_c = Color(0.31, 0.52, 0.47).lerp(Color(0.27, 0.63, 0.52), hv)
			text_c = Color(0.15, 0.30, 0.28)
			icon_c = Color(0.25, 0.54, 0.45)
		Art.rrect_grad(ci, rect, top_c, bot_c, 11.0)
		Art.rrect_outline(ci, rect, border_c, 1.8 + 0.5 * hv, 11.0)
		ci.draw_line(Vector2(rect.position.x + 14.0, rect.position.y + 3.0), Vector2(rect.end.x - 14.0, rect.position.y + 3.0), Color(1.0, 1.0, 1.0, 0.12), 1.2)

		var fs: int = int(d["font_size"])
		var font: Font = Art.RUBIK_600
		var label: String = d["text"]
		var tw: float = Art.text_w(font, label, fs)
		var icon_w: float = 18.0 if d["icon"] != "cross" else 15.0
		var gap: float = 9.0
		var total: float = icon_w + gap + tw
		var sx: float = center.x - total * 0.5
		var icon: String = d["icon"]
		if icon == "stairs":
			Art.stairs_icon(ci, Vector2(sx, center.y - 9.0), icon_c, 18.0)
		elif icon == "hanger":
			Art.hanger_icon(ci, Vector2(sx, center.y - 9.0), icon_c, 18.0)
		else:
			Art.cross_icon(ci, Vector2(sx + 7.5, center.y), 7.2, icon_c, 0.44)
		Art.text(ci, font, label, Vector2(sx + icon_w + gap, center.y + float(fs) * 0.355), fs, text_c)
