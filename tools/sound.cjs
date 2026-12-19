// J.S. Bach, prelude excerpts in a slower electronic registration.
// See docs/ASSET_LICENSES.md for sources. Pitch numbers are MIDI notes.
const fs=require('node:fs'),rate=24000,tau=2*Math.PI
function write(name,buf){
 const b=Buffer.alloc(44+2*buf.length)
 b.write('RIFF');b.writeUInt32LE(b.length-8,4);b.write('WAVEfmt ',8)
 b.writeUInt32LE(16,16);b.writeUInt16LE(1,20);b.writeUInt16LE(1,22)
 b.writeUInt32LE(rate,24);b.writeUInt32LE(rate*2,28);b.writeUInt16LE(2,32);b.writeUInt16LE(16,34)
 b.write('data',36);b.writeUInt32LE(b.length-44,40)
 buf.forEach((v,i)=>b.writeInt16LE(Math.round(24000*Math.tanh(v)),44+2*i))
 fs.writeFileSync('assets/'+name+'.wav',b)
}
function bach(name,notes,step){
 const length=Math.round(rate*step),buf=new Float32Array(length*notes.length)
 notes.forEach((pitch,i)=>{
  const w=tau*440*2**((pitch-69)/12)
  for(let j=0;j<rate*1.7;j++){
   let t=j/rate,a=t*w
   const v=(Math.sin(a)+.46*Math.sin(.996*a)+.17*Math.sin(a*2)+.08*Math.sin(a*3))*Math.min(1,t*55)*Math.exp(-t*4)*.26
   buf[(length*i+j)%buf.length]+=v
   buf[(length*(i+3)+j)%buf.length]+=.23*v
  }
 })
 write('music/'+name,buf)
}
const keys=[[48,52,55,60,64],[48,50,57,62,65],[47,50,55,62,65],[48,52,55,60,64],[48,52,57,64,69],[48,50,54,57,62],[47,50,55,62,67],[47,48,52,55,60],[45,48,52,55,60],[38,45,50,54,60],[43,47,50,55,59]]
bach('846',keys.flatMap(row=>{let a=row.concat(row.slice(2));return a.concat(a)}),.222)
const cello=[[43,50,59,57,59,50,59,50],[43,52,60,59,60,52,60,52],[43,54,60,59,60,54,60,54],[43,55,59,57,59,55,59,55,43,55,59,57,59,55,59,54],[43,52,59,57,59,55,54,55,52,55,54,55,47,50,49,47],[49,55,57,55,57,55,57,55],[54,57,62,61,62,57,55,57,54,57,55,57,50,54,52,50],[40,47,55,54,55,47,55,47]]
bach('1007',cello.flatMap(row=>row.length===8?row.concat(row):row),.175)
require('./table_sfx.cjs')
// Preserve the original relic sound when regenerating all effects.
let seed=1814789647
const noise=()=>2*((seed=seed*16807%2147483647)/2147483647)-1
for(let name of ['relic']){
 let buf=new Float32Array(rate*.5)
 let events=[0,.027,.09,.13]
 events.forEach((offset,i)=>{
  let w=tau*1100*(1+noise()*.36)
  for(let j=0;j<rate*.15;j++){
   let t=j/rate
   buf[Math.floor(rate*offset)+j]+=(.54*noise()+.45*Math.sin(w*t)+.21*Math.sin(w*2.37*t))*Math.exp(-t*105)*(1-i/events.length*.58)
  }
 })
 write('sfx/'+name,buf)
}
