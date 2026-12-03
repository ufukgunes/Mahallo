extends Node2D
## Büyük yuvarlak dokunma düğmesi (yazısız). icon: "home" | "gear"

signal pressed

const INK := Color("3D2E2A")

var icon := "home"
var radius := 70.0


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var local: Vector2 = make_input_local(event).position
		if local.length() > radius:
			return
		get_viewport().set_input_as_handled()
		Sfx.play("tap")
		var t := create_tween()
		t.tween_property(self, "scale", Vector2(0.9, 0.9), 0.1)
		t.tween_property(self, "scale", Vector2.ONE, 0.2)
		t.tween_callback(pressed.emit)


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, INK)
	draw_circle(Vector2.ZERO, radius - 5.0, Color("FFF6E9"))
	if icon == "home":
		draw_colored_polygon(PackedVector2Array([Vector2(-38, -4), Vector2(0, -38), Vector2(38, -4)]), Color("E5624B"))
		draw_rect(Rect2(-26, -4, 52, 36), Color("F4C95D"))
		draw_rect(Rect2(-8, 8, 16, 24), INK)
	else:
		for x: float in [-26.0, 0.0, 26.0]:
			draw_circle(Vector2(x, 0.0), 8.0, INK)
