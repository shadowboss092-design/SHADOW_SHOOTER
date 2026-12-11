extends Node3D

const PLAYER = preload("res://scripts/player.gd")
const BOT = preload("res://scripts/bot.gd")
var joystick_value := Vector2.ZERO
var player: CharacterBody3D
var ammo := 30
var reserve := 120
var kills := 0
var fire_held := false
var match_started := false
var camera: Camera3D
var ammo_text: Label
var kill_text: Label

func _ready():
    var sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-50, -25, 0)
    add_child(sun)
    _lobby()

func _lobby():
    camera = Camera3D.new()
    camera.position = Vector3(0, 3, 9)
    camera.rotation_degrees = Vector3(-12, 0, 0)
    camera.current = true
    add_child(camera)
    _box(Vector3(0,-0.3,0), Vector3(24,0.6,24), Color("#101c28"))
    _box(Vector3(0,0.1,0), Vector3(4,0.3,4), Color("#17394a"))
    _character(Vector3(0,0.25,0), Color("#16758a"))
    var ui = CanvasLayer.new()
    add_child(ui)
    var title = Label.new()
    title.text = "SHADOW / SHOOTER"
    title.position = Vector2(35,30)
    title.add_theme_font_size_override("font_size",34)
    title.add_theme_color_override("font_color",Color("#35d9ff"))
    ui.add_child(title)
    var loadout = Label.new()
    loadout.text = "TACTICAL SURVIVAL     •     MP5 / MP40"
    loadout.position = Vector2(40,100)
    loadout.add_theme_font_size_override("font_size",20)
    loadout.add_theme_color_override("font_color",Color("#f4c44e"))
    ui.add_child(loadout)
    var start = _button("START MATCH", Vector2(850,565), Vector2(380,90), Color("#ffc52e"))
    ui.add_child(start)
    start.pressed.connect(_start_match)

func _start_match():
    if match_started: return
    match_started = true
    for child in get_children():
        if child == camera or child is DirectionalLight3D: continue
        child.queue_free()
    _box(Vector3(0,-0.4,0),Vector3(70,0.8,70),Color("#344b3b"))
    for i in range(16):
        var x = float((i % 4) * 13 - 19)
        var z = float(int(i / 4) * 12 - 18)
        _box(Vector3(x,0.7,z),Vector3(3,1.4,2),Color("#65717a"))
    camera.position = Vector3(0,5,10)
    camera.rotation_degrees = Vector3(-22,0,0)
    player = CharacterBody3D.new()
    player.name = "Player"
    player.set_script(PLAYER)
    player.position = Vector3(0,0.2,5)
    add_child(player)
    var weapon = Node3D.new()
    weapon.set_script(load("res://scripts/weapon.gd"))
    player.add_child(weapon)
    for i in range(6):
        var bot = CharacterBody3D.new()
        bot.name = "Bot_%d" % i
        bot.set_script(BOT)
        bot.position = Vector3(randf_range(-22,22),0.2,randf_range(-22,22))
        add_child(bot)
    _game_hud()

func _game_hud():
    var ui = CanvasLayer.new()
    add_child(ui)
    kill_text = Label.new()
    kill_text.position = Vector2(25,20)
    kill_text.add_theme_font_size_override("font_size",24)
    kill_text.add_theme_color_override("font_color",Color("#35d9ff"))
    ui.add_child(kill_text)
    ammo_text = Label.new()
    ammo_text.position = Vector2(1080,25)
    ammo_text.add_theme_font_size_override("font_size",26)
    ui.add_child(ammo_text)
    var joy = Control.new()
    joy.set_script(load("res://scripts/joystick.gd"))
    joy.position = Vector2(35,425)
    joy.size = Vector2(210,210)
    ui.add_child(joy)
    joy.changed.connect(func(v): joystick_value = v)
    var fire = _button("FIRE",Vector2(1080,500),Vector2(155,90),Color("#d94c43"))
    ui.add_child(fire)
    fire.button_down.connect(func(): fire_held = true)
    fire.button_up.connect(func(): fire_held = false)
    var reload = _button("RELOAD",Vector2(1080,605),Vector2(155,55),Color("#287d9b"))
    ui.add_child(reload)
    reload.pressed.connect(_reload)
    var jump = _button("JUMP",Vector2(900,605),Vector2(130,55),Color("#27805b"))
    ui.add_child(jump)
    jump.pressed.connect(func(): if player: player.velocity.y = 6.0)

func _process(_delta):
    if match_started:
        if fire_held and ammo > 0:
            ammo -= 1
            fire_held = false
        ammo_text.text = "%02d / %03d" % [ammo,reserve]
        kill_text.text = "SHADOW ZONE  |  KILLS %d" % kills

func _reload():
    var take = min(30-ammo,reserve)
    ammo += take
    reserve -= take

func _unhandled_input(event):
    if not match_started: return
    if event is InputEventScreenDrag and event.position.x > 400:
        player.rotate_y(-event.relative.x * 0.004)
        camera.rotate_x(-event.relative.y * 0.003)
        camera.rotation.x = clamp(camera.rotation.x,deg_to_rad(-60),deg_to_rad(-8))

func _box(pos: Vector3, size: Vector3, color: Color):
    var m = MeshInstance3D.new()
    var mesh = BoxMesh.new()
    mesh.size = size
    m.mesh = mesh
    m.position = pos
    var mat = StandardMaterial3D.new()
    mat.albedo_color = color
    m.material_override = mat
    add_child(m)

func _character(pos: Vector3, color: Color):
    var m = MeshInstance3D.new()
    var mesh = CapsuleMesh.new()
    m.mesh = mesh
    m.position = pos + Vector3(0,0.9,0)
    var mat = StandardMaterial3D.new()
    mat.albedo_color = color
    m.material_override = mat
    add_child(m)

func _button(label: String, pos: Vector2, size: Vector2, color: Color) -> Button:
    var b = Button.new()
    b.text = label
    b.position = pos
    b.size = size
    b.add_theme_font_size_override("font_size",22)
    var style = StyleBoxFlat.new()
    style.bg_color = color
    style.corner_radius_top_left = 12
    style.corner_radius_top_right = 12
    style.corner_radius_bottom_left = 12
    style.corner_radius_bottom_right = 12
    b.add_theme_stylebox_override("normal",style)
    b.add_theme_stylebox_override("hover",style)
    b.add_theme_stylebox_override("pressed",style)
    return b
