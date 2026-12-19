// Original vector tokens for the table and atlas. Run from project root.
const fs=require('node:fs');
const out=(id,body)=>fs.writeFileSync('assets/icons/'+id+'.svg','<svg xmlns="http://www.w3.org/2000/svg" width="216" height="216" viewBox="0 0 160 168"><g stroke="#081b20" stroke-linecap="round" stroke-linejoin="round" stroke-width="6">'+body+'</g></svg>');
const p=(d,c='none',s='',w=5)=>'<path d="'+d+'" fill="'+c+'" '+(s?'stroke="'+s+'"':'')+' stroke-width="'+w+'"/>';
const dot=(x,y,r,c,w=5)=>'<circle cx="'+x+'" cy="'+y+'" r="'+r+'" fill="'+c+'" stroke-width="'+w+'"/>';
const group=(tf,body)=>'<g transform="'+tf+'">'+body+'</g>';
const g='#ffc55f',w='#ffedc5',m='#80e5b3',b='#98d6fa',r='#fa684d',v='#ca91ff',ink='#081b20';
const face=p('M28 66L94 48 129 62 126 116 94 138 28 120Z','#c09263')+p('M28 66L96 73 94 138 28 120Z',w)+p('M33 65L93 50 126 61 96 73Z','#fffbe9')+p('M37 78L57 88Q46 106 37 78M86 82L66 91Q78 109 86 82',ink)+p('M48 113L64 106 75 116')+dot(112,82,5,ink,0)+dot(111,100,5,ink,0)+dot(110,117,5,ink,0);
const hood=p('M20 116L16 78Q20 29 85 12L138 55 146 117 109 148 53 142Z','#237774')+p('M13 85L19 59 51 35 87 36 133 63 141 88 95 64 28 67Z',m)+face+p('M27 92L97 106 130 90 132 124 90 156 26 125Z','#1d5553')+p('M36 103L81 117M68 131L116 119','none',m,6);
const guard=p('M11 132L32 79 120 79 151 132 82 158Z','#49637a')+p('M67 47L48 7Q117 2 131 37L89 50Z',r)+face+p('M19 76Q21 27 89 29Q139 33 137 72L102 85 99 104 83 105 85 75Z',b)+p('M21 74L104 83 138 69 136 89 110 107 96 132 80 136 82 98 21 91Z','#6386a1')+p('M39 59L65 50M103 54L120 62','none',w,6)+p('M26 78L85 86','none',ink,10)+p('M35 78L46 80M66 83L76 85','none',g,5);
out('fight',hood);out('guard',guard);
out('pack',group('translate(46 0) scale(.74)',guard)+group('translate(-6 50) scale(.71)',hood));
out('elite',p('M37 63Q5 64 5 13Q26 42 57 33L121 37 152 13Q157 53 137 67L138 132 97 158 21 135 20 80Z',r)+face+p('M20 75L10 48 56 59 83 20 99 60 146 42 127 77 94 87Z','#bf4847')+p('M52 111L52 147 36 113M84 113L76 148 65 112',w)+p('M77 36L87 58 74 75 60 58Z',g));
out('cache',p('M15 71Q9 30 47 30H116Q147 30 147 66V131L31 148 13 136Z','#bc5d39')+p('M11 75L146 60 147 86 12 100Z',g)+p('M20 48Q24 29 44 31L49 142 30 147Z',g)+p('M103 30H125L130 133 109 136Z',g)+p('M60 75L95 70V104L78 119 61 108Z',g)+dot(78,92,6,ink,0)+p('M70 0L75 14 92 19 75 24 70 40 65 24 49 19 64 14Z',w,ink,3));
const king=fs.readFileSync('docs/ideas/duel.html','utf8').match(/<svg viewBox="0 0 160 168"[^>]*>([\s\S]*?)<\/svg>/)[1];
out('boss1',king);
out('boss2',king.replaceAll('#913838','#3f4785').replaceAll('#efaa38','#93d5ff').replaceAll('#db5642','#4978c3')+dot(108,96,34,b)+dot(108,96,25,w)+p('M108 77V96L124 103'));
out('boss3',king.replaceAll('#913838','#356746').replaceAll('#ed6043','#5cdd99')+dot(89,80,22,g)+dot(89,80,12,'#ba6d2d',3)+p('M111 84Q151 96 137 138','none',g,5));
out('boss4',king.replaceAll('#913838','#65488b').replaceAll('#ffc365','#ca91ff').replaceAll('#efaa38','#b77eed')+p('M72 34L123 61 105 117 55 140 77 92 55 77Z',v)+p('M81 63L104 75 80 90Z',w)+p('M27 7L36 24 53 30 37 36 27 52 21 37 4 30 19 24Z',w));
out('r63',dot(54,56,35,g)+dot(54,56,17,ink)+p('M73 87L90 71 148 128 127 151 117 139 124 130 113 120 103 129Z',g));
out('r64',p('M67 13H137L94 67H133L32 157 59 93H22Z',b)+p('M73 27H103L53 79H42Z',w));
out('r65',p('M16 93L77 31 130 82 76 139 50 105 28 129 11 109 33 87Z',r)+p('M68 39L91 15 153 77 130 102Z',b)+p('M40 77L79 115','none',w,8));
out('r66',p('M7 86Q75 -20 153 86Q77 189 7 86Z',m)+dot(80,85,40,w)+dot(80,85,23,ink)+dot(72,77,8,w,0));
out('r67',p('M9 115L28 75H83L92 115Z M76 115L86 75H136L151 115Z M42 73L55 32H105L118 73Z',g)+p('M65 45H88M39 87H61M95 87H119','none',w,6));
out('r68',p('M78 26Q3 3 12 84Q18 120 80 151Q146 109 149 64Q142 2 78 26Z',v)+p('M81 21L53 82 93 71 64 139 122 59 85 66 103 19',w));

