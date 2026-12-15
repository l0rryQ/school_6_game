class_name Art
extends RefCounted
## Общие помощники для процедурной 2D-графики: палитра, шрифты, фигуры и иконки.

const LORA_500 = preload("res://assets/fonts/Lora-500.ttf")
const LORA_600 = preload("res://assets/fonts/Lora-600.ttf")
const LORA_700 = preload("res://assets/fonts/Lora-700.ttf")
const RUBIK_400 = preload("res://assets/fonts/Rubik-400.ttf")
const RUBIK_500 = preload("res://assets/fonts/Rubik-500.ttf")
const RUBIK_600 = preload("res://assets/fonts/Rubik-600.ttf")
const RUBIK_700 = preload("res://assets/fonts/Rubik-700.ttf")

# Палитра по фотографии школы: закатное небо, светлая плитка, терракота, бирюза.
const INK := Color("2a2320")
const INK_SOFT := Color("4b4039")
const CREAM := Color("f8eedc")
const CREAM_DIM := Color("e7d6bd")
const PAPER := Color("f2e6d2")
const TERRA := Color("b25a39")
const TERRA_DARK := Color("8d4128")
const TERRA_LIGHT := Color("d58a5e")
const AMBER := Color("f2b661")
const AMBER_LIGHT := Color("ffe2a8")
const TEAL := Color("244a4f")
const TEAL_LIGHT := Color("3b6b70")
const SAGE := Color("6fa090")
const GREEN := Color("3f8571")
const NIGHT := Color("1d2828")
const GOLD := Color("d8a55a")
const FADE_COLOR := Color("f6ead6")

static var _glow_tex: Texture2D


# ---------------------------------------------------------------------------
#  Текст
# ---------------------------------------------------------------------------

static func text_w(font: Font, s: String, size: int) -> float:
	return font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


static func text(ci: CanvasItem, font: Font, s: String, pos: Vector2, size: int, color: Color) -> void:
	ci.draw_string(font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


static func text_center(ci: CanvasItem, font: Font, s: String, cx: float, baseline: float, size: int, color: Color, shadow: Color = Color(0, 0, 0, 0), shadow_off: Vector2 = Vector2(0, 3)) -> void:
	var w := text_w(font, s, size)
	var p := Vector2(cx - w * 0.5, baseline)
	if shadow.a > 0.0:
		ci.draw_string(font, p + shadow_off, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, shadow)
	ci.draw_string(font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


static func text_right(ci: CanvasItem, font: Font, s: String, right_x: float, baseline: float, size: int, color: Color) -> void:
	ci.draw_string(font, Vector2(right_x - text_w(font, s, size), baseline), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


static func text_wrap(ci: CanvasItem, font: Font, s: String, pos: Vector2, width: float, size: int, color: Color) -> void:
	ci.draw_multiline_string(font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, width, size, -1, color)


# ---------------------------------------------------------------------------
#  Свечение и градиенты
# ---------------------------------------------------------------------------

static func glow_tex() -> Texture2D:
	if _glow_tex == null:
		var s := 128
		var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
		var c := Vector2(s * 0.5 - 0.5, s * 0.5 - 0.5)
		for y in s:
			for x in s:
				var d := Vector2(x - c.x, y - c.y).length() / (s * 0.5)
				var a := clampf(1.0 - d, 0.0, 1.0)
				a = a * a * (3.0 - 2.0 * a)
				a = pow(a, 1.6)
				img.set_pixel(x, y, Color(1, 1, 1, a))
		_glow_tex = ImageTexture.create_from_image(img)
	return _glow_tex


static func glow(ci: CanvasItem, center: Vector2, radius: float, color: Color) -> void:
	var tex := glow_tex()
	ci.draw_texture_rect(tex, Rect2(center.x - radius, center.y - radius, radius * 2.0, radius * 2.0), false, color)


static func vgrad(ci: CanvasItem, rect: Rect2, top: Color, bottom: Color) -> void:
	var p := PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)])
	ci.draw_polygon(p, PackedColorArray([top, top, bottom, bottom]))


