extends Node2D
## Tek parmakla sürüklenen nesne. Görsel gelene kadar basit bir şekil çizer;
## `texture` atanırsa onu çizer. Nesneyi tutan parmak izlenir; o sırada ekrana değen
## başka parmaklar nesneyi oynatmaz.

signal picked(piece: Node2D)
signal dropped(piece: Node2D)

const Pointer := preload("res://scripts/pointer.gd")

const INK := Color("3D2E2A")
const MIN_TOUCH := 70.0
const PALE_SHADER := """shader_type canvas_item;
uniform float pale = 0.0;
void fragment() {
	// COLOR burada zaten doku rengi x modulate değerini taşır.
	COLOR.rgb = mix(COLOR.rgb, vec3(0.97, 0.91, 0.79), pale * 0.7);
}
"""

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
var radius := 90.0:
	set(v):
		radius = v
		queue_redraw()
var stem := false
## Atanırsa şekil yerine çizilir; en uzun kenarı 2 * radius olacak şekilde sığdırılır.
var texture: Texture2D = null:
	set(v):
		texture = v
		queue_redraw()
## 0..1: görseli çiğ hamur rengine doğru soldurur (pişmemiş görünüm).
var pale := 0.0:
	set(v):
		pale = v
		var mat := material as ShaderMaterial
		if mat == null:
			mat = ShaderMaterial.new()
			mat.shader = Shader.new()
			mat.shader.code = PALE_SHADER
			material = mat
		mat.set_shader_parameter("pale", v)
var draggable := true
var _grab := Vector2.ZERO
var _finger := 0  # nesneyi tutan parmak


## Görsel içe aktarılmışsa yükler; yoksa null döner ve yer tutucu şekil çizilir.
static func tex(path: String) -> Texture2D:
	return load(path) if ResourceLoader.exists(path) else null


## Şu an bir nesne sürükleniyor mu?
static func dragging() -> bool:
	return _active != null


func _exit_tree() -> void:
	if _active == self:
		_active = null


func _notification(what: int) -> void:
	# Uygulama arka plana giderse tutulan nesne olduğu yere bırakılır. (Yalnızca odak
	# kaybında sistem dokunuşu kendisi keser; o durum bırakma olayı olarak gelir.)
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_release()


func _input(event: InputEvent) -> void:
	match Pointer.kind(event):
		Pointer.DOWN:
			var local: Vector2 = make_input_local(event).position
			if not draggable or _active != null or local.length() > maxf(radius, MIN_TOUCH):
				return
			_active = self
			_finger = Pointer.finger(event)
			_grab = global_position - to_global(local)
			move_to_front()
			get_viewport().set_input_as_handled()
			Sfx.play("pick")
			create_tween().tween_property(self, "scale", Vector2(1.12, 1.12), 0.15)
			picked.emit(self)
		Pointer.UP:
			if Pointer.finger(event) == _finger:
				_release()
		Pointer.MOVE:
			if _active == self and Pointer.finger(event) == _finger:
				global_position = to_global(make_input_local(event).position) + _grab


func _release() -> void:
	if _active != self:
		return
	_active = null
	_settle()
	dropped.emit(self)


func _settle() -> void:
	var t := create_tween()
	t.tween_property(self, "scale", Vector2(1.08, 0.92), 0.1)
	t.tween_property(self, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Boşta ipucu: yerinde hafifçe sallanır, ses çıkarmaz.
func nudge() -> void:
	if _active == self or not draggable:
		return
	var base := rotation
	var t := create_tween()
	for angle: float in [0.14, -0.12, 0.08, 0.0]:
		t.tween_property(self, "rotation", base + angle, 0.16).set_trans(Tween.TRANS_SINE)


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
		var size := texture.get_size()
		size *= radius * 2.0 / maxf(size.x, size.y)
		draw_texture_rect(texture, Rect2(-size / 2.0, size), false)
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
