import {json,requireAdmin,safeId} from '../_shared.js';
const clean=(v,max)=>typeof v==='string'&&v.length<=max&&!/[\x00-\x1f\x7f]/.test(v)?v.trim():null;
export async function onRequestPatch({request,env}){
 const denied=await requireAdmin(request,env);if(denied)return denied;
 if(request.headers.get('Origin')&&request.headers.get('Origin')!==new URL(request.url).origin)return json({error:'Origin rejected.'},403);
 if(!env.DB)return json({error:'Database unavailable.'},503);
 let body;try{const raw=await request.text();if(raw.length>12000)return json({error:'Request too large.'},413);body=JSON.parse(raw)}catch{return json({error:'Invalid JSON.'},400)}
 if(!body||!Array.isArray(body.ids)||body.ids.length<1||body.ids.length>40||!body.ids.every(id=>typeof id==='string'&&safeId(id)))return json({error:'Select 1–40 valid images.'},400);
 const ids=[...new Set(body.ids)],sets=[],values=[];
 if('filename' in body){let n=clean(body.filename,180);if(ids.length!==1||!n||/[\\/]/.test(n))return json({error:'Invalid filename.'},400);sets.push('filename=?');values.push(n)}
 if('folder' in body){let n=clean(body.folder,80);if(n===null)return json({error:'Invalid folder name.'},400);sets.push('folder=?');values.push(n)}
 if('tags' in body){if(!Array.isArray(body.tags)||body.tags.length>12||body.tags.some(x=>!clean(x,32)))return json({error:'Use up to 12 tags, each 1–32 characters.'},400);sets.push('tags=?');values.push(JSON.stringify([...new Set(body.tags.map(x=>x.trim()))]))}
 if('favorite' in body){if(typeof body.favorite!=='boolean')return json({error:'Invalid favorite status.'},400);sets.push('favorite=?');values.push(body.favorite?1:0)}
 if(!sets.length)return json({error:'No changes supplied.'},400);
 try{const r=await env.DB.prepare('UPDATE images SET '+sets.join(',')+' WHERE deleted_at IS NULL AND id IN ('+ids.map(()=>'?').join(',')+')').bind(...values,...ids).run();const changed=r.meta?.changes??0;if(changed!==ids.length)return json({error:'Some selected images no longer exist.',updated:changed},409);if(typeof body.folder==='string'&&body.folder.trim())await env.DB.prepare('INSERT OR IGNORE INTO folders(name,created_at) VALUES(?,?)').bind(body.folder.trim(),new Date().toISOString()).run();await env.DB.prepare('INSERT INTO activity(action,detail,created_at) VALUES(?,?,?)').bind('metadata',changed+' image(s) updated',new Date().toISOString()).run();return json({ok:true,updated:changed})}catch(e){console.error('Metadata update failed',e?.message);return json({error:'Could not save image details.'},503)}
}