static func hgrad(ci: CanvasItem, rect: Rect2, left: Color, right: Color) -> void:
	var p := PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)])
	ci.draw_polygon(p, PackedColorArray([left, right, right, left]))


static func grad_poly(ci: CanvasItem, pts: PackedVector2Array, cols: PackedColorArray) -> void:
	ci.draw_polygon(pts, cols)


static func poly(ci: CanvasItem, pts: PackedVector2Array, color: Color) -> void:
	ci.draw_colored_polygon(pts, color)


static func outline(ci: CanvasItem, pts: PackedVector2Array, color: Color, width: float = 1.5, closed: bool = true, aa: bool = true) -> void:
	var p := pts
	if closed and pts.size() > 1:
		p = pts.duplicate()
		p.append(pts[0])
	ci.draw_polyline(p, color, width, aa)


static func quad(ci: CanvasItem, a: Vector2, b: Vector2, c: Vector2, d: Vector2, color: Color) -> void:
	ci.draw_colored_polygon(PackedVector2Array([a, b, c, d]), color)


# ---------------------------------------------------------------------------
#  Фигуры
# ---------------------------------------------------------------------------

static func rrect_points(rect: Rect2, radius: float, segs: int = 6) -> PackedVector2Array:
	var r := minf(radius, minf(rect.size.x, rect.size.y) * 0.5)
	var pts := PackedVector2Array()
	if r <= 0.01:
		pts.append(rect.position)
		pts.append(Vector2(rect.end.x, rect.position.y))
		pts.append(rect.end)
		pts.append(Vector2(rect.position.x, rect.end.y))
		return pts
	var centers := [
		Vector2(rect.end.x - r, rect.position.y + r),
		Vector2(rect.end.x - r, rect.end.y - r),
		Vector2(rect.position.x + r, rect.end.y - r),
		Vector2(rect.position.x + r, rect.position.y + r),
	]
	var starts := [-PI * 0.5, 0.0, PI * 0.5, PI]
	for c in 4:
		for i in range(segs + 1):
			var a: float = starts[c] + (PI * 0.5) * float(i) / float(segs)
			pts.append(centers[c] + Vector2(cos(a), sin(a)) * r)
	return pts


static func rrect(ci: CanvasItem, rect: Rect2, color: Color, radius: float = 12.0, segs: int = 6) -> void:
	ci.draw_colored_polygon(rrect_points(rect, radius, segs), color)


static func rrect_outline(ci: CanvasItem, rect: Rect2, color: Color, width: float = 1.5, radius: float = 12.0, segs: int = 6) -> void:
	outline(ci, rrect_points(rect, radius, segs), color, width, true, true)


static func rrect_grad(ci: CanvasItem, rect: Rect2, top: Color, bottom: Color, radius: float = 12.0, segs: int = 6) -> void:
	var pts := rrect_points(rect, radius, segs)
	var cols := PackedColorArray()
	for p in pts:
		var t: float = clampf((p.y - rect.position.y) / maxf(rect.size.y, 0.001), 0.0, 1.0)
		cols.append(top.lerp(bottom, t))
	ci.draw_polygon(pts, cols)


static func top_arch_points(rect: Rect2, r: float, segs: int = 14) -> PackedVector2Array:
	## Прямоугольник с закруглённым верхом (r = половина ширины даёт арку).
	var pts := PackedVector2Array()
	var rr := minf(r, minf(rect.size.x * 0.5, rect.size.y))
	pts.append(Vector2(rect.position.x, rect.end.y))
	pts.append(Vector2(rect.position.x, rect.position.y + rr))
	for i in range(1, segs):
		var a := PI + (PI * 0.5) * float(i) / float(segs)
		pts.append(Vector2(rect.position.x + rr, rect.position.y + rr) + Vector2(cos(a), sin(a)) * rr)
	pts.append(Vector2(rect.position.x + rr, rect.position.y))
	for i in range(0, segs):
		var a2 := -PI * 0.5 + (PI * 0.5) * float(i) / float(segs)
		pts.append(Vector2(rect.end.x - rr, rect.position.y + rr) + Vector2(cos(a2), sin(a2)) * rr)
	pts.append(Vector2(rect.end.x, rect.end.y))
	return pts


