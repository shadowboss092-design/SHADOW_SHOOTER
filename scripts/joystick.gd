extends Control
signal changed(value: Vector2)
var active := false
var finger := -1
var value := Vector2.ZERO
const RADIUS := 76.0

func _ready():
    mouse_filter = Control.MOUSE_FILTER_STOP
    queue_redraw()

func _gui_input(event):
    if event is InputEventScreenTouch:
        if event.pressed and not active:
            active = true
            finger = event.index
            _set_value(event.position)
        elif not event.pressed and event.index == finger:
            active = false
            finger = -1
            value = Vector2.ZERO
            changed.emit(value)
            queue_redraw()
    elif event is InputEventScreenDrag and active and event.index == finger:
        _set_value(event.position)
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        active = event.pressed
        if active: _set_value(event.position)
        else:
            value = Vector2.ZERO
            changed.emit(value)
            queue_redraw()
    elif event is InputEventMouseMotion and active:
        _set_value(event.position)

func _set_value(point: Vector2):
    var offset = point - size * 0.5
    if offset.length() > RADIUS:
        offset = offset.normalized() * RADIUS
    value = offset / RADIUS
    changed.emit(value)
    queue_redraw()

func _draw():
    var center = size * 0.5
    draw_circle(center,RADIUS,Color(0.02,0.06,0.09,0.7))
    draw_arc(center,RADIUS,0,TAU,64,Color("#35d9ff"),4)
    draw_circle(center + value * RADIUS,29,Color(0.1,0.65,0.82,0.95))
