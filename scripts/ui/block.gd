extends RefCounted

const PEOPLE=["boss1","boss2","boss3","boss4","fight","elite","fuse","lynx14",
	"guard","thief","medic","raven14","glass14","hound14","shade14","warden14",
	"moth14","winter17","oracle17","mage21","brute21","chemist21","necro21","vendor"]
const CAST=["roster","players","locals"]
const PLACES=["THE BACKYARD","THE COURT","CORNER STORE","THE CAR WASH",
	"THE BARBERSHOP","THE PARKING LOT","THE ROOFTOP","BLOCK PARTY"]
const LIGHT=["fff1d2","ffffff","ffdbc2","bfedff","ffcca3","a0b7f0","ffb298","ccaaf7"]

static func district(stage:int,length:int)->int:
	return posmod(stage-1,length)*8/length

static func tile(sheet:Texture2D,x:int,y:int,cols:int,rows:int)->AtlasTexture:
	var out:=AtlasTexture.new()
	out.atlas=sheet
	var size:=sheet.get_size()/Vector2(cols,rows)
	out.region=Rect2(Vector2(x,y)*size,size).grow(-1)
	out.filter_clip=true
	return out

static func person(id:String)->AtlasTexture:
	var i:=PEOPLE.find(id)
	if i<0:i=4
	return tile(load("res://assets/block/"+CAST[i/8]+".png"),i%4,(i%8)/4,4,2)

# The painted curbs are not equally spaced. Crop at the actual seams.
const BANDS=[Vector2i(0,255),Vector2i(258,496),Vector2i(500,727),Vector2i(731,941),
	Vector2i(0,237),Vector2i(242,468),Vector2i(473,697),Vector2i(704,941)]

static func skyline(area:int)->AtlasTexture:
	var out:=AtlasTexture.new()
	out.atlas=load("res://assets/block/"+("day" if area<4 else "night")+".png")
	var limits:Vector2i=BANDS[area]
	out.region=Rect2(0,limits.x,out.atlas.get_width(),limits.y-limits.x)
	out.filter_clip=true
	return out
