extends Node
## The first service: it finds the files next to the program before anything else is loaded.


func _init() -> void:
	ModFiles.boot()


## Not when the program crashes, or is ended because it hangs
func _exit_tree() -> void:
	ModInfo.it_ends()