static func top_arch_grad(ci: CanvasItem, rect: Rect2, top: Color, bottom: Color, r: float = -1.0, segs: int = 14) -> void:
	var rr := r if r > 0.0 else rect.size.x * 0.5
	var pts := top_arch_points(rect, rr, segs)
	var cols := PackedColorArray()
	for p in pts:
		var t: float = clampf((p.y - rect.position.y) / maxf(rect.size.y, 0.001), 0.0, 1.0)
		cols.append(top.lerp(bottom, t))
	ci.draw_polygon(pts, cols)


static func ellipse_points(center: Vector2, rx: float, ry: float, segs: int = 28, rot: float = 0.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in segs:
		var a := TAU * float(i) / float(segs)
		var p := Vector2(cos(a) * rx, sin(a) * ry).rotated(rot)
		pts.append(center + p)
	return pts


static func ellipse(ci: CanvasItem, center: Vector2, rx: float, ry: float, color: Color, rot: float = 0.0, segs: int = 28) -> void:
	ci.draw_colored_polygon(ellipse_points(center, rx, ry, segs, rot), color)


static func ellipse_grad(ci: CanvasItem, center: Vector2, rx: float, ry: float, top: Color, bottom: Color, rot: float = 0.0, segs: int = 28) -> void:
	var pts := ellipse_points(center, rx, ry, segs, rot)
	var cols := PackedColorArray()
	for p in pts:
		var t: float = clampf((p.y - (center.y - ry)) / maxf(ry * 2.0, 0.001), 0.0, 1.0)
		cols.append(top.lerp(bottom, t))
	ci.draw_polygon(pts, cols)


static func diamond(ci: CanvasItem, center: Vector2, rx: float, ry: float, color: Color) -> void:
	ci.draw_colored_polygon(PackedVector2Array([center + Vector2(0, -ry), center + Vector2(rx, 0), center + Vector2(0, ry), center + Vector2(-rx, 0)]), color)


static func rounded_line(ci: CanvasItem, a: Vector2, b: Vector2, color: Color, width: float) -> void:
	ci.draw_line(a, b, color, width, true)
	var r := width * 0.5
	ci.draw_circle(a, r, color)
	ci.draw_circle(b, r, color)


# ---------------------------------------------------------------------------
#  Иконки
# ---------------------------------------------------------------------------

static func mouse_icon(ci: CanvasItem, top_left: Vector2, color: Color, scale_f: float = 1.0) -> void:
	var w := 24.0 * scale_f
	var h := 36.0 * scale_f
	var r := 12.0 * scale_f
	var rect := Rect2(top_left, Vector2(w, h))
	rrect_outline(ci, rect, color, 2.0 * scale_f, r)
	ci.draw_line(top_left + Vector2(w * 0.5, 1.5 * scale_f), top_left + Vector2(w * 0.5, h * 0.42), color, 2.0 * scale_f, true)
	ci.draw_circle(top_left + Vector2(w * 0.5, h * 0.25), 2.2 * scale_f, color)


static func arrow_left(ci: CanvasItem, center: Vector2, color: Color, s: float = 10.0) -> void:
	ci.draw_line(center + Vector2(s, 0), center + Vector2(-s, 0), color, 2.2, true)
	ci.draw_line(center + Vector2(-s, 0), center + Vector2(-s * 0.35, -s * 0.62), color, 2.2, true)
	ci.draw_line(center + Vector2(-s, 0), center + Vector2(-s * 0.35, s * 0.62), color, 2.2, true)


static func arrow_right(ci: CanvasItem, center: Vector2, color: Color, s: float = 10.0) -> void:
	ci.draw_line(center + Vector2(-s, 0), center + Vector2(s, 0), color, 2.2, true)
	ci.draw_line(center + Vector2(s, 0), center + Vector2(s * 0.35, -s * 0.62), color, 2.2, true)
	ci.draw_line(center + Vector2(s, 0), center + Vector2(s * 0.35, s * 0.62), color, 2.2, true)


static func stairs_icon(ci: CanvasItem, top_left: Vector2, color: Color, s: float = 18.0) -> void:
	var u := s / 18.0
	var pts := PackedVector2Array([
		top_left + Vector2(1, 16) * u, top_left + Vector2(6, 16) * u,
		top_left + Vector2(6, 11) * u, top_left + Vector2(11, 11) * u,
		top_left + Vector2(11, 6) * u, top_left + Vector2(16, 6) * u,
		top_left + Vector2(16, 1) * u, top_left + Vector2(17.5, 1) * u,
		top_left + Vector2(17.5, 16) * u, top_left + Vector2(1, 16) * u,
	])
	ci.draw_polyline(pts, color, 2.0, true)


static func hanger_icon(ci: CanvasItem, top_left: Vector2, color: Color, s: float = 18.0) -> void:
	var u := s / 18.0
	var pts := PackedVector2Array([
		top_left + Vector2(9, 5) * u, top_left + Vector2(1.5, 13) * u,
		top_left + Vector2(16.5, 13) * u, top_left + Vector2(9, 5) * u,
	])
	ci.draw_polyline(pts, color, 1.9, true)
	ci.draw_arc(top_left + Vector2(9, 4.5) * u, 2.8 * u, PI * 0.95, TAU * 0.55, 10, color, 1.9, true)


static func cross_icon(ci: CanvasItem, center: Vector2, arm: float, color: Color, thickness: float = 0.42) -> void:
	Art.rounded_line(ci, center + Vector2(-arm, 0), center + Vector2(arm, 0), color, arm * thickness)
	Art.rounded_line(ci, center + Vector2(0, -arm), center + Vector2(0, arm), color, arm * thickness)


static func clock_icon(ci: CanvasItem, center: Vector2, r: float, color: Color) -> void:
	ci.draw_arc(center, r, 0.0, TAU, 32, color, 1.8, true)
	ci.draw_line(center, center + Vector2(0, -r * 0.55), color, 1.8, true)
	ci.draw_line(center, center + Vector2(r * 0.42, r * 0.15), color, 1.8, true)


static func speaker_icon(ci: CanvasItem, center: Vector2, color: Color, muted: bool = false) -> void:
	var s := 20.0
	var pts := PackedVector2Array([
		center + Vector2(-10, -3) * s / 20.0,
		center + Vector2(-5, -3) * s / 20.0,
		center + Vector2(0, -8) * s / 20.0,
		center + Vector2(0, 8) * s / 20.0,
		center + Vector2(-5, 3) * s / 20.0,
		center + Vector2(-10, 3) * s / 20.0,
	])
	ci.draw_colored_polygon(pts, color)
	if muted:
		ci.draw_line(center + Vector2(4, -4), center + Vector2(10, 4), color, 2.0, true)
		ci.draw_line(center + Vector2(10, -4), center + Vector2(4, 4), color, 2.0, true)
	else:
		ci.draw_arc(center + Vector2(1, 0), 6.5, -PI * 0.32, PI * 0.32, 10, color, 1.8, true)
		ci.draw_arc(center + Vector2(1, 0), 10.5, -PI * 0.32, PI * 0.32, 12, color, 1.8, true)


static func sparkle(ci: CanvasItem, center: Vector2, r: float, color: Color) -> void:
	Art.rounded_line(ci, center + Vector2(-r, 0), center + Vector2(r, 0), color, 2.0)
	Art.rounded_line(ci, center + Vector2(0, -r), center + Vector2(0, r), color, 2.0)
	Art.rounded_line(ci, center + Vector2(-r * 0.4, -r * 0.4), center + Vector2(r * 0.4, r * 0.4), color, 1.2)
	Art.rounded_line(ci, center + Vector2(r * 0.4, -r * 0.4), center + Vector2(-r * 0.4, r * 0.4), color, 1.2)