const medic=p('M9 132L31 85H120L152 134L75 158Z','#327d70')+face+p('M18 72L19 37Q64 9 132 32L140 70 95 60Z',m)+p('M45 25H63V37H76V52H63V64H45V52H32V37H45Z',w,ink,4)+p('M24 99L96 109 132 94 130 125 96 145 22 124Z',m)+p('M34 110L79 118M105 118L120 111','none',w,4);
const fuse=p('M18 137L19 61 98 43 138 73 153 126 86 158Z',r)+face+p('M18 71Q18 20 85 21Q140 22 141 66L94 78Z','#47516a')+p('M69 30L67 14H92L94 30Z',g)+p('M81 13Q106 -4 131 26','none',w,6)+p('M126 7L135 21 153 13 144 30 157 45 136 40 127 54 123 37 105 35 121 24Z',g,ink,4)+dot(42,86,17,r)+dot(81,89,17,r)+p('M36 81L43 78M75 84L82 81','none',w,5)+p('M41 117L84 123','none',ink,8);
for(const [token,squad,body] of [['medic','medics',medic],['fuse','sappers',fuse]]){
 out(token,body);
 out(squad,group('translate(46 0) scale(.74)',guard)+group('translate(-6 50) scale(.71)',body));
}

// Chapter trophies. Strong silhouettes at both card and inventory scale.
const pearl=(x,y)=>dot(x,y,9,w,4)+dot(x-2,y-2,3,'#fff',0);
const gear=(x,y,rad)=>dot(x,y,rad,g)+dot(x,y,rad*.66,'#884131')+dot(x,y,rad*.34,w);
out('r69',p('M14 43L49 76 80 20 110 76 147 43 130 127 31 127Z',g)+p('M27 109H133V138H27Z','#cc7140')+p('M79 67L96 86 79 103 62 86Z',m)+pearl(14,42)+pearl(80,19)+pearl(146,42)+p('M42 121H116','none',w,6));
out('r70',p('M52 82L78 62 139 126 116 149Z',g)+p('M75 103L99 80M94 120L116 98','none',w,5)+dot(42,49,32,m)+dot(42,49,13,ink)+dot(99,44,31,m)+dot(99,44,12,ink)+p('M65 72L74 57 93 79 79 92Z',g));
out('r71',p('M88 61L116 81 53 151 29 132Z','#bd6340')+p('M39 123L61 141M56 105L76 122','none',g,6)+p('M23 51Q11 36 28 24Q60 8 64 30L126 72Q152 62 151 89Q154 122 122 125L38 78Q12 91 8 68Q5 52 23 51Z',w)+p('M66 29L104 55 74 99 39 78Z',g)+dot(72,64,10,ink));
out('r72',gear(55,64,47)+gear(105,107,46)+dot(55,64,31,w)+p('M55 45V64L38 71')+dot(105,107,30,m)+p('M105 87V107L121 115'));
out('r73',p('M32 26Q28 64 72 83Q31 103 32 141H128Q130 105 88 83Q131 60 128 26Z',b)+p('M47 48L115 48 80 80Z M80 105L41 136H119Z',g)+p('M80 81V104','none',g,6)+p('M23 12H137V33H23Z M23 135H137V155H23Z','#b4754d')+p('M41 21H98M42 145H77','none',w,5));
out('r74',p('M11 57L38 19H121L150 57 80 148Z',b)+p('M10 58H149M40 21L57 57 80 147 105 58 121 20M57 57L80 20 105 58')+p('M94 7L53 79H80L48 152 119 56H90L125 7Z',w));
out('r75',gear(100,58,50)+gear(60,106,50)+p('M44 94H76V121H44Z',g)+dot(53,106,4,ink,0)+dot(67,106,4,ink,0)+p('M89 25Q119 22 130 53','none',w,6));
out('r76',p('M9 35H49L25 79H43L8 125 15 85H4Z',g)+p('M110 32H151L135 75H155L113 131 122 86H108Z',g)+p('M65 9H122L83 67H110L40 157 55 89H31Z',r)+p('M74 23H96L70 63','none',w,6));
out('r77',p('M34 22Q81 37 125 12L103 64Q151 85 146 128Q138 160 80 147Q12 164 12 119Q13 84 60 61Z',v)+p('M44 50L118 42 122 63 42 72Z',g)+p('M76 84L61 100 74 109 64 128 96 101 85 95 94 82Z',ink)+p('M28 119Q29 98 49 89','none',w,7));

