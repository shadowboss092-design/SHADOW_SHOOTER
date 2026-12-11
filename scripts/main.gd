extends Node3D

var started := false
var player: CharacterBody3D
var camera: Camera3D
var hud: CanvasLayer
var lobby: Control
var fire_held := false
var health := 100.0
var ammo := 30
var kills := 0
var bots: Array[CharacterBody3D] = []
var safe_radius := 42.0
var zone_clock := 0.0
var stats_label: Label
var status_label: Label

func _ready() -> void:
    _build_lobby()

func _style(color: Color) -> StyleBoxFlat:
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.corner_radius_top_left = 10
    style.corner_radius_top_right = 10
    style.corner_radius_bottom_left = 10
    style.corner_radius_bottom_right = 10
    style.content_margin_left = 14
    style.content_margin_right = 14
    return style

func _label(parent: Control, text_value: String, pos: Vector2, font_size: int, color: Color) -> Label:
    var label := Label.new()
    label.text = text_value
    label.position = pos
    label.add_theme_font_size_override("font_size", font_size)
    label.add_theme_color_override("font_color", color)
    parent.add_child(label)
    return label

func _build_lobby() -> void:
    lobby = Control.new()
    lobby.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(lobby)

    var bg := ColorRect.new()
    bg.color = Color(0.015, 0.025, 0.045)
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    lobby.add_child(bg)

    var glow := ColorRect.new()
    glow.color = Color(0.02, 0.25, 0.36, 0.32)
    glow.position = Vector2(0, 80)
    glow.size = Vector2(650, 560)
    lobby.add_child(glow)

    _label(lobby, "SHADOW SHOOTER", Vector2(55, 48), 46, Color(0.32, 0.9, 1))
    _label(lobby, "BATTLE ROYALE  //  ANDROID EDITION", Vector2(62, 105), 17, Color(0.72, 0.83, 0.91))
    _label(lobby, "PROFILE  /  SHADOWBOSS", Vector2(870, 35), 19, Color(1, 0.82, 0.25))
    _label(lobby, "LV. 01      COINS  0      DIAMONDS  0", Vector2(870, 68), 15, Color(0.82, 0.88, 0.94))

    var operator := ColorRect.new()
    operator.color = Color(0.06, 0.11, 0.16)
    operator.position = Vector2(490, 190)
    operator.size = Vector2(210, 390)
    lobby.add_child(operator)
    _label(lobby, "RECON", Vector2(550, 220), 28, Color(0.36, 0.92, 1))
    _label(lobby, "OPERATOR", Vector2(545, 540), 16, Color(0.8, 0.9, 0.95))

    var menu_items := ["STORE", "LUCK ROYALE", "CHARACTER", "VAULT", "PET", "WEAPON", "MISSIONS", "EVENTS"]
    for i in range(menu_items.size()):
        var item := Button.new()
        item.text = menu_items[i]
        item.position = Vector2(35, 180 + i * 55)
        item.size = Vector2(205, 46)
        item.add_theme_font_size_override("font_size", 18)
        item.add_theme_stylebox_override("normal", _style(Color(0.025, 0.06, 0.1, 0.92)))
        lobby.add_child(item)

    _label(lobby, "DAILY MISSIONS", Vector2(850, 215), 23, Color(0.35, 0.9, 1))
    _label(lobby, "Complete 3 matches\nClaim your daily reward\nSurvive the safe zone", Vector2(850, 255), 18, Color(0.86, 0.91, 0.96))
    _label(lobby, "LOADOUT  /  SMG", Vector2(850, 390), 21, Color(1, 0.8, 0.25))
    _label(lobby, "MP5     •     MP40\nSHADOW-9     •     SPECTRE-45", Vector2(850, 430), 17, Color(0.8, 0.88, 0.94))

    var map_card := ColorRect.new()
    map_card.position = Vector2(265, 600)
    map_card.size = Vector2(330, 75)
    map_card.color = Color(0.03, 0.08, 0.12)
    lobby.add_child(map_card)
    _label(lobby, "BR-RANKED  /  TRAINING ISLAND", Vector2(280, 620), 18, Color(0.85, 0.92, 0.98))

    var start := Button.new()
    start.text = "START MATCH  ▶"
    start.position = Vector2(820, 570)
    start.size = Vector2(370, 88)
    start.add_theme_font_size_override("font_size", 29)
    start.add_theme_color_override("font_color", Color(0.04, 0.04, 0.04))
    start.add_theme_stylebox_override("normal", _style(Color(1, 0.76, 0.08)))
    start.pressed.connect(_start_match)
    lobby.add_child(start)

    _label(lobby, "CONCEPT LOBBY  •  OFFLINE BOT MATCH", Vector2(55, 675), 14, Color(0.5, 0.66, 0.75))

