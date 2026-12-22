// World units: east is +x, up is +y, south is +z. All eight scenes share
// primitives and use instances, so the number of draw calls stays small.
import * as T from 'three';
import { buildCapital } from './capitals.js';
import { buildIstanbul } from './istanbul.js';

export function buildMap(scene, id, miniature=false) {
 let seed=1147+id*17;
 const random=()=>((seed=Math.imul(1664525,seed)+1013904223>>>0)/4294967296);
 const pick=a=>a[Math.floor(random()*a.length)];
 const pi=Math.PI,night=id===6;
 const sand=0xf2ca87, white=0xfff5d9, gold=0xffbc41, dark=0x52363a,
 teal=0x167b79, red=0xb65035, green=0x45804a;
 const blocks=new Map();
 const geom={box:new T.BoxGeometry(), round:new T.CylinderGeometry(1,1,1,16),
   cone:new T.CylinderGeometry(.04,1,1,12), leaf:new T.IcosahedronGeometry(1,0),
   ball:new T.SphereGeometry(1,12,8), dome:new T.SphereGeometry(1,24,12,0,2*pi,0,pi/2),
   flare:new T.CylinderGeometry(.72,1,1,10), ring:new T.TorusGeometry(1,.08,6,24)};
 const obj=new T.Object3D();
 function part(kind,x,y,z,w,h,d,color,ry=0,rx=0,rz=0,bright=false){
   // Omit subpixel ornaments on the atlas, especially Istanbul's railings.
   if(miniature && (kind==='seam'||kind==='crescent'||Math.max(w,h,d)<.28))return;
   const key=kind+(bright?'Glow':'');
   if(!blocks.has(key)) blocks.set(key,{g:geom[kind],bright,items:[]});
   obj.position.set(x,y,z);obj.scale.set(w,h,d);obj.rotation.set(rx,ry,rz,'YXZ');
   obj.updateMatrix();blocks.get(key).items.push([obj.matrix.clone(),new T.Color(color)]);
 }
 function finish(){
   const matte=new T.MeshStandardMaterial({roughness:.88});
   const glow=new T.MeshBasicMaterial();
   for(const {g,bright,items} of blocks.values()){
     const mesh=new T.InstancedMesh(g,bright?glow:g.userData.material??matte,items.length);
     items.forEach(([m,c],i)=>{mesh.setMatrixAt(i,m);mesh.setColorAt(i,c)});
     mesh.castShadow=mesh.receiveShadow=!bright;scene.add(mesh);
   }
 }
 // The base coordinate is the bottom of each box or cylinder.
 const B=(x,y,z,w,h,d,c,r=0)=>part('box',x,y+h/2,z,w,h,d,c,r);
 const C=(x,y,z,r,h,c)=>part('round',x,y+h/2,z,r,h,r,c);
 function light(x,y,z,r,c=0xffdf77){part('ball',x,y,z,r,r,r,c,0,0,0,true)}
 function tree(x,z,size=1,y=0,type='tree'){
   C(x,y,z,.105*size,1.25*size,0x815634);
   if(type==='pine'){
    part('leaf',x,y+1.24*size,z,.43*size,1.36*size,.43*size,0x216449);return;
   }
   if(type==='palm'){
    C(x,y,z,.107*size,1.96*size,0x76502f);
    for(let j=0;j<8;j++){
     let a=j*pi/4;
     part('leaf',x+.48*size*Math.sin(a),y+(1.85+j%2*.21)*size,z+.48*size*Math.cos(a),.32*size,.15*size,.81*size,j%2?green:0x799f3a,a,.25);
    }return;
   }
   part('leaf',x,y+1.29*size,z,.74*size,.79*size,.74*size,pick([green,0x719435,0x508539,0x267950]));
   if(id===2||id===0)for(let i=0;i<8;i++){
    let a=i*pi/4;part('ball',x+.65*size*Math.sin(a),y+(1.17+random()*.45)*size,z+.65*size*Math.cos(a),.1,.1,.1,0xff7400)
   }
 }
 function fountain(x,z,r,y=0){
   C(x,y,z,r,.28,white);C(x,y+.28,z,r*.87,.034,0x36bccc);
   C(x,y+.31,z,r*.13,.62,white);C(x,y+.9,z,r*.39,.1,sand);
   part('ball',x,y+1.15,z,.07,.33,.07,0x80e3f1);
 }
 function stall(x,z,color,y=0){
   B(x,y,z,2,.63,1.36,0x9c5734);
   for(const a of [-.89,.89])for(const b of [-.5,.5])C(x+a,y,z+b,.058,1.86,dark);
   for(let j=-3;j<4;j++){
     const u=x+j*.32,c=j%2===0?white:color;
     part('box',u,y+1.84,z,.323,.104,1.96,c,0,.21);
     B(u,y+1.35,z+.94,.326,.29,.095,c);
     B(u,y+.64,z+.3,.26,.09+random()*.25,.47,pick([gold,red,green,teal]));
     if(night)light(u,y+1.16,z+.96,.114,pick([0xffcc64,0xff7288,0x7bfbff]));
   }
 }
 const kit={geom,part,B,C,tree,stall,fountain,light,random,pick,miniature};
 const result=id===7?buildIstanbul(scene,kit):buildCapital(scene,id,kit);
 finish();
 return result;
}
