export function errorMessage(error){
 if(error?.message&&/fetch|network|failed to send|timeout/i.test(error.message))return 'No pudimos conectar. Conservamos los datos; comprueba internet y vuelve a intentar.';
 if(error?.code==='42501')return 'No tienes permiso para esta operación. Comprueba tu sesión.';
 if(error?.code==='PGRST202'||error?.code==='42P01')return 'Falta aplicar la migración de Lush Latte en Supabase.';
 return error?.message||'No se pudo completar la operación. Inténtalo nuevamente.';
}
export function pickupISO(day,time,now=new Date()){
 const date=new Intl.DateTimeFormat('en-CA',{timeZone:'America/La_Paz',year:'numeric',month:'2-digit',day:'2-digit'}).format(now);
 const [y,m,d]=date.split('-').map(Number);const target=new Date(Date.UTC(y,m-1,d+(day==='Mañana'?1:0)));
 const iso=target.toISOString().slice(0,10)+'T'+time+':00-04:00';
 if(!/^\d{2}:\d{2}$/.test(time)||!Number.isFinite(Date.parse(iso))||Date.parse(iso)<=now.getTime())throw new Error('Elige una hora de retiro futura. Puedes seleccionar Mañana.');
 return new Date(iso).toISOString();
}
export function cleanLines(lines){
 if(!Array.isArray(lines)||lines.length<1||lines.length>50)throw new Error('El pedido admite de 1 a 50 líneas.');
 return lines.map(p=>{const qty=p.qty??1;if(!p.id||!Number.isInteger(qty)||qty<1||qty>10)throw new Error('Cada producto admite de 1 a 10 unidades.');return {producto_id:p.id,cantidad:qty,configuracion:p.configuration??{}};});
}
export function requestFor(payload,previous,uuid=()=>crypto.randomUUID()){
 const signature=JSON.stringify(payload);return previous?.signature===signature?previous:{signature,id:uuid()};
}
export function fromRemote(p){return {id:p.id,name:p.nombre,category:p.categoria,price:Number(p.precio_base),img:p.imagen,desc:p.descripcion};}
