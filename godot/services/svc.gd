class_name Svc
## Typed service locator — the migration bridge (ARCHITECTURE.md §III.6.1).
## WHY NOT bare autoload identifiers: the probe suite runs `godot -s` with a
## custom SceneTree, where autoload names are not registered — scripts that
## reference them by identifier fail to COMPILE (verified empirically). Every
## service registers itself here on _enter_tree, whether instanced by the
## [autoload] list (game boot) or by ServiceBoot.install (probes). Gameplay
## code accesses services as Svc.audio / Svc.game / … — compiles everywhere,
## typed, and swappable in tests. Long-term, components receive injected
## context and this locator shrinks to the boot layer.

static var events: EventsService
static var pad: PadService
static var audio: AudioService
static var save: SaveService
static var game: GameService
static var data: DataService
