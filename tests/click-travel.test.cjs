const test=require('node:test'),assert=require('node:assert/strict'),vm=require('node:vm'),load=require('./load-app.cjs');
function session(){const c=load('EpicMap/app.js');vm.runInContext('window.TRAVEL_TEST={send:requestGo2,toggle:setClickTravel,select:travelSelection,enabled:()=>clickTravel};',c);const a=c.window.EPICMAP;a.live.host=a.live.pinned='Alice';a.setCharPos('Alice',36640,'Beach');a.setCharPos('Bob',36652,'Watch');a.live.connected=true;a.live.travelToken='test-token';return{c,a,t:c.window.TRAVEL_TEST};}
test('Click travel is off by default and sends only a numeric destination to the selected character',async()=>{
 const{c,a,t}=session(),calls=[];c.fetch=async(url,options)=>{calls.push({url,options});return{ok:true,json:async()=>({ok:true})}};
 assert.equal(t.enabled(),false);t.select({type:'room',i:a.byId.get(36652)});assert.equal(calls.length,0);
 a.live.pinned='Bob';t.toggle(true);t.select({type:'room',i:a.byId.get(36652)});await new Promise(r=>setImmediate(r));
 assert.equal(calls.length,1);assert.equal(calls[0].url,'/api/go2');assert.equal(calls[0].options.method,'POST');assert.deepEqual(JSON.parse(calls[0].options.body),{room:36652,character:'Bob'});
 assert.equal(calls[0].options.headers['X-EpicMap-Token'],'test-token');
});
test('Duplicate clicks, invalid rooms and missing local connection send no extra requests',async()=>{
 const{c,a,t}=session();let calls=0,finish;c.fetch=()=>{calls++;return new Promise(resolve=>finish=resolve)};
 const pending=t.send(36652);assert.equal(await t.send(36640),false);assert.equal(calls,1);finish({ok:true,json:async()=>({ok:true})});await pending;
 assert.equal(await t.send('36652;kill all'),false);assert.equal(await t.send(99999999),false);
 a.live.travelToken=null;t.toggle(true);assert.equal(t.enabled(),false);assert.equal(await t.send(36652),false);assert.equal(calls,1);
});
test('Lich errors are shown and event pictures never invent a travel destination',async()=>{
 const{c,t}=session();let calls=0;c.fetch=async()=>{calls++;return{ok:false,json:async()=>({error:'go2 is already running'})}};
 assert.equal(await t.send(36652),false);assert.match(c.document.getElementById('toast').textContent,/already running/);
 t.toggle(true);t.select({type:'event',i:0});assert.equal(calls,1);
});
