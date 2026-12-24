extends "res://scripts/ui/table.gd"

func shelf_page()->void:
	header(t("prices10"),true,true)
	panel(65,145,1790,156,DIM,TEAL)
	label(t("route10"),97,161,386,45,24,LOW,0)
	label(t(s.route.room),97,212,394,57,38,MINT,0)
	label(t("base10"),522,161,358,45,24,LOW,0)
	pic("chip",523,213,50,50)
	label("+"+str(R.payout(s,s.route)),590,212,238,55,36,SUN,0)
	label(t("guide10"),901,159,907,119,27,CREAM,0,true,true)
	for i in 5:
		var key:String=["face","points","level","multi","slot"][i]
		var x:=70+360*i
		panel(x,337,340,413,PANEL,TEAL,20,7)
		pic(key,x+81,364,178,171)
		label(t(key),x+18,545,304,58,32)
		label(t(key+"info"),x+22,604,296,122,25,LOW,1,true,true)
		var price:=M.shop_price(s,key)
		panel(x,769,340,74,DIM,TEAL)
		pic("chip",x+56,781,48,48)
		label(t("cost10")+"   "+str(price),x+119,775,182,60,30,SUN if s.chips>=price else LOW,0)
	label(t("backkey10"),529,919,322,74,26,LOW)
	button(t("back10"),884,917,526,79,"back",0,MINT)

var path_pick:=-1

func style_page()->void:
	header(t("pathTitle10"),true,true)
	panel(65,145,1790,156,DIM,TEAL)
	label(t("pathGuide10"),106,156,1112,127,30,CREAM,0,true,true)
	label(t("pathHint10"),1294,160,509,121,25,LOW,0,true,true)
	for i in 3:
		var rid:int=M.START_PATHS[i]
		var x:=144+555*i
		var active:=path_pick==i
		var color:=MINT if active else TEAL
		button("",x-7,313,536,443,"style_select",i,color)
		item_card("r"+str(rid),x,320,522,429)
		label(str(i+1),x+14,338,53,43,29,SUN)
		button(t("style"+str(rid))+"    /    "+str(M.path_price(s,rid)),x,771,522,72,"style_select",i,color)
	if path_pick>=0:
		var id:int=M.START_PATHS[path_pick]
		var price:=M.path_price(s,id)
		label(item("r"+str(id)),215,922,695,78,40,MINT,2)
		button(t("buy")+"   /   "+str(price) if price<=s.chips else t("priceShort10"),973,917,575,88,"style_buy",0,SUN,price<=s.chips)
	else:
		label(t("pathHint10"),260,920,1400,80,30,LOW)

var order_pick:=-1

func orders_page()->void:
	header(t("orders16"),true,true,900)
	var offers:=M.order_board(s)
	panel(65,153,1790,121,DIM,TEAL,20,7)
	label(t("orderHelp16"),96,164,1195,96,26,CREAM,0,true,true)
	label(t("active")+"   %d/%d    ·    "%[s.active.size(),M.capacity(s)]+t("reserve")+"   %d/3"%s.reserve.size(),1309,172,510,78,25,LOW,2)
	var left:=960.-(offers.size()*360-20)*.5
	for i in offers.size():
		var g:Dictionary=offers[i]
		var key:="r"+str(g.id)
		var x:=left+360*i
		var col:=SUN if i==order_pick else (MINT if g.partner else TEAL)
		label(t("family"+str(g.family)).to_upper(),x,282,340,46,22,CREAM)
		button("",x-5,328,350,429,"order_pick",i,col)
		item_card(key,x,333,340,419)
		var num:=label(str(i+1),x+14,346,45,46,26,SUN)
		num.add_theme_stylebox_override("normal",skin(INK,TEAL,12))
		button((t("partner13") if g.partner else t("choose16"))+"   /   "+str(g.price),x,770,340,68,"order_pick",i,col,true,26)
	panel(65,864,1790,157,DIM,TEAL,22,7)
	if order_pick<0 or order_pick>=offers.size():
		label(t("select16"),91,897,1738,93,33,LOW)
		return
	var selected_offer:Dictionary=offers[order_pick]
	var rid:int=selected_offer.id
	var other:=rid^1
	var link:="y"+str(11+int((rid-94)/2.))
	pic(link,87,880,122,122)
	var pair:=t("activeOrder16" if selected_offer.partner else "with16")+"   ·   "+item("r"+str(other))
	label(item(link)+"   /   "+pair,236,878,1032,52,30,MINT if selected_offer.partner else SUN,0)
	label(item(link,"desc"),236,931,1032,70,25,CREAM,0,true,true)
	var room:bool=s.active.size()<M.capacity(s)
	var space:bool=room or s.reserve.size()<3
	var price:int=selected_offer.price
	var caption:=t("go16" if room else "reserve16") if space else t("inventoryFull")
	if s.chips<price:caption=t("priceShort10")
	var after:int=s.chips-price
	label(t("balance16")+"   "+str(s.chips)+"   ›   "+str(after) if after>=0 else t("short16")+"   "+str(-after),1301,873,514,42,24,MINT if after>=0 else RED)
	button("Enter   ·   "+caption+"   /   "+str(price),1301,921,514,74,"order_buy",rid,SUN,space and after>=0,25)

