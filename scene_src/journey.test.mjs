import { test } from 'node:test';
import assert from 'node:assert/strict';
import * as T from 'three';
import { createJourney } from './journey.js';
import { nileRoutes, citadelHeight } from './nile.js';
import { easternRoutes } from './eastern.js';

import { damascusRoute } from './damascus.js';

globalThis.matchMedia = () => ({matches:false});
for (const [id,route] of Object.entries({0:damascusRoute,...easternRoutes,...nileRoutes})){
  test('Walk and replay in city '+id,()=>{
    const calls=[];
    const scene=new T.Scene();
    const pins=route.labels.map(textContent=>({textContent,dataset:{},setAttribute(){}}));
    const camera=new T.OrthographicCamera(-28,28,18,-18,.1,180);
    const controls={target:new T.Vector3(),update(){},getPolarAngle:()=>.92,getAzimuthalAngle:()=>-.185};
    const rig=createJourney(scene,{...route,terrain:id==="5"?citadelHeight:()=>0},pins,camera,controls,event=>calls.push(event),()=>{});
    function walk(done,from,to){
      rig.command('sync:'+done+':'+from);
      const start=performance.now();
      rig.command('walk:'+to);
      assert.ok(rig.moving);
      assert.equal(controls.enabled,false);
      rig.step(start+640);
      const first=controls.target.clone();
      rig.step(start+980);
      assert.ok(first.distanceTo(controls.target)>.1);
      assert.equal(calls.length,0);
      rig.step(start+9400);
      assert.equal(rig.moving,false);
      assert.equal(controls.enabled,true);
      assert.deepEqual(calls.splice(0),['arrive:'+to]);
      const [x,z]=route.path[route.checkpoints[to]];
      assert.ok(Math.hypot(x-controls.target.x,z-controls.target.z)<.001);
      assert.equal(pins.filter(p=>p.textContent.startsWith('✓')).length,done);
    }
    rig.command('walk:4');
    assert.equal(rig.moving,false);
    for(let cp=1;cp<=5;cp++)walk(cp-1,cp-1,cp);
    walk(2,3,1);
    walk(2,1,3);
    walk(5,5,1);
    walk(5,1,1);
    walk(5,1,5);
  });
}