func _material(color: Color) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    roughness_setup(mat)
    return mat

func roughness_setup(mat: StandardMaterial3D) -> void:
    mat.roughness = 0.88

func _start_match() -> void:
    if started:
        return
    started = true
    lobby.queue_free()
    _make_world()
    _make_player()
    _make_bots(8)
    _make_hud()

func _make_world() -> void:
    var env_node := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.07, 0.11, 0.14)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.65, 0.72, 0.78)
    env.ambient_light_energy = 0.8
    env_node.environment = env
    add_child(env_node)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.2
    add_child(sun)

    _add_box(Vector3(0, -0.5, 0), Vector3(90, 1, 90), Color(0.16, 0.23, 0.19))
    for i in range(20):
        var x := randf_range(-38, 38)
        var z := randf_range(-38, 38)
        if Vector2(x, z).length() > 10:
            _add_box(Vector3(x, 2.2, z), Vector3(randf_range(3, 7), 4.4, randf_range(3, 7)), Color(0.23, 0.3, 0.34))
    for i in range(18):
        _add_box(Vector3(randf_range(-40, 40), 0.65, randf_range(-40, 40)), Vector3(3.5, 1.3, 0.8), Color(0.34, 0.38, 0.32))

func _add_box(pos: Vector3, dimensions: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.position = pos
    var mesh := MeshInstance3D.new()
    var box_mesh := BoxMesh.new()
    box_mesh.size = dimensions
    mesh.mesh = box_mesh
    mesh.material_override = _material(color)
    body.add_child(mesh)
    var collision := CollisionShape3D.new()
    var box_shape := BoxShape3D.new()
    box_shape.size = dimensions
    collision.shape = box_shape
    body.add_child(collision)
    add_child(body)

func _make_player() -> void:
    player = CharacterBody3D.new()
    player.position = Vector3(0, 1.1, 0)
    var mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.45
    capsule.height = 1.8
    mesh.mesh = capsule
    mesh.material_override = _material(Color(0.04, 0.68, 0.82))
    player.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.45
    shape.height = 1.8
    collision.shape = shape
    player.add_child(collision)
    add_child(player)

    camera = Camera3D.new()
    camera.position = Vector3(0, 5, 8)
    camera.rotation_degrees = Vector3(-22, 0, 0)
    camera.current = true
    player.add_child(camera)

func _make_bots(amount: int) -> void:
    for i in range(amount):
        var bot := CharacterBody3D.new()
        bot.position = Vector3(randf_range(-35, 35), 1, randf_range(-35, 35))
        var mesh := MeshInstance3D.new()
        var capsule := CapsuleMesh.new()
        capsule.radius = 0.43
        capsule.height = 1.75
        mesh.mesh = capsule
        mesh.material_override = _material(Color(0.78, 0.19, 0.15))
        bot.add_child(mesh)
        var collision := CollisionShape3D.new()
        var shape := CapsuleShape3D.new()
        shape.radius = 0.43
        shape.height = 1.75
        collision.shape = shape
        bot.add_child(collision)
        bot.set_meta("hp", 100.0)
        bot.set_meta("cooldown", randf_range(1.0, 3.0))
        add_child(bot)
        bots.append(bot)

func _make_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var panel := ColorRect.new()
    panel.position = Vector2(18, 16)
    panel.size = Vector2(370, 72)
    panel.color = Color(0.01, 0.02, 0.03, 0.78)
    hud.add_child(panel)
    stats_label = _label(hud, "", Vector2(30, 28), 20, Color(0.35, 0.92, 1))
    status_label = _label(hud, "", Vector2(20, 100), 18, Color(1, 0.8, 0.3))

    var fire := Button.new()
    fire.text = "FIRE"
    fire.position = Vector2(1060, 555)
    fire.size = Vector2(155, 100)
    fire.add_theme_font_size_override("font_size", 25)
    fire.add_theme_stylebox_override("normal", _style(Color(0.85, 0.2, 0.16, 0.95)))
    fire.button_down.connect(func(): fire_held = true)
    fire.button_up.connect(func(): fire_held = false)
    hud.add_child(fire)

    var reload := Button.new()
    reload.text = "RELOAD"
    reload.position = Vector2(1060, 470)
    reload.size = Vector2(155, 60)
    reload.pressed.connect(func(): ammo = 30)
    hud.add_child(reload)

    var jump := Button.new()
    jump.text = "JUMP"
    jump.position = Vector2(890, 570)
    jump.size = Vector2(130, 75)
    jump.pressed.connect(_jump)
    hud.add_child(jump)

    _label(hud, "MOVE: WASD / ARROWS     AIM: DRAG SCREEN", Vector2(390, 675), 15, Color(0.85, 0.9, 0.95))

func _jump() -> void:
    if is_instance_valid(player):
        player.velocity.y = 7.0

func _unhandled_input(event: InputEvent) -> void:
    if not started or not is_instance_valid(player):
        return
    if event is InputEventScreenDrag and event.position.x > 0.45 * get_viewport().get_visible_rect().size.x:
        player.rotate_y(-event.relative.x * 0.004)
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
        player.rotate_y(-event.relative.x * 0.004)

func _physics_process(delta: float) -> void:
    if not started or not is_instance_valid(player):
        return
    var input_dir := Vector2.ZERO
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
        input_dir.y -= 1
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
        input_dir.y += 1
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
        input_dir.x -= 1
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
        input_dir.x += 1
    input_dir = input_dir.normalized()
    var forward := -player.global_transform.basis.z
    var right := player.global_transform.basis.x
    var move := right * input_dir.x + forward * -input_dir.y
    player.velocity.x = move.x * 7.0
    player.velocity.z = move.z * 7.0
    if not player.is_on_floor():
        player.velocity.y -= 20.0 * delta
    else:
        player.velocity.y = minf(player.velocity.y, 0.0)
    player.move_and_slide()

func _process(delta: float) -> void:
    if not started or not is_instance_valid(player):
        return
    zone_clock += delta
    if zone_clock >= 12.0:
        zone_clock = 0.0
        safe_radius = maxf(12.0, safe_radius - 3.0)
    if player.global_position.length() > safe_radius:
        health -= delta * 4.0
    _update_bots(delta)
    if fire_held:
        _shoot()
    stats_label.text = "HP %d     MP5 %02d/120     KILLS %d" % [int(maxf(0, health)), ammo, kills]
    status_label.text = "SAFE ZONE %.0f m     BOTS %d" % [safe_radius, bots.size()]

func _shoot() -> void:
    if ammo <= 0 or not is_instance_valid(camera):
        return
    ammo -= 1
    var origin := camera.global_position
    var target := origin + (-camera.global_transform.basis.z * 90.0)
    var query := PhysicsRayQueryParameters3D.create(origin, target)
    query.exclude = [player]
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if not hit.is_empty() and bots.has(hit.collider):
        var target_bot := hit.collider as CharacterBody3D
        var hp := float(target_bot.get_meta("hp")) - 35.0
        target_bot.set_meta("hp", hp)
        if hp <= 0:
            bots.erase(target_bot)
            target_bot.queue_free()
            kills += 1

func _update_bots(delta: float) -> void:
    for bot in bots.duplicate():
        if not is_instance_valid(bot):
            bots.erase(bot)
            continue
        var offset := player.global_position - bot.global_position
        var distance := offset.length()
        if distance > 4.0:
            var direction := offset.normalized()
            bot.velocity.x = direction.x * 2.0
            bot.velocity.z = direction.z * 2.0
            bot.move_and_slide()
        var cooldown := float(bot.get_meta("cooldown")) - delta
        if distance < 25.0 and cooldown <= 0.0:
            health -= 5.0
            cooldown = randf_range(1.8, 3.2)
        bot.set_meta("cooldown", cooldown)
