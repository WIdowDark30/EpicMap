const test=require('node:test'),assert=require('node:assert/strict');
const fs=require('node:fs'),vm=require('node:vm'),load=require('./load-app.cjs');
function session(){const c=load('EpicMap/app.js'),a=c.window.EPICMAP;a.live.host=a.live.pinned='Vaelzhar';return{c,a};}
test('Every event map has a finite inset anchor and a packaged illustration; mainland data stays unchanged',()=>{
 const{c,a}=session(),guide=c.window.EpicEvents,index=guide.buildIndex(c.window.GS4MAP.images);
 assert.equal(guide.events.length,6);
 for(const e of guide.events){
  assert.ok(fs.statSync('EpicMap/'+e.art).size>0);
  const maps=[...index].filter(([,v])=>v===e).map(([i])=>i);assert.ok(maps.length);
  for(const im of maps){const r=a.rooms.find(r=>r.im===im);if(!r)continue;const before=JSON.stringify(r);a.setCharPos('Vaelzhar',r.id,r.t);const ch=a.live.chars.get('Vaelzhar');assert.equal(ch.event.id,e.id);assert.ok(ch.pos.every(Number.isFinite));assert.deepEqual(Array.from(ch.pos),Array.from(e.anchor,v=>v*40));assert.equal(JSON.stringify(r),before);}
 }
 const normal=a.rooms.find(r=>r.xy&&!index.has(r.im));a.setCharPos('Vaelzhar',normal.id,normal.t);assert.equal(a.live.chars.get('Vaelzhar').event,null);assert.deepEqual(a.live.chars.get('Vaelzhar').pos,normal.xy);
 assert.equal(index.has(271),false,'Do not relocate Ornath itself into the event guide');
});
test('Close and Escape immediately reveal the event dot, without requiring another room update',()=>{
 for(const escape of [false,true]){const{c,a}=session();a.setCharPos('Vaelzhar',36652,'Watch');a.setFollow(true);c.flushFrames();const dialog=c.document.getElementById('areaDlg');assert.equal(dialog.open,true);
  if(escape){dialog.dispatch('cancel');dialog.close();}else c.document.getElementById('areaClose').onclick();
  assert.equal(dialog.open,false);assert.ok(a.live.chars.get('Vaelzhar').pos.every(Number.isFinite));assert.ok(a.viewDestination().x>28000);assert.ok(a.viewDestination().y>23000);
  a.setCharPos('Vaelzhar',36649,'Jungle');assert.equal(dialog.open,false);a.setFollow(true);assert.equal(dialog.open,true);
 }
});
test('Event pictures have searchable details and open the correct original maps',()=>{
 const{c,a}=session();a.select({type:'event',i:0},false);const html=c.document.getElementById('detail').innerHTML;
 assert.match(html,/Brayern Isle/);assert.match(html,/data-area="278"/);assert.match(html,/https:\/\/gswiki.play.net/);
 vm.runInContext('doSearch("Inquisitor")',c);assert.match(c.document.getElementById('results').innerHTML,/paid event/);
});
test('Dismissal remains active when crossing between local maps of the same event',()=>{
 const{c,a}=session(),images=c.window.GS4MAP.images;
 const first=images.findIndex(im=>im.f==='fest-naidem-part1-1696171838.png'),second=images.findIndex(im=>im.f==='fest-naidem-part2-1730328833.png');
 const r=a.rooms.find(r=>r.im===first&&r.c),q=a.rooms.find(r=>r.im===second&&r.c);assert.ok(r&&q);
 a.setCharPos('Vaelzhar',r.id,r.t);a.setFollow(true);c.flushFrames();c.document.getElementById('areaClose').onclick();a.setCharPos('Vaelzhar',q.id,q.t);
 assert.equal(c.document.getElementById('areaDlg').open,false);assert.equal(a.live.chars.get('Vaelzhar').event.id,'ebon-gate');
});
