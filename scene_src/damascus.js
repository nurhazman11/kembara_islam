import * as T from 'three';

export const damascusRoute = {
  startLabel:'Tebing',
  labels:['Mula','Barada','Gerai buku','Bengkel','Al-Khadra','Masjid Agung'],
  path:[[-16,14.4],[-16,12],[-16,9.2],[-16,6],[-16,3],[-17,-.35],
    [-15,-2.5],[-12.5,-3.5],[-11,-5.6],[-9,-6],[-7,-5.2],[-6.4,-2],
    [-4.3,.15],[-1,.2],[2,.6],[5.3,.2],[8.6,-1.6],[10.5,-3.6]],
  checkpoints:[0,2,5,9,13,17],
  angles:[-.39,.22,-.28,.18,-.24],
  overhead:(x,z)=>Math.min(1,(-z-1.3)/3.5,(1-x)/3),
  clues:[
    [-16,2.5,6,'Barada','Jambatan • Sungai Barada mengairi kebun Damsyik. Sambung jalur biru dalam mozek dari kiri ke kanan.',-.76],
    [-9,4.3,-9.3,'Mozek','Bengkel • Cari tiga motif pada mozek, iaitu pokok, gerbang bangunan dan air sungai.',.33],
    [-1,7.7,-5.6,'Istana al-Khadra','Muawiyah memerintah dari Damsyik. Istana al-Khadra pernah berdiri di selatan masjid. Rupa istana di sini ialah tafsiran.',-.42],
    [10.5,9.8,-10,'Masjid Agung','Al-Walid I memulakan pembinaan masjid pada 705 M. Perhatikan mozek berlatar emas di atas deretan gerbang.',.25],
    [20.2,5.4,-2.5,'Bab Sharqi','Pintu timur Damsyik ini berasal dari zaman Rom. Lihat laluan tengah yang lebih lebar daripada dua laluan di sisinya.',-.48],
  ],
};

// A miniature river landscape in gold tesserae, repeated above the colonnades.
function mosaicPanel(){
  const canvas=document.createElement('canvas');
  canvas.width=512;canvas.height=96;
  const g=canvas.getContext('2d');
  const rect=(x,y,w,h,c)=>{g.fillStyle=c;g.fillRect(x,y,w,h)};
  rect(0,0,512,96,'#f8c552');
  for(let i=0;i<4;i++){
    const x=i*128;
    for(const u of [12,38,98]){
      const h=33+(u+i*9)%28;
      rect(x+u,80-h,23,h,'#fff6cd');
      rect(x+u-3,77-h,29,6,'#a34b28');
      for(let j=0;j<3;j++)rect(x+u+2+7*j,86-h,4,10,'#24474b');
    }
    rect(x+74,37,6,46,'#78432c');
    g.fillStyle='#13623d';g.beginPath();g.ellipse(x+77,34,13,30,0,0,Math.PI*2);g.fill();
    for(let j=0;j<8;j++)rect(x+16*j,78+Math.sin(j*Math.PI/4)*3,16,11,'#208799');
  }
  for(let y=0;y<96;y+=3)for(let x=0;x<512;x+=3){
    rect(x,y,2.7,2.7,(17*x+13*y)%19<10?'#fff6ab44':'#68321233');
  }
  const map=new T.CanvasTexture(canvas);
  map.colorSpace=T.SRGBColorSpace;map.anisotropy=4;
  const panel=new T.PlaneGeometry(1,1);
  panel.userData.material=new T.MeshStandardMaterial({map,roughness:.47});
  return panel;
}

