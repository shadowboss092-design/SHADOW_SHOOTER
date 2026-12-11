extends CharacterBody3D

@export var move_speed := 7.0
var gravity := 18.0

func _ready():
    var shape = CollisionShape3D.new()
    var capsule = CapsuleShape3D.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    shape.shape = capsule
    add_child(shape)
    var visual = MeshInstance3D.new()
    var mesh = CapsuleMesh.new()
    mesh.radius = 0.42
    mesh.height = 1.8
    visual.mesh = mesh
    visual.position.y = 0.9
    var mat = StandardMaterial3D.new()
    mat.albedo_color = Color("#16758a")
    visual.material_override = mat
    add_child(visual)

func _physics_process(delta):
    var root = get_parent()
    var v = root.joystick_value if root else Vector2.ZERO
    if v.length() < 0.08:
        v = Input.get_vector("move_left","move_right","move_forward","move_back")
    var direction = (transform.basis * Vector3(v.x,0,v.y)).normalized()
    velocity.x = direction.x * move_speed
    velocity.z = direction.z * move_speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0
    move_and_slide()