func shop_page() -> void:
	pic("textures/logo",52,16,268,103)
	var title:=t(s.free if s.free else "shop")
	panel(637,16,646,89,DIM,RIM,20,6)
	label(title,661,18,598,82,51)
	if not s.free:
		button("J   ·   "+t("board16"),345,37,240,62,"orders",0,SUN,not M.order_board(s).is_empty(),26)
	trophy_button(1297,42)
	chips(1590,42)
	panel(56,130,620,139,DIM,RIM,20)
	panel(1265,130,603,139,DIM,RIM,20)
	inventory(143,84)
	if not s.free:
		var seller:=pic("vendor",722 if prefs.reactions else 863,139,177,188)
		seller.set_meta("shop_line",true)
		seller.rotation=-.075
		if prefs.reactions:
			var line:=t("trunk"+str((s.stage+s.goods.size())%6))
			panel(903,180,323,117,CREAM,INK,7,5).set_meta("shop_line",true)
			label(line,917,186,296,105,24,INK,1,true,true).set_meta("shop_line",true)
		var sale:=label("SALE!",754 if prefs.reactions else 895,303,145,54,34,CREAM)
		sale.rotation=-.1
		sale.add_theme_stylebox_override("normal",skin(Color("d94343"),INK,3,3))
	var prompt:="nav10"
	if s.free:prompt="choose1"
	if s.free=="black":prompt="blackinfo"
	elif s.free=="treasury" or s.free=="rare":prompt="quest9" if s.route.type=="cache" else "navfree10"
	if M.paths_open(s):
		tip(button(t("path10")+"   B",61,285,352,65,"style_open",0,MINT,true,27),t("pathGuide10"))
	else:
		panel(56,279,620,79,Color("19191def"),TEAL)
		label(t(prompt),70,281,592,75,23,CREAM,1,true,true)
	var count:int=s.goods.size()
	var width:=340 if count>4 else (392 if count==4 else 418)
	for i in count:
		var g:Dictionary=s.goods[i]
		var x:float=960-(count*(width+24)-24)*.5+i*(width+24)
		var instant:bool=g.kind=="r" and not g.price and s.free!="black"
		if instant and not g.sold:
			moon_hit(x,385,width,375,"claim",i)
		var key:String=g.kind
		if key=="etch":key="f"
		if key in ["r","m","use","f"]:
			key=("u" if key=="use" else key)+str(g.id)
			var banner:=""
			if g.get("lead",false):banner=t("build16")
			if g.has("rank"):banner=t("rankBoost13")+"   +%d%%"%int((g.rank-1)*D.balance.rank_pct)
			elif g.get("partner",false) and not D.items[key].get("cursed",false):banner=t("partner13")
			var synergy:=partner19(g.id) if g.kind=="r" else 0
			if synergy and not g.has("rank"):banner=t("link19")+"   /   "+item("y"+str(synergy))
			if g.kind=="m":
				var family:=S.family(g.id)
				var matches:int=group_counts19()[family]
				banner=t("fam18"+str(family))+"   ·   "+str(matches)+" / 5"
			item_card(key,x,385,width,375,M.cache_hand(s,i),banner)
			if synergy and not g.sold:
				var sy:="y"+str(synergy)
				tip(pic(sy,x+12,462,56,56),info(sy))
		else:
			item_card(key,x,385,width,375)
		var txt:=t("buy")+"   /   "+str(g.price) if g.price else t("take" if instant else "details")
		if not g.price and not s.free:txt=t("free19")
		if g.has("rank"):txt=t("forge13")+"  /  "+str(g.price)
		if g.sold:
			txt=t("sold")
			if s.free:
				txt=t("collect9" if g.get("claimed",false) else "notPicked")
				if not g.get("claimed",false):panel(x,385,width,375,Color("19191da6"))
		else:
			var shortcut:=label(str(i+1),x+15,400,46,46,25,SUN)
			shortcut.add_theme_stylebox_override("normal",skin(INK,RIM,12))
		var claim:=button(txt,x,775,width,78,"claim",i,SUN,not g.sold and (s.chips>=g.price or (s.mode!=3 and 60 in s.active and not s.debt and not s.free)))
		claim.add_theme_stylebox_override("focus",skin(Color.TRANSPARENT,CREAM,13))
		claim.set_meta("slot",i)
		if claim.disabled and not g.sold and s.chips<g.price:
			tip(claim,t("short16")+" "+str(g.price-s.chips))
		if g.get("claimed",false) and s.free:claim.add_theme_color_override("font_disabled_color",MINT)
	if not s.free and s.get("counterfeit",false):
		label(item("r117")+"   ·   "+item("r117","desc"),90,860,1220,42,21,SUN,0)
	row_dice(79,909,94,false)
	button(hand_title(),653,918,298,78,"combos")
	var price:=M.refresh_price(s)
	if not s.free:button(t("refresh")+"   /   "+str(price),977,918,360,78,"refresh",0,SAPPHIRE,s.chips>=price).set_meta("shop_refresh",true)
	button(t("next" if s.rooms else "out")+"   ›",1363,918,487,78,"advance").set_meta("shop_exit",true)
	if M.skipping(s) and (96 in s.active or 97 in s.active):
		var gain:=""
		if 96 in s.active and s.greed<D.balance.greed_cap:gain+="   +%d%%"%int(D.balance.greed_pct)
		if 97 in s.active:gain+="   +3 "+t("chips")
		if gain:label(t("pass16")+gain,1358,868,501,43,22,SUN)
	button("II",1805,42,66,62,"pause")

