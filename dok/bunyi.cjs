// Sintesis efek mono 22 kHz. Jalankan dari akar proyek dengan Node.js.
const fs = require("node:fs")
let benih=73, rendah=0
const derau=()=>((benih=Math.imul(benih,1664525)+1013904223>>>0)/2147483648-1)
const nada=(f,t)=>Math.sin(2*Math.PI*f*t)
function buat(nama,durasi,isi){
  const n=Math.round(22050*durasi), b=Buffer.alloc(44+n*2)
  b.write('RIFF'); b.writeUInt32LE(b.length-8,4); b.write('WAVEfmt ',8)
  b.writeUInt32LE(16,16); b.writeUInt16LE(1,20); b.writeUInt16LE(1,22)
  b.writeUInt32LE(22050,24); b.writeUInt32LE(44100,28); b.writeUInt16LE(2,32)
  b.writeUInt16LE(16,34); b.write('data',36); b.writeUInt32LE(n*2,40)
  let puncak=0, contoh=[]
  for(let i=0;i<n;i++){
    const t=i/22050
    rendah=rendah*.93+.07*derau()
    const a=isi(t)*Math.min(1,t*400,(durasi-t)*150)
    contoh.push(a); puncak=Math.max(puncak,Math.abs(a))
  }
  contoh.forEach((a,i)=>b.writeInt16LE(Math.round(27000*a/puncak),44+2*i))
  fs.writeFileSync("bunyi/"+nama+".wav",b)
}

// Pertahankan urutan derau efek lama setelah memindahkan sintesis langkah.
for(let i=0;i<Math.round(22050*.19);i++){
  rendah=rendah*.93+.07*derau()
  derau()
}
buat("gali",.36,t=>(rendah*3+derau()*.25+nada(170-180*t,t)*.5)*Math.exp(-12*t))
buat("tapak",.24,t=>(nada(420,t)+nada(607,t)+rendah*12)*Math.exp(-39*(t%.13)))
buat("sepeda",1,t=>rendah+.25*derau()*Math.exp(-150*(t%.05))+.1*nada(2400,t)*Math.exp(-70*(t%.125)))
buat("motor",2,t=>Math.tanh(1.8*nada(43,t+.002*nada(3,t))+.45*nada(86,t)+.38*nada(173,t))+.65*rendah)
buat("hujan",6,t=>derau()*.23+rendah+.18*derau()*Math.exp(-70*(t%.123)))
buat("guntur",2.6,t=>(rendah*4+nada(49-t*4,t)+nada(54,t))*Math.exp(-1.6*t))
buat("air",.65,t=>(derau()*.22+rendah+.25*nada(800+t*220,t))*Math.sin(t*4.83))
buat("masak",1.4,t=>derau()*(.2+Math.pow(nada(4,t),16))+.1*nada(950,t))
buat("sapa",.46,t=>Math.exp(-14*(t%.115))*(nada([310,392,345,466][Math.floor(t/.115)],t)+.28*nada(904,t)))
buat("pilih",.12,t=>nada(620+900*t,t)*Math.exp(-24*t))
buat("berita",1.2,t=>nada([392,494,587,784][Math.floor(t/.3)],t)*Math.exp(-7*(t%.3)))
// Variasi pijakan tanah, pasir dan lantai. Serangan 18 ms menghindari klik.
for(const [nama,warna,berat] of [["langkah",.15,128],["pasir",.22,103],["lantai",.1,184]]){
  let halus=0, dalam=0
  buat(nama,.235,t=>{
    halus+=warna*(rendah-halus)
    dalam+=.13*(halus-dalam)
    const tumit=Math.exp(-22*t)*(1-Math.exp(-80*t))
    const sol=Math.exp(-((t-.084)**2)/.0013)
    return (3*dalam+.13*nada(berat-85*t,t))*tumit+(halus-dalam)*sol*.58
  })
}
