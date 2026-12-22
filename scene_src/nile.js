// A walk through two periods of Cairo. Distances are compressed and the
// monuments include buildings from different reigns within each chapter.
const pi=Math.PI, ivory=0xffe7b5, sand=0xe9af69, ochre=0xbd7041, wood=0x73392b,
  gold=0xffbb39, red=0xb0342a, jade=0x127674, ink=0x302539, lapis=0x154579;
const sides=[-1,1];

export const nileRoutes={
  5:{
    startLabel:'Tebing',labels:['Mula','Jeti Nil','Al-Salih','Telaga Yusuf','Kubu','Menara'],
    path:[[-21.5,14],[-21.5,10],[-20,9],[-16,9],[-12,9],[-10,9],
      [-7.5,7],[-5,4],[-5,1],[-1,2],[3,5],[7,6],[8,5],[8,1],[8,-2],[8,-5],
      [11,-5.4],[14,-7],[17,-7],[19,-5],[19,-3.3]],
    checkpoints:[0,5,8,15,17,20],angles:[-.38,.12,-.3,.2,-.31],
    overhead:(x,z)=>Math.min(1,Math.max(0,(x-4)/4),Math.max(0,(3-z)/4)),
    clues:[
      [-5,5,-6,'Madrasah al-Salih','Sultan al-Salih Ayyub menaungi pengajian empat mazhab fikah Sunni di sini pada abad ke-13.',.5],
      [-5,7,-12.7,'Makam Imam al-Syafii','Kubah besar daripada kayu menaungi makam Imam al-Syafii. Bangunan ini berasal dari zaman Ayyubiyah.',-.52],
      [7.8,6,-8.1,'Telaga Yusuf','Dua roda penimba membawa air dari telaga yang dalam. Di sini roda ditunjukkan di luar untuk memudahkan pemerhatian.',.3],
      [15,8,-12,'Kubu Salahuddin','Pembinaan kubu di Bukit Muqattam bermula pada 1176. Sultan al-Kamil kemudian menjadikannya kediaman pemerintah.',-.45]
    ]
  },
  6:{
    startLabel:'Tebing',labels:['Mula','Baybars','Qalawun','Bengkel Kaca','Sultan Hasan','Qaytbay'],
    path:[[12,14.5],[12,12.5],[12,6],[12.8,4],[16,3],[14,.4],[11,-1],[8,-2],[8,-5],
      [5,-4],[3,-1],[1,2],[0,2],[-4,2],[-7,.5],[-9,-2],[-12,-1],[-15,1],[-18,1]],
    checkpoints:[0,4,8,12,15,18],angles:[.22,-.19,.38,-.29,.28],
    overhead:(x,z)=>Math.min(1,Math.max(0,(-z+1)/5)),
    clues:[
      [18,5,-6,'Masjid Baybars','Baybars memulakan pembinaan pada 1266. Lihat empat serambi yang mengelilingi halaman terbuka.',-.35],
      [7.5,7,-11,'Kompleks Qalawun','Hospital atau bimaristan, madrasah dan makam berkongsi satu kompleks.',.36],
      [-9,7,-10,'Masjid Sultan Hasan','Projek ini bermula pada 1356. Empat iwan besar menghadap halaman dengan pancuran air di tengahnya.',-.37],
      [-18,7,-7,'Kubah Qaytbay','Kubah batu berukir ini dihiasi corak geometri dan tumbuhan. Kompleks ini juga menyediakan air minuman untuk orang ramai.',.43]
    ]
  }
};

export function citadelHeight(x,z){
  if(x<3 || x>23 || z< -15)return 0;
  if(z<=-1)return 2.6;
  return Math.abs(x-8)<1.9?Math.max(0,(5-z)*2.6/6):0;
}

function quarter(k,x,z,w,d,h,night=false){
  const {facade,B,C,pick,part,miniature}=k;
  facade(x,z,w,d,h,0,pick([0xe3a576,0xeec890,0xffdfa6,0xd98c5a]));
  const front=z+d/2;
  B(x,0,front,.73,1.18,.14,wood);
  B(x,1.21,front+.13,1.14,.14,.54,pick([red,jade,ochre]));
  for(const s of sides){
    B(x,h,z+s*(d/2-.08),w,.28,.16,sand);
    B(x+s*(w/2-.08),h,z,.16,.28,d,sand);
  }
  if(miniature)return;
  if(h>2.6){
    B(x,1.6,front+.11,1.5,.93,.46,wood);
    for(let j=-3;j<=3;j++)B(x+j*.19,1.7,front+.36,.087,.68,.05,ochre);
    B(x,2.49,front+.1,1.78,.12,.75,ivory);
  }
  C(x+w*.29,h,z,.25,.41,ochre);
  if(night)part('box',x+.63,1,front+.06,.21,.38,.15,gold,0,0,0,true);
}

