import {json,requireAdmin} from '../_shared.js';
export async function onRequestGet({request,env}){
const denied=await requireAdmin(request,env);if(denied)return denied;
if(!env.DB)return json({error:'Database unavailable.'},503);
const p=new URL(request.url).searchParams;const limit=Math.max(1,Math.min(500,parseInt(p.get('limit')||'500',10)||500));const offset=Math.max(0,Math.min(1000000,parseInt(p.get('offset')||'0',10)||0));
try{const [list,stats]=await env.DB.batch([env.DB.prepare('SELECT id,filename,content_type,size_bytes,created_at,folder,tags,favorite FROM images ORDER BY created_at DESC,id DESC LIMIT ? OFFSET ?').bind(limit,offset),env.DB.prepare('SELECT COUNT(*) AS total,COALESCE(SUM(size_bytes),0) AS bytes,MAX(created_at) AS latest FROM images')]);const s=stats.results[0];return json({total:s.total,totalBytes:s.bytes,latest:s.latest,images:list.results.map(x=>({id:x.id,filename:x.filename,contentType:x.content_type,sizeBytes:x.size_bytes,createdAt:x.created_at,folder:x.folder||'',tags:parseTags(x.tags),favorite:!!x.favorite,viewerUrl:'/i/'+x.id,directUrl:'/img/'+x.id}))})}catch(e){console.error('Image list failed',e?.message);return json({error:'Could not load image library.'},503)}}
function parseTags(v){try{const a=JSON.parse(v);return Array.isArray(a)?a.filter(x=>typeof x==='string'):[]}catch{return []}}
