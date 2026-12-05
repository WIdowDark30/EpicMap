const test=require('node:test'),assert=require('node:assert/strict'),vm=require('node:vm');
const load=require('./load-app.cjs');
function session(){const ctx=load('EpicMap/app.js');vm.runInContext('window.EVENT_TEST={area:()=>A,setZoom:z=>A.z=z};',ctx);const api=ctx.window.EPICMAP;api.live.host=api.live.pinned='Vaelzhar';return{ctx,api,area:ctx.window.EVENT_TEST,dialog:ctx.document.getElementById('areaDlg')}}
test('Follow opens Nyessem for Brayern Isle and follows the logged route',()=>{
 const{ctx,api,area,dialog}=session();api.setCharPos('Vaelzhar',36640,'Beach');api.setFollow(true);ctx.flushFrames();assert.equal(dialog.open,true);assert.equal(area.area().im.label,'Nyessem');area.setZoom(.85);
 for(const id of [36643,36651,36650,36649,36652]){api.setCharPos('Vaelzhar',id,'Route');const r=api.rooms[api.byId.get(id)];assert.equal(area.area().focus,id);assert.equal(area.area().x,r.c[0]);assert.equal(area.area().y,r.c[1]);assert.equal(area.area().z,.85)}
 assert.match(ctx.document.getElementById('followStatus').textContent,/Local map: Nyessem/);
});
test('Other characters do not steal event follow; closing respects browsing until Follow is clicked',()=>{
 const{ctx,api,area,dialog}=session();api.setCharPos('Vaelzhar',36640,'Beach');api.setFollow(true);ctx.flushFrames();api.setCharPos('Zhavok',36652,'Watch');assert.equal(area.area().focus,36640);
 ctx.document.getElementById('areaClose').onclick();api.setCharPos('Vaelzhar',36643,'Beach');assert.equal(dialog.open,false);api.setFollow(true);ctx.flushFrames();assert.equal(dialog.open,true);assert.equal(area.area().focus,36643);
});
test('Unmapped rooms remain listed and leaving an event resumes world follow',()=>{
 const{ctx,api,dialog}=session();api.setCharPos('Vaelzhar',36652,'Watch');api.setFollow(true);ctx.flushFrames();const normal=api.rooms.find(r=>r.xy&&!r.ax);api.setCharPos('Vaelzhar',normal.id,normal.t);assert.equal(dialog.open,false);assert.equal(api.viewDestination().x,normal.xy[0]);
 api.setCharPos('Vaelzhar',9999999,'New event');assert.match(ctx.document.getElementById('followStatus').textContent,/no map coordinates yet/);assert.equal(api.live.chars.get('Vaelzhar').pos,null);
});