export function buildAyyubid(k){
  const {B,C,part,tree,stall,fountain,facade,portal,arcade,books,garden,random,miniature}=k;
  const base=2.6;
  // Terraced limestone outcrop and a continuous staircase between the towers.
  for(let j=0;j<5;j++){
    B(13,.52*j,-8,21.5-j*.38,.52,15.1-j*.27,[0x985535,0xc57d43,0xdf975c,0xe5ad6a,ivory][j]);
  }
  for(let j=0;j<24;j++){
    const z=4.875-j*.25, h=citadelHeight(8,z);
    B(8,0,z,3.68,h,.255,ivory);
    for(const s of sides)B(8+s*1.75,h,z,.26,.38,.26,sand);
  }
  function flag(x,y,z){
    C(x,y,z,.045,2.5,wood);
    for(let j=0;j<8;j++)B(x+.1+j*.2,y+1.55-.11*Math.sin(j*.8),z+.12*Math.sin(j),.22,.9,.13,gold);
    part('ball',x,y+2.51,z,.105,.16,.105,ivory);
  }
  function bastion(x,z,h,r){
    const y=base+h;
    C(x,base,z,r,h,sand);
    C(x,base,z,r+.14,.32,ochre);
    for(const a of [.42,.84,.94])C(x,base+h*a,z,r+.06,.13,ivory);
    C(x,y-.27,z,r+.15,.27,ivory);
    C(x,y,z,r-.12,.04,ochre);
    for(let j=0;j<14;j++){
      const a=j*pi/7, dx=Math.sin(a)*r,dz=Math.cos(a)*r;
      B(x+dx,y,z+dz,r*.26,.46,.31,ivory,a);
      if(j%2===0)B(x+dx,y-1.48,z+dz,.12,.64,.064,ink,a);
    }
    if(!miniature)for(let j=.55;j<h-.4;j+=.33)C(x,base+j,z,r+.008,.017,0xc48958);
  }
  function wall(x,z,len,h,angle=0){
    B(x,base,z,len,h,.86,sand,angle);
    B(x,base+h-.28,z,len,.16,.99,ivory,angle);
    for(let u=.3;u<len;u+=.73){
      const dx=x+(u-len/2)*Math.cos(angle), dz=z-(u-len/2)*Math.sin(angle);
      B(dx,base+h,dz,.43,.43,.77,ivory,angle);
      if(!miniature)B(dx,base+h-.94,dz,.104,.46,.89,wood,angle);
    }
  }
  wall(13,-14,18,3.6); wall(4,-8,12,2.35,pi/2);wall(22,-8,12,2.55,pi/2);
  wall(16.6,-1.7,10.85,1.21);wall(4.7,-1.7,1.8,1.52);
  for(const x of [4.4,13,21.6]){bastion(x,-13.6,4.9,1.53);flag(x,7.5,-13.6);}
  for(const x of [5.15,10.85]){bastion(x,-2.05,3.54,1.44);flag(x,6.14,-2);}
  bastion(21.48,-2,3.36,1.45);bastion(21.65,-8.2,3.93,1.25);
  facade(15.7,-11.7,8.3,3.7,3.3,base,ivory);
  portal(14,-9.72,3.2,3.73,base);
  arcade(18,base,-9.41,3,1.25,2.6);
  for(const x of [12.65,18.75])part('dome',x,5.9,-11.7,1.24,1.13,1.24,ochre);
  for(const x of [11.7,16.3,19.8])tree(x,-8.25,1.12,base,'pine');
  fountain(15,-3.8,.96,base);
  // Exposed hoist above the shaft so the buckets and axle can be inspected.
  C(8,base,-8.4,1.64,.6,ochre); C(8,base+.6,-8.4,1.72,.25,ivory);
  C(8,base+.85,-8.4,1.33,.02,ink);
  for(const z of [-8.81,-8.03]){
    B(8,base+.64,z,.23,2.12,.21,wood);
    part('ring',8,5.25,z,1.6,1.6,1.6,wood);
    for(let i=0;i<8;i++)part('box',8,5.25,z,.09,3.24,.09,ochre,0,0,i*pi/8);
  }
  B(8,5.1,-8.4,.28,.29,1.6,wood);
  for(let j=0;j<16;j++){
    const a=j*pi/8;
    part('box',8+1.62*Math.cos(a),5.25+1.62*Math.sin(a),-8.4,.26,.37,.83,gold,0,0,a);
  }

  // Double courtyard school and a timber dome above the square tomb.
  facade(-5,-12.65,6.1,5.55,3.6,0,ivory);
  C(-5,3.6,-12.65,2.74,.83,sand);
  part('onion',-5,4.41,-12.65,2.69,3.15,2.69,0x475360);
  for(let j=0;j<12;j++)part('rib',-5,4.41,-12.65,2.7,3.17,2.7,0x998169,j*pi/12);
  C(-5,7.52,-12.65,.055,.91,gold);
  part('ball',-5,8.19,-12.65,.4,.115,.13,gold);
  portal(-5,-9.8,2.81,3.6);
  for(const x of [-8.53,-1.47]){
    facade(x,-5.5,3.8,5.5,2.96);
    arcade(x,0,-2.28,3,1.22,2.39);
    books(x,-1.42);
  }
  portal(-5,-3.55,3.15,3.91);
  B(-2.33,2.95,-3.63,1.52,1.82,1.52,sand);
  C(-2.33,4.77,-3.63,.72,1.68,ivory);
  C(-2.33,6.31,-3.63,.83,.2,ochre);
  part('flare',-2.33,6.97,-3.63,.66,.94,.66,ivory);
  part('dome',-2.33,7.44,-3.63,.52,.48,.52,ochre);
  for(let j=0;j<6;j++)quarter(k,-21.5,-14+j*3.34,3.72,2.9,1.72+random()*1.28);
  for(const x of [-11,1])for(let j=0;j<2;j++)quarter(k,x,-13.45+3.4*j,3.12,3.04,2+random());
  for(let j=0;j<6;j++)quarter(k,-10.61+j*4.24,14,3.8,3.19,1.45+random());
  for(let j=0;j<4;j++)quarter(k,21.65,2.64+j*3.56,3.65,3.13,1.64+random()*1.57);
  garden(14.7,2.3,7.8,2.45);garden(14.7,11.3,7.8,2.45);
  fountain(14.7,6.85,2.02);fountain(-2,8.44,1.52);
  for(const x of [11,18.4])for(const z of [5,8.5])tree(x,z,1.38,0,'palm');
  for(const x of [-11.6,1.4])for(const z of [-6.5,-2.8,.5,11])tree(x,z,1.35,0,'palm');
  for(let j=0;j<3;j++){stall(-9.56,1.71+j*2.4,[jade,red,gold][j]);stall(3+j*2.68,9.42,[red,jade,red][j]);}
  for(const z of [5.47,12.63]){
    for(let j=0;j<9;j++)B(-13.48,.02,z+j*.23,2.71,.1,.21,wood);
    for(const x of [-14.66,-12.35])C(x,-.7,z,.13,1.18,ochre);
  }
  garden(-21.48,5.87,3.62,2.34);
}