// Build relics and set emblems.
const spark13=(x,y,c)=>p('M'+x+' '+(y-22)+'l7 15 15 7-15 7-7 15-7-15-15-7 15-7Z',c);
const bolt13=p('M81 18L41 95H76L60 148 126 66H89L116 18Z',g);
const flame13=p('M82 8Q130 53 123 75L137 65Q161 148 81 153Q8 149 28 74L49 91Q45 57 82 8Z',r)+p('M82 63Q144 140 80 145Q39 137 82 63Z',g);
const die13=p('M28 52L97 29 138 54 133 117 74 144 25 118Z',w)+p('M27 52L77 74 137 54 133 117 74 144Z',b)+p('M77 74L74 142')+dot(50,96,10,r)+dot(94,117,6,ink)+dot(116,84,6,ink);
const coin13=gear(80,84,58)+dot(80,84,42,g)+spark13(80,84,w);
const ace13=p('M43 14L133 34 110 155 17 130Z',w)+p('M82 41L105 86 69 122 48 78Z',r);
const wax13=p('M60 103L28 151 68 142 84 162 95 109 121 152 139 132 108 88Z',v)+dot(78,70,58,'#453057')+dot(78,70,43,r);
const forge13=[
 dot(80,83,65,g)+dot(80,83,45,ink)+Array.from({length:6},(_,i)=>group('rotate('+60*i+' 80 83)',p('M70 77V29H90V77Z',b))).join('')+dot(80,83,19,w),
 p('M17 25L81 84 17 143 17 103 38 84 17 65Z',m)+p('M76 25L144 84 76 143 76 103 97 84 76 65Z',g),
 p('M9 59L45 20 117 20 151 59 81 151Z',b)+p('M10 59H151L79 149Z','#4677a4')+bolt13,
 p('M22 68H138V142H22Z',m)+p('M35 21H125L140 79H19Z',b)+p('M44 108H116V130H44Z',ink)+group('translate(30 -3) scale(.61)',bolt13),
 p('M19 140V85H51V140ZM65 140V57H97V140ZM111 140V31H143V140Z',m)+p('M14 54L92 13 83 32 120 18','none',g,9),
 coin13+p('M103 20L65 67 95 88 60 146','none',ink,9),
 p('M26 48L85 11 133 44 131 107 83 145 22 107Z','#ae5144')+p('M25 47L135 96M22 75L117 120M56 27L135 65','none',g,9)+dot(83,142,14,b),
 flame13+p('M53 109L83 86 111 109 101 141 69 150 45 131Z','#3e304b')+p('M57 114L80 123 94 109','none',r,5),
 p('M16 150L101 26Q126 2 141 24Q153 41 126 66Z',b)+dot(121,38,10,ink)+p('M121 38Q38 6 36 49T97 93T139 146','none',r,8),
 group('translate(-12 14) scale(.77)',coin13)+p('M60 144Q8 117 15 84L25 63 42 100 59 102 89 53Q110 43 103 72L97 81 123 52Q143 46 136 71L119 97 147 84Q163 116 93 151Z',m),
 ace13+dot(105,51,9,ink)+spark13(122,113,g),
 die13+p('M16 41L117 9 123 28 20 58Z',r)+p('M37 41L41 48M61 33L65 40M85 26L89 33','none',w,4),
 wax13+spark13(78,70,ink),
 wax13+p('M54 43L99 97M99 43L54 97','none',w,11),
 p('M14 42Q77 9 146 42L136 126 80 149 24 126Z',r)+p('M21 57L140 52 130 111 79 133 26 113Z',ink)+p('M21 55L53 96 67 54 102 88 140 52Z M37 116L60 94 81 132 100 97 126 112 81 133Z',w),
 p('M26 21H125V145H26Z',w)+p('M47 48H98M46 69H86M47 90H78')+group('translate(65 66) scale(.6)',wax13)+dot(111,108,11,g)
];
forge13.forEach((shape,i)=>out('r'+(78+i),shape));
[0,2,5,7,8,10,13].forEach((i,j)=>out('y'+(4+j),dot(80,84,72,v)+group('translate(17 17) scale(.8)',forge13[i])+spark13(121,128,g)));

