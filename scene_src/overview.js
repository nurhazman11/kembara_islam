import * as T from 'three';
import { buildMap } from './model.js';

// One orthographic stage, in Flutter logical pixels. Each model has its own
// pivot so hovering or approaching it can change the viewing angle in 3D.
export function mountOverview(notify) {
  document.documentElement.style.background='transparent';
  document.body.style.background='transparent';
  const renderer=new T.WebGLRenderer({alpha:true,antialias:true,powerPreference:'low-power'});
  renderer.setPixelRatio(Math.min(2,devicePixelRatio));
  renderer.domElement.addEventListener('webglcontextlost',()=>notify('error'));
  document.body.append(renderer.domElement);
  const scene=new T.Scene();
  const camera=new T.OrthographicCamera(0,1,0,-1,.1,40000);
  camera.position.z=20000;
  const sun=new T.DirectionalLight(0xffecd4,2.15);
  sun.position.set(-4,7,3);
  scene.add(sun,new T.HemisphereLight(0xf4faff,0xdab9a0,1.61));

  const cities=Array.from({length:8},(_,id)=>{
    const pivot=new T.Group(), town=new T.Group();
    buildMap(town,id,true);
    const large=[1,2,3,4,7].includes(id);
    town.position.y=large?-1.6:-1.3;
    pivot.add(town);
    scene.add(pivot);
    const shadow=new T.Mesh(
      new T.PlaneGeometry(id===7?63:large?49:29,id===7?49:large?33:21),
      new T.MeshBasicMaterial({color:0x00181f,transparent:true,opacity:.56,depthWrite:false})
    );
    shadow.rotation.x=-Math.PI/2;
    shadow.position.set(.28,id===7?-3.4:-2.2,.5);
    town.add(shadow);
    return {pivot,shadow,large,hover:0};
  });

  let frame=0,layout=null,flight=null,focus=-1,lastTime=0;
  const request=()=>{if(!frame)frame=requestAnimationFrame(draw);};
  function resize(){
    renderer.setSize(innerWidth,innerHeight);
    request();
  }
  function draw(now){
    frame=0;
    if(!layout)return;
    const {w,h,d,points}=layout;
    camera.right=w;camera.bottom=-h;camera.updateProjectionMatrix();
    const delta=Math.min(48,now-lastTime);
    lastTime=now;
    const progress=flight ? T.MathUtils.smoothstep(now-flight.start,0,flight.ms) : 0;
    const t=flight?.reverse ? 1-progress : progress;
    cities.forEach(({pivot,shadow},i)=>{
      const selected=flight?.id===i;
      const city=cities[i];
      const target=focus===i?1:0;
      if(!flight && city.hover!==target){
        city.hover=T.MathUtils.lerp(city.hover,target,1-Math.exp(-delta/74));
        if(Math.abs(city.hover-target)<.005)city.hover=target;
        else request();
      }
      const [x,y]=points[i];
      const side=x>w/2?-1:1;
      const yaw=side*(.39-city.hover*.36);
      const scale=d/(i===7?60:city.large?44:26)*(1+.075*city.hover);
      const fly=selected?t:0;
      const away=flight&&!selected?T.MathUtils.smoothstep(t,0,.57):0;
      pivot.visible=away<1 && (selected || (x>-d&&x<w+d&&y>-d&&y<h+d));
      if(!pivot.visible)return;
      const lift=d*(.074+city.hover*.044);
      pivot.position.set(
        T.MathUtils.lerp(x,w/2,fly),
        -T.MathUtils.lerp(y-lift,flight?.center??0,fly),
        selected?5000:0
      );
      pivot.rotation.set(
        Math.PI/2-T.MathUtils.lerp(.92,city.large ? .92 : .78,fly),
        -T.MathUtils.lerp(yaw,-.185,fly),0,'XYZ'
      );
      pivot.scale.setScalar(T.MathUtils.lerp(scale,flight?.scale??scale,fly)*(1-away));
      shadow.material.opacity=.56*(1-t);
    });
    renderer.render(scene,camera);
    if(flight && progress<1)request();
  }
  function command(msg){
    if(typeof msg!=='string')return;
    if(msg.startsWith('layout:')){
      layout=JSON.parse(msg.slice(7));
    }else if(msg.startsWith('hover:')){
      focus=Number(msg.slice(6));
    }else if(msg.startsWith('enter:')){
      const path=JSON.parse(msg.slice(6));
      if(path.reverse){
        focus=-1;
        cities.forEach(city=>city.hover=0);
      }
      flight={...path,start:performance.now()+(path.delay??0)};
    }else if(msg==='reset'){
      flight=null;focus=-1;
      cities.forEach(city=>city.hover=0);
    }else return;
    request();
  }
  window.atlasCommand=command;
  addEventListener('message',e=>{
    if(e.source===parent && e.origin===location.origin)command(e.data);
  });
  addEventListener('resize',resize);
  addEventListener('pagehide',()=>{
    cancelAnimationFrame(frame);
    renderer.dispose();renderer.forceContextLoss();
  },{once:true});
  resize();
  notify('ready');
}
