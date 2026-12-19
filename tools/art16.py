# DICES 0.16. Source for the hand-drawn vector badges.
from pathlib import Path
from math import sin,cos,pi
out=Path(__file__).resolve().parents[1]/'assets/icons'
ink='#081b20'
bone='#fff0c8'
gold='#ffbf4a'
mint='#75e6b1'
sky='#76cfff'
purple='#cc93ff'
red='#ff6950'
dark='#234752'
def p(color,d,w=5):return f'<path d="{d}" fill="{color}" stroke-width="{w}"/>'
def c(x,y,r,f,w=5):return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{f}" stroke-width="{w}"/>'
def rect(x,y,w,h,r,f):return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" fill="{f}" />'
def g(t,v):return f'<g transform="{t}">{v}</g>'
def star(x,y,r,f):return p(f,'M'+' '.join(f'{x+cos(i*pi/4)*(r if i%2==0 else .32*r):.1f},{y+sin(i*pi/4)*(r if i%2==0 else .32*r):.1f}' for i in range(8))+'Z',3)
def coin(x,y,r):return c(x,y,r,gold)+c(x,y,r*.68,'#ed9332',3)+p(bone,f'M{x} {y-r*.45}l{r*.28} {r*.45} -{r*.28} {r*.45} -{r*.28} -{r*.45}Z',1)
def die(x,y,n,f=bone):
 return rect(x,y,59,59,11,f)+''.join(c(x+dx,y+dy,5,ink,1) for dx,dy in ([(30,30)] if n==1 else [(16,16),(43,43)]+([(16,43),(43,16)] if n>2 else [])+([(16,30),(43,30)] if n==6 else [])))
def save(key,img):
 (out/(key+'.svg')).write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="216" height="216" viewBox="0 0 160 168"><g stroke="{ink}" stroke-linejoin="round" stroke-linecap="round" stroke-width="5">{img}</g></svg>',encoding='utf8')
flame=p(red,'M80 14Q80 48 110 67L116 45C166 118 105 156 78 151C5 144 15 71 52 54L50 87Q78 64 80 14Z')+p(gold,'M79 142Q34 126 80 86Q114 120 79 142Z')
moon=c(75,84,59,sky)+p(dark,'M83 25A59 59 0 0 0 83 143Q17 84 83 25Z')
art=[
rect(20,46,120,99,13,'#b06843')+rect(15,35,130,36,9,gold)+rect(29,100,102,36,5,dark)+rect(66,57,28,30,4,bone)+coin(81,119,23)+star(126,32,14,bone),
flame+g('rotate(-27 80 84)',rect(10,70,69,34,16,mint)+rect(81,70,69,34,16,mint)+rect(53,78,55,18,8,bone)),
p(purple,'M22 133L12 49 47 71 80 20 113 71 148 49 138 133Z')+rect(23,123,114,19,6,gold)+coin(80,89,35)+star(129,43,17,bone),
p(mint,'M56 59L34 21 80 34 121 18 105 60C174 108 118 155 79 148C21 156 -8 104 56 59Z')+rect(47,50,68,16,6,gold)+coin(80,105,24)+p('none','M102 57Q141 53 130 106'),
p(red,'M26 18Q38 58 79 44Q122 58 134 18Q154 60 124 77L122 109 80 152 38 109 36 77Q6 60 26 18Z')+p(ink,'M43 69L70 84 69 94 46 90Z M117 69L90 84 91 94 114 90Z')+p(bone,'M59 107L80 115 102 107 80 132Z')+star(80,49,19,gold),
p('none','M90 100Q146 76 100 48',12)+c(68,99,48,dark)+rect(57,42,29,25,5,red)+p(gold,'M77 72L43 106H64L57 132 94 94H74Z')+star(100,41,26,red)+star(133,60,12,bone),
g('rotate(21 80 84)',rect(70,101,20,58,8,gold)+rect(27,10,106,108,38,purple)+rect(37,20,86,88,31,sky)+die(51,35,6))+star(28,66,21,bone),
c(77,84,67,gold)+c(68,78,53,dark)+p(bone,'M27 92Q64 156 119 92Q77 131 27 92Z',3)+star(114,56,30,bone)+star(52,57,13,mint),
g('rotate(-14 80 84)',rect(11,40,138,88,9,gold)+p('none','M80 41V53M80 66V77M80 91V102M80 115V127')+c(46,83,17,bone)+c(115,83,17,bone)),
g('rotate(-14 65 76)',die(17,34,2,sky))+g('rotate(12 105 108)',die(81,73,2,mint))+p(gold,'M32 98L60 118 46 122 58 147 17 111 33 108Z'),
moon+''.join(star(x,y,r,bone) for x,y,r in [(24,119,15),(50,99,16),(80,83,20),(108,62,16),(136,40,18)]),
p(mint,'M15 144L71 28H89L145 144Z')+p('none','M80 38V52M80 69V88M80 109V137')+''.join(coin(22+29*i,46+abs(i-2)*18,14) for i in range(5)),
p(purple,'M22 25Q80 56 138 25L130 102Q115 143 80 153Q43 141 30 102Z')+p(mint,'M80 40Q116 40 138 25L130 102Q115 143 80 153Z')+p(ink,'M35 64L69 81 49 90ZM125 64L91 81 111 90Z M59 108Q80 120 101 108Q80 147 59 108Z'),
''.join(g(f'rotate({i*28} 80 138)',rect(62,23,36,120,8,f)+star(80,45,11,bone)) for i,f in zip(range(-2,3),[red,gold,mint,sky,purple]))+c(80,136,14,gold),
p(sky,'M71 114L36 66 40 12 62 57 80 72 98 57 120 12 124 66 89 114Z')+rect(69,102,22,50,5,'#99523b')+rect(37,94,86,18,6,gold)+star(80,103,21,bone),
c(80,36,15,gold)+c(80,130,19,'#ec783d')+p(gold,'M18 127C49 102 17 46 80 42C143 46 111 102 142 127Z')+rect(15,117,130,16,5,bone)+star(80,82,24,red),
p(red,'M24 147L45 92 43 57 75 29 144 17 126 75 95 83 111 91 72 111 54 110Z')+p('none','M24 147L103 54M68 97L66 59')+c(123,128,14,purple),
g('rotate(34 80 84)',rect(60,12,40,67,10,'#b06a40')+p(sky,'M68 65H92L105 143H55Z')+rect(51,68,58,17,5,gold))+star(114,118,22,mint),
p(red,'M16 20L80 43 144 20 133 102 80 151 27 102Z')+p(ink,'M25 51L66 65 45 83Z M135 51L94 65 115 83Z')+coin(80,108,32)+star(80,41,16,gold),
''.join(rect(18,y,79,22,10,gold) for y in [112,95,78,61])+coin(103,99,40)+star(117,40,19,bone)]
for i,img in enumerate(art,94):save('r'+str(i),img)
for j,col in enumerate([red,gold,red,sky,mint,purple,sky,gold,purple,red]):
 save('y'+str(j+11),p(dark,'M80 5L149 45V123L80 163 11 123V45Z')+c(80,84,55,col)+g('translate(30 30) scale(.64)',art[2*j])+star(124,126,22,bone))
