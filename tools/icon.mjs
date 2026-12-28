// Build the same mark as visuals.blood directly into a multi-resolution ICO.
import { deflateSync, crc32 } from "node:zlib";
import { writeFileSync } from "node:fs";
const big = n => {const a=Buffer.alloc(4);a.writeUInt32BE(n);return a};
const chunk=(id,data)=>{
  const raw=Buffer.concat([Buffer.from(id),data]);
  return Buffer.concat([big(data.length),raw,big(crc32(raw))]);
};
function image(size) {
  const pixels=Buffer.alloc((4*size+1)*size);
  for(let y=0;y<size;y++) for(let x=0;x<size;x++) {
    let alpha=0,ink=0;
    for(let i=0;i<8;i++) for(let j=0;j<8;j++) {
      const px=(x+(i+.5)/8)*28/size, py=(y+(j+.5)/8)*28/size;
      const dx=Math.abs(px-14);
      if(Math.hypot(Math.max(0,dx-6),Math.max(0,Math.abs(py-14)-6))>8)continue;
      alpha++;
      const offset=Math.min(6,Math.max(0,(dx+18-py)/2));
      if(Math.hypot(dx,Math.max(0,6-py,py-17))<1.38 ||
         Math.hypot(dx-offset,py-18+offset)<1.38 ||
         Math.hypot(Math.max(0,dx-6),py-22)<1.15)ink++;
    }
    const idx=y*(4*size+1)+1+x*4;
    for(let k=0;k<3;k++){
      const channel=[126,241,202][k]+([32,187,171][k]-[126,241,202][k])*y/size;
      pixels[idx+k]=Math.round(channel+( [15,19,25][k]-channel)*ink/(alpha||1));
    }
    pixels[idx+3]=Math.round(255*alpha/64);
  }
  return Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),
    chunk('IHDR',Buffer.concat([big(size),big(size),Buffer.from([8,6,0,0,0])])),
    chunk('IDAT',deflateSync(pixels)),chunk('IEND',Buffer.alloc(0))]);
}
const sizes=[16,20,24,32,40,48,64,128,256];
const entries=sizes.map(image);
const header=Buffer.alloc(6+16*sizes.length);
header[2]=1;header[4]=sizes.length;
let offset=header.length;
entries.forEach((v,i)=>{
  const p=6+16*i;
  header[p]=header[p+1]=sizes[i]&255;header[p+4]=1;header[p+6]=32;
  header.writeUInt32LE(v.length,p+8);
  header.writeUInt32LE(offset,p+12);
  offset+=v.length;
});
writeFileSync(new URL('../app/media.ico',import.meta.url),Buffer.concat([header,...entries]));
