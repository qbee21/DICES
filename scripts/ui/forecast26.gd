extends RefCounted

const Forecast=preload("res://scripts/core/forecast26.gd")

# Rebuilt with the board so neither a new selection nor a new roll can
# reuse stale numbers. The overlay never captures the mouse or focus.
static func mount(ui,all_in:bool=false)->void:
	if ui.tutorial>=0 or not ui.r.choosing():return
	var view:=View.new()
	view.name="Forecast26"
	view.ui=ui
	view.all_in=all_in
	view.z_index=20
	view.visible=false
	ui.put(view,0,0,1920,1080)
	view.requested=all_in or Input.is_key_pressed(KEY_SHIFT)

class View extends Control:
	var ui
	var all_in:=false
	var requested:=false
	var forecast:Forecast
	var numbers:Array[Label]=[]
	var status:Label

	func _input(event:InputEvent)->void:
		if not all_in and event is InputEventKey and event.keycode==KEY_SHIFT:
			requested=event.pressed

	func _notification(what:int)->void:
		if what==NOTIFICATION_APPLICATION_FOCUS_OUT and not all_in:requested=false

	func _process(_delta:float)->void:
		visible=requested and not ui.busy
		if not visible:return
		if not forecast:
			forecast=Forecast.new(ui.r,all_in)
			draw_panel()
		if forecast.done<forecast.count:
			if forecast.step():
				if not forecast.odds:
					value(1,percent(forecast.busts,forecast.count,forecast.exact))
				value(2,percent(forecast.improved,forecast.count,forecast.exact))
				value(3,percent(forecast.kills,forecast.count,forecast.exact))
				status.text=(tr2("Все исходы · %d","All outcomes · %d") if forecast.exact else tr2("Оценка · %d проб","Estimate · %d trials"))%forecast.count
			else:status.text=tr2("Расчёт %d/%d","Calculating %d/%d")%[forecast.done,forecast.count]

	func tr2(ru:String,en:String)->String:
		return en if ui.prefs.lang else ru

	func percent(n:int,total:int,exact:bool)->String:
		var p:=n*100./total
		var text:=("%.1f"%p).trim_suffix(".0")
		if p>0. and p<.05:text="<0.1"
		if p<100. and p>99.95:text=">99.9"
		if not ui.prefs.lang:text=text.replace(".",",")
		return ("" if exact else "≈ ")+text+"%"

	func line(text:String,x:int,y:int,w:int,h:int,sz:int,color:Color,align:int=1)->Label:
		var label:Label=ui.label(text,x,y,w,h,sz,color,align)
		label.reparent(self,false)
		return label

	func value(index:int,text:String)->void:
		var label:=numbers[index]
		label.text=text
		label.add_theme_font_size_override("font_size",ui.fit(ui.HEAD,text,34,label.size.x-4))

	func draw_panel()->void:
		var x:=560 if all_in else 320
		var y:=325 if all_in else 139
		var w:=800 if all_in else 1280
		var h:=380 if all_in else 208
		ui.panel(x,y,w,h,ui.INK,ui.RIM,20,6).reparent(self,false)
		if not forecast.count:
			var hit:Dictionary=ui.r.forecast()
			line(tr2("Удар сейчас   %s    ·    Снимете %s HP","Strike now   %s    ·    Remove %s HP")%[ui.form(hit.net),ui.form(hit.removed)],x+24,y+34,w-48,62,32,ui.SUN)
			line(tr2("Закрепите кубики для прогноза переброса","Hold dice for a reroll forecast"),x+24,y+104,w-48,64,28,ui.CREAM)
			return
		var title:=tr2("Переброс свободных кубиков","Reroll free dice")
		if forecast.hot:title=tr2("Бросить все · Hot Dice","Roll all · Hot Dice")
		if all_in:title=tr2("Ва-банк · удар ×2","All in · strike ×2")
		line(title,x+28,y+9,w-342,44,26,ui.SUN,0)
		status=line("",x+w-314,y+9,286,44,20,ui.LOW,2)
		var risk:=tr2("Поражение","Defeat") if all_in else tr2("Болт","Bust")
		var captions:=[tr2("Удар сейчас","Strike now"),risk,tr2("Удар сильнее","Stronger hit"),tr2("Добивание","Win fight")]
		var colors:=[ui.CREAM,ui.RED,ui.BLUE,ui.MINT]
		var columns:=2 if all_in else 4
		var width:=floori((w-40.)/columns)
		for i in 4:
			var left:=x+24+width*(i%columns)
			var top:=y+58+floori(float(i)/columns)*109
			ui.panel(left,top,width-8,96 if all_in else 88,ui.PANEL).reparent(self,false)
			line(captions[i],left+8,top+4,width-24,33,22,ui.LOW)
			numbers.append(line("…",left+8,top+35,width-24,49,34,colors[i]))
		value(0,ui.form(forecast.current))
		if forecast.odds:value(1,percent(forecast.odds.misses,forecast.odds.outcomes,true))
		var note:=tr2("Сейчас снимете %s HP","Current HP loss %s")%ui.form(forecast.removed)
		if all_in:
			note=tr2("Болт завершит бой поражением","A bust loses the fight")
			line(tr2("Успех сразу наносит удар","A successful roll strikes immediately"),x+20,y+h-99,w-40,41,23,ui.CREAM)
		elif forecast.odds and not forecast.odds.misses:
			note+=tr2("    ·    Болт исключён","    ·    No bust risk")
		else:
			var penalty:=tr2("При болте","On bust")
			if not ui.s.shield and not (not ui.s.busts and 49 in ui.D.relics(ui.s)):
				penalty+=tr2(" −1 попытка"," −1 attempt")
			else:penalty+=tr2(" попытка сохранится"," keep attempt")
			if forecast.loss:penalty+=tr2("   −%s из банка","   −%s banked")%ui.form(forecast.loss)
			note+="    ·    "+penalty
		line(note,x+22,y+h-54,w-44,44,22,ui.RED if all_in else ui.LOW)
