/* Symbolic portal inset; never changes the original map database or travel routes. */
'use strict';
window.EpicEvents=(()=>{
  const definitions=[
    {id:'inquisitor',name:'The Inquisitor',place:'Brayern Isle / Nyessem',files:['Nyessem.png'],color:'#72d8f7',description:'A volcanic island within a perpetual mana storm leads through a portal to Nyessem, the extraplanar home of Lady Luari Maivaldius. Explore lantern-lit jungle paths, cliffside overlooks and the Inquisitor’s mysterious realm.',source:'https://gswiki.play.net/Category:The_Inquisitor'},
    {id:'duskruin',name:'Duskruin',place:'Bloodriven Village',files:['fest-duskruin-1503606263.png','fest-duskruin-1660957206.png'],color:'#ed9a79',description:'Bloodriven Village hosts the Duskruin arena, sewer exploration and heists. Combat, treasure hunting and shopping revolve around bloodscrip. The arena stands on the eastern side of the village.',source:'https://gswiki.play.net/Duskruin'},
    {id:'ebon-gate',name:'Ebon Gate',place:'Evermore Hollow / Naidem',files:['fest-naidem-part1-1696171838.png','fest-naidem-part2-1730328833.png','fest-ebon_gate-caligos_isle-1539222190.png'],color:'#c6a2f2',description:'Evermore Hollow lies in Naidem, a realm between death and the afterlife. Ebon Gate brings spectral surroundings, games, shops and soul shards. The original Caligos Isle map remains available below as a legacy venue.',source:'https://gswiki.play.net/Category:Evermore_Hollow'},
    {id:'rumor-woods',name:'Rumor Woods',place:'Woods / Summit Academy',files:['fest-RW2026.png','Spire_Grounds_5117.png','fest-foxhunt-1654928999.jpg','fest-pixiehunt-1654910951.png'],color:'#9fd99b',description:'A woodland festival of jousting, mounts and character customizations. The grounds incorporate Summit Academy and Sylinar’s Spire, with woodland hunts and shops among the event activities.',source:'https://gswiki.play.net/Category:Rumor_Woods'},
    {id:'lumnis',name:'Trials of Lumnis',place:'Needle of Pentas / Liabo',files:['fest-Rings of Lumnis 2022-1649952041.png'],color:'#edd287',description:'From the Needle of Pentas on Ornath, five teleportation disks lead to trials on Liabo: Planar, Spiritual, Elemental, Chaos and Order. Scholar’s cards grant entries, with progress applied to the Brooch of Lumnis.',source:'https://gswiki.play.net/Trials_of_Lumnis'},
    {id:'reim',name:'Reim',place:'Settlement / Fortress',files:['imt-reim-town_and_fortress-1676820399.png','imt-Reim-1260914759.png'],color:'#87c8bc',description:'An instanced undead quest through an abandoned settlement and fortress, progressing from township and approach to royal wings and treasury. Reim uses its own entry system and ethereal scrip; Fortress Defense is another activity.',source:'https://gswiki.play.net/Settlement_of_Reim'}
  ];
  // World-art pixels, multiplied by K by the viewer. This is an inset, not geography.
  const bounds={x:704,y:588,w:312,h:186};
  const events=definitions.map((e,i)=>{
    const x=bounds.x+9+(i%3)*99,y=bounds.y+31+Math.floor(i/3)*73;
    return {...e,x,y,w:95,h:66,anchor:[x+47.5,y+43],art:'events/'+e.id+'.png'};
  });
  function buildIndex(images){
    const direct=new Map();
    images.forEach((im,i)=>{const e=events.find(e=>e.files.includes(im.f));if(e)direct.set(i,e);});
    const index=new Map(direct);
    images.forEach((_,i)=>{const seen=new Set();let p=i;while(p>=0&&images[p]&&!seen.has(p)){if(direct.has(p)){index.set(i,direct.get(p));break;}seen.add(p);p=images[p].parent;}});
    return index;
  }
  return{events,bounds,buildIndex};
})();
