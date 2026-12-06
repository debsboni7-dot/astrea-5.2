extends Node3D

const GRASS := Color(0.31, 0.48, 0.30)
const WOOD := Color(0.30, 0.16, 0.09)
const ROOF := Color(0.18, 0.22, 0.24)
const STONE := Color(0.47, 0.48, 0.43)
const PINK := Color(0.91, 0.49, 0.65)

func _ready() -> void:
 _build_environment()

func _mat(color: Color, roughness := 0.9, transparency := false) -> StandardMaterial3D:
 var material := StandardMaterial3D.new()
 material.albedo_color = color
 material.roughness = roughness
 if transparency:
  material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
 return material

func _box(parent: Node, name: String, pos: Vector3, size: Vector3, color: Color, collision := false) -> Node3D:
 var body: Node3D
 if collision:
  body = StaticBody3D.new()
 else:
  body = Node3D.new()
 body.name = name
 body.position = pos
 parent.add_child(body)
 var mesh_instance := MeshInstance3D.new()
 var mesh := BoxMesh.new()
 mesh.size = size
 mesh.material = _mat(color)
 mesh_instance.mesh = mesh
 body.add_child(mesh_instance)
 if collision:
  var shape := CollisionShape3D.new()
  var box_shape := BoxShape3D.new()
  box_shape.size = size
  shape.shape = box_shape
  body.add_child(shape)
 return body

func _cylinder(parent: Node, name: String, pos: Vector3, height: float, radius: float, color: Color) -> MeshInstance3D:
 var item := MeshInstance3D.new()
 item.name = name
 item.position = pos
 var mesh := CylinderMesh.new()
 mesh.height = height
 mesh.top_radius = radius * 0.82
 mesh.bottom_radius = radius
 mesh.radial_segments = 8
 mesh.material = _mat(color)
 item.mesh = mesh
 parent.add_child(item)
 return item

func _sphere(parent: Node, pos: Vector3, scale_value: Vector3, color: Color) -> void:
 var item := MeshInstance3D.new()
 item.position = pos
 item.scale = scale_value
 var mesh := SphereMesh.new()
 mesh.radial_segments = 10
 mesh.rings = 6
 mesh.material = _mat(color)
 item.mesh = mesh
 parent.add_child(item)


func _model(parent: Node, asset_path: String, node_name: String, position: Vector3, scale_value: Vector3 = Vector3.ONE) -> Node3D:
 var packed := load(asset_path) as PackedScene
 if packed == null:
  return _box(parent, node_name + " fallback", position, Vector3(1, 1, 1), WOOD)
 var instance := packed.instantiate() as Node3D
 if instance == null:
  return _box(parent, node_name + " fallback", position, Vector3(1, 1, 1), WOOD)
 instance.name = node_name
 instance.position = position
 instance.scale = scale_value
 parent.add_child(instance)
 return instance

