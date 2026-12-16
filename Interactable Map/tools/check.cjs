// Dependency-free interaction smoke checks. This is not a browser layout test.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const vm = require('node:vm');
const root = path.resolve(__dirname, '..');
const html = fs.readFileSync(path.join(root, 'index.html'), 'utf8');
const data = JSON.parse(fs.readFileSync(path.join(root, 'data/locations.json'), 'utf8'));
class Element {
  constructor() {
    this.children=[]; this.listeners={}; this.attributes={}; this.dataset={};
    this.hidden=false; this.checked=false; this.value=''; this.textContent='';
    this.clientWidth=1000; this.clientHeight=700; this.offsetWidth=200; this.offsetHeight=100;
    this.style={setProperty(name,value){this[name]=value;}};
    const classes=new Set();
    this.classList={add:c=>classes.add(c),remove:c=>classes.delete(c),contains:c=>classes.has(c),
      toggle(c,force){const on=force ?? !classes.has(c);if(on)classes.add(c);else classes.delete(c);return on;}};
  }
  append(...items){this.children.push(...items);}
  replaceChildren(...items){this.children=[...items];}
  setAttribute(k,v){this.attributes[k]=v;}
  removeAttribute(k){delete this.attributes[k];}
  addEventListener(k,fn){(this.listeners[k]??=[]).push(fn);}
  fire(k,event={}){for(const fn of this.listeners[k]||[])fn({target:this,...event});}
}
const saved=new Map();
function load() {
  const elements=new Map([...html.matchAll(/id="([^"]+)"/g)].map(m=>[m[1],new Element()]));
  const get=id=>{assert.ok(elements.has(id),`Missing HTML control: ${id}`);return elements.get(id);};
  get('category').value='all';get('show-markers').checked=true;get('detail').hidden=true;
  const document=new Element();
  Object.assign(document,{getElementById:get,createElement:()=>new Element(),createTextNode:text=>text});
  const context=vm.createContext({document,window:{ENDERAL_LOCATIONS:data,matchMedia:()=>({matches:false})},
    localStorage:{getItem:k=>saved.get(k),setItem:(k,v)=>saved.set(k,v)},ResizeObserver:class{observe(){}}});
  vm.runInContext(fs.readFileSync(path.join(root,'js/map.js'),'utf8'),context);
  return get;
}
const get=load();
assert.equal(get('markers').children.length,data.length);
assert.equal(get('location-list').children.length,data.length);
assert.equal(get('marker-legend').children.length,5);
assert.ok(get('markers').children.every(m=>m.style['--marker-color']));
get('search').value='Riverville';get('search').fire('input');
assert.equal(get('location-list').children.length,data.filter(p=>`${p.name} ${p.category}`.toLowerCase().includes('riverville')).length);
get('location-list').children.find(li=>li.children[0].children[1].textContent==='Riverville').children[0].fire('click');
assert.equal(get('detail-name').textContent,'Riverville');
assert.equal(get('detail').hidden,false);
assert.match(get('wiki-link').href,/Enderal%3ARiverville/);
get('mark-visited').fire('click');
assert.match(get('visited-count').textContent,/^1 of /);
assert.equal(get('mark-visited').attributes['aria-pressed'],'true');
get('clear-filters').fire('click');
get('visited-only').checked=true;get('visited-only').fire('change');
assert.equal(get('location-list').children.length,1);
get('mark-visited').fire('click');
assert.equal(get('detail').hidden,true);
get('clear-filters').fire('click');
get('category').value='Cave';get('category').fire('change');
assert.equal(get('location-list').children.length,data.filter(p=>p.category==='Cave').length);
get('search').value='no-such-location';get('search').fire('input');
assert.match(get('location-list').children[0].textContent,/No locations found/);
get('clear-filters').fire('click');
const marker=get('markers').children[0];
marker.fire('focus');assert.equal(marker.attributes['aria-describedby'],'tooltip');
marker.fire('blur');assert.equal(marker.attributes['aria-describedby'],undefined);
get('show-markers').checked=false;get('show-markers').fire('change');
assert.equal(get('markers').hidden,true);
get('show-markers').checked=true;get('show-markers').fire('change');
assert.equal(get('markers').hidden,false);
get('location-list').children[0].children[0].fire('click');get('mark-visited').fire('click');
assert.match(load()('visited-count').textContent,/^1 of /);
const before=get('zoom-level').textContent;
get('zoom-in').fire('click');assert.notEqual(get('zoom-level').textContent,before);
get('fit-map').fire('click');assert.equal(get('zoom-level').textContent,'100%');
console.log(`Passed: ${data.length} markers, legend, search, filters, details, visited persistence, tooltip cleanup, marker visibility, zoom and fit. Layout still requires a browser check.`);
