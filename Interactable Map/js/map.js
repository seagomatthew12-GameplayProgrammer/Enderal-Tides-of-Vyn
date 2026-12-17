/* Offline-capable map: no external scripts, tile servers, fonts, or API keys. */
(() => {
  'use strict';
  const $ = id => document.getElementById(id);
  const locations = window.ENDERAL_LOCATIONS;
  const map = $('map'), world = $('world'), tooltip = $('tooltip');
  const symbols = {'City':'♜','Town':'⌂','Settlement':'⌂','Farm':'⌂','Shack':'⌂','Cave':'◭','Mine':'⚒','Ruins':'▥','Pyrean Ruin':'▥','Fort':'♜','Stronghold':'♜','Tower':'♜','Lighthouse':'♜','Myrad Tower':'⚑','Camp':'△','Docks':'⚓','Shipwreck':'⚓','Mill':'✣','Shrine':'✦','Altar':'✦','Grove':'♧','Clearing':'♧','Tavern':'⌂','Dragon Lair':'♆','Pass':'⋀','Barracks':'♜','Doomstone':'♧','Landmark':'◇'};
  const groups = {
    settlements: {label:'Settlements', color:'#f3cd81', categories:['City','Town','Settlement','Farm','Shack','Tavern','Barracks']},
    depths: {label:'Caves & mines', color:'#b8a9e4', categories:['Cave','Mine']},
    ruins: {label:'Ruins & forts', color:'#e9a28b', categories:['Ruins','Pyrean Ruin','Fort','Stronghold','Tower','Lighthouse']},
    routes: {label:'Travel & coast', color:'#8bd2e2', categories:['Myrad Tower','Docks','Shipwreck','Pass','Mill']},
    wilds: {label:'Wilderness & sites', color:'#b2d493', categories:[]}
  };
  const groupFor = category => Object.values(groups).find(g=>g.categories.includes(category)) || groups.wilds;
  for (const g of Object.values(groups)) {
    const item=document.createElement('li'), dot=document.createElement('span');
    dot.className='legend-dot';dot.style.backgroundColor=g.color;dot.setAttribute('aria-hidden','true');
    item.append(dot,document.createTextNode(g.label));$('marker-legend').append(item);
  }
  let visited;
  try { const saved = JSON.parse(localStorage.getItem('tov-atlas-visited') || '[]'); visited = new Set(Array.isArray(saved) ? saved.filter(x=>typeof x==='string') : []); } catch { visited = new Set(); }
  let scale=1, minScale=.2, x=0, y=0, selected=null, hover=null, drag=null;
  const markers = new Map();
  if (!Array.isArray(locations) || !locations.length) { $('map-error').hidden=false; $('map-error').textContent='Location data could not load. Keep data/locations.js beside the other project files.'; return; }
  $('data-note').textContent=`${locations.length} locations · Approximate paper-map positions`;
  const element = (tag, text, className) => {const el=document.createElement(tag); if(text) el.textContent=text; if(className) el.className=className; return el;};
  function draw() {
    const w=map.clientWidth,h=map.clientHeight;
    x=Math.min(w-60,Math.max(60-1331*scale,x)); y=Math.min(h-60,Math.max(60-1080*scale,y));
    world.style.transform=`translate(${x}px,${y}px) scale(${scale})`;
    world.style.setProperty('--inverse-scale',1/scale);
    $('zoom-level').textContent=`${Math.round(scale/minScale*100)}%`;
    if(hover) positionTooltip(hover);
  }
  function fit() { minScale=Math.min(map.clientWidth/1331,map.clientHeight/1080)*.96; scale=minScale; x=(map.clientWidth-1331*scale)/2; y=(map.clientHeight-1080*scale)/2; hideTooltip(); draw(); }
  function zoom(factor,cx=map.clientWidth/2,cy=map.clientHeight/2) { const next=Math.max(minScale,Math.min(minScale*12,scale*factor)); x=cx-(cx-x)*next/scale; y=cy-(cy-y)*next/scale; scale=next;draw(); }
  function hideTooltip() {if(hover)markers.get(hover.id)?.removeAttribute('aria-describedby');tooltip.hidden=true; hover=null;}
  function positionTooltip(p) {
    const px=x+p.x*scale,py=y+p.y*scale;
    const w=tooltip.offsetWidth,h=tooltip.offsetHeight;
    tooltip.style.left=`${Math.max(8,Math.min(map.clientWidth-w-8,px-w/2))}px`;
    tooltip.style.top=`${Math.max(8,Math.min(map.clientHeight-h-38,py>h+32?py-h-18:py+20))}px`;
  }
  function showTooltip(p) {
    hideTooltip();
    hover=p;tooltip.replaceChildren(element('span',p.category.toUpperCase(),'eyebrow'),element('strong',p.name),element('p',p.description));
    tooltip.hidden=false;positionTooltip(p);markers.get(p.id).setAttribute('aria-describedby','tooltip');
  }
  function closeDetail(){selected=null;$('detail').hidden=true;for(const m of markers.values())m.classList.remove('selected');}
  function select(p,center=false) {
    selected=p;hideTooltip();for(const [id,m] of markers)m.classList.toggle('selected',id===p.id);
    $('detail-type').textContent=p.category.toUpperCase();$('detail-name').textContent=p.name;$('detail-description').textContent=p.description;
    $('wiki-link').href=`https://wiki.en.sureai.net/index.php?search=${encodeURIComponent('Enderal:'+p.name)}&title=Special:Search`;
    $('mark-visited').textContent=visited.has(p.id)?'✓ Visited · mark as unvisited':'Mark as visited';
    $('mark-visited').setAttribute('aria-pressed',String(visited.has(p.id)));$('detail').hidden=false;
    if(center) {scale=Math.max(scale,minScale*3);x=map.clientWidth*.42-p.x*scale;y=map.clientHeight*.42-p.y*scale;draw();}
    if(window.matchMedia('(max-width:650px)').matches) setSidebar(false);
  }
  for(const p of locations){
    const marker=element('button',symbols[p.category]||'◇','marker');marker.type='button';marker.style.left=p.x+'px';marker.style.top=p.y+'px';marker.dataset.id=p.id;marker.setAttribute('aria-label',p.name);
    marker.addEventListener('mouseenter',()=>showTooltip(p));marker.addEventListener('mouseleave',()=>{hideTooltip();marker.removeAttribute('aria-describedby');});
    marker.addEventListener('focus',()=>showTooltip(p));marker.addEventListener('blur',hideTooltip);marker.addEventListener('click',()=>select(p));
    marker.style.setProperty('--marker-color',groupFor(p.category).color);
    markers.set(p.id,marker);$('markers').append(marker);
  }
  for(const cat of [...new Set(locations.map(p=>p.category))].sort()) {const option=element('option',cat);option.value=cat;$('category').append(option);}
  function render(){
    const query=$('search').value.trim().toLocaleLowerCase(),cat=$('category').value,onlyVisited=$('visited-only').checked;
    const shown=locations.filter(p=>(cat==='all'||p.category===cat)&&(!onlyVisited||visited.has(p.id))&&`${p.name} ${p.category}`.toLocaleLowerCase().includes(query));
    const ids=new Set(shown.map(p=>p.id));hideTooltip();
    for(const p of locations){const m=markers.get(p.id);m.hidden=!ids.has(p.id);m.classList.toggle('visited',visited.has(p.id));}
    if(selected&&!ids.has(selected.id))closeDetail();
    $('result-count').textContent=`${shown.length} of ${locations.length} locations`;
    $('visited-count').textContent=`${locations.filter(p=>visited.has(p.id)).length} of ${locations.length} places visited`;
    $('location-list').replaceChildren();
    for(const p of shown){const li=element('li'),button=element('button',null,'location-row');button.type='button';
      const label=element('span',p.name);label.append(element('small',p.category.toUpperCase()));
      const symbol=element('span',symbols[p.category]||'◇','symbol');symbol.setAttribute('aria-hidden','true');button.append(symbol,label);
      if(visited.has(p.id))button.append(element('span','✓','check'));
      button.addEventListener('click',()=>select(p,true));li.append(button);$('location-list').append(li);
    }
    if(!shown.length)$('location-list').append(element('li','No locations found. Try a different name or reset your filters.','empty'));
  }
  $('search').addEventListener('input',render);$('category').addEventListener('change',render);$('visited-only').addEventListener('change',render);
  $('show-markers').addEventListener('change',()=>{
    $('markers').hidden=!$('show-markers').checked;hideTooltip();
  });
  $('clear-filters').addEventListener('click',()=>{$('search').value='';$('category').value='all';$('visited-only').checked=false;render();});
  $('close-detail').addEventListener('click',closeDetail);
  $('mark-visited').addEventListener('click',()=>{if(!selected)return;const p=selected;if(visited.has(p.id))visited.delete(p.id);else visited.add(p.id);try{localStorage.setItem('tov-atlas-visited',JSON.stringify([...visited]));}catch{/* Private browsers may disable storage. */}render();if(selected)select(p);});
  $('zoom-in').addEventListener('click',()=>zoom(1.4));$('zoom-out').addEventListener('click',()=>zoom(1/1.4));$('fit-map').addEventListener('click',fit);
  map.addEventListener('wheel',e=>{if(e.target.closest('#detail'))return;e.preventDefault();const r=map.getBoundingClientRect();zoom(Math.exp(-e.deltaY*.0015),e.clientX-r.left,e.clientY-r.top);},{passive:false});
  map.addEventListener('pointerdown',e=>{if(e.button!==0||e.target.closest('button,a,input,select,#detail'))return;drag={id:e.pointerId,cx:e.clientX,cy:e.clientY,x,y};map.setPointerCapture(e.pointerId);map.classList.add('dragging');hideTooltip();});
  map.addEventListener('pointermove',e=>{if(!drag||drag.id!==e.pointerId)return;x=drag.x+e.clientX-drag.cx;y=drag.y+e.clientY-drag.cy;draw();});
  function endDrag(){drag=null;map.classList.remove('dragging');}map.addEventListener('pointerup',endDrag);map.addEventListener('pointercancel',endDrag);map.addEventListener('lostpointercapture',endDrag);
  map.addEventListener('keydown',e=>{if(e.target!==map)return;const moves={ArrowLeft:[60,0],ArrowRight:[-60,0],ArrowUp:[0,60],ArrowDown:[0,-60]};if(moves[e.key]){e.preventDefault();x+=moves[e.key][0];y+=moves[e.key][1];draw();}if(['+','=','-','Home'].includes(e.key)){e.preventDefault();if(e.key==='Home')fit();else zoom(e.key==='-'?1/1.4:1.4);}});
  document.addEventListener('keydown',e=>{if(e.key==='Escape'){closeDetail();hideTooltip();}if(e.key==='/'&&!e.target.matches('input,select,textarea')){e.preventDefault();setSidebar(true);$('search').focus();}});
  function setSidebar(open){$('sidebar').classList.toggle('closed',!open);$('toggle-sidebar').setAttribute('aria-expanded',String(open));}
  $('toggle-sidebar').addEventListener('click',()=>setSidebar($('sidebar').classList.contains('closed')));
  if(window.matchMedia('(max-width:650px)').matches)setSidebar(false);
  new ResizeObserver(fit).observe(map);
  $('map-image').addEventListener('error',()=>{$('map-error').hidden=false;$('map-error').textContent='The paper map could not load. Restore assets/maps/enderal-map.jpg.';});
  render();fit();
})();