func relic_page() -> void:
	header(t("relics"),true,true)
	item_card(selected,125,231,574,527)
	var rid:=int(selected.substr(1))
	if rid==96:label(t("greed16")+"   %d   /   +%d%%"%[s.greed,int(s.greed*D.balance.greed_pct)],124,766,570,25,20,SUN)
	if s.blessed==rid:label(t("bless")+"   ×1.5",123,150,567,63,29,SUN)
	if s.ranks.has(rid):
		label(t("rank13")+"   "+str(s.ranks[rid])+"    /    "+t("rankBoost13")+"  +%d%%"%Run.Builds.bonus(s,rid),118,891,580,68,28,MINT)
	var allowed:bool=s.phase in ["map","shop","reward"]
	var is_active:bool=rid in s.active
	button(t("reserve" if is_active else "active"),125,791,275,79,"move",false,MINT,allowed)
	button(t("sell")+"  +"+str(int(s.paid.get(rid,0)/2.0)),425,791,274,79,"move",true,SUN,s.phase=="shop")
	label(t("swap"),787,182,927,70,42,LOW,0)
	for a in 2:
		var list:Array=s.active if not a else s.reserve
		var y:=299+390*a
		label(t("active" if not a else "reserve"),787,y,920,52,30,CREAM,0)
		for j in list.size():
			var x:=787+184*(j%5)
			var yy:=y+70+147*int(j/5.0)
			var n:=button("",x,yy,160,122,"swap",list[j],TEAL,allowed and list[j]!=rid)
			pic("r"+str(list[j]),x+25,yy+7,110,110)
			tip(n,info("r"+str(list[j])))

