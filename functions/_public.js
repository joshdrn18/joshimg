import {json} from './_shared.js';
import {sha256} from './_imagecheck.js';
export const MAX_FILE=5*1024*1024,USER_BYTES=25*1024*1024,GLOBAL_BYTES=500*1024*1024;
export const enc=new TextEncoder();
export const hashToken=t=>sha256(enc.encode(t).buffer);
export const token=()=>Array.from(crypto.getRandomValues(new Uint8Array(32)),b=>b.toString(16).padStart(2,'0')).join('');
export const cookie=(v,age=86400)=>'jimg_public='+v+'; Path=/; HttpOnly; Secure; SameSite=Strict; Max-Age='+age;
export function sessionToken(request){const m=(request.headers.get('Cookie')||'').match(/(?:^|;\s*)jimg_public=([a-f0-9]{64})(?:;|$)/);return m?.[1]||null}
export async function user(request,env,allowApi=false){let t=sessionToken(request);if(allowApi){const m=(request.headers.get('Authorization')||'').match(/^Bearer ([a-f0-9]{64})$/);if(m)return await env.DB.prepare('SELECT id,username FROM public_users WHERE api_hash=? AND suspended=0').bind(await hashToken(m[1])).first()}if(!t)return null;return await env.DB.prepare('SELECT u.id,u.username FROM public_sessions s JOIN public_users u ON u.id=s.user_id WHERE s.token_hash=? AND s.expires_at>? AND u.suspended=0').bind(await hashToken(t),Date.now()).first()}
export async function settings(env){return await env.DB.prepare('SELECT registration_open,uploads_open FROM public_settings WHERE id=1').first()}
export const denied=()=>json({error:'Sign in to your JoshIMG account.'},401);
export function item(r){return {id:r.id,filename:r.filename,sizeBytes:r.size_bytes,contentType:r.content_type,createdAt:r.created_at,state:r.state,url:'/p/'+r.id,username:r.username}}

export async function accountRate(env,id,scope,limit,seconds=86400){const window=Math.floor(Date.now()/1000/seconds)*seconds;const r=await env.DB.prepare('INSERT INTO rate_limits(scope,bucket,window,hits) VALUES(?,?,?,1) ON CONFLICT(scope,bucket,window) DO UPDATE SET hits=hits+1 RETURNING hits').bind(scope,id,window).first();return Number(r?.hits||0)<=limit}
export async function boundedForm(request,max){if(Number(request.headers.get('content-length'))>max||!request.body)throw Error('Upload too large or empty.');const reader=request.body.getReader(),chunks=[];let size=0;try{for(;;){const {done,value}=await reader.read();if(done)break;size+=value.byteLength;if(size>max){await reader.cancel();throw Error('Upload too large.')}chunks.push(value)}}finally{reader.releaseLock()}return new Response(new Blob(chunks),{headers:{'content-type':request.headers.get('content-type')||''}}).formData()}

export async function boundedJson(request,max=8192){if(Number(request.headers.get('content-length'))>max||!request.body)throw Error('Invalid request size');const reader=request.body.getReader();const parts=[];let n=0;try{for(;;){const {done,value}=await reader.read();if(done)break;n+=value.byteLength;if(n>max){await reader.cancel();throw Error('Invalid request size')}parts.push(value)}}finally{reader.releaseLock()}return JSON.parse(await new Blob(parts).text())}