export function buildDamascus(k){
  const {B,C,geom,part,tree,stall,fountain,light,random,pick,miniature,
    arcade,facade,cupola,portal,books,garden}=k;
  const ivory=0xffedcd,stone=0xd4a573,slate=0x366378,ink=0x203947,
    gold=0xf8b336,emerald=0x057257,rust=0xb4482b,pi=Math.PI;
  if(!miniature)geom.mosaic=mosaicPanel();
  function frieze(x,y,z,w,h){
    B(x,y,z,w,h,.12,gold);
    if(!miniature)part('mosaic',x,y+h/2,z+.064,w,h*.91,1,0xffffff);
  }
  function tower(x,z,h){
    facade(x,z,1.66,1.66,h,0,ivory);
    B(x,h,z,2,.29,2,stone);
    for(const a of [-.52,.52])for(const b of [-.52,.52])C(x+a,h+.29,z+b,.12,1.25,ivory);
    light(x,h+.89,z,.32);
    B(x,h+1.5,z,1.7,.2,1.7,gold);
    part('hip',x,h+2.17,z,.99,1,.99,emerald);
    C(x,h+2.62,z,.055,.56,gold);
  }

  // Three parallel roof ridges crossed by a raised central nave.
  const cx=10.5;
  B(cx,0,-7.9,14.8,.015,13.6,ivory);
  facade(cx,-11.25,14.4,6,3.65,0,ivory);
  for(const z of [-13.25,-11.25,-9.25]){
    for(const s of [-1,1])part('box',cx,4.01,z+s*.55,14.7,.16,1.34,slate,0,s*.54);
    B(cx,4.34,z,14.8,.1,.14,stone);
  }
  for(const s of [-1,1]){
    const x=cx+4.5*s;
    arcade(x,0,-7.7,4,1.36,2.16,0,false,2);
    frieze(x,3.94,-7.44,5.61,.91);
    B(x,4.88,-7.72,5.83,.18,.91,slate);
    arcade(cx+s*7.04,0,-4.79,4,1.48,1.73,pi/2,false,2);
    B(cx+s*7.04,3.66,-4.79,1.14,.18,6.36,slate);
    tower(cx+s*6.45,-13.29,6.6);
  }
  facade(cx,-10.49,3.75,7.65,5.43,0,ivory);
  for(const s of [-1,1])part('box',cx+s*1.04,6.02,-10.49,2.49,.19,8.27,slate,0,0,-s*.55);
  for(let i=0;i<12;i++)B(cx,5.42+i*.099,-6.66,3.91-i*.32,.103,.3,ivory);
  part('ball',cx,5.89,-6.44,.34,.34,.09,ink);
  arcade(cx,0,-6.2,3,1.26,3.24);
  frieze(cx,3.42,-6.13,4.04,1.81);
  C(cx,6.38,-10.65,2.06,1.29,ivory);
  for(let i=0;i<16;i++){
    const a=i*pi/8;
    B(cx+2.03*Math.sin(a),6.93,-10.65+2.03*Math.cos(a),.29,.57,.09,ink,a);
  }
  cupola(cx,7.61,-10.65,2.19,slate);
  // Raised octagonal treasury on columns and a courtyard fountain.
  for(let i=0;i<8;i++)C(6.2+Math.sin(i*pi/4),0,-4.72+Math.cos(i*pi/4),.12,1.92,stone);
  C(6.2,1.9,-4.72,1.33,1.06,gold);
  cupola(6.2,2.95,-4.72,1.32,emerald);
  fountain(14.45,-4.02,1.3);

  // Al-Khadra is lost. The green dome and reception court are interpretive.
  facade(-1,-5.63,7.48,6.24,3.71);
  facade(-1,-5.63,4.88,4.88,1.21,3.71,ivory);
  cupola(-1,4.92,-5.63,2.39,emerald);
  for(const s of [-1,1]){
    const x=-1+s*2.99;
    arcade(x,0,-1.91,2,1.04,2.76);
    B(x,3,-2.14,2.31,.46,1.03,emerald);
    cupola(x,3.71,-3.31,.79,emerald);
    tree(x,-.89,1.15,0,'pine');
  }
  portal(-1,-2.01,3.59,4.66);
  B(-1,.008,-.69,2.84,.017,2.47,rust);
  for(const x of [-2.24,.24])B(x,.025,-.69,.11,.014,2.47,gold);

  // East gate with a larger passage for carts and two smaller side arches.
  for(const [x,w,h] of [[18.55,1.15,2.38],[20.49,2.73,3.98],[22.43,1.15,2.38]]){
    arcade(x,0,-2.31,1,w,h);
    for(const s of [-1,1])B(x+s*w/2,0,-2.31,.4,h,1.19,stone);
    B(x,h,-2.31,w+.35,.27,1.31,ivory);
  }
  for(const x of [18.56,22.41])for(const z of [.18,2.25,4.32]){
    C(x,0,z,.22,2.48,ivory);C(x,2.48,z,.34,.2,stone);
  }
  // Each workshop displays the same motifs as the in-game mosaic.
  facade(-9,-10.53,6,3.63,3.36,0,ivory);
  frieze(-9,1.45,-8.61,5.89,1.33);
  for(const x of [-10.84,-7.16]){
    B(x,0,-7.96,2,.81,.86,stone);
    for(let j=0;j<6;j++)B(x-.8+j*.32,.81,-7.96,.29,.12,.71,pick([gold,slate,emerald,rust]));
  }
  books(-18.4,-2.68);books(-21.3,-2.68);
  stall(-19.85,-.58,emerald);
  for(const [x,z,c] of [[-22,3.75,gold],[-19.55,3.75,rust],[-12.57,3.6,slate],
    [-10,3.6,rust],[11.2,3.65,slate],[13.8,3.65,rust],[16.39,3.65,emerald],
    [-11.1,14.15,rust],[-8.5,14.15,gold],[12,14.15,emerald],[14.6,14.15,rust]])stall(x,z,c);

  // Flat-roofed houses, orchard courtyards and the river promenade.
  function house(x,z,w,d){
    const h=1.96+random()*1.84;
    facade(x,z,w,d,h,0,pick([ivory,0xf1c28d,0xffd6a2]));
    B(x,h,z,w,.12,d,stone);
    B(x,h+.12,z,w-.37,.04,d-.37,0x996143);
    B(x,h+.16,z,w*.69,.07,d*.63,pick([rust,slate,emerald]));
    B(x,0,z+d/2,.7,1.29,.18,0x743525);
  }
  for(const x of [-21.6,-17.87,-14.13]){
    for(const z of [-13.67,-9.59,-5.84])house(x,z,3.34,3.12);
  }
  for(const x of [-10.31,-6.83,-3.35,.13])house(x,-14.02,3.22,3.06);
  for(const z of [-13.72,-9.97,-6.38])house(20.72,z,4.03,3.21);
  for(const [x,z,w] of [[-4.97,3.9,6],[3.14,3.9,6],[8.22,3.9,3.36],
    [-20.78,14.2,5.65],[-3.95,14.2,5.31],[6.18,14.2,6.81],[19.98,14.2,6.44],
    [-2,-10.8,7]])garden(x,z,w,2.52);
  fountain(-12.09,-.35,1.22);
  fountain(-.9,3.89,.88);
  fountain(.86,14.18,1.11);
  for(const [x,z] of [[-22.86,.06],[-14.01,1.82],[-6.37,-7.85],[-12.45,-7.8],
    [-13.45,14.18],[2.03,-.63],[16.62,-.43],[22.46,14.21],[10.43,1.81]])tree(x,z,1.46,0,'palm');
  for(const x of [-17.33,-14.67])for(const z of [5.78,12.63]){
    C(x,0,z,.09,1.77,ink);C(x,1.73,z,.27,.12,gold);
    light(x,2.15,z,.36);part('cone',x,2.62,z,.36,.33,.36,emerald);
  }
}