func _build_environment() -> void:
 # Flat central clearing plus rounded, low collision mounds creates gentle terrain.
 _box(self, "Walkable Meadow", Vector3(0, -0.3, 0), Vector3(96, 0.6, 96), GRASS, true)
 for hill in [Vector3(-27, 0.7, -20), Vector3(28, 0.9, -24), Vector3(-30, 0.55, 25), Vector3(30, 0.65, 28)]:
  var shape := SphereShape3D.new()
  shape.radius = 1
  var body := StaticBody3D.new()
  body.position = hill
  add_child(body)
  var collision := CollisionShape3D.new()
  collision.shape = shape
  collision.scale = Vector3(9, 1.2, 10)
  body.add_child(collision)
  _sphere(body, Vector3.ZERO, Vector3(9, 1.2, 10), Color(0.37, 0.50, 0.33))
 # River and raised banks: water is a lightweight translucent surface.
 _box(self, "West Riverbank", Vector3(-3.6, 0.05, 0), Vector3(4.5, 0.25, 84), Color(0.28, 0.48, 0.34), true)
 _box(self, "East Riverbank", Vector3(3.6, 0.05, 0), Vector3(4.5, 0.25, 84), Color(0.28, 0.48, 0.34), true)
 var water := MeshInstance3D.new()
 water.name = "River"
 water.position = Vector3(0, 0.12, 0)
 var plane := PlaneMesh.new()
 plane.size = Vector2(2.7, 84)
 var water_mat := _mat(Color(0.20, 0.59, 0.69, 0.78), 0.24, true)
 water_mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
 plane.material = water_mat
 water.mesh = plane
 add_child(water)
 # Trois franchissements praticables est-ouest; les GLB Kenney habillent les ponts.
 # La place reste centrée aux coordonnées d’horaire d’Astrea (0, 0, -3).
 for z in [-24.0, 0.0, 24.0]:
  var bridge := _box(self, "Wooden Bridge", Vector3(0, 0.58, z), Vector3(8.2, 0.25, 2.4), Color(0.43, 0.25, 0.14), true)
  _model(self, "res://assets/models/nature/bridge_wood.glb", "Kenney Bridge Deck", Vector3(0, 0.73, z), Vector3(1.0, 1.0, 1.0))
  for x in [-3.5, 3.5]:
   _box(bridge, "Bridge Rail", Vector3(x, 0.65, 0), Vector3(0.14, 0.5, 2.4), Color(0.28, 0.14, 0.08))
  for x in [-2.5, 0.0, 2.5]:
   _cylinder(bridge, "Bridge Support", Vector3(x, -0.55, 0), 1.2, 0.12, WOOD)
 # Fine grass tufts use one low-poly mesh and a compact MultiMesh batch.
 var grass_multimesh := MultiMesh.new()
 grass_multimesh.transform_format = MultiMesh.TRANSFORM_3D
 var tuft := PrismMesh.new()
 tuft.size = Vector3(0.13, 0.42, 0.13)
 tuft.subdivide_width = 0
 tuft.material = _mat(Color(0.48, 0.62, 0.35))
 grass_multimesh.mesh = tuft
 grass_multimesh.instance_count = 180
 var rng := RandomNumberGenerator.new()
 rng.seed = 52026
 for index in range(grass_multimesh.instance_count):
  var gx := rng.randf_range(-34.0, 34.0)
  var gz := rng.randf_range(-40.0, 40.0)
  if absf(gx) < 1.8 or (absf(gx - 12.0) < 6.0 and absf(gz + 15.0) < 6.0):
   gx += 7.0
  var transform := Transform3D(Basis().rotated(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3.ONE * rng.randf_range(0.7, 1.25)), Vector3(gx, 0.22, gz))
  grass_multimesh.set_instance_transform(index, transform)
 var grass := MultiMeshInstance3D.new()
 grass.name = "Grass Patches"
 grass.multimesh = grass_multimesh
 add_child(grass)
 # Stepping-stone path to the house.
 for i in range(12):
  var stone := _box(self, "Path Stone", Vector3(6.8, 0.12, -18.0 + i * 2.0), Vector3(1.5, 0.18, 1.3), STONE, true)
  stone.rotation.y = float(i % 3) * 0.12
 # Voie principale: pont est (z=0) vers la place, contournant l’eau et la zone de départ.
 for i in range(5):
  _box(self, "Village Main Road Stone", Vector3(3.8 - i, 0.08, 0), Vector3(0.95, 0.12, 1.25), Color(0.58, 0.55, 0.47))
 for i in range(1, 4):
  _box(self, "Square Approach Stone", Vector3(0, 0.08, -float(i)), Vector3(1.25, 0.12, 0.95), Color(0.58, 0.55, 0.47))
 # Simple timber fence along les jardins, hors de la voie principale.
 for fence_z in [-21.0, -10.0]:
  for post_x in [7.0, 9.5, 12.0, 14.5, 17.0]:
   _box(self, "Garden Fence Post", Vector3(post_x, 0.65, fence_z), Vector3(0.16, 1.3, 0.16), WOOD, true)
  _box(self, "Garden Fence Rail", Vector3(12.0, 0.85, fence_z), Vector3(10.0, 0.16, 0.14), Color(0.41, 0.25, 0.15), true)
  for segment_x in [8.0, 10.5, 13.0, 15.5]:
   _model(self, "res://assets/models/nature/fence_simple.glb", "Kenney Garden Fence", Vector3(segment_x, 0.4, fence_z), Vector3(0.5, 0.5, 0.5))
 # Traditional home: collidable floor, walls, entry door and tiled roof.
 var house := Node3D.new()
 house.name = "Japanese House"
 house.position = Vector3(12, 0, -15)
 add_child(house)
 _box(house, "Raised Interior Floor", Vector3(0, 0.2, 0), Vector3(9, 0.4, 8), Color(0.56, 0.39, 0.24), true)
 for x in [-4.25, 4.25]:
  _box(house, "Timber Wall", Vector3(x, 1.8, 0), Vector3(0.5, 3.2, 7.6), Color(0.71, 0.57, 0.39), true)
 for z in [-3.8, 3.8]:
  _box(house, "Timber Wall", Vector3(0, 1.8, z), Vector3(8, 3.2, 0.45), Color(0.71, 0.57, 0.39), true)
 _box(house, "Front Door", Vector3(0, 1.25, 4.05), Vector3(1.35, 2.3, 0.16), WOOD, true)
 _box(house, "Porch", Vector3(0, 0.26, 5.0), Vector3(5.2, 0.32, 2.0), Color(0.46, 0.29, 0.17), true)
 _box(house, "Roof Eaves", Vector3(0, 3.55, 0), Vector3(11, 0.35, 9.5), ROOF)
 for i in range(9):
  _box(house, "Roof Tile Ridge", Vector3(-4.4 + i * 1.1, 3.78, 0), Vector3(0.9, 0.12, 8.6), Color(0.25, 0.29, 0.31))
 # Deux façades de maisons modulaires Kenney, alignées sur la rue à l’est; la maison d’Astrea reste à (12,0,-15).
 for house_pos in [Vector3(20, 0, -7), Vector3(20, 0, 8)]:
  var frontage := Node3D.new()
  frontage.name = "Kenney Village House"
  frontage.position = house_pos
  frontage.rotation.y = -PI / 2.0 # Entrée tournée vers l’ouest, côté place et rue.
  add_child(frontage)
  _model(frontage, "res://assets/models/village/floor.glb", "Floor", Vector3.ZERO, Vector3(3, 1, 3))
  _model(frontage, "res://assets/models/village/wall-window-square.glb", "Rear Window Wall", Vector3(0, 1.5, -3), Vector3(3, 3, 1))
  _model(frontage, "res://assets/models/village/wall.glb", "Side Wall A", Vector3(-3, 1.5, 0), Vector3(1, 3, 3))
  _model(frontage, "res://assets/models/village/wall.glb", "Side Wall B", Vector3(3, 1.5, 0), Vector3(1, 3, 3))
  _model(frontage, "res://assets/models/village/wall-doorway-square.glb", "Front Door Wall", Vector3(0, 1.5, 3), Vector3(3, 3, 1))
  _model(frontage, "res://assets/models/village/roof-flat-center.glb", "Roof", Vector3(0, 3, 0), Vector3(3.3, 1, 3.3))
 # Torii gate near the stone trail.
 _box(self, "Torii Post", Vector3(8, 1.8, 11), Vector3(0.45, 3.6, 0.45), Color(0.69, 0.18, 0.12), true)
 _box(self, "Torii Post", Vector3(13, 1.8, 11), Vector3(0.45, 3.6, 0.45), Color(0.69, 0.18, 0.12), true)
 _box(self, "Torii Crossbeam", Vector3(10.5, 3.6, 11), Vector3(6.5, 0.45, 0.65), Color(0.69, 0.18, 0.12), true)
 _box(self, "Torii Lintel", Vector3(10.5, 3.95, 11), Vector3(7.2, 0.28, 0.8), Color(0.27, 0.18, 0.14))
 # Low-poly tree grove, alternating forest green and cherry-blossom crowns.
 var tree_positions := [Vector3(-13, 0, -17), Vector3(15, 0, -29), Vector3(-17, 0, 10), Vector3(18, 0, 18), Vector3(-21, 0, 31), Vector3(23, 0, -4), Vector3(-25, 0, -36), Vector3(29, 0, 36), Vector3(4, 0, 35), Vector3(-8, 0, -36)]
 for i in tree_positions.size():
  var tree := Node3D.new()
  tree.position = tree_positions[i]
  add_child(tree)
  var foliage := PINK if i % 3 == 0 else Color(0.22, 0.42, 0.24)
  var visual := _model(tree, "res://assets/models/nature/tree_default.glb", "Kenney Tree", Vector3.ZERO, Vector3.ONE)
  if visual.get_child_count() == 0:
   _cylinder(tree, "Trunk", Vector3(0, 1.15, 0), 2.3, 0.24, WOOD)
   _sphere(tree, Vector3(0, 2.6, 0), Vector3(1.25, 1.3, 1.2), foliage)
 # Lanterns and rocks as recognizable silhouettes.
 for pos in [Vector3(2.5, 0, -3.0), Vector3(-2.5, 0, -3.0), Vector3(7, 0, 4), Vector3(15, 0, 5), Vector3(-6, 0, 14)]:
  _box(self, "Stone Lantern Base", pos + Vector3(0, 0.3, 0), Vector3(0.8, 0.6, 0.8), STONE, true)
  _box(self, "Lantern Pillar", pos + Vector3(0, 1.0, 0), Vector3(0.35, 0.9, 0.35), Color(0.57, 0.54, 0.44), true)
  _box(self, "Lantern Cap", pos + Vector3(0, 1.6, 0), Vector3(0.85, 0.2, 0.85), Color(0.39, 0.40, 0.36))
 for pos in [Vector3(-5, 0.25, -8), Vector3(20, 0.35, 25), Vector3(-20, 0.3, 19), Vector3(5, 0.2, 30)]:
  _model(self, "res://assets/models/nature/rock_largeA.glb", "Kenney River Rock", pos, Vector3(0.7, 0.45, 0.7))
 # Mobile-friendly ambient outdoor lighting and soft atmospheric sky.
 var environment := WorldEnvironment.new()
 var env := Environment.new()
 env.background_mode = Environment.BG_SKY
 var sky := Sky.new()
 var sky_material := ProceduralSkyMaterial.new()
 sky_material.sky_top_color = Color(0.28, 0.48, 0.70)
 sky_material.sky_horizon_color = Color(0.79, 0.84, 0.78)
 sky_material.ground_bottom_color = Color(0.23, 0.31, 0.24)
 sky_material.ground_horizon_color = Color(0.56, 0.62, 0.49)
 sky.sky_material = sky_material
 env.sky = sky
 env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color = Color(0.72, 0.79, 0.86)
 env.ambient_light_energy = 0.7
 env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
 env.fog_enabled = true
 env.fog_light_color = Color(0.72, 0.80, 0.77)
 env.fog_density = 0.003
 environment.environment = env
 add_child(environment)
 var sun := DirectionalLight3D.new()
 sun.rotation = Vector3(-0.8, -0.5, 0)
 sun.light_color = Color(1.0, 0.9, 0.73)
 sun.light_energy = 1.05
 sun.shadow_enabled = true
 add_child(sun)
