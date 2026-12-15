extends Control
## Титульный экран: фотография школы, парящие пылинки и интерактивный вход.
## При наведении подсвечивается крыльцо, при нажатии камера «влетает» внутрь.

signal enter_school

const PHOTO := preload("res://assets/textures/school_photo.jpg")
const FOCUS := Vector2(642.0, 520.0)
const HOTSPOT := Rect2(394.0, 416.0, 508.0, 246.0)
const CARD := Rect2(986.0, 580.0, 244.0, 96.0)
const ENTER_TIME := 1.3

var time := 0.0
var hovered := false
var hover_amt := 0.0
var entering := false
var enter_t := 0.0
var enter_sent := false
var _mouse_pos := Vector2(-1, -1)

var _motes: Array = []
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process(true)
	_rng.seed = 6016
	for i in 34:
		_motes.append({
			"pos": Vector2(_rng.randf_range(0.0, 1280.0), _rng.randf_range(240.0, 720.0)),
			"phase": _rng.randf_range(0.0, TAU),
			"speed": _rng.randf_range(4.0, 13.0),
			"size": _rng.randf_range(1.2, 3.2),
			"alpha": _rng.randf_range(0.12, 0.42),
		})
	grab_focus()
	_update_hover(Vector2(-1, -1))


func _exit_tree() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _process(delta: float) -> void:
	time += delta
	for m in _motes:
		var pos: Vector2 = m["pos"]
		pos.y -= float(m["speed"]) * delta
		pos.x += sin(time * 0.55 + float(m["phase"])) * delta * 11.0
		if pos.y < 220.0:
			pos.y = 730.0
			pos.x = _rng.randf_range(0.0, 1280.0)
		m["pos"] = pos
	if entering:
		enter_t += delta
		if enter_t >= ENTER_TIME and not enter_sent:
			enter_sent = true
			enter_school.emit()
	else:
		_update_hover(get_local_mouse_position())
	hover_amt = move_toward(hover_amt, 1.0 if hovered else 0.0, delta * 6.5)
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if entering:
		return
	if event is InputEventMouseMotion:
		_update_hover(event.position)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_update_hover(event.position)
		if hovered:
			_start_enter()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER or event.keycode == KEY_SPACE:
			_start_enter()
			accept_event()


func _update_hover(pos: Vector2) -> void:
	_mouse_pos = pos
	var now_hover := HOTSPOT.has_point(pos) or CARD.has_point(pos)
	if now_hover and not hovered and not entering:
		Sound.play("hover")
	hovered = now_hover
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hovered and not entering else Input.CURSOR_ARROW)


