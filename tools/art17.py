from pathlib import Path
out=Path(__file__).resolve().parents[1]/'assets/icons'
def icon(name,body):
    (out/(name+'.svg')).write_text('<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 160 160"><g stroke="#0a1e25" stroke-width="5" stroke-linejoin="round" stroke-linecap="round">'+body+'</g></svg>',encoding='utf-8')

def ray(i,c):
    return f'<path transform="rotate({i*60} 80 80)" stroke="{c}" stroke-width="9" d="M80 80V22 M63 35L80 50L97 35"/>'
icon('ice17','<path fill="#185887" d="M80 4L146 42V118L80 156L14 118V42Z"/><path fill="#288fba" stroke="#62eefa" d="M80 13L138 46V114L80 147L22 114V46Z"/>'+''.join(ray(i,'#efffff') for i in range(6))+'<path fill="#73e8ff" stroke="#efffff" d="M80 58L100 69V91L80 102L60 91V69Z"/>')
icon('hex17','<path fill="#923468" d="M80 4L152 75L133 118L80 156L27 118L8 75Z"/><path fill="#fc7c9f" d="M16 53L54 64L80 13L108 65L144 52L116 99L90 106L80 148L70 106L44 99Z"/><path fill="#ffefc7" d="M22 79Q80 13 138 79Q80 137 22 79Z"/><circle fill="#9c2479" cx="80" cy="78" r="23"/><path fill="#0a1e25" d="M80 63L87 79L80 93L73 79Z"/><circle fill="#fff" stroke="none" cx="72" cy="70" r="6"/>')
icon('winter17','''<path fill="#36509d" d="M46 63L3 41L18 95L6 122L36 118L34 142L80 155L126 142L124 118L154 122L142 95L157 41L114 63Z"/>
<path fill="#96f4ff" d="M61 112L17 76L22 111L44 118L43 136L80 153L117 136L116 118L138 111L143 76L99 112Z"/>
<rect fill="#448ec9" x="30" y="35" rx="20" width="100" height="94"/>
<rect fill="#a4faff" x="37" y="39" rx="18" width="86" height="81" stroke="none"/>
<path fill="#163658" d="M34 59Q80 44 126 59L122 99Q81 116 38 99Z"/>
<path fill="#f3ffff" stroke="#74edff" d="M48 75L69 85Q52 97 48 75ZM112 75L91 85Q108 97 112 75Z"/>
<path fill="#ffe59c" d="M28 66L14 17L51 38L80 5L109 38L146 17L132 66L80 60Z"/>
<path fill="#6fe8ff" d="M46 60L37 10L63 41L80 5L97 41L123 10L114 60L80 73Z"/>
<path fill="#fff" d="M80 29L93 50L80 72L67 50Z"/>
<path fill="#4a65ae" d="M80 106L98 128L80 151L62 128Z"/><path fill="#e1ffff" stroke="none" d="M80 115L89 128L80 140L71 128Z"/>''')
icon('oracle17','''<path fill="#7f418c" d="M50 69Q6 76 8 10Q33 41 59 30L80 8L101 30Q127 41 152 10Q154 76 110 69L128 144L80 153L32 144Z"/>
<path fill="#dc5b86" d="M34 65Q5 78 7 125L38 110L27 140L80 156L133 140L122 110L153 125Q155 78 126 65Z"/>
<path fill="#4a255e" d="M80 12Q11 36 27 100L80 144L133 100Q149 36 80 12Z"/>
<path fill="#ffbc70" d="M21 75L35 45L80 77L125 45L139 75L80 134Z"/>
<path fill="#151d36" d="M80 54Q40 52 33 90L54 114L80 144L106 114L127 90Q120 52 80 54Z"/>
<path fill="#ff93c2" d="M34 85Q80 32 126 85Q80 132 34 85Z"/>
<circle fill="#fff5c3" cx="80" cy="83" r="21"/><path fill="#111d29" d="M80 69L86 83L80 97L74 83Z"/>
<path fill="#ffb553" d="M80 5L98 31L80 58L62 31Z"/><path fill="#dc4480" stroke="none" d="M80 15L90 31L80 47L70 31Z"/>
<path stroke="#ffc384" d="M70 116L80 129L90 116" fill="none"/>''')
