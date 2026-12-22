import { buildDamascus, damascusRoute } from './damascus.js';
import { buildAyyubid, buildMamluk, nileRoutes, citadelHeight } from './nile.js';
import * as T from 'three';
import { waterHorizon } from './water.js';
import { buildCairo, buildIsfahan, easternRoutes } from './eastern.js';

// The river, monuments and public squares are compressed for exploration.
// Paths share the same spline and elevation samples as Rafi's walking rig.
export function buildCapital(scene,id,kit){
  const {part,geom,B,C,tree,stall,fountain,light,random,pick,miniature}=kit;
  const baghdad=id===1, cairo=id===3, isfahan=id===4;
  const special=id===0?damascusRoute:easternRoutes[id]??nileRoutes[id];
  const westNile=cairo||id===5;
  const vertical=baghdad||westNile;
  const bx=westNile||isfahan||id===0?-16:baghdad?9.5:12, bz=westNile?9:baghdad?-1:9.2;
  if(!miniature)waterHorizon(scene,id);
  const pi=Math.PI, signs=[-1,1], cream=0xffebc9, plaster=0xfff3da, clay=0xc87843,
    brick=0xa74629, teal=0x086660, amber=0xffc155, wood=0x73402d,
    ink=0x253444, green=0x47813f, limestone=0xe8bd86;
  const path=special?.path ?? (baghdad ?
    [[-19,14.65],[-14.7,14.6],[-8,13],[-8,11],[-8,5],[-8,1.3],
      [-4.8,.5],[-2,-1],[.3,-1],[4.45,-1],[9.5,-1],[14,-1],[15,2.3],[17,5],
      [20,4.7],[21.5,1],[20,-2],[17.8,-3.7]] :
    [[12,14.5],[12,11],[12,8.1],[12,5.6],[10,2.55],[5,2],[1.25,.6],[.8,-3.8],[.4,-6],
      [-3.1,-5.6],[-4,-1.1],[-6.7,2],[-12,2.6],[-12,.2],[-12,-3.3],[-12,-6.4]]);
  const checkpoints=special?.checkpoints ?? (baghdad?[0,2,5,8,13,17]:[0,2,4,8,12,15]);
  const labels=special?.labels ?? (baghdad?['Mula','Kota Bulat','Istana','Pasar Buku','Baitul Hikmah','Madrasah']:
    ['Mula','Jambatan','Masjid Agung','Pustaka','Taman','Al-Zahra']);
  const clues=special?.clues ?? (baghdad?[
    [-8,8,-4,'Kubah Hijau','Al-Mansur mengasaskan Baghdad pada 762. Di tengah Kota Bulat berdiri istana berkubah hijau dan masjid.',-.54],
    [1.6,3,1.6,'Pasar Buku','Al-Khwarizmi menulis tentang algebra. Untuk mencari bilangan buku di dalam peti, tolak bilangan di luar daripada jumlahnya.'],
    [17.6,6,10,'Baitul Hikmah','Baghdad ialah pusat ilmu. Hunayn ibn Ishaq menterjemah teks perubatan Yunani. Rupa perpustakaan ini ialah tafsiran.',2.7],
    [17.6,5,-10,'Madrasah','Madrasah al-Mustansiriyyah di tebing Tigris dibuka pada 1234. Tentera Mongol menawan Baghdad pada 1258.',.43],
  ]:[
    [12,2,10,'Guadalquivir','Jambatan ini berasal dari zaman Rom dan dibaiki berkali-kali. Abd al-Rahman I memulakan pemerintahan bebas pada 756.',-.84],
    [12,5,-6,'Masjid Agung','Perhatikan dua tingkat gerbang. Bata merah berselang dengan batu cerah. Masjid ini diperluas beberapa kali.',.36],
    [0,4,-11,'Perpustakaan','Al-Hakam II mengumpulkan buku. Al-Zahrawi menulis tentang pembedahan manakala al-Majriti mengkaji astronomi.',-.37],
    [-12,6,-11,'Madinat al-Zahra','Abd al-Rahman III membangunkan kota istana ini di luar Córdoba. Jarak dipendekkan untuk permainan.',-.47]
  ]);
  const terrain=(x,z)=>{
    if(id===5 && x>=3)return citadelHeight(x,z);
    if(vertical)return Math.abs(z-bz)<1.8?.25*T.MathUtils.smoothstep(4.1-Math.abs(x-bx),0,1.2):0;
    if(Math.abs(x-bx)<1.8 && z>5.25)return .32*T.MathUtils.smoothstep(4.3-Math.abs(z-9.2),0,1.1);
    if(id===2 && x<-7 && x>-17 && z<.6)return Math.min(1.7,Math.max(0,(.6-z)*.28));
    return 0;
  };
  geom.onion=new T.SphereGeometry(1,miniature?14:36,miniature?8:16,0,2*pi,0,pi*.52);
  geom.rib=new T.TorusGeometry(1,.014,4,24,pi);
  geom.hip=new T.CylinderGeometry(.25,Math.SQRT2,1,4,1,false,pi/4);
  geom.trim=new T.CylinderGeometry(1,1,1,32);
  const stone=baghdad?0xe9ac6c:0xefcca3;
  // Textured courtyards and river ripples without external texture downloads.
  function surface(w,d,x,y,z,water){
    const canvas=document.createElement('canvas');
    canvas.width=miniature?256:1024;canvas.height=canvas.width;
    const ctx=canvas.getContext('2d');ctx.scale(canvas.width/w,canvas.height/d);
    ctx.fillStyle=water?'#167d8c':baghdad?'#bb885a':'#b39378';ctx.fillRect(0,0,w,d);
    if(water){
      const g=ctx.createLinearGradient(0,0,vertical?w:0,vertical?0:d);
      g.addColorStop(0,id===6?'#3785a5':'#62cab5');g.addColorStop(.43,id===6?'#184471':'#248999');g.addColorStop(1,id===6?'#347f98':'#51bfb7');
      ctx.fillStyle=g;ctx.fillRect(0,0,w,d);
      for(let i=0;i<1700;i++){
        ctx.fillStyle=pick(['#dcfffe70','#0459694a','#efffff33']);
        ctx.fillRect(random()*w,random()*d,.16+random()*.62,.025+random()*.041);
      }
    }else{
      for(let j=0;j<80;j++)for(let i=-1;i<=80;i++){
        ctx.fillStyle=vertical?pick(['#ecc08a','#e2b57f','#f2ca96']):pick(['#e6c9a6','#efdebc','#e5cfb0']);
        ctx.fillRect((i+j%2*.5)*.64,j*.4,.62,.38);
      }
    }
    const map=new T.CanvasTexture(canvas);
    map.colorSpace=T.SRGBColorSpace;map.anisotropy=4;
    const mesh=new T.Mesh(new T.PlaneGeometry(w,d),water?new T.MeshBasicMaterial({map}):new T.MeshStandardMaterial({map}));
    mesh.rotation.x=-pi/2;mesh.position.set(x,y,z);mesh.receiveShadow=true;scene.add(mesh);
  }
  B(0,-1.75,0,48,.78,32,0x103e49);
  B(0,-1.49,0,48.08,.11,32.08,amber);
  function bank(x,z,w,d){
    B(x,-1,z,w,.98,d,stone);
    B(x,-.23,z,w+.05,.12,d+.05,cream);
    surface(w,d,x,0,z,false);
  }
  if(vertical){
    bank((bx-27)/2,0,bx+21,32);bank((bx+27)/2,0,21-bx,32);
    surface(6,32,bx,-.7,0,true);
  }else{
    bank(0,-5,48,22);bank(0,14.2,48,3.6);
    surface(48,6.4,0,-.7,9.2,true);
  }
  // A curved lateen sail with a continuous silhouette, even at close zoom.
  const sail=new T.PlaneGeometry(1,1,6,8);
  const vertices=sail.attributes.position;
  for(let i=0;i<vertices.count;i++){
    const u=vertices.getX(i)+.5, v=vertices.getY(i)+.5;
    vertices.setXYZ(i,.22*Math.sin(pi*u)*(1-v),v*1.91,u*(1-v)*1.19);
  }
  sail.computeVertexNormals();
  sail.userData.material=new T.MeshStandardMaterial({side:T.DoubleSide,roughness:1});
  geom.sail=sail;
  function vessel(x,z,a){
    part('ball',x,-.708,z,.95,.034,1.88,0x20717a,a);
    part('crown',x,-.61,z,.7,.46,1.78,wood,a);
    B(x,-.42,z,1,.13,2.7,0xbd7a42,a);
    C(x,-.38,z,.05,2.66,wood);
    part('sail',x,.02,z,1,1,1,cream,a);
    part('sail',x,.1,z,1,.68,.68,baghdad||cairo?0xe7a151:0xb94e36,a+pi);
    for(const s of signs)B(x+s*.47*Math.cos(a),-.32,z-s*.47*Math.sin(a),.09,.18,2.55,wood,a);
    B(x+.16,2.08,z,.43,.21,.07,brick);
  }
  geom.crown=new T.DodecahedronGeometry(1,0);
  if(!miniature){
    for(const [x,z,a] of [[-28,-8,.4],[27,12,-.3],[30,-13,1],[-16,21,1.7],[12,-21,.4],[4,24,1.3],[-23,-22,.8],[-9,-28,1.6],[20,31,.5],[-12,38,-.52],[7,-38,-.77]])vessel(x,z,a);
  }
  if(westNile)for(const z of [-12,-5,1,5,14])vessel(-16+Math.cos(z),z,.15);
  else if(baghdad)for(const z of [-12.5,-7,5,11.6])vessel(z>7||z<-10?10.7:8.48,z,.22);
  else for(const x of [-20,-7,1,20])vessel(x,x===1?10.73:8.45,pi*.47);
  // A low arcade under each bridge keeps the walkable deck unobstructed.
  function bridge(){
    const cross=(u,v,y,w,h,d,c)=>vertical?B(bx+u,y,bz+v,w,h,d,c):B(bx+v,y,bz+u,d,h,w,c);
    for(let j=0;j<32;j++){
      const u=-3.875+j*.25,top=terrain(vertical?bx+u:bx,vertical?bz:bz+u);
      cross(u,0,top-.18,.255,.18,2.68,stone);
      for(const s of signs)cross(u,s*1.29,top,.252,.28,.17,cream);
      if(j%8===3)cross(u,0,-.96,.48,top+.96,2.92,limestone);
      if(j%8===0)for(const s of signs)cross(u,s*1.29,top,.32,.54,.32,stone);
    }
  }
  bridge();
  function finial(x,y,z,r){
    C(x,y,z,.04*r,.69*r,amber);
    for(let i=0;i<3;i++)part('ball',x,y+(.08+i*.24)*r,z,(.16-i*.035)*r,.14*r,(.16-i*.035)*r,amber);
  }
  function cupola(x,y,z,r,color){
    part('trim',x,y+r*.13,z,r,.28*r,r,cream);
    part('trim',x,y+r*.27,z,r*1.025,.064*r,r,amber);
    part('onion',x,y+r*.32,z,r,.94*r,r,color);
    if(!miniature)for(let i=0;i<10;i++)part('rib',x,y+r*.32,z,r,.94*r,r,0x67b6a7,i*pi/10);
    finial(x,y+1.24*r,z,r*.61);
  }
  // Freestanding arches have open centres and individual voussoirs.
  function arcade(x,y,z,count,span,h,a=0,striped=false,levels=1){
    const dx=Math.cos(a),dz=-Math.sin(a),r=span*.5;
    for(let j=0;j<=count;j++){
      const u=(j-count/2)*span;
      C(x+dx*u,y,z+dz*u,.12*span,h*levels,cream);
      for(const step of [0,h-r-.14,h*levels-.2])B(x+dx*u,y+step,z+dz*u,.32*span,.17,.32*span,limestone,a);
      if(j===count)continue;
      for(let level=1;level<=levels;level++)for(let k=0;k<13;k++){
        const t=(k+.5)*pi/13,dist=u+r+r*Math.cos(t);
        part('box',x+dx*dist,y+h*level-r+r*Math.sin(t),z+dz*dist,
          .205*span,.144*span,.3*span,striped&&k%2===0?brick:cream,a,0,t);
      }
    }
    B(x,y+h*levels+.12,z,count*span+.44,.22,.58,striped?limestone:clay,a);
  }
  function facade(x,z,w,d,h,y=0,c=stone){
    B(x,y,z,w,h,d,c);
    if(!miniature && (h>=3 || baghdad)){
      for(let j=.33;j<h-.33;j+=.245)B(x,y+j,z,w+.012,.018,d+.012,baghdad?0xc68c55:0xeed0aa);
    }
    for(const [t,color] of [[.12,limestone],[h-.34,cream],[h-.16,vertical?clay:brick]])
      B(x,y+t,z,w+.19,.14,d+.19,color);
    for(const s of signs){
      for(let j=0;j<Math.floor(w);j++){
        const u=x+j-(Math.floor(w)-1)/2;
        for(let v=.51;v<h-.99;v+=1.36){
          B(u,y+v,z+s*d/2,.39,.63,.053,ink);
          part('dome',u,y+v+.63,z+s*d/2,.195,.215,.038,ink);
          B(u,y+v-.05,z+s*d/2,.58,.1,.12,cream);
        }
      }
      for(let j=0;j<Math.floor(d);j++)B(x+s*w/2,y+.6,z+j-(Math.floor(d)-1)/2,.062,.77,.42,ink);
    }
  }
  function portal(x,z,w,h,y=0){
    B(x,y,z,w,h,.66,baghdad?clay:limestone);
    B(x,y+.1,z+.36,w-.42,h-.43,.11,cream);
    B(x,y+.18,z+.44,w-.65,h-.65,.13,teal);
    B(x,y+.27,z+.54,w-1,h-.91,.12,stone);
    const r=w*.28;
    B(x,y,z+.62,r*2,h*.48,.12,ink);
    part('dome',x,y+h*.48,z+.62,r,h*.28,.07,ink);
    for(let i=-2;i<=2;i++)part('box',x+i*.32,y+h-.51,z+.58,.17,.17,.08,amber,0,0,pi/4);
  }
  function house(x,z,w,d,h,y=0){
    facade(x,z,w,d,h,y,baghdad?pick([stone,clay,limestone]):pick([cream,plaster,0xffd39f]));
    const v=z+d/2+.072;
    B(x,y,v,.86,1.18,.12,limestone);
    B(x,y,v+.09,.65,1.06,.08,wood);
    B(x,y+.52,v+.14,.64,.04,.018,amber);
    if(baghdad){
      B(x,y+h,z,w*.91,.08,d*.91,0xc1844c);
      if(random()>.4)cupola(x,y+h,z,.59,0xc58749);
    }else{
      part('hip',x,y+h+.36,z,w*.55,.75,d*.55,pick([brick,0xd26839,0x9e4531]));
      B(x+w*.28,y+h+.14,z,.3,.72,.34,plaster);
    }
  }
  function garden(x,z,w,d,y=0){
    B(x,y,z,w,.12,d,cream);B(x,y+.12,z,w-.26,.08,d-.26,green);
    for(const s of signs){
      B(x,y+.18,z+s*(d*.5-.26),w-.42,.22,.32,0x396a37);
      for(let i=0;i<w*3-2;i++)part('leaf',x-w/2+.4+i*.333,y+.45,z+s*(d*.5-.26),.15,.13,.15,pick([0xd82a35,0xffdf78,0xffad65]));
    }
    for(let i=0;i<Math.floor(w/1.8);i++)tree(x-(Math.floor(w/1.8)-1)*.91+i*1.82,z,1.18,y+.19,baghdad?'palm':'tree');
  }
  function books(x,z,side=1){
    B(x,.06,z,2.46,1.66,.6,wood);
    for(let k=0;k<2;k++){
      B(x,.14+k*.76,z+.33*side,2.53,.09,.32,limestone);
      for(let j=-5;j<=5;j++)B(x+j*.202,.19+k*.76,z+.31*side,.17,.43+random()*.22,.27,pick([teal,amber,brick,ink,cream]));
    }
  }

  const tools={...kit,arcade,facade,cupola,portal,books,garden};
  if(id===0)buildDamascus(tools);
  else if(id===5)buildAyyubid(tools);
  else if(id===6)buildMamluk(tools);
  else if(cairo)buildCairo(tools);
  else if(isfahan)buildIsfahan(tools);
  else if(baghdad){
    // Four openings line up with the radial roads, including the bridge.
    for(let j=0;j<96;j++){
      const a=j*pi/48,s=Math.sin(a),c=Math.cos(a);
      const p=(r,h,w,t,d,color)=>B(-8+s*r,h,-1+c*r,w,t,d,color,a);
      if(j%24<2||j%24>22)continue;
      p(12.36,0,.84,2.13,.53,stone);
      p(12.36,1.91,.84,.14,.67,clay);
      p(12.36,2.11,.42,.45,.56,cream);
      if(j%4===2){
        C(-8+s*12.42,0,-1+c*12.42,.51,2.73,clay);
        C(-8+s*12.42,2.57,-1+c*12.42,.57,.22,cream);
      }
      if(j%24>3&&j%24<21){
        const h=1.2+random()*1.5;
        p(9.94,0,.69,h,1.65,pick([stone,cream,limestone]));
        p(9.94,h,.71,.13,1.76,clay);
        p(10.79,.44,.24,.63,.07,ink);
        if(j%4===0)tree(-8+s*7.92,-1+c*7.92,1.15,0,'palm');
      }
    }
    for(let j=0;j<4;j++){
      const a=j*pi*.5,x=-8+Math.sin(a)*12.36,z=-1+Math.cos(a)*12.36;
      for(const s of signs){
        const u=x+s*Math.cos(a)*1.49,v=z-s*Math.sin(a)*1.49;
        C(u,0,v,.67,3.7,stone);C(u,3.46,v,.74,.24,clay);
        cupola(u,3.67,v,.68,teal);
      }
      B(x,2.85,z,3.18,.8,1.02,stone,a);
      B(x,3.55,z,3.24,.23,1.08,cream,a);
      arcade(x,0,z,1,2.48,3.21,a);
    }
    // Golden Gate palace and the congregational mosque behind it.
    facade(-8,-4.64,7.7,4.6,3.64);
    facade(-8,-4.7,5.58,4,1.26,3.64,cream);
    cupola(-8,4.91,-4.73,2.38,0x09836d);
    portal(-8,-2.18,3.38,4.16);
    for(const s of signs){
      cupola(-8+3*s,3.65,-3.17,.73,teal);
      arcade(-8+s*2.89,0,-1.99,2,1.06,2.56);
      garden(-8+3.92*s,3.83,3.12,2.72);
      tree(-8+1.69*s,7.7,1.36,0,'palm');
    }
    facade(-8,-8.8,8,2.45,2.64,0,cream);
    for(let i=-2;i<=2;i++)cupola(-8+i*1.55,2.62,-8.8,.73,0xc18448);
    for(const x of [-22.2,-18.9,-15.65])for(const z of [-13.9,12.4])house(x,z,2.82,2.46,1.4+random());
    for(let i=0;i<6;i++)tree(-22.26,-9.6+i*3.46,1.45,0,'palm');
    for(const x of [-.9,1.52,4.03])for(const z of [-14,13.33])house(x,z,2.24,3.26,1.75+random());
    stall(.44,-3.6,teal);stall(1.46,2.67,brick);books(.52,1.01,-1);
    for(const x of [-14.24,-1.77])fountain(x,1.42,.84);
    // The House of Wisdom is an interpretation, not a surviving building.
    facade(18,11.83,9.35,5.77,3.73);
    portal(18,14.78,3.16,4.21);
    for(const s of signs){
      arcade(18+3.07*s,0,14.97,3,1.03,2.46);
      B(18+s*3.08,3.04,14.74,3.05,.32,.13,teal);
      for(let j=-4;j<=4;j++)part('box',18+s*3.08+j*.31,3.2,14.83,.155,.155,.045,amber,0,0,pi/4);
    }
    cupola(18,3.75,11.6,2.15,0x197a8e);
    arcade(18,0,8.55,6,1.52,2.9,pi);
    for(const s of signs){
      cupola(18+3.63*s,3.71,9.93,.97,0x397f8e);
      books(18+s*2.56,7.9,-1);
      tree(18+s*4.3,6.7,1.22,0,'palm');
    }
    // Al-Mustansiriyya: rectangular brick courtyard and tall central iwan.
    facade(18,-13.18,9.45,3.71,4.26,0,clay);
    portal(18,-11.21,3.82,5.57);
    for(const s of signs){
      facade(18+s*3.88,-8.56,1.65,5.9,3.68);
      arcade(18+s*2.63,0,-5.86,2,1.22,1.71,0,false,2);
      B(18+s*2.63,3.6,-5.99,2.67,.19,.76,clay);
      for(let i=0;i<4;i++)tree(18+s*4.92,-14.5+2.54*i,1.04,0,'palm');
    }
    fountain(18,-8.26,1);
    garden(17.7,1,4.08,2.43);tree(14.16,-3,1.23,0,'palm');
    for(const x of [5.8,13.06])for(const z of [-14,-9,-4,3.4,9,14])C(x,0,z,.12,.87,wood);
  }else{
    // A cutaway of the hypostyle hall reveals Córdoba's stacked arcades.
    facade(12,-12.43,14.69,4.46,3.69,0,cream);
    for(let j=-3;j<=3;j++){
      for(const s of signs){
        part('box',12+j*2.09+s*.53,4.01,-12.37,1.23,.14,4.95,brick,0,0,-s*.52);
        if(!miniature)for(let n=0;n<5;n++)B(12+j*2.09+s*(.12+n*.2),4.33-n*.114,-12.37,.061,.058,4.96,0xc35c36);
      }
      B(12+j*2.09,4.28,-12.37,.15,.14,5,0xc46941);
    }
    for(const z of [-9.3,-7.13,-4.96])arcade(12,0,z,8,1.74,1.94,0,true,2);
    for(const s of signs){
      const x=12+s*7.24;
      B(x,0,-5,.62,1.69,11.75,limestone);
      for(let j=0;j<11;j++)B(x,1.68,-10.19+j*1.04,.67,.43,.47,cream);
      garden(12+s*3.86,-2.14,4.47,2.69);
      arcade(12+s*4.29,0,.1,3,1.68,1.98,0,true);
    }
    fountain(12,-2.35,1.02);
    const tx=5.15,tz=-2.48;
    facade(tx,tz,2.42,2.48,6.68,0,cream);
    for(const y of [2.46,4.1,6.48])B(tx,y,tz,2.53,.18,2.58,brick);
    facade(tx,tz,1.52,1.56,1.61,6.68,limestone);
    part('hip',tx,8.59,tz,.93,.75,.93,brick);finial(tx,8.95,tz,.78);
    // Terraced palace city to the west, with a reflecting pool and gardens.
    for(let i=0;i<3;i++){
      B(-12,.55*i,-10.72,15.37-i*.35,.56,9.79-i*.34,limestone);
      B(-12,.55*i+.49,-10.72,15.42-i*.35,.09,9.82-i*.34,cream);
    }
    facade(-12,-13.15,13.5,3.54,3.02,1.68,plaster);
    arcade(-12,1.68,-11.12,7,1.78,2.71,0,true);
    for(let i=-1;i<=1;i++)part('hip',-12+i*4.47,5.12,-13.1,2.37,.99,2.23,brick);
    B(-12,1.69,-8.67,6.38,.13,2.83,cream);B(-12,1.82,-8.67,6.01,.04,2.5,0x42bbbc);
    for(let i=0;i<17;i++){
      const z=.45-i*.36;
      B(-12,0,z,2.73,terrain(-12,z)+.01,.37,cream);
    }
    for(const s of signs){
      garden(-12+s*5,-8.68,2.94,2.72,1.69);
      garden(-12+s*4.28,-2.89,4.65,4.59);
      B(-12+s*1.82,0,-2.8,.46,.22,6.34,limestone);
      B(-12+s*1.82,.22,-2.8,.24,.03,6.21,0x43c7c3);
      for(let j=0;j<3;j++)tree(-12+s*2.64,-.78-1.92*j,1.27,0,'pine');
    }
    facade(0,-12.18,6.25,5.48,3.21,0,plaster);
    part('hip',0,3.84,-12.18,3.35,1.32,2.96,brick);
    portal(0,-9.32,2.74,3.17);books(-2.22,-8.43);books(2.23,-8.43);
    for(const s of signs)for(let j=0;j<6;j++)house(s*21.77,-13.73+j*3.24,3.14,2.68,1.51+random()*1.33);
    for(let j=0;j<8;j++)house(-21.72+j*3.89,14.25,3.27,2.56,1.61+random()*.76);
    for(let j=0;j<3;j++)house(15.42+3.22*j,14.26,2.8,2.5,1.8+random());
    for(let j=0;j<3;j++)stall(-20+j*2.54,4.48,[teal,brick,amber][j]);
    // Waterwheel on the Guadalquivir, with carved spokes and buckets.
    for(const z of [6.64,7.38]){
      part('ring',-14,1.22,z,1.78,1.78,1.78,wood);
      for(let i=0;i<8;i++)part('box',-14,1.22,z,.081,3.56,.092,wood,0,0,i*pi/8);
    }
    for(let i=0;i<16;i++){
      const a=i*pi/8;
      part('box',-14+1.77*Math.cos(a),1.22+1.77*Math.sin(a),7,.3,.16,1,0xa56840,0,0,a);
    }
    B(-14,0,6.13,.56,1.66,.49,stone);B(-14,1.12,6.92,.23,.22,1.76,wood);
    garden(-2.73,3.7,6.13,2.39);garden(17,3.71,5.48,2.38);
    tree(2.84,-4.84,1.21);tree(-2.57,-1.47,1.1);
    fountain(-8.47,3.92,1);stall(4.12,4.51,brick);
  }
  const points=checkpoints.map(i=>{
    const [x,z]=path[i],y=terrain(x,z);
    C(x,y+.02,z,.82,.11,amber);C(x,y+.13,z,.71,.075,teal);
    return new T.Vector3(x,y+.51,z);
  });
  for(let i=1;i<checkpoints.length;i++){
    const curve=new T.CatmullRomCurve3(path.slice(checkpoints[i-1],checkpoints[i]+1).map(([x,z])=>new T.Vector3(x,0,z)));
    for(const p of curve.getSpacedPoints(Math.ceil(curve.getLength()/.54))){
      if(points.some(q=>Math.hypot(q.x-p.x,q.z-p.z)<.84))continue;
      const y=terrain(p.x,p.z);
      C(p.x,y+.016,p.z,.16,.05,0xa15a17);light(p.x,y+.09,p.z,.111,0xffdf44);
    }
  }
  return {points,labels,route:{path,checkpoints,terrain,clues,
    startLabel:special?.startLabel??'Pintu',overhead:special?.overhead,
    angles:special?.angles??(baghdad?[-.3,.08,.42,.43,-.21]:[.34,-.28,.29,-.31,.14])}};
}