func _start_enter() -> void:
	if entering:
		return
	entering = true
	enter_t = 0.0
	hovered = false
	Sound.play("door")
	get_tree().create_timer(0.38).timeout.connect(func() -> void: Sound.play("steps"))
	get_tree().create_timer(0.55).timeout.connect(func() -> void: Sound.play("enter"))
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _draw() -> void:
	var k: float = clampf(enter_t / ENTER_TIME, 0.0, 1.0) if entering else 0.0
	var zoom_e: float = smoothstep(0.0, 1.0, k)
	zoom_e = pow(zoom_e, 2.1)
	var ui_alpha: float = 1.0 - smoothstep(0.0, 0.42, k)

	# --- Фотография с медленным «дыханием» камеры и наездом при входе ---
	var idle_zoom: float = 1.052 + 0.007 * sin(time * 0.16)
	var zoom: float = idle_zoom + 0.02 * hover_amt
	zoom = lerpf(zoom, 3.05, zoom_e)
	var pan := Vector2(sin(time * 0.13) * 6.0, cos(time * 0.11) * 3.0)
	pan = pan.lerp(Vector2(0.0, 18.0), zoom_e)
	draw_set_transform(FOCUS - FOCUS * zoom + pan, 0.0, Vector2(zoom, zoom))
	draw_texture_rect(PHOTO, Rect2(-2.0, -8.0, 1284.0, 736.0), false, Color(1.0, 0.975, 0.94, 1.0))

	# Тёплый отсвет у входа, привязанный к фотографии.
	var pulse: float = 0.5 + 0.5 * sin(time * 2.2)
	Art.glow(self, Vector2(636.0, 588.0), 150.0, Color(1.0, 0.80, 0.50, 0.11 + 0.12 * hover_amt + 0.2 * zoom_e))
	Art.glow(self, Vector2(636.0, 588.0), 64.0, Color(1.0, 0.86, 0.62, 0.10 * hover_amt + 0.25 * zoom_e))

	# Подсветка крыльца: тонкий контур, мягкие уголки-«фокус» и подпись.
	var ring_alpha: float = (0.20 + 0.16 * pulse + 0.55 * hover_amt) * (1.0 - smoothstep(0.02, 0.3, k))
	if ring_alpha > 0.01:
		Art.rrect_outline(self, HOTSPOT, Color(1.0, 0.86, 0.60, ring_alpha), 1.8, 34.0, 8)
		if hover_amt > 0.02:
			Art.glow(self, HOTSPOT.get_center(), 330.0, Color(1.0, 0.78, 0.44, 0.16 * hover_amt))
			var gr: Rect2 = HOTSPOT.grow(8.0 + 4.0 * pulse)
			Art.rrect_outline(self, gr, Color(1.0, 0.88, 0.62, 0.36 * hover_amt), 1.4, 40.0, 8)
			_draw_corners(gr.grow(6.0), 30.0, Color(1.0, 0.92, 0.76, 0.9 * hover_amt), 3.4)
		# Табличка над крыльцом появляется при наведении.
		var pill_alpha: float = hover_amt * (1.0 - smoothstep(0.05, 0.34, k))
		if pill_alpha > 0.01:
			var pr := Rect2(498.0, 352.0 - 8.0 * hover_amt, 276.0, 50.0)
			Art.rrect(self, pr.translated(Vector2(0, 4)), Color(0, 0, 0, 0.25 * pill_alpha), 25.0)
			Art.rrect(self, pr, Color(0.075, 0.105, 0.10, 0.92 * pill_alpha), 25.0)
			Art.rrect_outline(self, pr, Color(0.95, 0.76, 0.42, 0.85 * pill_alpha), 1.6, 25.0)
			Art.mouse_icon(self, Vector2(pr.position.x + 20.0, pr.position.y + 11.0), Color(1.0, 0.90, 0.70, pill_alpha), 0.78)
			Art.text(self, Art.RUBIK_600, "Нажмите, чтобы войти", Vector2(pr.position.x + 58.0, pr.position.y + 32.0), 17, Color(0.98, 0.94, 0.85, pill_alpha))

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# --- Атмосферные оверлеи ---
	Art.vgrad(self, Rect2(0.0, 0.0, 1280.0, 150.0), Color(0.06, 0.05, 0.045, 0.55), Color(0.06, 0.05, 0.045, 0.0))
	Art.vgrad(self, Rect2(0.0, 360.0, 1280.0, 360.0), Color(0.06, 0.05, 0.045, 0.0), Color(0.06, 0.05, 0.045, 0.90))
	Art.hgrad(self, Rect2(0.0, 420.0, 700.0, 300.0), Color(0.06, 0.05, 0.045, 0.58), Color(0.06, 0.05, 0.045, 0.0))
	Art.hgrad(self, Rect2(0.0, 0.0, 90.0, 720.0), Color(0.04, 0.035, 0.03, 0.38), Color(0.04, 0.035, 0.03, 0.0))
	Art.hgrad(self, Rect2(1190.0, 0.0, 90.0, 720.0), Color(0.04, 0.035, 0.03, 0.0), Color(0.04, 0.035, 0.03, 0.38))

	# Пылинки в вечернем воздухе.
	for m in _motes:
		var mp: Vector2 = m["pos"]
		var ma: float = float(m["alpha"]) * (0.75 + 0.25 * sin(time * 1.3 + float(m["phase"])))
		var ms: float = m["size"]
		Art.glow(self, mp, ms * 5.5, Color(1.0, 0.82, 0.55, ma * 0.55))
		draw_circle(mp, ms, Color(1.0, 0.93, 0.78, ma))

	if ui_alpha > 0.005:
		_draw_branding(ui_alpha)
		_draw_hero(ui_alpha)
		_draw_card(ui_alpha)

	# Тёплая вспышка и плавное перекрытие при входе.
	if k > 0.0:
		Art.glow(self, FOCUS, 520.0, Color(1.0, 0.88, 0.68, 0.42 * zoom_e))
		var fade: float = smoothstep(0.50, 0.93, k)
		if fade > 0.0:
			draw_rect(Rect2(0, 0, 1280, 720), Color(Art.FADE_COLOR, fade))


func _draw_corners(rect: Rect2, length: float, color: Color, width: float) -> void:
	var l: float = rect.position.x
	var t: float = rect.position.y
	var r: float = rect.end.x
	var b: float = rect.end.y
	# верх-лево
	draw_line(Vector2(l, t + length), Vector2(l, t), color, width, true)
	draw_line(Vector2(l, t), Vector2(l + length, t), color, width, true)
	# верх-право
	draw_line(Vector2(r - length, t), Vector2(r, t), color, width, true)
	draw_line(Vector2(r, t), Vector2(r, t + length), color, width, true)
	# низ-лево
	draw_line(Vector2(l, b - length), Vector2(l, b), color, width, true)
	draw_line(Vector2(l, b), Vector2(l + length, b), color, width, true)
	# низ-право
	draw_line(Vector2(r - length, b), Vector2(r, b), color, width, true)
	draw_line(Vector2(r, b), Vector2(r, b - length), color, width, true)


