extends CharacterBody3D
var target: Node3D
var speed := 2.2
var gravity := 18.0

func _ready():
    var collision = CollisionShape3D.new()
    var shape = CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 1.8
    collision.shape = shape
    add_child(collision)
    var body = MeshInstance3D.new()
    var mesh = CapsuleMesh.new()
    body.mesh = mesh
    body.position.y = 0.9
    var mat = StandardMaterial3D.new()
    mat.albedo_color = Color("#8d332c")
    body.material_override = mat
    add_child(body)
    target = get_parent().get_node_or_null("Player")

func _physics_process(delta):
    if not is_instance_valid(target):
        target = get_parent().get_node_or_null("Player")
    if is_instance_valid(target):
        var d = target.global_position - global_position
        d.y = 0
        if d.length() > 2.0:
            d = d.normalized()
            velocity.x = d.x * speed
            velocity.z = d.z * speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
    move_and_slide()
