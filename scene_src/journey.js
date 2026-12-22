import * as T from 'three';

// The same waypoints drive the yellow lane in model.js and the walking rig.
export function createJourney(scene,route,pins,camera,controls,notify,request){
  const {path,checkpoints,terrain}=route;
  const last=checkpoints.length-1;
  pins = pins.slice(0, checkpoints.length); // Exclude clue buttons added later.
  const avatar=makeRafi();
  scene.add(avatar.root);
  const shadow=new T.Mesh(new T.CircleGeometry(.5,24),
    new T.MeshBasicMaterial({color:0x4c280b,transparent:true,opacity:.28,depthWrite:false}));
  shadow.rotation.x=-Math.PI/2;
  scene.add(shadow);

  const colors=[0xf8af26,0x13be99,0x35595d];
  const markers=checkpoints.map((j)=>{
    const [x,z]=path[j],y=terrain(x,z);
    const ring=new T.Mesh(new T.TorusGeometry(.62,.085,8,32),new T.MeshBasicMaterial());
    ring.rotation.x=Math.PI/2;
    ring.position.set(x,y+.24,z);
    scene.add(ring);
    return ring;
  });
  let walk=null,done=0,position=0;
  function place(x,z,angle,phase=0,amount=0){
    const y=terrain(x,z);
    const lift=markers.some(m=>Math.hypot(m.position.x-x,m.position.z-z) < .54) ? .23 : .085;
    shadow.position.set(x,y+lift+.006,z);
    avatar.root.position.set(x,y+lift,z);
    avatar.root.rotation.y=angle;
    avatar.pose(phase,amount);
  }
  function updatePins(){
    pins.forEach((el,i)=>{
      const active=i===done+1 || (i===0 && done===0);
      const passed=i<=done;
      el.className='pin cp '+(active?'active':passed?'passed':'locked');
      const title=i===0?(position===0?'Mula':route.startLabel??(route.angles?'Jeti':'Pintu')):'CP '+i+' · '+el.dataset.label;
      el.textContent=(i===0?'':passed?'✓ ':'')+title;
      markers[i].material.color.set(colors[active?0:passed?1:2]);
      el.setAttribute('aria-label',title+(active?'':passed?', selesai':', terkunci'));
    });
  }
  function sync(completed,current){
    if(completed<0||completed>last||current<0||current>Math.min(last,completed+1))return;
    walk=null; controls.enabled=true;
    done=completed;position=current;
    const [x,z]=path[checkpoints[position]];
    place(x,z,-.3);updatePins();request();
  }
  function start(cp){
    if(walk || cp>done+1 || cp>last)return;
    // Preserve each drawn spline, even when walking the route in reverse.
    // Revisiting the current stop includes a short walk out and back.
    const same=cp===position, from=same?cp-1:Math.min(cp,position);
    const curve=new T.CurvePath();
    for(let i=from;i<Math.max(cp,position);i++){
      const leg=path.slice(checkpoints[i],checkpoints[i+1]+1);
      curve.add(new T.CatmullRomCurve3(leg.map(([x,z])=>new T.Vector3(x,0,z))));
    }
    const length=curve.getLength();
    const distance=same?Math.min(length,2.5)*2:length;
    const reversed=cp<position;
    walk={cp,curve,distance,same,reversed,length,start:performance.now(),
      ms:T.MathUtils.clamp(distance*(route.angles?245:310),1250,7900),
      cameraStart:controls.target.clone(),zoom:camera.zoom,
      polar:controls.getPolarAngle(),yaw:controls.getAzimuthalAngle(),
      reduced:matchMedia('(prefers-reduced-motion: reduce)').matches};
    controls.enabled=false;
    request();
  }
  function step(now){
    if(!walk)return;
    const w=walk;
    const elapsed=Math.max(0,now-w.start);
    const t=w.reduced?1:T.MathUtils.clamp((elapsed-350)/w.ms,0,1);
    const u=w.same ? 1-Math.min(t,1-t)*w.distance/w.length : w.reversed ? 1-t : t;
    const at=w.curve.getPoint(u);
    const dir=w.curve.getTangent(u);
    if(w.reversed || (w.same && t<.5))dir.negate();
    const amount=Math.min(1,t*10,(1-t)*10);
    const yaw=Math.atan2(dir.x,dir.z);
    const turn=T.MathUtils.smoothstep(t,.88,1);
    const delta=Math.atan2(Math.sin(-.3-yaw),Math.cos(-.3-yaw));
    place(at.x,at.z,yaw+turn*delta,t*w.distance*Math.PI*1.32,amount);
    if(!w.reduced){
      const blend=T.MathUtils.smoothstep(elapsed,0,630);
      controls.target.lerpVectors(w.cameraStart,avatar.root.position,blend);
      controls.target.y+=.85*blend;
      const angle=route.angles?.[w.cp-1]??(w.cp===1?-.76:-.22);
      const goal=angle+Math.PI*2*Math.round((w.yaw-angle)/(Math.PI*2));
      const lift=T.MathUtils.smoothstep(route.overhead?.(at.x,at.z)??0,0,1);
      const polar=T.MathUtils.lerp(w.cp===1 ? .81 : .97,.4,lift);
      camera.position.setFromSpherical(new T.Spherical(52,T.MathUtils.lerp(w.polar,polar,blend),
        T.MathUtils.lerp(w.yaw,goal-angle*lift,blend))).add(controls.target);
      camera.zoom=T.MathUtils.lerp(w.zoom,route.angles?Math.min(7,camera.right/6.9):innerWidth<innerHeight?3.45:2.85,blend);
      camera.updateProjectionMatrix();controls.update();
    }
    if(w.reduced||elapsed>=w.ms+870){
      sync(done,w.cp);notify('arrive:'+w.cp);
    }else request();
  }
  function command(msg){
    if(msg.startsWith('sync:')){
      const fields=msg.match(/^sync:([0-9]):([0-9])$/);
      if(fields)sync(+fields[1],+fields[2]);
      return true;
    }
    if(/^walk:[1-9]$/.test(msg)){start(Number(msg.at(-1)));return true;}
    return false;
  }
  pins.forEach((el,i)=>{
    el.dataset.label=el.textContent;
    el.onclick=()=>{if(!walk)notify('pin:'+i);};
  });
  sync(0,0);
  return {step,command,get moving(){return !!walk;},
    offset:i=>i===position?2.22:.78};
}