// Rooms, traders and rival dice.
const shadow14=p('M13 136L33 48 81 14 134 50 151 135 83 158Z','#403358');
const wing14=p('M67 52L10 17Q0 90 44 108L14 150 86 119 143 154 126 100Q159 72 149 18L94 51Z',v);
const claw14=p('M9 33L33 10 51 51 107 52 137 7 151 33 132 124 73 154 23 119Z','#ad4438');
const beak14=p('M40 89L66 74 83 92 60 136Z',g);
const mask14=p('M16 58L70 68 137 55 133 81 85 105 27 96Z','#30243c')+p('M31 70L56 81 47 88 34 85Z M78 81L104 70 95 87 85 90Z',m);
const horns14=p('M18 9L55 37 88 27 140 7 121 63 86 52 29 68Z',g);
out('warden14',guard+p('M9 80L64 99 64 154Q19 143 9 80Z',g)+p('M22 98L49 108 50 135Z',b));
out('moth14',wing14+group('translate(16 2) scale(.8)',face+mask14)+dot(49,25,11,g)+dot(107,25,11,g));
out('lynx14',claw14+face+p('M12 48L41 58 16 22Z M146 46L115 54 143 19Z',g)+p('M49 103L78 103 66 117Z',ink)+p('M33 110L9 99M37 118L7 121M86 113L133 100M86 120L137 123','none',w,4));
out('raven14',wing14+shadow14+face+horns14+mask14+beak14);
out('glass14',p('M10 58L47 10 81 35 112 6 150 64 89 158Z',b)+face+p('M13 54L81 12 141 61 86 82Z',m)+p('M15 56L84 82 90 154 24 120Z','#3c849d')+p('M28 77L60 93 48 108Z M70 91L83 88 78 110Z',w)+spark13(126,110,g));
out('hound14',claw14+face+horns14+p('M31 93L96 98 90 142 44 141Z','#903646')+p('M38 99L46 129 57 99Z M71 100L83 130 90 101Z',w)+dot(63,100,11,ink));
out('shade14',shadow14+group('translate(26 -4) scale(.88)',face)+group('translate(-10 28) scale(.88)',face+mask14)+spark13(107,45,v)+dot(73,24,16,m));
const bowl14=p('M12 92H148L123 137 92 144H62L34 137Z',g)+p('M35 116H124','none',w,8);
out('spring14',p('M81 7Q5 91 80 114Q154 92 81 7Z',b)+bowl14+spark13(51,67,w));
out('press14',p('M28 28H138V147H28Q7 141 13 115V37Z',r)+p('M23 15H129V129H21Q8 134 13 141V26Z',w)+p('M35 39H98M35 65H79M35 91H66')+group('translate(59 35) scale(.66)',forge13[8]));
out('fire14',flame13+bowl14);
out('toll14',group('translate(0 40) scale(.73)',coin13)+group('translate(50 0) scale(.73)',wax13)+p('M24 37L43 13 63 33M137 126L117 147 99 132','none',m,8));
out('smith14',guard+group('translate(63 53) scale(.67)',forge13[3])+p('M96 16L137 43 112 82 68 55Z',g)+spark13(99,47,w));
out('dealer14',hood+group('translate(73 67) scale(.61)',ace13)+dot(43,83,17,g)+dot(43,83,9,ink));
out('crypt14',p('M18 150V69Q18 7 80 7T142 69V150Z','#3a8b7b')+p('M36 149V68Q36 28 80 28T124 68V149Z',ink)+p('M42 145V62L109 45V127Z',g)+dot(89,96,7,ink)+spark13(122,50,w));
out('tower14',p('M24 148L48 62H113L136 148Z',b)+p('M53 144V84H100V144Z',ink)+p('M15 67L77 8 146 67Z',v)+spark13(78,61,g)+dot(77,115,13,m));
out('bet14',group('translate(20 -4) scale(.89)',die13)+group('translate(0 63) scale(.64)',coin13));
