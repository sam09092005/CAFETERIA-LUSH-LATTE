import {client} from './supabase.js';
const select='id,usuario_id,nombre,telefono,sucursal_id,retiro_at,total,created_at,updated_at,pedido_items(id,producto_id,cantidad,configuracion,precio_unitario)';
export async function listOrders(){const {data,error}=await client().from('pedidos').select(select).order('created_at',{ascending:false});if(error)throw error;return data??[];}
export async function getOrder(id){const {data,error}=await client().from('pedidos').select(select).eq('id',id).maybeSingle();if(error)throw error;if(!data)throw new Error('El pedido no existe o no tienes acceso.');return data;}
export async function createOrder(payload,id){const {data,error}=await client().rpc('crear_pedido',{p_request_id:id,...payload});if(error)throw error;if(!data)throw new Error('Supabase no confirmó el guardado. Revisa Mis pedidos antes de reintentar.');return getOrder(data);}
export async function updateOrder(id,changes){
 // Lista explícita: nunca enviar propietario ni importes aunque la base también lo impide.
 const allowed={nombre:changes.nombre,telefono:changes.telefono,sucursal_id:changes.sucursal_id,retiro_at:changes.retiro_at};
 const {data,error}=await client().from('pedidos').update(allowed).eq('id',id).select('id');if(error)throw error;
 if(data?.length!==1)throw new Error('No se modificó el pedido: puede no existir o no pertenecer a tu cuenta.');return getOrder(id);
}
export async function deleteOrder(id){const {data,error}=await client().from('pedidos').delete().eq('id',id).select('id');if(error)throw error;if(data?.length!==1)throw new Error('No se eliminó ningún pedido. Comprueba tu cuenta y actualiza la lista.');}