function makeRafi(){
  const root=new T.Group();
  const body=new T.Group();
  root.add(body);
  const ball=new T.SphereGeometry(1,16,12);
  const cylinder=new T.CylinderGeometry(1,1,1,20);
  const cube=new T.BoxGeometry();
  const skin=0xb86c3a, jacket=0x068077, boots=0x4f3025, cloth=0xff7525;
  const mesh=(parent,g,c,x,y,z,a,b,d)=>{
    const part=new T.Mesh(g,new T.MeshStandardMaterial({color:c,roughness:.85}));
    part.position.set(x,y,z);part.scale.set(a,b,d);
    parent.add(part);return part;
  };
  const limbs=[];
  mesh(body,ball,jacket,0,.92,0,.36,.49,.245);
  mesh(body,cube,0x793c23,0,.95,-.28,.54,.58,.28);
  mesh(body,cube,0xcc7333,0,1.08,-.435,.55,.19,.04);
  mesh(body,cube,0xffce57,0,1,-.464,.12,.13,.04);
  mesh(body,cylinder,cloth,0,1.23,0,.345,.145,.30);
  mesh(body,ball,0x3b231a,0,1.54,-.04,.36,.35,.34);
  mesh(body,ball,skin,0,1.5,.075,.347,.32,.303);
  mesh(body,ball,skin,0,1.46,.372,.055,.041,.039);
  mesh(body,cylinder,0x995523,0,1.76,0,.56,.064,.54);
  mesh(body,cylinder,0xefaf4a,0,1.8,0,.56,.055,.54);
  mesh(body,ball,0xf4b558,0,1.85,0,.372,.242,.357);
  mesh(body,cylinder,0x793f23,0,1.865,0,.38,.09,.362);
  for(const s of [-1,1]){
    mesh(body,ball,0x2d1816,s*.133,1.55,.355,.033,.047,.026);
    mesh(body,ball,skin,s*.33,1.48,0,.063,.088,.068);
    mesh(body,cube,boots,s*.2,1.073,.171,.067,.38,.067);
    const arm=new T.Group(),leg=new T.Group(),knee=new T.Group();
    arm.position.set(s*.348,1.139,0);leg.position.set(s*.152,.645,0);
    knee.position.y=-.28;
    body.add(arm,leg);leg.add(knee);
    mesh(arm,ball,jacket,0,-.15,0,.116,.248,.126);
    mesh(arm,ball,skin,0,-.398,.055,.091,.145,.099);
    mesh(leg,cylinder,0x4e4037,0,-.135,0,.121,.32,.127);
    mesh(knee,cylinder,boots,0,-.121,0,.111,.31,.114);
    mesh(knee,ball,boots,0,-.265,.066,.125,.098,.186);
    limbs.push({s,arm,knee,leg});
  }
  return {root,pose:(phase,strength)=>{
    body.position.y=.048*strength*Math.sin(phase)**2;
    body.rotation.y=.12*strength*Math.cos(phase);
    for(const {s,arm,knee,leg} of limbs){
      const swing=Math.sin(phase)*s*strength;
      leg.rotation.x=-swing*.59;
      knee.rotation.x=Math.max(0,Math.cos(phase)*s)*.69*strength;
      arm.rotation.x=swing*.62-.12;
    }
  }};
}
