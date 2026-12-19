const fs = require("node:fs");
function write(name,svg,w=128,h=w){fs.writeFileSync('assets/'+name+'.svg','<svg xmlns="http://www.w3.org/2000/svg" width="'+w+'" height="'+h+'" viewBox="0 0 '+w+' '+h+'">'+svg+'</svg>')}
const K='#0a201f',W='#ffefcb',Y='#f8ba50',R='#ed6249',M='#76e3ae',B='#6eb4eb',G='#247666',V='#c797f2',A='#899f90';
const seq=(n,fn)=>Array.from({length:n},(_,i)=>fn(i)).join('')
const path=(d,c='none',s=K,t=5)=>'<path d="'+d+'" fill="'+c+'" stroke="'+s+'" stroke-linecap="round" stroke-linejoin="round" stroke-width="'+t+'"/>'
const circle=(x,y,r,c,s=K,t=5)=>'<circle cx="'+x+'" cy="'+y+'" r="'+r+'" fill="'+c+'" stroke="'+s+'" stroke-width="'+t+'"/>'
const box=(x,y,w,h,r,c,s=K,t=5)=>'<rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" rx="'+r+'" fill="'+c+'" stroke="'+s+'" stroke-width="'+t+'"/>'
const g=(tr,str,op=1)=>'<g transform="'+tr+'" opacity="'+op+'">'+str+'</g>'
const star=(x,y,r,c)=>g('translate('+x+' '+y+') scale('+r/50+')',path('M0 -50 Q5 -5 40 0 Q5 5 0 50 Q-5 5 -40 0 Q-5 -5 0 -50',c,'none'))
const pip=(n,c=K)=>[[[64,64]],[[34,34],[94,94]],[[34,34],[64,64],[94,94]],[[34,34],[94,34],[34,94],[94,94]],[[34,34],[94,34],[34,94],[94,94],[64,64]],[[34,32],[94,32],[34,64],[94,64],[34,96],[94,96]]][n-1].map(([x,y])=>circle(x,y,n==1?20:11,n==1?R:c,'none')).join('')
for(let i=1;i<=6;i++)write('icons/d'+i,box(4,10,120,117,19,'#9b795a',K,2)+box(4,2,120,116,18,W,K,2)+path('M12 37V22Q12 10 24 10H69','none','#fffcf0',5)+g('translate(0 -4)',pip(i)))
function chip(c){return circle(64,68,56,K)+circle(64,59,54,c)+seq(8,i=>g('rotate('+45*i+' 64 59)',box(55,7,18,14,2,W,'none')))+circle(64,59,36,c,K,4)+circle(64,59,29,'none',W,2)+star(64,59,24,W)}
write('icons/chip',chip(Y))
const die=(n,a,b)=>g('translate(-111 -112)',path('M0 56L112 -6L224 56V180L112 242L0 180Z',K,K,14)+g('matrix(.875 .46 -.875 .46 112 -6)',box(0,0,128,128,10,W,W,3)+pip(n))+g('matrix(.875 .46 0 .94 0 56)',box(0,0,128,128,9,'#e7b578','#e7b578',2)+pip(a))+g('matrix(.875 -.46 0 .94 112 115)',box(0,0,128,128,9,'#60af92','#60af92',2)+pip(b))+path('M7 56L112 112L217 56M112 112V228','none','#fffae2',6)+seq(12,i=>path('M'+(120+i*8)+' '+(184-i*4.2)+'l0 35','none','#307264',2)))
let seed=49
const rand=()=>((seed=seed*16807%2147483647)/2147483647)
let bg=box(0,0,1920,1080,0,'#0c2826','none')+seq(58,i=>path('M'+(-800+i*34)+' 1130 q400 -660 810 -620 t960 -670','none','#113431',3))
let menu=bg+g('translate(1380 530) rotate(-23)',seq(55,i=>g('rotate('+i*6.545+')',path('M0 0 Q260 66 390 -60 T980 -142 Q640 -184 396 -35 T0 0',i%3?'#185245':'#236756','none')))+circle(0,0,445,'none',M,3)+circle(0,0,465,'none',G,5)+circle(0,0,368,'#144139',K,8)+circle(0,0,356,'none',G,6)+seq(110,i=>g('rotate('+i*360/110+')',path('M0 -389v'+(i%5==0?-40:-18),'none',i%5==0?Y:M,i%5==0?5:3)))+seq(5,i=>'<ellipse rx="'+(572+i*9)+'" ry="'+(172+i*11)+'" fill="none" stroke="'+(i==2?Y:G)+'" stroke-width="4"/>'))
menu+=g('translate(1150 670) rotate(-17) scale(2.35)',die(5,3,1))+g('translate(1540 342) rotate(19) scale(1.95)',die(1,4,2))
menu+=g('translate(1590 673) rotate(25) skewX(10) scale(1.95 1.5)',chip(R))+g('translate(977 147) rotate(-23) scale(1.2 .88)',chip(Y))+g('translate(1780 553) rotate(-60) scale(.9 .58)',chip(Y))
menu+=seq(58,i=>star(800+rand()*1100,rand()*1080,4+rand()*12,i%3?W:Y))+[[1230,200,74],[1740,696,50],[890,462,64],[1462,847,80],[970,970,38],[1850,210,35],[1330,96,30]].map(([x,y,r])=>star(x,y,r,W)).join('')
write('textures/cover',menu,1920,1080)
write('textures/felt',bg+g('translate(1180 520)',seq(4,i=>circle(0,0,430+i*10,'none',G,2))+seq(50,i=>g('rotate('+i*7.2+')',path('M0 380v40','none',G,3)))+star(0,0,370,G),0.23),1920,1080)
const letters='M0 0H107L144 34V140L108 175H0ZM54 43V132H79L90 122V54L78 43ZM161 0H217V175H161ZM269 0H379V45H302L291 56V120L302 130H379V175H269L236 142V34ZM397 0H529V42H451V67H515V106H451V133H529V175H397ZM580 0H691V42H612L601 53V64L690 91V143L658 175H546V132H625L636 122V113L546 87V34Z'
write('textures/logo',g('translate(49 61) skewX(-8) rotate(-4)',[K,G,K,R,K,W].map((c,i)=>g('translate(0 '+(5-i)*7+')',path(letters,c,c,i==5?1:7).replace('d="','fill-rule="evenodd" d="'))).join('')),760,290)
const line=(d,c=K,t=6)=>path(d,'none',c,t)
const tile=(c)=>box(20,18,88,92,12,c)
const gem=(c)=>path('M9 49L35 17H93L119 49L64 113Z',c)+line('M9 49H119M35 17L45 49L64 113L83 49L93 17M45 49L64 17L83 49',K,4)+star(43,36,22,W)
const gear=(c)=>seq(8,i=>g('rotate('+45*i+' 64 64)',box(53,8,22,32,3,c)))+circle(64,64,41,c)+circle(64,64,17,K,W,4)
const ring=c=>circle(64,64,50,c)+circle(64,64,31,K,W)
const candle=box(0,0,23,48,3,W)+path('M12 0Q-7 -7 14 -38Q38 -8 12 0',Y)
const clock=box(19,11,90,11,4,Y)+box(19,105,90,11,4,Y)+path('M27 22H101Q96 51 70 62Q97 73 101 105H27Q31 75 58 62Q32 47 27 22',B)+path('M39 96L64 70L89 96ZM44 40H84L64 59Z',Y,'none')
const bag=c=>path('M36 13L55 20L65 8L78 21L96 12L84 41Q148 121 65 119Q-21 118 44 41Z',c)+line('M39 39H90',Y,9)+star(65,78,27,W)
const bolt=path('M77 7L22 74H54L44 121L109 45H73Z',Y)
const book=box(24,16,82,103,6,W)+box(20,10,82,99,5,R)+line('M36 12V107')+box(48,26,40,22,3,W)
const eyes=c=>path('M11 64Q64 -12 117 64Q64 140 11 64',W)+circle(64,64,25,c)+circle(64,64,10,K)
const target=seq(4,i=>circle(64,64,52-i*14,[R,W,R,Y][i]))
const relics=[
box(9,65,110,42,12,A)+box(21,34,86,50,18,R)+line('M34 53Q38 44 54 44',W),
path('M34 14H92L119 64L92 114H34L7 64Z',A)+circle(64,64,24,K,W),
g('rotate(38 64 64)',path('M48 9H80V53L67 45L48 59ZM48 70L67 56L80 66V92L64 119L48 92Z',Y)+box(48,9,32,16,2,R)),
path('M16 19H44V70Q64 104 84 70V19H112V76Q64 153 16 76Z',R)+box(16,19,28,23,3,W)+box(84,19,28,23,3,W),
chip(R),g('translate(-4 8) scale(.8)',chip(M))+g('translate(29 30) scale(.76)',chip(Y)),
seq(4,i=>g('translate('+(14+i*27)+' '+(i%2*13)+')',path('M1 22H21V32H16L11 103L6 32H1Z',A,K,3))),
seq(3,i=>g('translate('+(19+34*i)+' '+(i==1?47:66)+')',candle)),
g('rotate(35 64 64)',box(43,4,42,120,4,Y)+seq(8,i=>line('M44 '+(16+i*13)+'h'+(i%2?12:21),K,4))),
g('rotate(-27 64 64)',box(32,8,64,112,8,W)+line('M33 64H95')+g('translate(35 8) scale(.44)',pip(5))+g('translate(35 64) scale(.44)',pip(2))),
box(17,77,94,32,5,R)+path('M33 76Q62 55 42 39Q32 9 64 9Q96 9 86 39Q66 55 95 76Z',Y),
circle(64,64,54,K,R)+line('M64 13L94 103L17 47H111L34 103Z',Y),
seq(5,i=>g('translate(0 '+(12*i)+')',path('M20 46C-2 5 129 5 107 46C98 64 30 64 20 46','none','#de8447',7))),
line('M28 15L86 46L49 80L91 111',K,17)+line('M28 15L86 46L49 80L91 111',A,9)+line('M14 37L43 7',W,9),
box(48,7,32,20,3,A)+box(26,21,76,97,9,G)+g('translate(24 30) scale(.62)',bolt),
path('M17 49L25 14L51 32Q113 17 111 74L100 109H83L79 95H45L42 109H24Z','#ef977e')+box(6,56,36,22,6,R)+circle(41,49,4,K)+line('M61 42H85'),
g('rotate(-15 64 64)',path('M9 26H119V49Q97 64 119 79V102H9V79Q31 64 9 49Z',Y)+line('M48 46H82M48 65H82M48 84H68')),
g('rotate(40 64 64)',circle(64,33,25,Y)+circle(64,33,9,K)+path('M54 57H74V86H89V100H74V117H54Z',Y)),
clock, g('rotate(40 64 64)',box(47,12,34,104,8,B)+box(43,10,42,24,4,A)+box(43,94,42,24,4,A)+line('M64 35L56 61L72 75L64 93',W,4)),
seq(4,i=>g('rotate('+90*i+' 64 64)',path('M64 64Q9 21 51 13L64 21L77 13Q119 21 64 64',M))),
gear(A),box(48,9,32,85,16,W)+circle(64,89,29,R)+line('M64 43V91',R,13),
box(30,11,68,31,5,M)+path('M23 42H105L118 108H10Z',A)+seq(4,i=>box(26+i*21,53,13,16,3,W))+line('M39 89H89'),
circle(64,64,54,Y)+circle(64,64,43,G)+path('M93 25L75 74L34 101L52 52Z',R)+circle(64,64,6,W),
box(22,52,84,60,3,W)+path('M7 56L64 9L121 56Z',R)+box(53,74,22,38,2,G),
box(13,13,78,78,8,G)+box(37,37,78,78,8,B)+line('M52 67L67 52M55 92L92 55',W),
book+seq(5,i=>line('M13 '+(24+17*i)+'h18',Y)),
path('M47 13H81L111 114H17Z',R)+line('M64 90L94 13',W)+box(66,42,24,16,2,Y),
path('M16 20L50 40H78L112 20V77Q64 148 16 77Z',K,A)+circle(44,68,9,Y)+circle(84,68,9,Y)+path('M56 86H72L64 94Z',R),
g('rotate(40 64 64)',path('M27 17H101L81 61V116H47V61Z',Y)+box(27,10,74,20,5,W)+box(54,73,20,23,4,R)),
box(52,71,24,48,7,Y)+circle(64,48,42,B,Y)+line('M76 11L52 41L74 57L46 84M52 41L24 45'),
seq(4,i=>g('rotate('+90*i+' 64 64)',seq(4,j=>line('M'+(34+20*j)+' 12v23',Y,8))))+tile(G)+box(39,37,50,51,4,K)+star(64,64,22,M),
path('M64 23Q12 -2 17 44Q32 122 44 116L64 74L84 116Q96 122 111 44Q116 -2 64 23',Y)+star(39,35,18,W),
box(8,28,112,73,10,A)+seq(3,i=>box(17+i*33,42,28,42,5,K)+circle(31+i*33,64,8,Y)),
gem(R),gem(B),box(23,98,82,16,4,A)+seq(5,i=>box(41,32+13*i,46,13,4,Y))+circle(64,24,21,B)+g('scale(.6)',bolt),
book+circle(81,81,27,Y)+line('M64 80L76 93L97 67',G),
ring(G)+seq(3,i=>g('rotate('+120*i+' 64 64)',path('M64 51L43 19Q64 7 85 19Z',M)))+circle(64,64,13,Y),
circle(64,64,52,W)+line('M64 26V64L91 78',R,9)+circle(64,64,7,K),
tile(A)+box(30,29,59,68,4,G)+circle(62,64,22,Y)+line('M62 64V43'),
box(22,11,84,94,6,A)+box(9,38,110,47,5,G)+box(32,67,64,48,3,M)+circle(64,91,12,Y),
path('M64 10L119 103H9Z',B)+path('M64 10L63 88L119 103Z',V)+line('M9 103L63 88',W),
circle(64,64,48,K,V)+g('rotate(-26 64 64)',path('M6 54Q72 100 122 54Q82 109 6 54Z',Y,'none'))+star(97,16,14,W),
gear(Y)+circle(64,64,27,G)+g('translate(31 31) scale(.52)',bolt),
gem(Y)+star(67,63,38,R),circle(64,64,43,V)+g('rotate(-25 64 64)',path('M23 44C-31 80 153 80 105 44C178 95 -49 95 23 44',Y))+star(68,45,21,W),
gear(G)+g('translate(14 14) scale(.78)',eyes(Y)),
line('M64 64C-6 -38 -6 166 64 64C134 -38 134 166 64 64',Y,17)+star(64,64,23,W)]
relics.forEach((s,i)=>write('icons/r'+(i+1),s))
seq(25,i=>{let col=[W,Y,R,M,B,V,'#efae78','#83c5ca','#f27a9b'][i%9];write('icons/m'+(i+1),g('rotate(-10 64 64)',box(16,22,96,98,18,K)+box(16,10,96,98,18,col)+box(24,18,80,82,12,'none',K,3)+g('translate(25 18) scale(.61)',pip(i%6+1)))+star(98,24,24,W))})
const specials={bag:bag(R),kit:bag(G),shop:box(20,50,88,62,4,Y)+box(48,74,32,38,2,K)+seq(5,i=>path('M'+(24+i*16)+' 18h16l'+(i*5-8)+' 35q-12 21 -24 0Z',i%2?W:R)),workshop:gear(Y),training:book,treasury:bag(Y),level:book,slot:tile(G)+line('M39 64H89M64 39V89',W,12),points:gem(B),value:chip(M),multi:bolt,face:relics[2],body:relics[10],normal:target,hard:bolt}
Object.entries(specials).forEach(([name,s])=>write('icons/'+name,s))
;[relics[28],clock,box(20,34,88,58,8,R)+box(20,34,40,58,8,W),relics[2],book,chip(M),relics[38],path('M16 23L64 9L112 23V62Q98 105 64 119Q30 105 16 62Z',B)+star(64,57,32,W)].forEach((s,i)=>write('icons/u'+(i+1),s))
;[eyes(R),relics[6],chip(R),relics[15],relics[10],relics[44],relics[14],relics[31],relics[8],clock].forEach((s,i)=>write('icons/c'+(i+1),circle(64,64,60,'#952b30',R)+g('translate(16 16) scale(.75)',s)+star(102,97,21,R)))

