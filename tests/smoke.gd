extends SceneTree
const Run=preload("res://scripts/core/run.gd")
func _initialize() -> void:
	var r:=Run.new("demo")
	r.start(0)
	r.roll()
	print(r.s.values,r.preview)
	r.bank()
	print(r.s.phase)
	quit()
