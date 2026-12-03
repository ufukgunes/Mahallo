extends Node2D
## Tek parmakla sürüklenen nesne. Görsel gelene kadar basit bir şekil çizer;
## `texture` atanırsa onu çizer.

signal picked(piece: Node2D)
signal dropped(piece: Node2D)

const INK := Color("3D2E2A")
const MIN_TOUCH := 70.0

## Aynı anda yalnızca bir nesne sürüklenir.
static var _active: Node2D = null

var shape := "circle":  # circle | ring | boat | tall
	set(v):
		shape = v
		queue_redraw()
var color := Color("C98A4B"):
	set(v):
		color = v
		queue_redraw()
var radius := 90.0
var stem := false
var texture: Texture2D = null
var draggable := true
var _grab := Vector2.ZERO


func _exit_tree() -> void:
	if _active == self:
		_active = null


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var local: Vector2 = make_input_local(event).position
		if event.pressed:
			if not draggable or _active != null or local.length() > maxf(radius, MIN_TOUCH):
				return
			_active = self
			_grab = global_position - to_global(local)
			move_to_front()
			get_viewport().set_input_as_handled()
			Sfx.play("pick")
			create_tween().tween_property(self, "scale", Vector2(1.12, 1.12), 0.15)
			picked.emit(self)
		elif _active == self:
			_active = null
			_settle()
			dropped.emit(self)
	elif event is InputEventMouseMotion and _active == self:
		global_position = to_global(make_input_local(event).position) + _grab


func _settle() -> void:
	var t := create_tween()
	t.tween_property(self, "scale", Vector2(1.08, 0.92), 0.1)
	t.tween_property(self, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func pop() -> void:
	var t := create_tween()
	t.tween_property(self, "scale", Vector2(1.2, 1.2), 0.15)
	t.tween_property(self, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func appear() -> void:
	scale = Vector2.ZERO
	modulate.a = 1.0
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func glide_to(target: Vector2, seconds := 0.4) -> void:
	create_tween().tween_property(self, "position", target, seconds).set_trans(Tween.TRANS_SINE)


func _draw() -> void:
	if texture != null:
		draw_texture(texture, -texture.get_size() / 2.0)
		return
	var top := radius
	match shape:
		"ring":
			draw_arc(Vector2.ZERO, radius * 0.68, 0.0, TAU, 48, INK, radius * 0.64 + 10.0, true)
			draw_arc(Vector2.ZERO, radius * 0.68, 0.0, TAU, 48, color, radius * 0.64, true)
		"boat":
			top = radius * 0.65
			_ellipse(radius * 1.45, top)
		"tall":
			top = radius * 1.2
			_ellipse(radius * 0.72, top)
		_:
			_ellipse(radius, radius)
	if stem:
		draw_circle(Vector2(0.0, -top), 16.0, INK)
		draw_circle(Vector2(0.0, -top), 12.0, Color("8DB36B"))


func _ellipse(rx: float, ry: float) -> void:
	var pts := PackedVector2Array()
	for i in 40:
		var a := TAU * i / 40.0
		pts.append(Vector2(cos(a) * rx, sin(a) * ry))
	draw_colored_polygon(pts, color)
	pts.append(pts[0])
	draw_polyline(pts, INK, 5.0, true)