export function buildMamluk(k){
  const {B,C,part,tree,stall,fountain,facade,arcade,garden,light,random,miniature}=k;
  function striped(x,z,w,d,h){
    for(let i=0;i<14;i++)B(x,i*h/14,z,w,h/14,d,i%2?ivory:0x97432d);
    B(x,h,z,w+.22,.19,d+.22,gold);
    for(let i=.32;i<w;i+=.64){
      B(x-w/2+i,h+.19,z+d/2,.28,.31,.21,ivory);
      part('cone',x-w/2+i,h+.61,z+d/2,.19,.29,.19,ivory);
    }
    for(const s of sides){
      for(let j=0;j<Math.floor(w/1.32);j++){
        const u=x+1.32*(j-(Math.floor(w/1.32)-1)/2),v=z+s*d/2;
        B(u,.42,v,.86,h*.61,.08,ivory);
        B(u,.52,v,.68,h*.59,.14,ink);
        for(const a of sides)part('box',u+a*.15,h*.42,v,.18,h*.36,.16,gold,0,0,0,true);
        part('dome',u,.52+h*.59,v,.34,.42,.08,ink);
      }
    }
  }
  function minaret(x,z,h){
    B(x,0,z,1.63,h*.46,1.63,sand);
    for(let j=0;j<6;j++)B(x,h*.22+j*.36,z,1.67,.15,1.67,ivory);
    C(x,h*.44,z,.76,h*.26,ivory); C(x,h*.7,z,.53,h*.22,sand);
    for(const t of [.45,.7,.89]){
      const y=h*t,r=1.47-t*.76;
      for(let i=0;i<3;i++)C(x,y-.3+i*.11,z,r*(.76+.11*i),.11,i===1?ochre:ivory);
      C(x,y,z,r,.1,gold);
      for(let j=0;j<12;j++){
        const a=j*pi/6,u=Math.sin(a),v=Math.cos(a);
        B(x+u*r,y,z+v*r,.091,.36,.09,ivory,a);
        if(j%2===0 && t<.8){
          const radius=t===.45?.75:.53;
          B(x+u*radius,y+.43,z+v*radius,.31,1.01,.075,ink,a);
          part('box',x+u*(radius+.04),y+.89,z+v*(radius+.04),.11,.69,.055,gold,a,0,0,true);
        }
      }
      C(x,y+.31,z,r,.07,ochre);
    }
    C(x,h*.9,z,.39,h*.1,lapis);
    part('ball',x,h,z,.57,.72,.57,ivory);
    C(x,h+.53,z,.041,.89,gold);light(x,h+1.4,z,.1);
  }
  // Crossed ribs and stone rosettes echo the carved geometric decoration.
  function carved(x,y,z,r,color){
    C(x,y,z,r,.82,sand); C(x,y+.72,z,r*1.04,.23,gold);
    const top=y+.95;
    part('onion',x,top,z,r,r*1.28,r,color);
    if(!miniature && color===jade){
      for(let j=0;j<12;j++)part('rib',x,top,z,r,r*1.28,r,0x68b99f,j*pi/12);
    }else if(!miniature)for(let i=0;i<24;i++){
      const a=i*pi/12;
      for(let j=0;j<7;j++){
        const b=(j+.5)*.2,rad=r*Math.cos(b);
        const t=a+(j%2)*pi/24;
        part('box',x+rad*Math.sin(t),top+r*1.28*Math.sin(b),z+rad*Math.cos(t),
          rad*.15,r*.123,.068,j%2?sand:ivory,t,-b,pi/4);
      }
    }
    C(x,top+r*1.25,z,.06,1.13,gold);
    for(let j=0;j<3;j++)light(x,top+r*1.28+j*.33,z,.19-j*.04);
  }
  function lamp(x,y,z,r){
    C(x,y+r*.45,z,.03,r*1.58,wood);
    part('ball',x,y,z,r,r*.8,r,jade);
    C(x,y-.17*r,z,1.03*r,.31*r,lapis);
    part('flare',x,y+r*.91,z,.76*r,.64*r,.76*r,gold,0,pi);
    C(x,y-r*.96,z,.56*r,.25*r,gold);
    for(let i=0;i<8;i++)light(x+r*Math.sin(i*pi/4),y,z+r*Math.cos(i*pi/4),r*.14);
  }
  // Baybars: open central court framed by four colonnades.
  facade(18,-12.1,10.55,4.22,3.67,0,ivory);
  carved(18,3.67,-12.1,1.85,jade);
  arcade(18,0,-9.43,6,1.59,2.87,0,true);
  for(const s of sides){
    arcade(18+s*4.34,0,-5.3,5,1.46,2.81,pi/2,true);
    B(18+s*4.34,3.03,-5.3,1.72,.23,7.85,sand);
  }
  arcade(18,0,-1.56,5,1.76,2.67,0,true);
  minaret(22.17,-1.45,7.66); fountain(18,-5.56,1.19);
  tree(20.66,2.8,1.18,0,'palm');
  // Qalawun, with the hospital wing behind the striped street facade.
  facade(6.15,-13.49,10.54,3.8,3.96,0,ivory);
  striped(6.85,-10.04,9.5,3.76,4.63);
  carved(5.12,4.82,-10.39,2.31,0x278588);minaret(10.87,-8.45,9.16);
  k.portal(8,-7.87,2.71,4.96);
  garden(10.12,2.45,3.63,2.54);
  // The four deep, open iwans of Sultan Hasan surround a roofed fountain.
  const x=-9,z=-9.49;
  B(x,.01,z,10.58,.08,10.54,ivory);
  for(let j=0;j<4;j++){
    const a=j*pi/2;
    const block=(dx,dz,y,w,h,d,c)=>B(x+dx*Math.cos(a)+dz*Math.sin(a),y,z+dz*Math.cos(a)-dx*Math.sin(a),w,h,d,c,a);
    if(j!==0)block(0,5.19,0,10.79,4.25,.39,sand);
    if(j===0){
      // Lower gateway on the approach, leaving the courtyard visible.
      arcade(x,0,z+5.22,1,3.74,4.48,0,true);
    }
    for(const s of sides)block(3.68*s,4,0,3.26,4.9,2.6,ivory);
    arcade(x+2.72*Math.sin(a),0,z+2.72*Math.cos(a),1,4,4.61,a,true);
    for(const s of sides){
      block(3.68*s,5.35,4.38,3.29,.21,.2,ochre);
      block(3.68*s,5.35,4.67,3.29,.15,.2,gold);
      for(let t=0;t<6;t++)block((2.3+t*.54)*s,5.23,4.9,.29,.36,.34,ivory);
      for(const dx of [3.04,4.29]){
        block(dx*s,5.36,.32,.91,3.69,.12,sand);
        for(const y of [.57,2.54]){
          block(dx*s,5.44,y,.63,1.08,.08,ink);
          block(dx*s,5.45,y-.09,.82,.14,.18,ivory);
          for(const offset of [-.13,.13])block(dx*s+offset,5.5,y+.14,.13,.74,.06,gold);
        }
      }
    }
    block(0,3.95,4.84,4.43,.22,2.95,ochre);
    block(0,4.06,5.06,4.61,.18,3.12,ivory);
  }
  fountain(x,z,1.42);
  for(let j=0;j<8;j++)C(x+1.33*Math.sin(j*pi/4),.1,z+1.33*Math.cos(j*pi/4),.085,1.93,wood);
  C(x,2.03,z,1.76,.22,gold);part('dome',x,2.25,z,1.53,1.22,1.53,jade);
  carved(-9,5.21,-13.31,2.23,0xb67848);
  minaret(-13.41,-5.34,9.94);minaret(-4.45,-5.34,8.56);
  // Qaytbay and the sabil facing the street.
  striped(-19.51,-8.36,6.52,6.28,4.37);
  carved(-19.57,4.56,-8.64,2.63,0xca8553);
  minaret(-16.6,-5.81,8.5);
  arcade(-19.93,0,-4.26,3,1.51,2.66,0,true);fountain(-19.94,-2.29,.92);
  for(let j=0;j<2;j++)quarter(k,-21.26+j*3.83,-13.69,3.49,3.44,2.76,true);
  // Glass workshop with a demonstration lamp and strands of festival lights.
  striped(-.47,-6.5,4.76,6.37,3.49);
  B(-.47,3.51,-2.79,4.95,.15,1.77,lapis);
  lamp(-.47,1.99,-2.16,.77);
  for(const u of [-2.43,1.48]){C(u,0,-2,.08,3.56,wood);lamp(u,2.69,-1.94,.35);}
  for(const [u,v] of [[-6,4.51],[.1,4.51],[6.2,4.51],[-22.34,3.49],[-12.25,3.49],[20.48,4.38]]){
    for(const s of sides)C(u+s*2.96,0,v,.052,2.61,wood);
    for(let j=0;j<18;j++){
      const h=2.65-.55*Math.sin((j+.5)*pi/18),t=u+(j-8.5)*.33;
      B(t,h,v,.36,.048,.046,wood);
      if(j%2===0)light(t,h-.12,v,.115,j%4?gold:0xffeda6);
    }
  }
  for(let j=0;j<6;j++)stall(-7.5+j*2.88,4.43,[red,lapis,jade,gold][j%4]);
  for(let j=0;j<8;j++)quarter(k,-21.83+j*4.07,14.36,3.62,2.94,1.51+random(),true);
  for(let j=0;j<3;j++)stall(15.74+j*3.21,14.27,[jade,red,gold][j]);
  for(const u of [-19.8,-11.65,-3.52,4.6,9,14])tree(u,12.66,1.24,0,'palm');
  for(const u of [-22.53,-16,-10.71])tree(u,3.8,1.31,0,'palm');
  garden(-13.13,3.96,3.87,2.09);
  for(const u of [-19,-12,-5,2,9,16,22]){
    for(const v of [5.73,12.56]){
      C(u,0,v,.1,1.47,wood);light(u,1.58,v,.19);
      for(let j=0;j<9;j++)part('box',u+random()*.41,-.67,v+(v<9?1:-1)*(.47+j*.13),.11+random()*.35,.01,.035,gold,0,0,0,true);
    }
  }
}