// DICES 0.7 • workshop marks and the second relic series
const flame=path('M62 9Q105 41 83 63Q99 59 105 40Q135 102 66 119Q-3 100 29 39Q32 61 47 65Q39 42 62 9',R)+path('M61 58Q101 103 64 109Q32 102 61 58',Y,'none')
const ice=seq(6,i=>g('rotate('+60*i+' 64 64)',line('M64 64V10M45 24L64 42L83 24',B,9)))+circle(64,64,13,W)
const wildcard=g('rotate(12 64 64)',box(21,8,86,111,12,W)+star(64,63,45,R)+circle(64,63,11,Y))
const clink=path('M24 13H102L93 36L69 63V96H92V110H36V96H59V63L32 36Z',B)+path('M34 30H91L64 58Z',W,'none')
const vampire=path('M64 7Q76 38 102 65Q120 113 64 118Q12 112 26 65Z',R)+line('M42 70Q33 84 47 96',W,9)
const seedling=path('M64 85Q16 85 12 30Q64 25 64 85M65 70Q61 10 119 11Q109 73 65 70',M)+line('M64 111V71',M,11)+line('M31 111H97',Y,9)
const skull=circle(64,54,46,W)+box(40,79,48,35,6,W)+circle(44,55,12,K)+circle(84,55,12,K)+line('M55 114V97M73 114V97')
const broken=gem(B)+line('M71 12L53 42L71 53L54 76L57 104',K)
const dial=circle(64,64,55,Y)+circle(64,64,39,G)+line('M64 65L86 39',R,10)+circle(64,64,9,W)
const cart=box(19,31,90,74,9,K,A)+seq(3,i=>box(26+i*27,45,22,44,4,W)+circle(37+i*27,68,6,R))+box(47,12,34,11,4,Y)
const potion=path('M44 11H84V26H76V45L112 96L102 114H26L16 96L52 45V26H44Z',B)+path('M42 70H86L101 97L95 104H33L27 97Z',M,'none')+circle(61,62,7,W)
const anvil=path('M7 27H119L101 52H79L72 81H94V103H27V81H49L42 57L7 43Z',A)+line('M15 33H107',W,5)+star(78,28,28,Y)
const ruby=gem(R)
const crown=path('M8 28L38 53L64 10L90 53L120 28L105 101H23Z',Y)+circle(64,69,13,R)
const cross=box(15,45,99,38,7,R)+box(45,15,38,98,7,R)+line('M25 64H103',R,23)
const pair=(a,b)=>g('translate(2 5) rotate(-13 50 50) scale(.71)',a)+g('translate(42 41) rotate(12 40 40) scale(.67)',b)
;[pair(relics[2],wildcard),relics[31]+star(43,37,29,W),wildcard,cross+star(65,64,35,W),dial,box(32,32,64,85,11,M)+box(42,9,44,30,4,Y)+star(64,74,24,W),potion,pair(chip(R),chip(B)),cart+star(98,33,27,Y),bag(K)+star(94,71,23,R),circle(64,64,50,B)+path('M54 19Q19 81 110 64Q90 115 45 93Q9 69 54 19',Y),pair(clock,clock)].forEach((a,i)=>write('icons/r'+(51+i),a))
;[chip(Y),flame,relics[31],ice,wildcard,broken,vampire,seedling,ring(V),gem(V)+star(42,49,33,Y),skull].forEach((a,i)=>write('icons/f'+(i+1),a))
;[pair(relics[3],bolt),pair(ruby,gem(B)),relics[44]+star(64,64,53,Y)].forEach((a,i)=>write('icons/y'+(i+1),a))
for(const [k,v] of Object.entries({forge:anvil,pawn:pair(bag(M),chip(Y)),lab:potion,altar:crown,casino:pair(chip(M),chip(R)),scrap:pair(gear(A),gear(Y)),black:bag(K)+star(99,64,22,R),vault:relics[41],arcade:cart,rare:gem(B),gift:bag(Y),epic:gem(V),trophy:clink+star(63,49,34,Y),contract:book+star(70,80,40,Y),tricks:wildcard,up:seedling}))write('icons/'+k,v)
;[chip(M),chip(Y),pair(chip(M),chip(B)),potion,crown,broken,gear(A),bag(R),star(64,64,60,Y),flame].forEach((a,i)=>write('icons/set'+i,a))