func _draw_branding(a: float) -> void:
	# Эмблема слева сверху.
	var c := Vector2(68.0, 52.0)
	draw_circle(c, 28.0, Color(0.075, 0.105, 0.10, 0.78 * a))
	draw_arc(c, 28.0, 0.0, TAU, 40, Color(0.86, 0.66, 0.38, 0.9 * a), 1.8, true)
	draw_arc(c, 23.5, 0.0, TAU, 40, Color(0.98, 0.92, 0.82, 0.22 * a), 1.0, true)
	Art.text_center(self, Art.LORA_700, "6", c.x, c.y + 10.0, 28, Color(0.98, 0.92, 0.82, a))
	Art.text(self, Art.RUBIK_600, "СРЕДНЯЯ ШКОЛА №6", Vector2(108.0, 48.0), 15, Color(0.98, 0.94, 0.86, 0.96 * a))
	Art.text(self, Art.RUBIK_400, "имени А. С. Пушкина · Калуга", Vector2(108.0, 68.0), 13, Color(0.98, 0.94, 0.86, 0.72 * a))

	# Таблетка со временем справа сверху (не залезает на кнопку звука).
	var pill := Rect2(962.0, 26.0, 228.0, 40.0)
	Art.rrect(self, pill, Color(0.075, 0.105, 0.10, 0.62 * a), 20.0)
	Art.rrect_outline(self, pill, Color(0.98, 0.92, 0.82, 0.16 * a), 1.2, 20.0)
	Art.clock_icon(self, Vector2(pill.position.x + 23.0, pill.position.y + 20.0), 7.5, Color(0.95, 0.76, 0.42, a))
	Art.text(self, Art.RUBIK_600, "16:40", Vector2(pill.position.x + 39.0, pill.position.y + 25.0), 14, Color(0.98, 0.92, 0.82, a))
	Art.text(self, Art.RUBIK_400, "· после уроков", Vector2(pill.position.x + 89.0, pill.position.y + 25.0), 14, Color(0.98, 0.92, 0.82, 0.72 * a))


func _draw_hero(a: float) -> void:
	# Надзаголовок.
	draw_line(Vector2(62.0, 520.0), Vector2(92.0, 520.0), Color(0.96, 0.78, 0.47, 0.95 * a), 2.0, true)
	Art.text(self, Art.RUBIK_600, "ДОБРО ПОЖАЛОВАТЬ", Vector2(104.0, 525.0), 13, Color(0.98, 0.86, 0.64, 0.96 * a))

	# Крупный заголовок.
	Art.text(self, Art.LORA_700, "Школа №6", Vector2(58.0, 610.0) + Vector2(0.0, 5.0), 88, Color(0.03, 0.025, 0.02, 0.5 * a))
	Art.text(self, Art.LORA_700, "Школа №6", Vector2(58.0, 610.0), 88, Color(0.98, 0.94, 0.86, a))
	Art.text(self, Art.LORA_500, "имени А. С. Пушкина", Vector2(62.0, 654.0) + Vector2(0.0, 2.0), 29, Color(0.03, 0.025, 0.02, 0.45 * a))
	Art.text(self, Art.LORA_500, "имени А. С. Пушкина", Vector2(62.0, 654.0), 29, Color(0.98, 0.91, 0.80, 0.96 * a))
	Art.text(self, Art.RUBIK_400, "город Калуга  ·  первый этаж  ·  после уроков", Vector2(64.0, 686.0), 14, Color(0.98, 0.92, 0.82, 0.62 * a))


func _draw_card(a: float) -> void:
	var h: float = hover_amt
	var rect: Rect2 = CARD
	Art.rrect(self, rect.translated(Vector2(0, 5)), Color(0, 0, 0, 0.22 * a), 20.0)
	Art.rrect(self, rect, Color(0.065 + 0.02 * h, 0.085, 0.082, (0.64 + 0.12 * h) * a), 20.0)
	var border_c := Color(0.98, 0.92, 0.82, 0.18 * a).lerp(Color(0.96, 0.78, 0.45, 0.95 * a), h)
	Art.rrect_outline(self, rect, border_c, 1.4 + 0.4 * h, 20.0)
	if h > 0.02:
		Art.glow(self, Vector2(rect.position.x + 34.0, rect.position.y + 48.0), 54.0, Color(0.98, 0.74, 0.40, 0.22 * h * a))

	# Иконка мыши.
	var icon_col := Color(0.98, 0.92, 0.82, 0.92 * a).lerp(Color(1.0, 0.90, 0.68, a), h)
	Art.mouse_icon(self, Vector2(rect.position.x + 25.0, rect.position.y + 29.0), icon_col, 1.0)
	var tx: float = rect.position.x + 63.0
	var line1: String = "Войти в школу" if h > 0.5 else "Наведите на вход"
	var line2: String = "нажмите, чтобы войти" if h > 0.5 else "и нажмите, чтобы войти"
	Art.text(self, Art.RUBIK_600, line1, Vector2(tx, rect.position.y + 45.0), 16, Color(0.98, 0.94, 0.86, a))
	Art.text(self, Art.RUBIK_400, line2, Vector2(tx, rect.position.y + 67.0), 13, Color(0.98, 0.92, 0.82, 0.72 * a))
