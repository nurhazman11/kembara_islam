import * as T from 'three';
import { OrbitControls } from 'three/examples/jsm/controls/OrbitControls.js';
import { buildMap } from './model.js';

const notify = event => {
  if (window.AtlasChannel) window.AtlasChannel.postMessage(event);
  else if (parent !== window) parent.postMessage('atlas:'+event, location.origin);
};
let active = false;
window.startAtlas = function(id) {
  if(active || !Number.isInteger(id) || id < 0 || id > 7) return;
  active = true;
  try {mount(id);} catch(err) {console.error(err);notify('error');}
};
function mount(id){
  const renderer=new T.WebGLRenderer({antialias:true,alpha:true,powerPreference:'low-power'});
  renderer.setPixelRatio(Math.min(2,devicePixelRatio));
  renderer.shadowMap.enabled=true;renderer.shadowMap.type=T.PCFSoftShadowMap;
  renderer.shadowMap.autoUpdate=false;renderer.shadowMap.needsUpdate=true;
  const surface=renderer.domElement;
  surface.addEventListener('webglcontextlost',()=>notify('error'));
  document.body.append(surface);
  const scene=new T.Scene(), night=id===6;
  const hemi=new T.HemisphereLight(night?0xbfdcff:0xfff6ef,0xe4b094,night?1.36:1.68);
  scene.add(hemi);
  const sun=new T.DirectionalLight(night?0xffc794:0xffefd6,night?1.66:2.04);
  sun.position.set(-13,24,12);sun.castShadow=true;
  Object.assign(sun.shadow.camera,{top:20,bottom:-20,left:-20,right:20,near:1,far:70});
  sun.shadow.mapSize.set(1536,1536);sun.shadow.bias=-.00035;sun.shadow.normalBias=.032;
  scene.add(sun);
  const {points,labels}=buildMap(scene,id);
  const camera=new T.OrthographicCamera(-1,1,1,-1,.1,180);
  const controls=new OrbitControls(camera,surface);
  controls.minPolarAngle=.16;controls.maxPolarAngle=1.29;
  controls.minZoom=.56;controls.maxZoom=6;
  controls.enableDamping=false;controls.screenSpacePanning=false;
  controls.zoomToCursor=true;controls.rotateSpeed=.57;
  const pins=labels.map((label,i)=>{
    const el=document.createElement('button');el.className='pin';
    el.textContent=(i===2?'★ ':'')+label;
    el.onclick=()=>command('place'+i);
    document.getElementById('tags').append(el);return el;
  });
  const pos=new T.Vector3();
  let frame=0,flight=null,showPins=true;
  function request(){if(!frame)frame=requestAnimationFrame(draw);}
  function draw(now){
    frame=0;
    if(flight){
      const f=flight, t=Math.min(1,(now-f.start)/f.ms), k=t*t*(3-2*t);
      controls.target.lerpVectors(f.origin,f.target,k);
      const angle=new T.Spherical(52,T.MathUtils.lerp(f.polar,f.goalPolar,k),T.MathUtils.lerp(f.yaw,f.goalYaw,k));
      camera.position.setFromSpherical(angle).add(controls.target);
      camera.zoom=T.MathUtils.lerp(f.scale,f.zoom,k);camera.updateProjectionMatrix();
      controls.update();if(t===1)flight=null;else request();
    }
    renderer.render(scene,camera);
    const rects=[];
    for(let i=2;i>=0;i--){
      const el=pins[i];
      pos.copy(points[i]).project(camera);
      const x=(pos.x+1)*innerWidth/2,y=(1-pos.y)*innerHeight/2;
      const w=el.offsetWidth,h=el.offsetHeight;
      const l=Math.max(4,Math.min(innerWidth-w-4,x-w/2));
      let top=Math.max(4,y-h-9);
      for(const r of rects) if(l<r.right+4 && l+w>r.left-4 && top<r.bottom+3 && top+h>r.top-3)top=r.top-h-5;
      el.style.visibility=(!showPins||top<0||Math.abs(pos.x)>1||Math.abs(pos.y)>1)?'hidden':'visible';
      if(el.style.visibility==='visible')rects.push({left:l,right:l+w,top,bottom:top+h});
      el.style.transform='translate('+Math.round(l)+'px,'+Math.round(top)+'px)';
    }
  }
  function resize(){
    const aspect=innerWidth/Math.max(innerHeight,1);
    const width=Math.max(34,Math.min(2.6,aspect)*25);
    Object.assign(camera,{left:-width/2,right:width/2,top:width/aspect/2,bottom:-width/aspect/2});
    camera.updateProjectionMatrix();renderer.setSize(innerWidth,innerHeight);request();
  }
  const home=new T.Vector3(0,1.3,0);
  function command(msg){
    if(msg==='pins'){showPins=!showPins;request();return;}
    if(msg==='pause'){flight=null;return;}
    const yaw=controls.getAzimuthalAngle(),polar=controls.getPolarAngle();
    const f={start:performance.now(),ms:360,origin:controls.target.clone(),target:controls.target.clone(),yaw,polar,scale:camera.zoom,goalPolar:polar,goalYaw:yaw,zoom:camera.zoom};
    switch(msg){
      case 'in':case 'out': f.zoom=T.MathUtils.clamp((flight?.zoom??camera.zoom)*(msg==='in'?1.35:1/1.35),.56,6);break;
      case 'left':case 'right':f.goalYaw+=msg==='left'?-.65:.65;break;
      case 'home':f.target.copy(home);f.goalPolar=.78;f.goalYaw=-.185+2*Math.PI*Math.round((yaw+.185)/(2*Math.PI));f.zoom=1;f.ms=620;break;
      case 'place0':case 'place1':case 'place2':
        f.target.copy(points[Number(msg.at(-1))]);f.zoom=innerWidth<innerHeight?2.55:2.15;f.goalPolar=.75;f.ms=720;break;
      default:return;
    }
    if(matchMedia('(prefers-reduced-motion: reduce)').matches) f.ms=1;
    flight=f;request();
  }
  window.atlasCommand=command;
  addEventListener('message',e=>{if(e.source===parent&&e.origin===location.origin&&typeof e.data==='string')command(e.data)});
  controls.target.copy(home);
  camera.position.setFromSpherical(new T.Spherical(52,.58,.24)).add(home);
  camera.zoom=.71;controls.update();
  controls.addEventListener('start',()=>{flight=null;});
  controls.addEventListener('change',()=>{
    const delta=controls.target.clone();
    controls.target.clamp(new T.Vector3(-14,0,-10),new T.Vector3(14,5,10));
    camera.position.sub(delta.sub(controls.target));request();
  });
  window.addEventListener('resize',resize);
  window.addEventListener('pagehide',()=>{cancelAnimationFrame(frame);controls.dispose();renderer.dispose();renderer.forceContextLoss();},{once:true});
  resize();command('home');draw(performance.now());notify('ready');
}
const city=new URLSearchParams(location.search).get('city');
if(city!==null)window.startAtlas(Number(city));