func current_offer() -> Dictionary:
	if page=="consume":
		var id:int=s.uses[index][0]
		return {"id":id,"kind":["","","","","face","level","value","",""][id],"price":0,"choices":[]}
	return s.goods[index]

func offer_page() -> void:
	var g:=current_offer()
	var kind:String=g.kind
	var key:String=kind
	var consumable:=page=="consume"
	if consumable or kind=="use": key="u"+str(g.id)
	elif kind in ["r","m"]: key+=str(g.id)
	elif kind=="etch":key="f"+str(g.id)
	header(item(key) if key in D.items else t(key),true,true,800 if kind in Preview.SUPPORTED else 905)
	if kind in Preview.SUPPORTED:
		var changed_die:=Preview.change(s,g,di,fi,value,choice)
		var peek:=button(t("compare18") if changed_die else t("nodiff18"),692,906,415,80,"preview18",0,TEAL,not changed_die.is_empty(),30)
		peek.set_meta("preview18",true)
	if kind in ["bag","kit"]:
		for i in 3:
			var id:String=("r" if kind=="bag" else "m")+str(g.choices[i])
			var x:=149+555*i
			var owned:bool=kind=="bag" and g.choices[i] in s.owned
			var n:=button("",x,149,516,415,"choice",i,MINT if i==choice else TEAL,not owned)
			item_card(id,x+9,158,498,395)
			if owned:
				panel(x+9,158,498,395,Color(.02,.07,.07,.72))
				label(t("owned10"),x+22,305,470,72,37,SUN)
			n.z_index=0
		if kind=="kit": die_selector(603)
	elif kind=="level":
		for i in 9:
			var x:=128+(i%3)*559
			var y:=176+int(i/3.0)*208
			var c:=S.combo(s,i)
			var up:Array=D.balance.combos[i]
			button("",x,y,530,181,"hand",i,SAPPHIRE if hand==i else PANEL)
			label(("›   " if hand==i else "")+t("h"+str(i)),x+20,y+19,490,49,32,MINT if hand==i else CREAM)
			label("LV "+str(s.levels[i])+"   /   "+form(c[0])+" × "+form(c[1])+"   ›   "+form(c[0]+up[2])+" × "+form(c[1]+up[3]),x+15,y+89,500,63,29,SUN)
	else:
		panel(751,137,1059,709,Color(INK,.91),RIM,7,5)
		if key in D.items: item_card(key,115,214,562,549)
		else:
			panel(115,214,562,549,PANEL,TEAL)
			pic(key,267,263,258,258)
			label(t(key+"info"),160,540,470,176,32,LOW,1,true,true)
		if kind in ["face","m","body","points","etch"]:
			die_selector(157)
		if kind in ["face","points","etch"]:
			label(t("selectface"),784,413,900,60,30,LOW,0)
			for i in 6:
				var x:=787+i*165
				button("",x,486,141,120,"fi",i,SUN if fi==i else TEAL)
				pic("d"+str(s.dice[di].faces[i]),x+21,498,98,98)
				if s.dice[di].etch[i]:pic("f"+str(s.dice[di].etch[i]),x+91,469,57,57)
		if kind in ["face","value","multi"]:
			label(t("selectvalue"),784,634,900,60,30,LOW,0)
			for i in 6:
				button(str(i+1),787+i*165,709,141,91,"value",i+1,MINT if i+1==value else TEAL)
		if kind in ["r","use",""]:
			var line:=t("uses")+"   "+str(s.uses.size())+" / 2"
			if kind=="r":line=t("active")+"   "+str(s.active.size())+" / "+str(M.capacity(s))+"      "+t("reserve")+"   "+str(s.reserve.size())+" / 3"
			if g.has("rank"):
				line=t("rank13")+"    "+("I   ›   II" if g.rank==2 else "II   ›   III")
				label(t("rankBoost13")+"    +%d%%   ›   +%d%%"%[Run.Builds.bonus(s,g.id),int((g.rank-1)*D.balance.rank_pct)],790,435,935,88,45,SUN,0)
				label(t("rankInfo13")%int(D.balance.rank_pct),790,545,920,218,30,CREAM,0,true,true)
			else:
				label("«"+item(key,"flavor")+"»",790,436,935,205,36,CREAM,0,true,true)
				if kind=="r" and M.cache_hand(s,index)<0:
					for j in Run.K.SETS.size():
						var group:Array=Run.K.SETS[j]
						if g.id not in group:continue
						var other:=[]
						for rid in group:
							if rid!=g.id:other.append(item("r"+str(rid)))
						var link:="y"+str(j+1)
						label(item(link)+"    +    "+", ".join(other),790,651,930,63,29,SUN,0)
						label(item(link,"desc"),790,715,940,116,27,LOW,0,true,true)
						break
			panel(769,326,966,96,DIM,RIM)
			label(line,790,327,920,94,38,MINT,0)
		if kind=="body":label("+%d    ›    +%d"%[s.dice[di].points,s.dice[di].points+15],780,460,980,110,52,SUN)
		if kind=="points":label("+%d    ›    +%d"%[s.dice[di].bonus[fi],s.dice[di].bonus[fi]+30],780,645,980,110,52,SUN)
		if kind=="slot":label("%d    ›    %d"%[s.slots,mini(8,s.slots+1)],780,400,980,110,52,SUN)
		if kind in ["value","multi"]:
			var current:int=s.cost[value] if kind=="value" else s.plus[value]
			label("+%d    ›    +%d"%[current,current+(15 if kind=="value" else 2)],780,390,980,110,52,SUN)
	if not consumable and M.cache_hand(s,index)>=0:
		label(t("training")+"    /    "+t("h"+str(M.cache_hand(s,index)))+"  +1 LV",790,713,943,79,38,SUN,0)
	if kind=="etch":
		var old:int=s.dice[di].etch[fi]
		label((item("f"+str(old))+"   ›   " if old else "")+item(key),771,675,1010,56,35,SUN)
		if old:label(t("replaceface"),771,738,1010,59,25,LOW)
	if not consumable and not s.free and g.price and s.mode!=3 and 60 in s.active and s.debt==0:
		button(t("credit"),120,909,534,79,"credit",0,RED)
	if not consumable and s.free=="black":label(t("debt"),114,902,856,84,29,RED,0)
	var txt:=t("use") if consumable else (t("buy")+"   /   "+str(g.price) if g.price else t("take"))
	button(txt,1169,904,580,89,"confirm",0,MINT,consumable or s.chips>=g.price,36)
	if consumable and s.phase=="shop": button(t("sell")+"   +"+str(int(s.uses[index][1]/2.0)),128,904,403,89,"sell",0,SUN)

