// The historical landmarks span several reigns. Streets, bridge and public
// gardens are compressed to make the five walks legible on a phone.
export const easternRoutes={
  3:{
    startLabel:'Tebing', labels:['Mula','Jeti Nil','Al-Azhar','Dar al-Ilm','Al-Hakim','Bab al-Futuh'],
    path:[[-21.6,14],[-21.6,10],[-20.3,9],[-16,9],[-12,9],[-10,9],
      [-7,8],[-4,4],[-3,1.4],[1.6,2],[6,2.5],[10.5,1.3],[16,1],[18,-1.2],
      [18,-5],[14.4,-5.2],[12.35,-5.7],[12.33,-8.65],[10,-10.6],[7,-10.6]],
    checkpoints:[0,5,8,11,14,19],angles:[-.51,.06,-.44,.27,-.14],
    // Look down into the lane between Dar al-Ilm and the mosque.
    overhead:(x,z)=>Math.min(1,Math.max(0,(-z-3)/3),Math.max(0,(16-x)/3)),
    clues:[
      [-16,3,-4,'Sungai Nil','Kaherah diasaskan oleh Jawhar pada 969. Kerajaan Fatimiyah sudah wujud di Afrika Utara sejak 909.',.62],
      [-3,6,-9,'Al-Azhar','Pembinaan al-Azhar bermula pada 970. Perhatikan ruang terbuka yang dikelilingi deretan gerbang.',-.42],
      [9,5,-4,'Dar al-Ilm','Al-Hakim mengasaskan Dar al-Ilm pada 1005. Rupa perpustakaan ini ialah tafsiran. Ibn al-Haytham pula mengkaji cahaya dan penglihatan.',.32],
      [17.9,6,-11.9,'Masjid al-Hakim','Masjid ini siap pada 1013. Di sebelahnya, Bab al-Futuh dibina oleh Badr al-Jamali pada 1087.',-.5]
    ]
  },
  4:{
    startLabel:'Tebing',labels:['Mula','Bazar','Menara','Balai Cerap','Taman','Masjid Jamek'],
    path:[[-16,14.7],[-16,12.6],[-16,6],[-16,3.8],[-16.7,.4],[-16.6,-4.5],
      [-14,-5.2],[-10,-5.3],[-7.4,-3.8],[-6,1.3],[-3.5,2],[1,2],
      [5,2],[9,.7],[10,-1.87]],
    checkpoints:[0,3,5,7,11,14],angles:[.17,.75,-.29,.35,-.12],
    clues:[
      [-20,8,-6,'Chihil Dukhtaran','Menara bata ini dibina sekitar 1107–1108. Perhatikan jalur bercorak di sekeliling batang silinder.',.44],
      [-11,5,-11.5,'Balai cerap','Malik Shah I menaungi kajian Umar Khayyam dan rakan-rakannya. Mereka mengusahakan takwim suria Jalali. Rupa balai ini ialah tafsiran.',-.51],
      [1,4,-8,'Kubah utara','Taj al-Mulk menaungi pembinaan kubah utara Masjid Jamek pada 1088. Jarak antara dua kubah dipendekkan.',.38],
      [10,7,-11,'Masjid Jamek','Nizam al-Mulk menaungi kubah selatan. Perhatikan iwan, ruang berkubah yang terbuka ke arah halaman.',-.45]
    ]
  }
};

const pi=Math.PI, signs=[-1,1], white=0xfff1d4, stone=0xe6ba7c, gold=0xf2b441,
  blue=0x205881, turquoise=0x219993, shadow=0x332939, brick=0xb75736, sand=0xe3a362;

function facadeBand({B,part,miniature},x,y,z,w,base,accent){
  B(x,y,z,w,.36,.11,base);
  if(!miniature)for(let i=0;i<Math.floor(w/.42);i++){
    const px=x-w/2+.23+i*.42;
    part('box',px,y+.18,z+.06,.19,.19,.038,accent,0,0,pi/4);
  }
}

function pool({B,part},x,z,w,d){
  B(x,0,z,w,.17,d,white);
  B(x,.17,z,w-.32,.028,d-.32,turquoise);
  for(let j=1;j<d*2-1;j++)part('box',x+.18*Math.sin(j),.203,z-d/2+.5*j,.34,.014,.025,0x8fe7dc);
}

