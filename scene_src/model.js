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
 const sand=0xf2ca87, wall=0xffe2b0, white=0xfff5d9, gold=0xffbc41, dark=0x52363a,
 teal=0x167b79, red=0xb65035, slate=0x506573, blue=0x2673a5, green=0x45804a;
 const base=0xe6b579, roof=slate;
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
 function dome(x,y,z,r,c=roof){
   C(x,y,z,r*1.05,.16*r,wall);C(x,y+.16*r,z,r*1.06,.06*r,gold);
   part('dome',x,y+.21*r,z,r,r*.92,r,c);
   C(x,y+1.09*r,z,.035*r,.46*r,gold);
   part('ball',x,y+1.46*r,z,.09*r,.11*r,.09*r,gold);
 }
 function arch(x,y,z,w,h,trim,opening,ang=0){
   const r=w/2,leg=h-r;
   B(x,y,z,w,leg,.1,opening,ang);
   part('dome',x,y+leg,z,r,r,.055,opening,ang);
   for(const s of [-1,1]) B(x+s*(r+.07)*Math.cos(ang),y,z-s*(r+.07)*Math.sin(ang),.15,leg,.15,trim,ang);
   for(let i=0;i<12;i++){
    const t=(i+.5)*pi/12, dx=(r+.064)*Math.cos(t);
    part('box',x+dx*Math.cos(ang),y+leg+(r+.064)*Math.sin(t),z-dx*Math.sin(ang),.163,(r+.09)*.274,.155,trim,ang,0,t);
   }
 }
 function tower(x,y,z,h,r){
   const color=wall;
   B(x,y,z,r*2,h*.28,r*2,color);
   C(x,y+h*.27,z,r*.94,h*.65,color);
   for(const t of [.28,.63,.83]){
    C(x,y+h*t,z,r*1.19,h*.034,roof);
    C(x,y+h*t+.04,z,r*1.27,.067,gold);
   }
   for(let k=0;k<6;k++){
    let a=k*pi/3;
    B(x+Math.sin(a)*r*.93,y+h*.68,z+Math.cos(a)*r*.93,r*.29,h*.1,.1,dark,a);
   }
   dome(x,y+.9*h,z,r*.98);
 }
 function house(x,z,w,d,h,y=0,c=pick([sand,wall,0xecad73,0xdba768])){
   B(x,y,z,w,h,d,c);B(x,y+h-.19,z,w+.13,.11,d+.13,white);
    B(x,y+h,z,w+.07,.13,d+.07,c);B(x,y+h+.13,z,w-.25,.025,d-.25,base);
    if(random()>.58)B(x+.14,y+h+.14,z,w*.48,.3,d*.6,c);
   for(let s of [-1,1]){
     for(let k of [-1,0,1]){
      B(x+k*w*.28,y+h*.5,z+s*d*.5,.25,h*.29,.052,dark);
      B(x+s*w*.5,y+h*.47,z+k*d*.24,.063,h*.28,.22,dark);
     }
   }
 }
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
   if(id===2)for(let i=0;i<8;i++){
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
 function gate(x,z,y=0){
   const c=wall;
   for(let s of [-1,1]){
     const u=x+2*s;
     B(u,y,z,1.28,2.95,1.45,c);B(u,y+2.8,z,1.46,.24,1.61,sand);
     for(let q=-1;q<=1;q++)B(u+q*.47,y+3,z,.25,.31,1.4,c);
   }
   B(x,y+2.34,z,3,.61,1.31,c);B(x,y+2.97,z,3,.12,1.47,roof)
   for(let i=0;i<12;i++){
    let a=pi*(i+.5)/12;
    part('box',x+1.31*Math.cos(a),y+1.38+1.31*Math.sin(a),z,.32,.37,1.52,i%2?sand:white,0,0,a);
   }
 }
 function mosque(x,z,w,d,y=0){
   const c=wall;
   B(x,y,z,w+.5,.18,d+.5,white);
   const back=z-d/2+1.15;
   B(x,y+.18,back,w,2.64,2.3,c);
   B(x,y+2.82,back,w+.27,.23,2.58,roof);
   for(let side of [-1,1]){
    const wing=x+side*(w/2-.58);
    B(wing,y+.18,z,1.16,1.9,d,c);
    B(wing,y+2.08,z,1.35,.2,d+.16,roof);
    let n=Math.floor(d/1.4);
    for(let i=0;i<n;i++)arch(wing-side*.59,y+.2,z-d*.5+(i+.5)*d/n,.99,1.62,white,dark,side*pi/2);
   }
   const n=Math.floor((w-2)/1.56);
   for(let j=0;j<n;j++){
    const u=x+(j-(n-1)*.5)*(w-2)/n;
    arch(u,y+.2,back+1.18,1.22,2.07,white,dark);
   }
   B(x,y+2.4,back+1.18,w-.4,.42,.11,gold);
   for(let i=-10;i<=10;i++)part('box',x+i*.64,y+2.63,back+1.26,.22,.22,.04,teal,0,0,pi/4);
   dome(x,y+3.05,back,1.8);
   tower(x-w*.5+.4,y,back,5.2,.64);
   fountain(x,z+.76,1.05,y+.18);
 }
 function boat(x,z){
   part('leaf',x,.32,z,.65,.41,1.72,0x905135);
   C(x,.4,z,.046,2.1,dark);
   for(let i=0;i<14;i++)B(x,.81+i*.1,z+.5-.035*i,.08,.106,1.42-i*.096,white);
 }
 function canal(x,z,w,d){
   B(x,.022,z,w,.067,d,0x2fa6b7);
   for(let j=0;j<(w*d*.48);j++)B(x+(random()-.5)*(w-.7),.09,z+(random()-.5)*(d-.3),.15+random()*.49,.012,.043,0x95dfd7);
 }
 if(id>=1 && id<=6){
   const result=buildCapital(scene,id,{geom,part,B,C,tree,stall,fountain,light,random,pick,miniature});
   finish();return result;
 }
 if(id===7){
   const result=buildIstanbul(scene,{geom,part,B,C,light,random,pick,miniature});
   finish();
   return result;
 }
 const points=[], labels=['Mula','Puzzle','Nota','Corak','Kuiz'];
 // Damascus is the only city using the small base.
 const ground=(x,z,w,d,h,col)=>B(x,h-.14,z,w,.14,d,col);
 B(0,-1.08,0,28,.92,20,0x103c46);B(0,-.92,0,28.06,.08,20.06,gold);
 B(0,-.21,0,28.05,.1,20.05,gold);
 ground(0,0,28,20,0,base);
 mosque(2,-5.45,14,7.6);
 canal(-7,0,3.45,20);
 boat(-7,-1.2);
 // A paved crossing, a reading kiosk, a mosaic workshop and a courtyard.
 B(-7,.11,5,5.4,.13,2.6,white);
 for(const z of [3.82,6.18]){
   B(-7,.24,z,5.4,.25,.18,sand);
   for(let i=-2;i<=2;i++){
     B(-7+i*1.24,.25,z,.23,.49,.23,wall);
     light(-7+i*1.24,.79,z,.12);
   }
 }
 for(let i=-1;i<2;i++)stall(9+i*2.4,6.2,[red,teal,red][i+1]);
 // Tiled sample board directly behind the third stop.
 B(9,0,.25,3.5,2.18,.24,0x814534);
 for(let r=0;r<6;r++)for(let x=-5;x<=5;x++)
   B(9+x*.286,.18+.30*r,.40,.272,.28,.08,r===0?blue:
     (r===1?teal:(Math.abs(x)%3===0&&r<5?green:r===3?white:gold)));
 for(let i=-1;i<=1;i++)house(-11.3,-3+i*4,3.85,3.2,2.3);
 for(let x of [-3.6,1.2,6])tree(x,.07,1.1,0,'pine');
 for(let j=0;j<4;j++)tree(-9.4,-7+3.3*j,1.1,0,'palm');
 gate(-11,9.35);house(-2.55,8.68,3.45,1.88,1.35);
 // Open book with gold clasps and two shelves of manuscripts.
 B(.6,0,3.5,2.35,.86,1.12,0x924725);
 for(let j=-4;j<=4;j++)B(.6+.226*j,.08,4.08,.196,.49+.11*(j%2),.18,[red,teal,slate,gold][j+4&3]);
 for(let side of [-1,1]){
   part('box',.6+side*.47,1,3.55,.95,.2,1.21,white,0,0,side*.21);
   for(let j=-1;j<=1;j++)
     part('box',.6+side*.47,1.11,3.55+j*.21,.62,.025,.035,dark,0,0,side*.21);
 }
 for(let x of [10.3,12.5]){
   for(let z of [-8.3,-5.8,-3.3])tree(x,z,1.13);
 }
 for(let x of [3.5,5.3,11.9])tree(x,8.1,1.02,0,'palm');
 for(let z of [2.1,3.5])tree(12.5,z,.82);
 for(let x of [-4,-2.4])tree(x,2, .76);
 for(let x of [4,5.4]){
   for(let z of [6.1,6.95]){
     B(x,0,z,1.22,.18,.73,white);
     for(let j=-2;j<=2;j++)part('leaf',x+j*.22,.3,z,.24,.23,.24,green);
     for(let j=-2;j<=2;j++)part('ball',x+j*.22,.51,z,.093,.095,.085,j%2?red:gold);
   }
 }
 const path=[[-11,5.95],[-11,5],[-7,5],[-4.2,5],[.55,5.55],[4.1,3.38],
       [9,2.54],[6.92,1.32],[4.1,.5],[3,-2.73]];
 const checkpoints=[0,2,4,6,9];
 function terrain(x,z){
   if(z<-1.4)return .19;
   if(Math.abs(z-5)<1.2)return .065+.19*T.MathUtils.smoothstep(2.95-Math.abs(x+7),0,.55);
   return .065;
 }
 for(let j=1;j<path.length;j++){
   let [x,z]=path[j-1],[u,v]=path[j],length=Math.hypot(x-u,z-v),n=Math.ceil(length/.51);
   for(let k=0;k<n;k++){
    let a=x+(u-x)*k/n,b=z+(v-z)*k/n,h=terrain(a,b);
    if(h<.13)C(a,.006,b,.72,.025,0xffdda0);
    C(a,h+.04,b,.127,.047,0xd1760d);
    light(a,h+.105,b,.104,0xffe44d);
   }
 }
 for(let j of checkpoints){
   const [x,z]=path[j],y=terrain(x,z);
   C(x,y+.11,z,.45,.06,gold);C(x,y+.17,z,.33,.05,0x16716d);
   points.push(new T.Vector3(x,y+.66,z));
 }
 // Two lanterns mark each active task area, clear of the walking line.
 for(const [x,z] of [[-9.5,3.9],[-4.5,3.9],[-.88,3.6],[2.1,3.6],[7.1,.39],[10.9,.39],[1.55,-1.55],[4.45,-1.55]]){
   C(x,0,z,.14,.26,slate); C(x,.24,z,.055,.9,dark);
   C(x,1.14,z,.17,.42,gold);light(x,1.35,z,.2,0xffda89);
   part('cone',x,1.68,z,.25,.27,.25,teal);
 }
 finish();
 return {points,labels,route:{path,checkpoints,terrain}};
}
