/* uso sem internet: tenta a rede e, se falhar, usa a última cópia (só arquivos do próprio app) */
self.addEventListener('install',()=>self.skipWaiting());
self.addEventListener('activate',e=>e.waitUntil(clients.claim()));
self.addEventListener('fetch',e=>{const r=e.request;if(r.method!=='GET'||new URL(r.url).origin!==location.origin)return;
e.respondWith(fetch(r).then(x=>{if(x.ok){const c=x.clone();caches.open('agenda-v1').then(k=>k.put(r,c))}return x}).catch(()=>caches.match(r,{ignoreSearch:true})))});
