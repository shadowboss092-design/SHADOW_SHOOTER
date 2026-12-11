extends Node3D
# Fictional stylized low-poly SMG placeholder mesh.
@export_enum("MP5","MP40") var weapon_type := "MP5"

func _ready():
    var dark = _material(Color("#17232b"))
    var metal = _material(Color("#596b75"))
    var cyan = _material(Color("#00a9cf"),true)
    _part("Receiver",Vector3(0.42,1.05,-0.32),Vector3(0.22,0.18,0.62),dark)
    _part("Front",Vector3(0.42,1.06,-0.78),Vector3(0.09,0.09,0.38),metal)
    _part("Stock",Vector3(0.42,1.08,0.08),Vector3(0.12,0.12,0.42),metal)
    _part("Grip",Vector3(0.42,0.84,-0.12),Vector3(0.12,0.28,0.14),dark)
    _part("Magazine",Vector3(0.42,0.83,-0.43),Vector3(0.13,0.34,0.16),dark)
    _part("Sight",Vector3(0.42,1.19,-0.38),Vector3(0.08,0.07,0.14),cyan)

func _part(label,pos,dimensions,material):
    var node = MeshInstance3D.new()
    node.name = label
    var mesh = BoxMesh.new()
    mesh.size = dimensions
    node.mesh = mesh
    node.position = pos
    node.material_override = material
    add_child(node)

func _material(color,glow=false):
    var mat = StandardMaterial3D.new()
    mat.albedo_color = color
    if glow:
        mat.emission_enabled = true
        mat.emission = color
    return mat
