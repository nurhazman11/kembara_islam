import * as T from 'three';

const pi=Math.PI, sides=[-1,1];
const ivory=0xffefd4, stone=0xe1cdb1, coral=0xe69878, lead=0x516780,
  slate=0x334656, brass=0xf2ae39, wood=0x78432d, glass=0x243845, jade=0x167668;

// A compressed, multi-period view of the old city. Each CP sits in a public
// square in front of the monument, leaving its silhouette clear.
const path=[[-6,14],[-6,11],[-9,10],[-15,10],
  [-15,7],[-14,4],[-11,2],[-6,2],[-4,-1],[-3,-6],[0,-8],
  [3,-6],[4,0],[6,3],[11,3.5],[15,4],[18,6],[18,10],[15,12],[12,14]];
const checkpoints=[0,3,6,10,14,19];

export function buildIstanbul(scene,{geom,part,B,C,light,random,pick,miniature}){
  const points=checkpoints.map(i=>new T.Vector3(path[i][0],.54,path[i][1]));
  const labels=['Mula','Bazar','Hagia Sophia','Topkapı','Masjid Biru','Pelabuhan'];
  const clues=[
    [-19,2,6,'Pedagang','Osman I mengasaskan dinasti di Anatolia sekitar 1299. Istanbul menjadi ibu kota kemudian.'],
    [-11,9,-5,'Hagia Sophia','Selepas penaklukan pada 1453, Mehmed II menjadikan gereja Hagia Sophia sebuah masjid. Menaranya ditambah secara berperingkat.',-.52],
    [11,9,-6,'Masjid Biru','Kira menaranya. Empat mengelilingi ruang solat dan dua lagi di hujung halaman. Jubin İznik menghiasi bahagian dalam.',.49],
    [18,3,18,'Kapal','Kekalahan dalam Perang Dunia Pertama pada 1918 mendahului pemansuhan kesultanan pada 1922.']
  ];
  // Masonry detail stays at the same scale across walls of different sizes.
  const blocks=document.createElement('canvas');
  blocks.width=blocks.height=256;
  const ctx=blocks.getContext('2d');
  ctx.fillStyle='#bab5af';ctx.fillRect(0,0,256,256);
  for(let j=0;j<12;j++)for(let i=-1;i<6;i++){
    const tone=229+Math.floor(random()*26);
    ctx.fillStyle='rgb('+[tone,tone,tone].join(',')+')';
    ctx.fillRect((i+j%2*.5)*256/6,j*256/12,41.7,20.45);
  }
  const masonry=new T.CanvasTexture(blocks);
  masonry.wrapS=masonry.wrapT=T.RepeatWrapping;
  masonry.anisotropy=4;
  const wallMaterial=new T.MeshStandardMaterial({map:masonry});
  wallMaterial.onBeforeCompile=shader=>{
    shader.vertexShader=shader.vertexShader.replace('#include <uv_vertex>',`
      #include <uv_vertex>
      vec3 p = (instanceMatrix * vec4(position,1.)).xyz;
      vMapUv = vec2(abs(normal.x)>.5?p.z:p.x,abs(normal.y)>.5?p.z:p.y)/3.6;
    `);
  };
  geom.stonework=new T.BoxGeometry();
  geom.stonework.userData.material=wallMaterial;
  const masonryBox=(x,y,z,w,h,d,c)=>part('stonework',x,y+h/2,z,w,h,d,c);
  geom.seam=new T.TorusGeometry(1,.009,4,24,pi);
  geom.cap=new T.SphereGeometry(1,miniature?16:40,miniature?7:14,0,pi*2,0,pi/2);
  geom.spire=new T.ConeGeometry(1,1,20);
  geom.balcony=new T.CylinderGeometry(1,.55,1,16);
  geom.hip=new T.CylinderGeometry(.15,Math.SQRT2,1,4,1,false,pi/4);
  geom.crown=new T.DodecahedronGeometry(1,miniature?0:1);
  geom.crescent=new T.TorusGeometry(1,.22,6,18,pi*1.56);
  const arch=new T.Shape();
  arch.moveTo(-.5,0);arch.lineTo(-.4,0);
  arch.bezierCurveTo(-.4,.29,-.18,.44,0,.52);
  arch.bezierCurveTo(.18,.44,.4,.29,.4,0);
  arch.lineTo(.5,0);arch.lineTo(.5,.62);arch.lineTo(-.5,.62);arch.closePath();
  geom.arcade=new T.ExtrudeGeometry(arch,{depth:.17,bevelEnabled:false,curveSegments:8});
  geom.arcade.translate(0,0,-.085);
  geom.sail=new T.BufferGeometry();
  geom.sail.setAttribute('position',new T.Float32BufferAttribute([-.5,-.5,0,.5,-.5,0,-.5,.5,0,-.5,.5,0,.5,-.5,0,-.5,-.5,0],3));
  geom.sail.computeVertexNormals();

  // Canvas textures are generated locally, including paving and contact shade.
  function plane(w,d,y,pixels,material){
    const canvas=document.createElement('canvas');
    canvas.width=pixels;canvas.height=Math.round(pixels*d/w);
    const ctx=canvas.getContext('2d');
    ctx.scale(canvas.width/w,canvas.height/d);ctx.translate(w/2,d/2);
    const map=new T.CanvasTexture(canvas);
    map.colorSpace=T.SRGBColorSpace;map.anisotropy=4;
    material.map=map;
    const mesh=new T.Mesh(new T.PlaneGeometry(w,d),material);
    mesh.rotation.x=-pi/2;mesh.position.y=y;mesh.receiveShadow=true;scene.add(mesh);
    return ctx;
  }
  const sea=miniature ? plane(62,48,-.8,512,new T.MeshBasicMaterial())
                      : plane(152,152,-.8,2048,new T.MeshBasicMaterial());
  if(miniature){
    B(0,-2.2,0,62,1.38,48,slate);
    B(0,-1.4,0,62.05,.22,48.05,brass);
  }
  const wash=sea.createRadialGradient(0,2,13,0,0,56);
  wash.addColorStop(0,'#39b4ad');wash.addColorStop(.35,'#168b99');wash.addColorStop(1,'#0a414f');
  sea.fillStyle=wash;sea.fillRect(-76,-76,152,152);
  // Isolate wave sampling so the low-resolution sea keeps the same city seed.
  for(let i=0;i<38000;i++){
    const x=random()*100-50,z=random()*90-45;
    sea.fillStyle=pick(['#062f5120','#08355818','#bdffff24','#a7f3e433','#ffffff44']);
    const len=.13+random()**3*1.4;
    const width=.033+random()*.058;
    if(miniature && i>3800)continue;
    sea.beginPath();sea.moveTo(x,z);
    sea.quadraticCurveTo(x+len*.43,z+.08,x+len,z-.025);
    sea.lineWidth=width;sea.strokeStyle=sea.fillStyle;sea.stroke();
  }
  B(0,-1.1,0,48,1.08,32,0x977966);
  const paving=plane(48,32,0,miniature?512:2048,new T.MeshStandardMaterial({roughness:1}));
  paving.fillStyle='#ae967c';paving.fillRect(-24,-16,48,32);
  for(let j=0;j<100;j++)for(let i=0;i<81;i++){
    paving.fillStyle=pick(['#dac5ab','#ead7bf','#e4ceb4','#dec9ad','#d9c1a8']);
    paving.fillRect(i*.6-24-j%2*.3,j*.32-16,.58,.304);
  }
  function shade(x,z,w,d){
    paving.save();paving.translate(x,z);paving.scale(w,d);
    const g=paving.createRadialGradient(0,0,0,0,0,1);
    g.addColorStop(0,'#301e12a8');g.addColorStop(1,'#47261700');
    paving.fillStyle=g;paving.fillRect(-1,-1,2,2);paving.restore();
  }
  function tree(x,z,h,pine=false){
    shade(x,z,1.35,1);
    C(x,0,z,.10,h*.67,wood);
    if(pine){
      part('crown',x,h*.6,z,.42,h*.54,.42,pick([0x165747,0x21644b,0x2c6243]));
      part('cone',x,h*.98,z,.32,h*.6,.32,0x316848);
    }else{
      for(let k=0;k<6;k++)part('crown',x+.45*Math.sin(k*1.3),h*.65+k*.095,z+.45*Math.cos(k*1.3),
        .68,.64,.72,pick([0x527f37,0x5d8836,0x86a341,0x436c40]),k);
    }
  }
  function garden(x,z,w,d){
    B(x,0,z,w,.12,d,ivory);B(x,.12,z,w-.24,.045,d-.24,0x729741);
    for(const s of sides){
      B(x,.16,z+s*(d/2-.25),w-.35,.24,.26,0x43713b);
      for(let i=0;i<w*4-2;i++)part('leaf',x-w/2+.3+i*.25,.4,z+s*(d/2-.25),.13,.1,.13,pick([0xd5463a,0xffab47,0xffebe3]));
    }
    for(let a=-w/2+.85;a<w/2-.3;a+=1.9)tree(x+a,z,1.7+random(),random()<.43);
  }
  function windowArch(x,y,z,w,h,angle=0,trim=ivory){
    const dx=Math.sin(angle),dz=Math.cos(angle);
    for(const [r,c,off] of [[w*.62,trim,0],[w*.5,glass,.022]]){
      B(x+dx*off,y,z+dz*off,r*2,h-w/2,.054,c,angle);
      part('dome',x+dx*off,y+h-w/2,z+dz*off,r,r*1.15,.029,c,angle);
    }
    B(x+dx*.05,y,z+dz*.05,.04,h,.03,brass,angle);
    B(x+dx*.05,y+h*.53,z+dz*.05,w,.04,.03,stone,angle);
  }
  function finial(x,y,z,r){
    C(x,y,z,r*.09,r*1.45,brass);
    for(let j=0;j<3;j++)part('ball',x,y+r*(.25+j*.46),z,r*(.28-.055*j),r*.2,r*(.28-.055*j),brass);
    part('crescent',x,y+r*1.71,z,r*.39,r*.39,r*.39,brass,0,0,pi*.72);
  }
  function dome(x,y,z,r,h,wall=stone,roof=lead){
    const drum=.32*r;
    C(x,y,z,r,drum,wall);
    C(x,y+drum-.056,z,r*1.026,.09,slate);
    part('cap',x,y+drum,z,r,h,r,roof);
    if(r>=1){
      const n=Math.round(r*9);
      for(let i=0;i<n;i++){
        const a=i*2*pi/n;
        windowArch(x+Math.sin(a)*r,y+.03,z+Math.cos(a)*r,.16,drum*.7,a,wall);
      }
      // Raised lead seams along the meridians.
      for(let j=0;j<12;j++)part('seam',x,y+drum,z,r,h,r,0x738299,j*pi/12);
    }
    finial(x,y+drum+h-.04,z,r*.16+.06);
  }
  function minaret(x,z,h,levels,wall=ivory){
    shade(x,z,1.3,1.3);
    C(x,0,z,.46,h*.21,wall);
    C(x,.1,z,.51,.23,stone);
    part('flare',x,h*.23,z,.46,h*.06,.46,wall);
    C(x,h*.24,z,.286,h*.57,wall);
    for(let i=0;i<levels;i++){
      const y=h*(.72-(levels-1-i)*.142);
      part('balcony',x,y-.14,z,.50,.36,.50,stone);
      C(x,y,z,.53,.09,slate);C(x,y+.09,z,.50,.22,ivory);C(x,y+.31,z,.51,.05,brass);
      for(let j=0;j<12;j++){
        const a=j*pi/6;
        B(x+.498*Math.sin(a),y+.13,z+.498*Math.cos(a),.11,.12,.02,0x75645a,a);
      }
    }
    C(x,h*.8,z,.34,.12,slate);
    part('spire',x,h*.895,z,.35,h*.19,.35,slate);
    finial(x,h*.98,z,.21);
  }
  function hall(x,z,w,d,h,wall){
    shade(x,z,w*.87,d*.89);
    masonryBox(x,0,z,w,h,d,wall);
    B(x,.15,z,w+.28,.24,d+.28,stone);
    B(x,h-.26,z,w+.24,.12,d+.24,ivory);
    B(x,h-.14,z,w+.38,.18,d+.38,slate);
    for(let f=0;f<4;f++){
      const angle=f*pi/2,dx=Math.sin(angle),dz=Math.cos(angle);
      const n=Math.floor(f%2?d:w),depth=(f%2?w:d)/2+.025;
      for(let j=0;j<n;j++){
        const u=j-(n-1)/2;
        for(let y=.58;y<h-1;y+=1.38)
          windowArch(x+dx*depth+dz*u,y,z+dz*depth-dx*u,.46,1.01,angle);
      }
    }
  }
  function sophia(x,z){
    hall(x,z,8,8,3.52,coral);
    masonryBox(x,3.5,z,5.9,2.56,5.56,coral);
    for(const s of sides){
      // Massive buttresses, brick bands and the two axial half-domes.
      dome(x+s*2.88,3.45,z,2.23,1.67,coral,0x6c757d);
      for(const t of sides){
        const u=x+s*3.68,v=z+t*1.65;
        C(u,0,v,1.18,3.02,coral);
        dome(u,2.99,v,1.22,.93,coral);
        masonryBox(x+s*2.59,3.4,z+t*2.62,.94,3.25,1.12,coral);
        B(x+s*2.59,6.55,z+t*2.62,1.12,.18,1.29,slate);
        minaret(x+s*5.14,z+t*4.25,10,1,s===1&&t===1?0xcc785e:stone);
      }
      for(let j=-3;j<=3;j++){
        const u=x+j*1.15,v=z+s*4.18;
        masonryBox(u,0,v,.44,3.16,.7,coral);
        B(u,2.98,v,.52,.24,.79,lead);
        if(Math.abs(j)<3)B(u,3.5,z+s*3.08,.49,1.3,1.32,coral);
      }
      for(let k=0;k<5;k++)B(x,3.7+k*.48,z+s*2.79,5,.068,.07,stone);
      for(let j=-3;j<=3;j++)windowArch(x+j*.55,4.88,z+2.86*s,.34,.99,s===1?0:pi);
    }
    dome(x,5.92,z,2.95,1.84,coral,0x667787);
    B(x,.03,z+4.68,3.15,1.98,1.32,stone);
    B(x,1.97,z+4.68,3.43,.18,1.55,slate);
    windowArch(x,.05,z+5.36,1.03,1.75);
  }
  function blueMosque(x,z){
    hall(x,z,8,8,3.34,stone);
    C(x,3.28,z,3,2,stone);
    for(let j=0;j<4;j++){
      const a=j*pi/2,dx=Math.sin(a),dz=Math.cos(a);
      dome(x+dx*2.47,3.28,z+dz*2.47,1.95,1.52,ivory);
      for(const s of sides)dome(x+dx*3.4+dz*s*1.47,3.25,z+dz*3.4+dx*s*1.47,.91,.69);
    }
    for(const s of sides){
      for(const t of sides){
        dome(x+s*2.9,3.29,z+t*2.9,1.16,1.1);
        minaret(x+s*4.28,z+t*4.24,11.45,3);
        C(x+s*1.99,3.35,z+t*1.99,.317,2.74,ivory);
        dome(x+s*1.99,6.04,z+t*1.99,.37,.49);
      }
      minaret(x+s*4.28,z+8.61,10.2,2);
    }
    dome(x,5.18,z,2.32,1.98,ivory,0x476380);
    B(x,.01,z+6.55,8.6,.14,4.86,ivory);
    for(let i=-4;i<=4;i++){
      for(let j=4;j<=8;j++){
        if(Math.abs(i)<4&&j!==8)continue;
        const u=x+i,v=z+j+.42;
        C(u,0,v,.108,1.63,ivory);
        C(u,.14,v,.16,.14,stone);C(u,.95,v,.147,.11,stone);
        if(j===8 && i<4)part('arcade',u+.5,.95,v,1,1,1,ivory);
        if(j<8)part('arcade',u,.95,v+.5,1,1,1,ivory,pi/2);
        B(u,1.51,v,1.03,.19,1.03,ivory);
        dome(u,1.68,v,.49,.39);
      }
    }
    B(x,0,z+4.09,1.49,2.34,.24,ivory);
    windowArch(x,.15,z+4.24,.87,1.84,0,0x6095a3);
    for(let i=-4;i<=4;i++){
      C(x+i,.14,z+4.65,.079,1.57,ivory);
      if(i===4)continue;
      part('arcade',x+i+.5,1.01,z+4.65,1,1,1,ivory);
      dome(x+i+.5,1.65,z+4.57,.47,.36);
    }
    B(x,1.58,z+4.58,8.1,.14,.81,stone);
    C(x,.13,z+6.2,.8,.44,stone);dome(x,.56,z+6.2,.87,.42);
  }
  function palace(){
    hall(0,-13.95,12,3,2.71,ivory);
    for(let i=-2;i<=2;i++)dome(i*2.36,2.64,-14,1.15,.94);
    masonryBox(0,0,-11,12,2.45,.72,stone);
    for(let i=-11;i<=11;i++)B(i*.516,2.45,-11,.37,.35,.73,ivory);
    for(const s of sides){
      const x=2.06*s;
      C(x,0,-10.7,.83,4.31,stone);C(x,4.26,-10.7,.97,.24,ivory);
      part('spire',x,5.56,-10.7,1.05,2.23,1.05,slate);
      finial(x,6.61,-10.7,.21);
      for(let j=0;j<8;j++)windowArch(x+.83*Math.sin(j*pi/4),3.04,-10.7+.83*Math.cos(j*pi/4),.24,.83,j*pi/4);
      for(let i=0;i<3;i++)tree(s*(3.4+i),-12,2.6,true);
    }
    B(0,0,-10.61,2.89,3.24,.78,ivory);
    windowArch(0,.02,-10.18,1.84,2.51);
    B(0,2.78,-10.18,1.97,.36,.07,jade);
    for(let j=-3;j<=3;j++)part('box',j*.24,2.96,-10.12,.13,.13,.04,brass,0,0,pi/4);
  }

  function house(x,z,w,d,h){
    const wall=pick([0xf2d8b9,0xf3e4c8,0xc88259,0xe8ac73,0xb46244,0xf3dfbb]);
    const roof=pick([0xb45532,0xa74729,0xc45f37,0x9b4431]);
    shade(x,z,w,d);
    B(x,0,z,w-.3,h/2,d-.3,stone);
    B(x,h/2,z,w,h/2,d,wall);
    for(const k of [.5,.95])B(x,h*k,z,w+.1,.12,d+.1,wood);
    part('hip',x,h+.41,z,w/2+.25,.85,d/2+.25,roof);
    B(x+w*.29,h+.15,z-.32,.28,.81,.3,ivory);
    B(x+w*.29,h+.92,z-.32,.35,.1,.37,roof);
    for(const s of sides){
      for(let j=-1;j<=1;j++){
        B(x+j*w*.27,h*.59,z+s*d*.5,.4,h*.26,.05,glass);
        B(x+j*w*.27,h*.59,z+s*d*.5,.045,h*.26,.08,ivory);
        B(x+s*w*.5,h*.59,z+j*d*.27,.06,h*.26,.32,glass);
      }
      for(const t of sides)B(x+s*(w/2-.05),h/2,z+t*(d/2-.05),.14,h/2,.14,wood);
      B(x,0,z+s*(d/2-.14),.68,1.14,.06,wood);
    }
  }
  function market(x,z,color){
    shade(x,z,2,1.6);
    B(x,.02,z,2.43,.78,1.38,wood);
    for(const a of sides)for(const b of sides)C(x+a*1.14,.7,z+b*.6,.055,1.3,wood);
    for(let j=-3;j<=3;j++){
      const stripe=j%2?color:ivory;
      part('box',x+j*.39,2,z,.393,.1,1.94,stripe,0,.21);
      B(x+j*.39,1.56,z+.93,.395,.27,.08,stripe);
      for(let k=-1;k<=1;k++)part('ball',x+j*.32,.79,z+k*.34,.18,.18,.18,pick([0xb82522,0xed9c25,0x779537]));
    }
  }
  function ship(x,z,s){
    sea.save();sea.translate(x,z);sea.scale(3.7*s,1.52*s);
    const reflection=sea.createRadialGradient(0,0,.15,0,0,1);
    reflection.addColorStop(0,'#082b37c0');reflection.addColorStop(1,'#072b3200');
    sea.fillStyle=reflection;sea.fillRect(-1,-1,2,2);sea.restore();
    part('crown',x,-.58,z,2.76*s,.62*s,.83*s,wood);
    B(x,-.29,z,4.45*s,.12*s,1.1*s,0xe3ac64);
    for(const sign of sides){
      B(x,-.43,z+sign*.72*s,4.06*s,.08*s,.08*s,brass);
      part('box',x+sign*2.35*s,-.17,z,.78*s,.29*s,.75*s,wood,0,0,sign*.44);
    }
    C(x,-.22,z,.061*s,3.96*s,wood);
    part('sail',x+1.11*s,1.76*s,z,2.1*s,3.12*s,s,ivory);
    part('sail',x-.78*s,1.51*s,z-.07,1.46*s,2.58*s,s,0xffda9d,pi);
    B(x+.41*s,3.37*s,z,.86*s,.33*s,.04,0xb92b26);
    for(let i=0;i<11;i++)B(x+random()*6-3,-.783,z+random()*.6+.88*s,random()*.82,.012,.034,0x93e9e2);
  }
  sophia(-11,-5.6);blueMosque(11,-7);palace();
  for(const s of sides){
    for(let j=0;j<9;j++){
      house(s*21.45,-13.7+3.18*j,3.42,2.7,1.95+1.21*random());
      tree(s*(18.5+random()*.53),-14.4+j*2.18,1.92+random()*1.52,j%3!==0);
    }
    for(let j=0;j<4;j++)house(s*(7.87+3.12*j),-13.76,2.62,2.74,1.82+.97*random());
    garden(s*9.65,6.45,6.1,2.04);
    garden(s*2.08,7.7,2.88,5.3);
    garden(s*1.57,-3.67,1.8,3.75);
    for(let j=0;j<3;j++)tree(s*2.96,-.15+j*1.82,2.35,true);
    for(let j=0;j<7;j++)tree(s*23.46,-12+j*4,2+random(),true);
    for(let j=0;j<3;j++)house(s*(7.98+j*3.18),s<0?13.59:9.67,2.84,2.51,1.78+.42*random());
    for(let i=0;i<24;i++)B(s*(i+.5),-.22,15.94,.97,.33,.3,stone);
    for(let i=0;i<32;i++)B(s*23.9,-.22,i-15.5,.33,.35,.96,stone);
    if(s>0)for(let j=0;j<3;j++)market(s*(2.26+j*2.79),12.72,j%2?jade:0xc23b33);
    for(let i=0;i<12;i++){
      const x=s<0?-6:12;
      B(x,-.18,16.32+i*.34,2.91,.24,.305,0xad6844);
      if(i%3===0)for(const a of sides)C(x+a*1.37,-.85,16.32+i*.34,.094,1.24,wood);
    }
  }
  for(let j=0;j<3;j++)market(-18.36,j*2.6+7.06,[jade,0xdb852d,0xa22e21][j]);
  market(-15,12.78,0x196b7e);market(-11.14,8.65,0xbc3030);
  market(15,7.1,0x285d73);
  for(const x of [-21.2,-17.9,18.5,21.8])house(x,13.94,2.84,2.41,1.95);
  for(const [x,z,s] of [[-12,18,1.08],[4,19,1.25],[18,18,1.02],[23,21,.81],[-25,11,.8],[-29,-4,.91],[27,4,1.1],[-4,23,.91],[26,-13,.78]])ship(x,z,s);
  // A tiled garden fountain marks the centre of the square.
  for(const [r,h,c] of [[2.46,.18,stone],[2.24,.34,ivory],[2.05,.35,jade],[1.96,.37,0x47c7cc],[.46,1.28,stone],[.96,1.37,ivory],[.87,1.4,0x3fb7c0],[.19,1.86,brass]])C(0,.01,1.4,r,h,c);
  for(let j=0;j<22;j++){
    const a=j*pi/11;
    for(let i=0;i<9;i++){
      const t=i/9,r=.9+t*.68;
      part('ball',Math.sin(a)*r,1.41-t*t,1.4+Math.cos(a)*r,.038,.06,.038,0xacedef);
    }
  }
  for(let i=0;i<checkpoints.length;i++){
    const [x,z]=path[checkpoints[i]];
    C(x,.02,z,.85,.085,brass);C(x,.095,z,.74,.076,jade);
    if(i>0){
      const curve=new T.CatmullRomCurve3(path.slice(checkpoints[i-1],checkpoints[i]+1).map(([u,v])=>new T.Vector3(u,0,v)));
      for(const p of curve.getSpacedPoints(Math.ceil(curve.getLength()/.53))){
        if(points.some(q=>Math.hypot(q.x-p.x,q.z-p.z)<.87))continue;
        C(p.x,.012,p.z,.155,.047,0xb16014);light(p.x,.071,p.z,.106,0xffdf52);
      }
    }
  }
  return {points,labels,route:{path,checkpoints,terrain:()=>0,clues,angles:[-.52,.4,-.45,.34,-.48]}};
}