export function buildCairo(k){
  const {B,C,part,arcade,tree,cupola,facade,portal,books,stall,fountain,random,light}=k;
  const ivory=0xffedbc, buff=0xe3af6c, claret=0x943930;
  function parapet(x,y,z,w){
    B(x,y,z,w,.18,.28,white);
    for(let i=0;i<Math.floor(w/.46);i++){
      const u=x-w/2+.24+i*.46;
      B(u,y+.17,z,.27,.22,.21,ivory);
      part('box',u,y+.42,z,.18,.18,.16,ivory,0,0,pi/4);
    }
  }
  function mosque(x,z,w,depth,hakim){
    const back=z-depth/2+1.6, front=z+depth/2;
    B(x,.01,z,w,.13,depth,ivory);
    facade(x,back,w,3.1,3,.14,ivory);
    arcade(x,.14,back+2,8,(w-1)/8,2.47);
    facadeBand(k,x,2.87,back+2.2,w-.62,claret,ivory);
    parapet(x,3.16,back+1.37,w);
    for(const s of signs){
      const u=x+s*(w/2-.72);
      B(u,.14,z+1.5,1.44,2.11,depth-3,buff);
      B(u,2.24,z+1.5,1.63,.18,depth-3,white);
      arcade(u-s*.87,.14,z+1.71,5,(depth-3.55)/5,2.04,pi/2);
      cupola(x+s*w*.355,3.15,back,.92,ivory);
      if(hakim){
        // Projecting stone bastions at the corners of the front elevation.
        B(u,0,front-.84,1.92,3.2,1.9,stone);
        B(u,3.2,front-.84,2.04,.21,2.04,white);
        C(u,3.41,front-.84,.63,1.31,ivory);
        C(u,4.44,front-.84,.78,.17,claret);
        cupola(u,4.72,front-.84,.58,buff);
      }else{
        for(let j=0;j<4;j++)cupola(u,2.43,z-1.6+j*2.1,.6,white);
        arcade(x+s*4.08,.08,front-.24,3,1.37,1.72);
      }
    }
    cupola(x,3.16,back,hakim?1.51:2.15,white);
    if(!hakim){
      portal(x,back+2.49,2.95,3.71,.13);
      for(let j=-2;j<=2;j++)B(x+j*1.19,.147,z+2,.038,.012,4,stone);
      fountain(x,z+1.5,1,.18);
    }else pool(k,x,z+1.28,2.5,1.54);
  }
  mosque(-3,-6.92,14.8,12.41,false);
  mosque(18.43,-11.4,10.26,8.53,true);
  // Bab al-Futuh and its rounded flanking towers.
  for(const s of signs){
    const x=7+2.54*s;
    C(x,0,-13.9,1.62,4.1,stone);
    for(const y of [.32,2.74,3.68,4.06])C(x,y,-13.9,1.67,.145,ivory);
    for(let i=0;i<18;i++){
      const a=i*pi/9;
      B(x+1.48*Math.sin(a),4.18,-13.9+1.48*Math.cos(a),.34,.51,.34,stone,a);
      if(i%2===0)B(x+1.62*Math.sin(a),2.05,-13.9+1.62*Math.cos(a),.1,.54,.05,shadow,a);
    }
  }
  portal(7,-14.24,4,3.89);
  parapet(7,3.86,-14,3.44);
  B(-4.42,0,-14.95,16.92,2.16,1.13,buff);parapet(-4.42,2.14,-14.51,16.92);
  // A reading court, manuscripts and a demonstration lantern.
  facade(8,-5.43,6.74,4.57,3.4,0,ivory);
  facadeBand(k,8,2.91,-3.05,6.76,turquoise,white);
  parapet(8,3.41,-3.18,6.74);
  cupola(8,3.45,-5.43,1.68,0x299787);
  portal(8,-3,2.47,3.15);
  books(5.66,-2);books(10.38,-2);
  B(6.17,0,-.48,1.16,.76,.85,0x894d28);
  C(6.17,.76,-.48,.18,.51,gold);light(6.17,1.36,-.48,.2);
  for(let i=0;i<7;i++){
    const z=-13.7+i*3.03;
    facade(-22.12,z,2.83,2.55,1.57+random()*1.46,0,i%2?buff:ivory);
    tree(-20.21,z+.72,1.21,0,'palm');
  }
  for(let i=0;i<9;i++){
    const x=-10.44+3.91*i;
    const height=1.65+random()*1.05;
    facade(x,13.35,3.42,3.54,height,0,i%2?ivory:stone);
    if(i%2)cupola(x,height,13.35,.68,claret);
    else parapet(x,height,15.04,3.32);
    B(x,0,15.18,.63,1.19,.12,0x673721);
    tree(x,10.98,1+random()*.37,0,'palm');
  }
  for(let j=0;j<4;j++){
    stall(-1.3+j*2.64,7.7,[claret,turquoise,blue,gold][j]);
    stall(21.6,-4.71+j*2.5,j%2?claret:blue);
    tree(-11.58,-10+j*4.22,1.46,0,'palm');
    tree(14.7+j*2.47,8.7,1.46,0,'palm');
  }
  for(const x of [9,13,17])facade(x,6.62,3.5,3.24,2.1+random(),0,stone);
  fountain(2,4.86,1);
  pool(k,-1.01,9.8,6.3,.98);
  for(const x of [-10.6,-8.14])for(const z of [4.09,11.05])tree(x,z,1.45,0,'palm');
  for(let i=0;i<13;i++)B(-13.81,-.52,4.42+i*.285,2.65,.24,.26,0x8a532b);
  for(const z of [4.5,7.8])C(-15,-.81,z,.14,1.12,0x633923);
}

