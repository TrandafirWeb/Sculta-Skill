# Godot 4 editor binary, after --import. Static scene only, no rendering.
# --script res://check-import.gd -- res://door.glb [res://targets.json]
extends SceneTree

const EPS_M := 0.002
var _bounds := AABB()
var _meshes: Array[String] = []
var _origins: Dictionary = {}
var _surfaces := 0
var _unassigned := 0


func _initialize() -> void:
    # A runtime error in the checked function must never print the success marker.
    var result: Variant = call("_check")
    if result == true:
        print("SCULTA_IMPORT_OK")
        quit(0)
    else:
        printerr("SCULTA_IMPORT_FAILED")
        quit(1)


func _reject(reason: String) -> bool:
    printerr("FAIL: ", reason)
    return false


func _walk(item: Node, parent_xf: Transform3D) -> bool:
    var xf := parent_xf
    if item is Node3D:
        var spatial := item as Node3D
        xf = spatial.transform if spatial.top_level else parent_xf * spatial.transform
        if not xf.is_finite():
            return _reject("Transform non finita: " + str(item.name))
        var label := str(item.name)
        if not _origins.has(label):
            _origins[label] = []
        _origins[label].append(xf.origin)
    if item is MeshInstance3D:
        var visual := item as MeshInstance3D
        var mesh := visual.mesh
        if mesh == null or mesh.get_surface_count() == 0:
            return _reject("Mesh vuota: " + str(item.name))
        var box: AABB = xf * mesh.get_aabb()
        if not box.position.is_finite() or not box.size.is_finite():
            return _reject("AABB non finita: " + str(item.name))
        _bounds = box if _meshes.is_empty() else _bounds.merge(box)
        _meshes.append(str(item.name))
        for surface in range(mesh.get_surface_count()):
            _surfaces += 1
            if visual.get_active_material(surface) == null:
                _unassigned += 1
    for child in item.get_children():
        if not _walk(child, xf):
            return false
    return true


func _valid_vector(values: Variant) -> bool:
    if not values is Array or values.size() != 3:
        return false
    for value in values:
        if typeof(value) not in [TYPE_FLOAT, TYPE_INT] or not is_finite(float(value)):
            return false
    return true


func _expect(contract: Dictionary) -> bool:
    var dims: Variant = contract.get("size_xyz")
    var names: Variant = contract.get("parts")
    if not _valid_vector(dims) or not names is Array or names.is_empty():
        return _reject("Contratto non valido: size_xyz o parts")
    var wanted := Vector3(dims[0], dims[2], dims[1])
    if wanted.x <= 0 or wanted.y <= 0 or wanted.z <= 0:
        return _reject("Dimensioni attese non positive")
    for i in range(3):
        if absf(_bounds.size[i] - wanted[i]) > EPS_M:
            return _reject("Dimensioni Godot attese: " + str(wanted))
    var base: Variant = contract.get("base_z", 0.0)
    if typeof(base) not in [TYPE_FLOAT, TYPE_INT] or absf(_bounds.position.y - float(base)) > EPS_M:
        return _reject("Base Godot inattesa")
    var sorted_names: Array[String] = []
    for part in names:
        sorted_names.append(str(part))
    sorted_names.sort()
    _meshes.sort()
    if _meshes != sorted_names:
        return _reject("Mesh attese: " + str(sorted_names))
    if _unassigned > 0:
        return _reject("Superfici senza materiale: " + str(_unassigned))
    if contract.has("pivot"):
        var pivot: Variant = contract["pivot"]
        if not pivot is Dictionary or not _valid_vector(pivot.get("xyz")):
            return _reject("Contratto pivot non valido")
        var label := str(pivot.get("node", ""))
        var matches: Array = _origins.get(label, [])
        if matches.size() != 1:
            return _reject("Pivot non univoco o assente: " + label)
        var pos: Array = pivot["xyz"]
        var target := Vector3(pos[0], pos[2], -pos[1])
        if target.distance_to(matches[0]) > EPS_M:
            return _reject("Pivot " + label + " atteso " + str(target) + ", trovato " + str(matches[0]))
    return true


func _check() -> bool:
    var args := OS.get_cmdline_user_args()
    if args.size() < 1 or args.size() > 2:
        return _reject("Uso: -- res://asset.glb [res://targets.json]")
    for path in args:
        if not path.begins_with("res://") or ".." in path or "\\" in path:
            return _reject("Percorso non locale")
    if args[0].get_extension().to_lower() != "glb":
        return _reject("Atteso GLB")
    var packed := ResourceLoader.load(args[0], "PackedScene") as PackedScene
    if packed == null:
        return _reject("Import mancante: " + args[0])
    var instance := packed.instantiate()
    if instance == null:
        return _reject("Istanza non creata")
    var valid := _walk(instance, Transform3D.IDENTITY)
    instance.free()
    if not valid or _meshes.is_empty() or not _bounds.has_volume():
        return _reject("Nessun volume 3D valido")
    print("Asset=", args[0], " Mesh=", _meshes, " AABB=", _bounds,
          " Superfici=", _surfaces, " SenzaMateriale=", _unassigned)
    if args.size() == 1:
        print("SOLO CARICAMENTO: nessun contratto dimensionale o di nomi")
        return true
    if args[1].get_extension() != "json" or not FileAccess.file_exists(args[1]):
        return _reject("Manifest mancante")
    var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(args[1]))
    var key := args[0].get_file().get_basename()
    if not data is Dictionary or not data.get(key) is Dictionary:
        return _reject("Manifest non valido per " + key)
    return _expect(data[key])
