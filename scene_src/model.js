// World units: east is +x, up is +y, south is +z. All eight scenes share
// primitives and use instances, so the number of draw calls stays small.
import * as T from 'three';

export const stops = [
 ['Bengkel Mozek','Masjid Agung'], ['Pasar Buku','Baitul Hikmah'],
 ['Taman Oren','Masjid Agung'], ['Rumah Peta','Al-Azhar'],
 ['Taman Air','Masjid Jamek'], ['Teras Tinjau','Kubu Salahuddin'],
 ['Pasar Tanglung','Bengkel Kaca'], ['Bengkel Jubin','Istana Topkapı']
];

export function buildMap(scene, id) {
 let seed=1147+id*17;
 const random=()=>((seed=Math.imul(1664525,seed)+1013904223>>>0)/4294967296);
 const pick=a=>a[Math.floor(random()*a.length)];
 const pi=Math.PI,night=id===6;
 const sand=0xf2ca87, wall=0xffe2b0, white=0xfff5d9, gold=0xffbc41, dark=0x52363a,
 teal=0x167b79, red=0xb65035, slate=0x506573, blue=0x2673a5, green=0x45804a;
 const base=[0xe6b579,0xe5ae68,0xecbc8d,0xe8c388,0xd6a670,0xd09a61,0xb29aa0,0xd4b583][id];
 const roof=[slate,teal,red,0xe9b372,0xad683c,0xaf6541,0x6f6070,slate][id];
 const blocks=new Map();
 const geom={box:new T.BoxGeometry(), round:new T.CylinderGeometry(1,1,1,16),
   cone:new T.CylinderGeometry(.04,1,1,12), leaf:new T.IcosahedronGeometry(1,0),
   ball:new T.SphereGeometry(1,12,8), dome:new T.SphereGeometry(1,24,12,0,2*pi,0,pi/2),
   flare:new T.CylinderGeometry(.72,1,1,10), ring:new T.TorusGeometry(1,.08,6,24)};
 const obj=new T.Object3D();
 function part(kind,x,y,z,w,h,d,color,ry=0,rx=0,rz=0,bright=false){
   const key=kind+(bright?'Glow':'');
   if(!blocks.has(key)) blocks.set(key,{g:geom[kind],bright,items:[]});
   obj.position.set(x,y,z);obj.scale.set(w,h,d);obj.rotation.set(rx,ry,rz,'YXZ');
   obj.updateMatrix();blocks.get(key).items.push([obj.matrix.clone(),new T.Color(color)]);
 }
 function finish(){
   const matte=new T.MeshStandardMaterial({roughness:.88});
   const glow=new T.MeshBasicMaterial();
   for(const {g,bright,items} of blocks.values()){
     const mesh=new T.InstancedMesh(g,bright?glow:matte,items.length);
     items.forEach(([m,c],i)=>{mesh.setMatrixAt(i,m);mesh.setColorAt(i,c)});
     mesh.castShadow=mesh.receiveShadow=!bright;scene.add(mesh);
   }
 }
 // The base coordinate is the bottom of each box or cylinder.
 const B=(x,y,z,w,h,d,c,r=0)=>part('box',x,y+h/2,z,w,h,d,c,r);
 const C=(x,y,z,r,h,c)=>part('round',x,y+h/2,z,r,h,r,c);
 function light(x,y,z,r,c=0xffdf77){part('ball',x,y,z,r,r,r,c,0,0,0,true)}
 function stripe(x,z,x2,z2,w,y,c,h=.035){
   B((x+x2)/2,y,(z+z2)/2,w,h,Math.hypot(x2-x,z2-z)+.03,c,Math.atan2(x2-x,z2-z));
 }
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
    part('box',x+dx*Math.cos(ang),y+leg+(r+.064)*Math.sin(t),z-dx*Math.sin(ang),.163,(r+.09)*.274,.155,id===2&&i%2===0?red:trim,ang,0,t);
   }
 }
 function tower(x,y,z,h,r=.57,tip='dome'){
   const color=night?0xd4afa0:wall;
   B(x,y,z,r*2,h*.28,r*2,color);
   C(x,y+h*.27,z,r*.94,h*.65,color);
   for(const t of [.28,.63,.83]){
    C(x,y+h*t,z,r*1.19,h*.034,roof);
    C(x,y+h*t+.04,z,r*1.27,.067,gold);
   }
   for(let k=0;k<6;k++){
    let a=k*pi/3;
    B(x+Math.sin(a)*r*.93,y+h*.68,z+Math.cos(a)*r*.93,r*.29,h*.1,.1,night?gold:dark,a);
   }
   if(tip==='cone')part('cone',x,y+1.06*h,z,r*1.13,.34*h,r*1.13,slate);
   else dome(x,y+.9*h,z,r*.98);
 }
 function house(x,z,w,d,h,y=0,c=pick([sand,wall,0xecad73,0xdba768])){
   if(id===2)c=white;
   B(x,y,z,w,h,d,c);B(x,y+h-.19,z,w+.13,.11,d+.13,white);
   if(id===2||id===7){
    for(let s of [-1,1])part('box',x,y+h+.18,z+s*d*.25,w+.22,.15,d*.59,red,0,s*.32);
   }else{
    B(x,y+h,z,w+.07,.13,d+.07,c);B(x,y+h+.13,z,w-.25,.025,d-.25,base);
    if(random()>.58)B(x+.14,y+h+.14,z,w*.48,.3,d*.6,c);
   }
   for(let s of [-1,1]){
     for(let k of [-1,0,1]){
      let lit=night&&random()>.2;
      B(x+k*w*.28,y+h*.5,z+s*d*.5,.25,h*.29,.052,lit?gold:dark);
      B(x+s*w*.5,y+h*.47,z+k*d*.24,.063,h*.28,.22,lit?gold:dark);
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
   if(id===2||id===7)for(let i=0;i<8;i++){
    let a=i*pi/4;part('ball',x+.65*size*Math.sin(a),y+(1.17+random()*.45)*size,z+.65*size*Math.cos(a),.1,.1,.1,id===2?0xff7400:0xfc709b)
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
 function gate(x,z,y=0,style=false){
   const c=style?white:wall;
   for(let s of [-1,1]){
     const u=x+2*s;
     B(u,y,z,1.28,2.95,1.45,c);B(u,y+2.8,z,1.46,.24,1.61,sand);
     if(style) tower(u,y,z,4.48,.64,'cone');
     else for(let q=-1;q<=1;q++)B(u+q*.47,y+3,z,.25,.31,1.4,c);
   }
   B(x,y+2.34,z,3,.61,1.31,c);B(x,y+2.97,z,3,.12,1.47,roof)
   for(let i=0;i<12;i++){
    let a=pi*(i+.5)/12;
    part('box',x+1.31*Math.cos(a),y+1.38+1.31*Math.sin(a),z,.32,.37,1.52,i%2?sand:white,0,0,a);
   }
 }
 function mosque(x,z,w,d,y=0){
   const c=id===4?0xc17c49:wall;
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
    if(id===2){
     arch(u,y+.19,back+1.18,1.14,1.32,white,dark);
     arch(u,y+1.55,back+1.18,1.14,1.15,white,dark);
    }else arch(u,y+.2,back+1.18,1.22,2.07,white,night?gold:dark);
   }
   if(id===0){
     B(x,y+2.4,back+1.18,w-.4,.42,.11,gold);
     for(let i=-10;i<=10;i++)part('box',x+i*.64,y+2.63,back+1.26,.22,.22,.04,teal,0,0,pi/4)
   }
   if(id===2) {
     for(let j=0;j<7;j++)for(let s of [-1,1])
      part('box',x+(j-3)*w/7+s*w/28,y+3.13,back,w/13,.22,2.65,red,0,0,-s*.33);
     for(let j of [-1,1])for(let k of [-1,0,1])tree(x+j*3,z+1+k*1.58,.77,y+.2)
   }else if(id===4){
     for(let s of [-1,1]){
       dome(x+s*4.8,y+2.3,back,1.54);
       B(x+s*(w*.5-.7),y+.15,z,1.7,3.2,3.1,c);
       arch(x+s*(w*.5-1.56),y+.17,z,2.38,2.8,teal,dark,pi/2)
     }
     B(x,y+.15,back,4.4,4.28,2.5,c);arch(x,y+.19,back+1.28,3.41,3.85,teal,dark);
     gate(x,z+d/2,y+.1);
   }else{
     dome(x,y+3.05,back,id===3?1.18:1.8);
     if(id===3)for(let j of [-3.6,3.6])dome(x+j,y+3.05,back,.8,wall)
     else tower(x-w*.5+.4,y,back,5.2,.64)
   }
   fountain(x,z+.76,1.05,y+.18);
 }
 function fortress(x,z,y){
   B(x,y,z,11,2.4,6.6,0xc78346);
   B(x,y+2.38,z,10.65,.09,6.2,sand);
   for(let s of [-1,1]){
    for(let t of [-1,1]){
     const a=x+s*5.25,b=z+t*3.15;
     C(a,y,b,.91,3.37,0xe2a358);C(a,y+3.2,b,1.01,.25,sand);
     for(let j=0;j<10;j++)B(a+.82*Math.sin(j*pi/5),y+3.42,b+.82*Math.cos(j*pi/5),.28,.31,.29,wall,j*pi/5)
    }
    for(let i=-7;i<=7;i++)B(x+i*.66,y+2.37,z+s*3.14,.37,.4,.35,sand);
    for(let j=-4;j<=4;j++)B(x+s*5.27,y+2.37,z+j*.6,.3,.4,.32,sand);
   }
   house(x,y?z-1:z,4.52,2.42,1.79,y+2.43);
   gate(x,z+3.4,y);arch(x,y,z+3.37,2.26,2.31,white,dark);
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
 function bridge(x,z,len){
   B(x,.115,z,2.96,.15,len,white);
   for(let s of [-1,1]){
    B(x+s*1.35,.26,z,.17,.32,len,wall);
    for(let j=0;j<=6;j++)B(x+s*1.35,.26,z+len*(j/6-.5),.3,.54,.31,sand);
   }
 }
 const points=[], labels=['Mula',...stops[id]];
 // Ordered ground anchors for the lit path. Heights are used on the hill.
 let path,stopIndex,checkpoints;
 const ground=(x,z,w,d,h,col)=>B(x,h-.14,z,w,.14,d,col);
 B(0,-1.08,0,28,.92,20,0x103c46);B(0,-.92,0,28.06,.08,20.06,gold);
 B(0,-.21,0,28.05,.1,20.05,gold);
 ground(0,0,28,20,0,base);
 if(id===0){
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
   path=[[-11,5.95],[-11,5],[-7,5],[-4.2,5],[.55,5.55],[4.1,3.38],
         [9,2.54],[6.92,1.32],[4.1,.5],[3,-2.73]];
   checkpoints=[0,2,4,6,9];
   labels.splice(0,labels.length,'Mula','Puzzle','Nota','Corak','Kuiz');
 }else if(id===1){
   canal(11.8,0,4.38,20);boat(11.95,1);boat(11.9,-6.5);
   const cx=-1.4;
   for(let j=0;j<48;j++){
    const a=pi*j/24;
    if(j%12<2||j%12>10)continue;
    const sx=Math.sin(a),sz=Math.cos(a);
    B(cx+sx*9.1,0,sz*9.1,1.32,1.42,.59,sand,a);
    if(j%3===0)C(cx+sx*9.1,0,sz*9.1,.53,1.95,wall);
    B(cx+sx*6.69,0,sz*6.69,.83,.85+random()*1.25,2,pick([wall,sand,0xcb8545]),a);
    B(cx+sx*5.17,0,sz*5.17,.5,.54,.72,white,a);
   }
   gate(cx,9.1);
   for(let i of [-1,1]){tower(cx+i*3,-.04,-3,4.2);tree(cx+i*3.95,1.46,1,0,'palm')}
   house(cx,-1.8,5.51,4,2.6,0,white);dome(cx,2.6,-1.8,1.83,0x149b80);
   arch(cx,0,.24,1.58,2.51,teal,dark);
   stall(-4.3,2.9,red);stall(-6.6,1.9,teal);
   path=[[8,8],[5.6,8.8],[cx,9.3],[cx,5.2],[-4.1,4.3],[cx,3.3],[cx,.87]];stopIndex=4;
 }else if(id===2){
   canal(0,5.6,28,4.8);bridge(4,5.6,5.52);gate(4,9.1);boat(-7.4,5.6);
   mosque(3,-5.5,14,8);
   ground(-7.4,-.5,5.71,6,.045,0x789e42);
   for(let i=0;i<4;i++)for(let k=0;k<2;k++)tree(-9.38+i*1.34,.49-2.65*k,.91);
   fountain(-7.3,-.83,.89);
   for(let i=-2;i<=1;i++)house(-7+i*2.8,-6.65,2.48,3.8,1.6+random()*1.7);
   house(11.66,1,4,3.38,2.39);house(-12,-.23,2.7,4,2.4);
   path=[[4,8.92],[4,2.25],[-1,1.1],[-6.6,1.66],[-3.67,-.14],[.4,-.2],[1,-2.15]];stopIndex=3;
 }else if(id===3){
   canal(-12.27,0,3.4,20);boat(-12,3.4);
   mosque(5,-5.16,13,7.83);
   for(let i=0;i<4;i++)house(-8.4+i*1.93,-5.31,1.78,5.6,1.64+random()*1.4);
   for(let i=0;i<2;i++)house(8.3+3.7*i,4.84,3.36,5.7,1.92+i);
   for(let i=0;i<5;i++)tree(-9.55,-1.6+i*2.45,1,0,'palm');
   house(-6,1,4.1,3.4,2.75);arch(-6,0,2.72,1.55,2.38,white,dark);
   gate(.1,8.4);for(let s of [-1,1]) B(7*s,0,8.6,9,1.36,.76,sand);
   B(-6,.01,3.61,1.71,.64,1,0x784129);B(-6,.65,3.61,1.59,.05,.92,white);
   fountain(.53,-.96,1.03);
   path=[[.1,9],[.1,5.64],[-5.93,4.75],[-2.47,2.72],[2.72,1.12],[5.1,-1.67]];stopIndex=2;
 }else if(id===4){
   mosque(1,-5.31,15.1,8.69);
   ground(5.4,4.79,12.6,8,.049,0x83a750);
   canal(5.4,4.8,.86,8);canal(5.4,4.76,12.6,.82);
   fountain(5.4,4.76,1.28,.1);
   for(let i=0;i<4;i++)for(let k=0;k<4;k++)tree(1.13+i*2.97,1.94+1.86*k,.87,0,(i+k)%2===0?'pine':'tree');
   for(let i=0;i<4;i++)house(-11,-7+3.41*i,4.61,3.1,2.64);
   for(let i=0;i<2;i++)stall(-7.1+i*2.49,2.91,red);
   gate(-10,8.41);
   path=[[-10,7.46],[-7,5.83],[-2,4.75],[3.61,4.75],[2.6,3.8],[-1.6,.76],[1,.026],[1,-1.32]];stopIndex=3;
 }else if(id===5){
   canal(-12,0,3.9,20);boat(-12,3);boat(-12,-5);
   for(let j=0;j<3;j++)house(-8.3+j*2.4,-5.74,2.14,4.58,2.97-j*.44);
   for(let j=0;j<4;j++)ground(5.42,-5.67,16.6-j*.83,8.54-j*.59,.75*(j+1),[0xad7142,0xc68146,0xc9915d,sand][j]);
   fortress(5.4,-5.83,3);
   for(let j=0;j<2;j++)stall(-6.8+j*2.81,1.6,j?teal:red);
   gate(-7.95,8.35);tree(-9.42,4,1.1,0,'palm');tree(11.73,4,1.2,0,'pine');
   for(let j=0;j<=23;j++)B(5.4,0,5.2-j*.32,4.1,.125*(j+1),.35,wall);
   path=[[-8,7],[-5,5.5],[-3.9,3.45],[.2,4.78],[5.4,5.2],[5.4,-1.96]];stopIndex=2;
 }else if(id===6){
   for(const x of [-12,-8,-4,0,4,8,12]){
    house(x,-7,3.56,4.85,3.6,0,0xd39965);dome(x,3.66,-7,1.48)
   }
   for(let x of [-11,1,10])tower(x,0,-4.68,7.42,.79);
   for(let j=0;j<4;j++){
    stall(2.15+j*2.64,1.52,[red,blue,red,teal][j]);stall(-10+j*2.54,1.22,j%2?gold:teal);
   }
   for(let j=0;j<3;j++)house(3+j*3.5,7.73,3.27,2.85,1.75+random());
   gate(-9,7.89);fountain(-2.42,5.45,.94);
   arch(-6,.0,-4.51,3.39,3.29,sand,0x61352e);
   part('flare',-6,2.1,-3.89,.85,1.35,.85,blue);
   C(-6,2.78,-3.89,.63,.61,blue);C(-6,1.36,-3.89,.82,.15,gold);
   for(let j=0;j<10;j++)light(-6+.77*Math.sin(j*pi/5),1.81,-3.89+.77*Math.cos(j*pi/5),.109);
   for(const x of [-8,-4,0,4,8]){
    for(const z of [-3,3])C(x,0,z,.046,2.7,dark);
    for(let j=0;j<7;j++)light(x,2.8-.34*Math.sin(j*pi/6),-3+j,.114);
   }
   path=[[-9,6.95],[-8,4.21],[2.4,3.41],[6,3.44],[7.58,.03],[4,-1.65],[-3,-1.97],[-6,-2.72]];stopIndex=3;
 }else{
   canal(0,7.74,28,4.44);canal(-11.97,-2.19,4.05,15.5);
   boat(-11.83,-.41);boat(10.47,7.8);boat(-7,7.55);
   B(5.4,.1,7.42,3.1,.26,4.6,0xaa6339);
   for(let i=0;i<4;i++)for(const a of [4.1,6.7])C(a,0,6.26+i,.1,.79,dark);
   gate(5,-3.86,0,true);
   for(let j=0;j<4;j++){
    const x=-5+j*4.6;house(x,-7.71,4.22,3.38,2.42,0,white);dome(x,2.7,-7.71,1.37)
   }
   for(let x of [-7.1,-2.8]) tower(x,0,-6,6.46,.42,'cone');
   for(let x of [.02,10.95]){B(x,0,-3.89,4.8,1.85,1.9,white);B(x,1.85,-3.89,5,.24,2.15,slate)}
   house(-6.38,-.6,5.18,3.61,2.41,0,white);arch(-6.38,0,1.24,1.65,2.12,blue,dark);
   for(const x of [-8,-4.76])for(let j=0;j<3;j++)part('box',x,.52+j*.64,1.24,.44,.44,.1,blue,0,0,pi/4);
   for(let x of [-1,9,12])for(let z of [-1.45,.8,3])tree(x,z,1.16,0,z===.8?'pine':'tree');
   fountain(1.82,.57,1.31);
   path=[[5.4,8.21],[5.4,4.64],[-2.15,4.51],[-6.23,2.47],[-2.68,2.53],[4.71,1.67],[5,-3.31]];stopIndex=3;
 }
 function terrain(x,z){
   if(id===5&&x>3.3&&x<7.6&&z<=5.26)return Math.min(3,.125+Math.max(0,(5.2-z)/.32)*.125);
   if(id===0){
     if(z<-1.4)return .19;
     if(Math.abs(z-5)<1.2)return .065+.19*T.MathUtils.smoothstep(2.95-Math.abs(x+7),0,.55);
   }
   if(id===2&&z>2.84&&z<8.33)return .27;
   if(id===7&&z>5.11)return .36;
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
 for(let j of checkpoints??[0,stopIndex,path.length-1]){
   const [x,z]=path[j],y=terrain(x,z);
   C(x,y+.11,z,.45,.06,gold);C(x,y+.17,z,.33,.05,0x16716d);
   points.push(new T.Vector3(x,y+.66,z));
 }
 if(checkpoints){
   // Two lanterns mark each active task area, clear of the walking line.
   for(const [x,z] of [[-9.5,3.9],[-4.5,3.9],[-.88,3.6],[2.1,3.6],[7.1,.39],[10.9,.39],[1.55,-1.55],[4.45,-1.55]]){
     C(x,0,z,.14,.26,slate); C(x,.24,z,.055,.9,dark);
     C(x,1.14,z,.17,.42,gold);light(x,1.35,z,.2,0xffda89);
     part('cone',x,1.68,z,.25,.27,.25,teal);
   }
   finish();
   return {points,labels,route:{path,checkpoints,terrain}};
 }
 // Miniature Rafi marks the start.
 const {x,z}=points[0],y=terrain(x,z);
 B(x-.72,y+.29,z,.49,.71,.39,teal);
 for(let s of [-1,1])B(x-.72+s*.145,y,z,.19,.38,.25,dark);
 C(x-.72,y+.86,z,.32,.14,0xeb5f2b);
 C(x-.72,y+1,z,.29,.42,0xae6336);
 C(x-.72,y+1.33,z,.52,.1,0x8c4e24);C(x-.72,y+1.43,z,.32,.26,0xf5b255);
 B(x-.72,y+.41,z+.24,.4,.44,.21,0x8c472d);
 finish();return {points,labels};
}
