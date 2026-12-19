// Original non-musical Foley for DICES. Run from the project root with node tools/table_sfx.cjs.
const fs = require('node:fs')
const rate=24000, tau=2*Math.PI
let seed=873559
const rnd=()=> (seed=seed*16807%2147483647)/2147483647
const rand=(lo,hi)=>lo+(hi-lo)*rnd()
const clip=seconds=>new Float64Array(Math.round(seconds*rate))

// Excite short inharmonic modes with a rounded impact and filtered surface noise.
// Mode parameters: frequency (Hz), relative weight and decay time (ms).
function excite(out,at,gain,modes,attack,roughness,slip) {
  const offset=Math.round(at*rate)
  const resonances=modes.map(([f,g,decay])=>[tau*f/rate,g,Math.exp(-1/(.001*rate*decay)),rand(-.8,.8)])
  let low=0,body=0
  for(let n=0;n<out.length-offset;n++) {
    low+=.62*(rnd()*2-1-low)
    body+=.118*(low-body)
    let v=(body*1.6+low*.45)*roughness*Math.exp(-n/(.001*rate*slip))
    for(const mode of resonances){
      v+=mode[1]*Math.sin(mode[0]*n+mode[3])
      mode[1]*=mode[2]
    }
    out[offset+n]+=gain*v*(1-Math.exp(-n/(.001*rate*attack)))
  }
}
function write(name,buf,peak,filter) {
  // Felt, nearby reflections and a soft high-frequency roll-off.
  let a=0,b=0,c=0,max=0
  for(let i=0;i<buf.length;i++){
    let v=buf[i]
    if(i>173)v+=buf[i-173]*.115
    if(i>315)v+=buf[i-315]*.066
    if(i>591)v+=buf[i-591]*.045
    a+=filter*(v-a);b+=filter*(a-b);c+=.013*(b-c)
    buf[i]=(b-c)*Math.min(1,(buf.length-i-1)/160)
    max=Math.max(max,Math.abs(buf[i]))
  }
  const wav=Buffer.alloc(44+2*buf.length)
  wav.write('RIFF');wav.writeUInt32LE(wav.length-8,4);wav.write('WAVEfmt ',8)
  wav.writeUInt32LE(16,16);wav.writeUInt16LE(1,20);wav.writeUInt16LE(1,22)
  wav.writeUInt32LE(rate,24);wav.writeUInt32LE(rate*2,28);wav.writeUInt16LE(2,32);wav.writeUInt16LE(16,34)
  wav.write('data',36);wav.writeUInt32LE(wav.length-44,40)
  buf.forEach((v,i)=>wav.writeInt16LE(Math.round(32767*peak*v/max),44+2*i))
  fs.writeFileSync('assets/sfx/'+name+'.wav',wav)
}
function clack(buf,time,gain,p,hard){
  excite(buf,time,gain,[
    [146,.29,15],[274,.25,10],[463*p,.43,6.1],[846*p,.29,5.3],
    [1390*p,.43*hard,4.2],[2073*p,.41*hard,3.8],[3178*p,.21*hard,2.4],
    [4290*p,.15*hard,1.9]],.26,.78,5)
}
for(let i=0;i<6;i++) {
  const buf=clip(.095)
  const p=rand(.81,1.22)
  clack(buf,0,1,p,rand(.82,1.35))
  clack(buf,rand(.0035,.009),rand(.29,.55),p*1.1,.85)
  excite(buf,.006,.19,[[234,.38,16],[501,.23,9]],.9,1,16)
  write('tap'+i,buf,.38,.63)
}
// A brief rustle in the palm before the individual impacts on the felt.
{
  const buf=clip(.167)
  excite(buf,0,.24,[],10,1.9,41)
  for(const time of [.008,.024,.051,.066,.094])clack(buf,time,rand(.18,.42),rand(.95,1.28),1.25)
  write('roll',buf,.139,.5)
}
// A leather pouch closes around loose brass pieces. No sampled game sounds.
for(let i=0;i<3;i++) {
  const buf=clip(.49)
  excite(buf,0,.46,[[127,.46,32],[245,.67,17],[426,.28,9],[872,.21,6]],.84,.9,14)
  excite(buf,.025,.32,[],5,1.6,32)
  for(const [t,g] of [[.013,.55],[.029,.3],[.058,.42],[.086,1],[.101,.45],[.136,.25],[.181,.14]]) {
    const p=rand(.91,1.14)
    excite(buf,t+rand(-.004,.004),g,[
      [337,.33,9],[774*p,.29,15],[1295*p,.2,36],[1837*p,.24,47],
      [2530*p,.14,31],[3148*p,.11,26],[4677*p,.06,14]],.78,.65,9)
  }
  excite(buf,.084,.73,[[159,.31,28],[285,.41,18],[521,.34,12]],.51,.59,12)
  write(['buy','buy2','buy3'][i],buf,.36,.56)
}
