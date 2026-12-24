extends "res://tests/screens15.gd"

func move_to(p:Vector2)->void:
	var event:=InputEventMouseMotion.new()
	event.position=root.get_final_transform()*p
	Input.parse_input_event(event)
	await process_frame
	await process_frame

func _initialize()->void:
	if "--qa" not in OS.get_cmdline_user_args():quit(1);return
	await process_frame
	ui=load("res://scenes/main.tscn").instantiate()
	root.add_child(ui)
	ui.prefs.merge({"lang":0,"speed":0,"sound":0,"music":0,"scale":1.0,"tray3d":true,"reduced":false},true)
	ui.restored={"stage":1}
	ui.render()
	var first:Button=ui.buttons[0]
	var second:Button=ui.buttons[1]
	verify(ui.buttons.any(func(btn):return btn.text==ui.t("hall15")),"localized room shortcut")
	var a=first.get_child(0)
	var b=second.get_child(0)
	var bounds:=first.get_rect()
	await move_to(bounds.get_center())
	await create_timer(.24).timeout
	verify(a.lift==1. and b.lift==0.,"only hovered text unfolds")
	verify(first.get_rect()==bounds,"stable hit region")
	await move_to(second.get_rect().get_center())
	await move_to(bounds.get_center())
	await move_to(Vector2(801,350))
	await create_timer(.24).timeout
	verify(a.lift==0. and b.lift==0.,"interrupted hover returns to white")
	verify(ui.restored=={"stage":1} and not ui.s,"hover leaves run untouched")
	ui.restored={}
	ui.prefs.merge({"lang":1,"scale":1.2,"reduced":true,"tray3d":false},true)
	ui.render()
	await move_to(bounds.get_center())
	var disabled:Button=ui.layer.find_children("*","Button",false,false).filter(func(btn):return btn.text==ui.t("continue")).front()
	verify(disabled.disabled and disabled.get_child(0).lift==0.,"locked continue")
	var fresh:Button=ui.buttons[0]
	await move_to(fresh.get_rect().get_center())
	verify(fresh.get_child(0).motion==null and fresh.get_child(0).lift==1.,"reduced motion is instant")
	for btn in ui.buttons:
		var face=btn.get_child(0)
		var width:float=ui.HEAD.get_string_size(face.caption,HORIZONTAL_ALIGNMENT_LEFT,-1,face.pixels).x
		verify(width<=btn.size.x-face.padding(face.action,btn.size.y)+2,"fits "+face.caption)
	await click(fresh.get_rect().get_center())
	verify(ui.page=="new","menu click")
	print("screens_menu22 ",checks," checks, ",bad," failures")
	ui.queue_free()
	await process_frame
	quit(1 if bad else 0)