export function buildIsfahan(k){
  const {B,C,part,arcade,tree,cupola,facade,portal,stall,fountain,random,miniature}=k;
  const clay=0xbd643e, terracotta=0xcd8258;
  // A recessed iwan framed by geometric brick and glazed bands.
  function iwan(x,z,w,h,angle){
    function panel(u,y,v,width,height,depth,color){
      B(x+u*Math.cos(angle)+v*Math.sin(angle),y,z-u*Math.sin(angle)+v*Math.cos(angle),width,height,depth,color,angle);
    }
    panel(0,0,0,w,h,1,clay);
    for(const s of signs){
      panel(s*w*.437,0,.56,w*.085,h,.24,stone);
      panel(s*w*.363,0,.55,.105,h,.2,turquoise);
    }
    panel(0,0,.56,.66*w,h*.55,.12,shadow);
    for(let i=0;i<19;i++){
      const t=i/19;
      const width=.66*w*Math.sqrt(1-Math.pow(t,1.35));
      panel(0,h*(.55+.30*t),.56,width,h*.017,.12,shadow);
      for(const s of signs)panel(s*width/2,h*(.55+.30*t),.59,.16,h*.02,.19,stone);
    }
    panel(0,h*.9,.55,w,.32,.23,blue);
    for(let i=-5;i<=5;i++)panel(i*.078*w,h*.905,.69,.12,.16,.06,white);
  }
  // Two brick dome chambers and a walled courtyard with four iwans.
  B(10,0,-9.51,16.8,.1,12.58,stone);
  facade(10,-13.34,16.5,4.72,3.77,0,terracotta);
  cupola(10,3.78,-13,2.85,clay);
  facade(1.1,-9.34,5.31,5.39,3,0,terracotta);
  cupola(1.1,3,-9.34,2.43,clay);
  portal(1.1,-6.56,2.57,2.93);
  iwan(10,-10.83,4.96,5.87,0);
  for(const s of signs){
    B(10+s*7.52,.08,-7.15,1.74,2.24,7.68,terracotta);
    arcade(10+s*6.52,.12,-7.3,6,1.24,2.16,pi/2);
    arcade(10+s*4.58,.12,-10.72,3,1.38,2.28);
    arcade(10+s*4.58,.12,-3.68,3,1.38,1.93);
    iwan(10+s*6.15,-7.24,3.44,4.09,-s*pi/2);
    for(let i=0;i<5;i++)cupola(10+s*7.52,2.3,-4.3-i*1.48,.68,sand);
    for(let i=0;i<3;i++)part('box',10+s*(2.24+i*.68),.124,-7.41,.45,.019,.45,turquoise,pi/4);
  }
  iwan(10,-4.03,3.76,3.33,pi);
  facadeBand(k,10,2.74,-3.49,3.79,blue,white);
  portal(10,-3.29,3.17,2.72);
  pool(k,10,-7.4,3.34,2.72);
  // A slender cylindrical shaft. Bands of angled brick cast distinct shadows.
  const mx=-20,mz=-6;
  C(mx,0,mz,1.58,.43,stone);
  C(mx,.43,mz,1.29,1.4,clay);
  for(let j=0;j<9;j++){
    const r=1.18-.057*j,y=1.83+j*.86;
    C(mx,y,mz,r,.88,j%2?sand:terracotta);
    C(mx,y,mz,r+.05,.083,j%3?clay:blue);
    if(!miniature)for(let i=0;i<22;i++){
      const a=i*pi/11;
      part('box',mx+r*Math.sin(a),y+.46,mz+r*Math.cos(a),.13,.47,.085,i%2?stone:clay,a,0,i%2?.49:-.49);
    }
  }
  C(mx,9.56,mz,.9,.24,stone);C(mx,9.8,mz,.63,.65,clay);C(mx,10.45,mz,.72,.14,stone);
  // A brass armillary sphere symbolises the observatory, whose form is unknown.
  const ox=-11,oz=-11.24;
  C(ox,0,oz,4.11,.32,stone);C(ox,.32,oz,3.74,1.24,terracotta);
  C(ox,1.56,oz,3.89,.27,white);C(ox,1.83,oz,3.62,.11,blue);
  C(ox,1.94,oz,.89,.66,stone);
  for(const tilt of [0,.6,1.22])part('ring',ox,4.48,oz,2.03,2.03,2.03,gold,tilt,.27,0);
  part('ring',ox,4.48,oz,2.18,2.18,2.18,0xb97933,0,1.15,0);
  part('ball',ox,4.48,oz,.69,.69,.69,turquoise);
  for(let i=0;i<24;i++){
    const a=i*pi/12;
    B(ox+3.21*Math.sin(a),1.96,oz+3.21*Math.cos(a),.11,.064,.46,i%3?white:gold,a);
  }
  for(let i=0;i<7;i++)B(ox,0,-6.87-i*.22,2.37,(i+1)*.28,.31,stone);
  // A garden on both sides of the footpath leaves the travel lane clear.
  for(const z of [-1.78,4.62]){
    for(const x of [-2.28,4.41]){
      B(x,0,z,5.71,.13,2.34,0x658740);
      for(let i=-1;i<=1;i++)tree(x+i*1.86,z,1.12,.13,'pine');
      for(let i=0;i<19;i++)part('leaf',x-2.52+i*.28,.28,z+.86,.15,.19,.16,i%3?0xe3614b:gold);
    }
    pool(k,1.08,z,.84,2.56);
  }
  fountain(1.08,-.19,.94);
  for(const x of [-21,-11]){
    for(let i=0;i<3;i++)stall(x,-1.1+2.56*i,[brick,turquoise,blue][i]);
    for(const j of [-1,1])tree(x+1.77*j,1.84,1.08,0,'pine');
  }
  for(let j=0;j<6;j++){
    const z=-13.61+j*3.46;
    facade(21.2,z,3.78,2.97,2.04+random(),0,sand);
    tree(18.93,z+.59,1.07,0,'pine');
  }
  for(let i=0;i<9;i++){
    const x=-11.88+i*4.14;
    facade(x,14.25,3.81,2.55,1.25+random()*.91,0,i%3?terracotta:stone);
    tree(x-1.68,12.89,.87,0,'pine');
  }
  for(let i=0;i<3;i++){
    facade(-21+i*2.45,-13.4,2.15,3.5,2.11+i*.38,0,stone);
    stall(12.5+i*2.64,3.6,[turquoise,brick,blue][i]);
    facade(-4.37,-13.72+i*3.38,3.74,3.08,1.76+random(),0,terracotta);
  }
  for(const x of [-21,-19])tree(x,14,1.05,0,'pine');
  fountain(14.54,.43,1.33);
}
