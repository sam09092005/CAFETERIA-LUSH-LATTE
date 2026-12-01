import {createClient} from '@supabase/supabase-js';
const url=import.meta.env.VITE_SUPABASE_URL?.trim();
const key=import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY?.trim();
export const configured=Boolean(url&&key);
export let configError='';
export let supabase=null;
if(configured){try{if(key.startsWith('sb_secret_'))throw new Error('Clave secreta no permitida');if(key.split('.').length===3){let role;try{role=JSON.parse(atob(key.split('.')[1].replace(/-/g,'+').replace(/_/g,'/'))).role;}catch{}if(role==='service_role')throw new Error('service_role no permitida');}supabase=createClient(url,key);}catch{configError='Revisa la URL y utiliza solo una clave publicable (o anon) en .env.local. Nunca una clave secreta ni service_role.';}}
export function client(){if(!supabase)throw new Error(configError||'Configura Supabase en .env.local para guardar pedidos.');return supabase;}
