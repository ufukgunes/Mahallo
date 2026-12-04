extends RefCounted
## Dokunuşu ve fareyi tek biçime çevirir: bas, bırak, kaydır ve hangi parmak olduğu.
## Küçük çocuk ekrana çoğu zaman birkaç parmağıyla ya da cihazı tutan başparmağıyla
## dokunur. Her parmak ayrı izlenir ki ekranda duran bir parmak diğerlerini kilitlemesin.
## Motorun dokunuştan türettiği fare olayları yok sayılır (asıl dokunuş zaten işlenir);
## gerçek fare, masaüstünde denemek için tek bir "parmak" sayılır.

enum { NONE, DOWN, UP, MOVE }

const MOUSE := -1  # farenin parmak kimliği


static func kind(event: InputEvent) -> int:
	if event is InputEventScreenTouch:
		return DOWN if event.pressed else UP
	if event is InputEventScreenDrag:
		return MOVE
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return NONE
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		return DOWN if event.pressed else UP
	if event is InputEventMouseMotion:
		return MOVE
	return NONE


## Olayın ait olduğu parmak. Yalnızca kind() NONE değilse anlamlıdır.
static func finger(event: InputEvent) -> int:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		return event.index
	return MOUSE


## Sistem dokunuşu yarıda kesti (avuç algılama, sistem hareketi): dokunma sayılmaz.
static func canceled(event: InputEvent) -> bool:
	return event is InputEventScreenTouch and event.canceled
