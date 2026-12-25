class_name ServiceBoot
## Installs the service autoloads into a probe's SceneTree. Under
## `godot -s <probe>` a custom SceneTree replaces the main loop and project
## autoloads are NOT instanced — any probe that exercises code using the
## services must call ServiceBoot.install(get_root()) in _init() first.
## Keep this list in lockstep with [autoload] in project.godot.

const SERVICES := [
	["Events", "res://services/events.gd"],
	["Pad", "res://services/pad.gd"],
	["Audio", "res://services/audio.gd"],
	["Save", "res://services/save.gd"],
	["Game", "res://services/game.gd"],
	["Data", "res://services/data.gd"],
]


static func install(root: Node) -> void:
	for entry in SERVICES:
		if root.get_node_or_null(NodePath(entry[0])) == null:
			var n: Node = load(entry[1]).new()
			n.name = entry[0]
			root.add_child(n)
