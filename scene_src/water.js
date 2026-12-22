import * as T from 'three';

// A decorative water surround beyond the river banks. Keep it out of atlas
// thumbnails and out of the city RNG so landmarks stay identical at both scales.
export function waterHorizon(scene,id){
  const canvas=document.createElement('canvas');
  canvas.width=canvas.height=1536;
  const c=canvas.getContext('2d');
  c.scale(10,10);c.translate(76.8,76.8);
  const deep=id===6?'#091838':id===4?'#102f54':'#07364d';
  const sea=c.createRadialGradient(0,0,14,0,0,64);
  sea.addColorStop(0,id===6?'#266e94':id===3?'#289e99':'#2194a0');
  sea.addColorStop(.38,id===6?'#193864':id===4?'#166282':'#116b7b');
  sea.addColorStop(1,deep);
  c.fillStyle=sea;c.fillRect(-77,-77,154,154);
  let state=473+id;
  const random=()=>(state=Math.imul(state,16807)>>>0)/4294967296;
  // Narrow foam bands meet the cut stone quay, broken into short dashes.
  for(let i=0;i<29000;i++){
    const x=random()*154-77,z=random()*154-77;
    const d=Math.max(Math.abs(x)-24,Math.abs(z)-16);
    c.strokeStyle=d<2.5?'#9ef4d755':random()>.4?'#b4faff36':'#001e4140';
    c.lineWidth=.028+random()*.064;
    c.beginPath();c.moveTo(x,z);
    c.quadraticCurveTo(x+.23,z+.11,x+.22+random()*.9,z);
    c.stroke();
  }
  for(let i=0;i<9;i++){
    const a=.2+i*.19;
    c.strokeStyle=i<3?'#dcffed91':'#87eff44d';
    c.setLineDash([.2+random()*1.7,.45+random()*.48]);
    c.lineWidth=.085;
    c.strokeRect(-24-a,-16-a,48+2*a,32+2*a);
  }
  const map=new T.CanvasTexture(canvas);map.colorSpace=T.SRGBColorSpace;map.anisotropy=4;
  const seaMesh=new T.Mesh(new T.PlaneGeometry(153.6,153.6),new T.MeshBasicMaterial({map}));
  seaMesh.rotation.x=-Math.PI/2;seaMesh.position.y=-.72;
  scene.add(seaMesh);
  scene.background=new T.Color(deep);
}