func die_selector(y:int) -> void:
	var x:=787 if y<500 else 501
	label(t("die")+"  "+str(di+1),x,y,870,48,30,LOW,0)
	row_dice(x,y+63,140)
	var id:int=s.dice[di].trait_id
	label(str(s.dice[di].faces)+"     /     "+(item("m"+str(id))+"    ·    "+t("replace_mod") if id else t("plain")),x,y+211,967,43,23,SUN,0)

# Only explicit arrows select a purchase. Focus is cleared when stock changes.
func shop_direction(code:int)->void:
	var upper:Array=[]
	var lower:Array=[]
	for b in buttons:
		if b.has_meta("slot"):upper.append(b)
		elif b.has_meta("shop_exit") or b.has_meta("shop_refresh"):lower.append(b)
	var focused:=get_viewport().gui_get_focus_owner()
	if code==KEY_DOWN:
		lower.back().grab_focus()
	elif code==KEY_UP:
		if upper:upper[0].grab_focus()
	else:
		var row:Array=lower if focused in lower else upper
		if row.is_empty():return
		var ix:=row.find(focused)
		if ix<0:ix=0 if code==KEY_RIGHT else row.size()-1
		else:ix=posmod(ix+(1 if code==KEY_RIGHT else -1),row.size())
		row[ix].grab_focus()
