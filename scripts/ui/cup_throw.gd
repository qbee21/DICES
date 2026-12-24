extends Control

const Cup=preload("res://scripts/ui/dice_cup.gd")
const GRIP=preload("res://assets/block/hand/grip.svg")
const THUMB=preload("res://assets/block/hand/thumb.svg")
const SLEEVE=preload("res://assets/block/hand/sleeve.svg")
const REST:=Vector2(960,590)
const WRIST:=Vector2(267,146)
var cup:=Cup.new()
var fingers:Sprite2D
var thumb:Sprite2D
var sleeve:Sprite2D
var lift:=0.

func _part(texture:Texture2D,offset:Vector2)->Sprite2D:
	var sprite:=Sprite2D.new()
	sprite.centered=false
	sprite.texture=texture
	sprite.offset=offset
	sprite.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(sprite)
	return sprite

func setup(ui,count:int)->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	z_index=10
	fingers=_part(GRIP,Vector2(60,-108))
	add_child(cup)
	cup.setup(ui,count,false)
	thumb=_part(THUMB,Vector2(32,0)-WRIST)
	sleeve=_part(SLEEVE,Vector2(-216,-48))
	frame(0.)

# The simulation samples the rim before playback. No tween, RNG or node state here.
static func _pose(t:float)->Transform2D:
	var pull:=smoothstep(.17,.285,t)
	var snap:=smoothstep(.28,.432,t)
	var exit:=smoothstep(.48,.79,t)
	var shake:=sin((t-.18)*TAU*13.)*pull*(1.-snap)
	var center:=REST+Vector2(82,88)*pull-Vector2(135,104)*snap
	center+=Vector2(19,9)*shake+Vector2(404,680)*exit
	var angle:=.125*pull-.43*snap+.065*shake+.52*exit
	var size_factor:=1.+.08*pull-.12*snap+.23*exit
	return Transform2D(angle,Vector2.ONE*size_factor,0.,center)

static func _pitch(t:float)->float:
	return 1.-.32*(smoothstep(.29,.45,t)-smoothstep(.48,.71,t))

func release_position(i:int,t:float)->Vector2:
	return _pose(t)*(cup.die_offset(i)*Vector2(1.,_pitch(t)))

func frame(t:float)->void:
	visible=t<.8
	if not visible:return
	var pose:=_pose(t)
	cup.position=pose.origin
	cup.rotation=pose.get_rotation()
	cup.scale=pose.get_scale()*Vector2(1.,_pitch(t))
	lift=smoothstep(.17,.34,t)
	queue_redraw()

	# The back fingers arrive first. The thumb closes across the near edge.
	var reach:=1.-smoothstep(.01,.176,t)
	var open:=1.-smoothstep(.103,.203,t)
	var hand:=pose.translated_local(Vector2(440,620)*reach+Vector2(0.,-50.*(1.-_pitch(t))))
	fingers.transform=hand
	thumb.transform=hand.translated_local(WRIST).rotated_local(-.22*open)
	# The forearm follows the wrist but turns less than the hand.
	sleeve.transform=Transform2D(-.57+cup.rotation*.36-.18*reach,pose.get_scale(),0.,hand*WRIST)

func _draw()->void:
	draw_set_transform(cup.position+Vector2(9,163+42*lift),0.,Vector2(1.,.139))
	draw_circle(Vector2.ZERO,195.+31.*lift,Color(.05,.04,.07,.63-.46*lift))
