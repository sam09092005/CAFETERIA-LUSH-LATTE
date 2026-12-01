-- Lush Latte H4: primera integración. No elimina tablas ni datos existentes.
create table public.productos (
 id text primary key, nombre text not null check (length(btrim(nombre))>0),
 categoria text not null check(categoria in ('clasicos','especiales','frios','frappes','desayunos')),
 precio_base numeric(10,2) not null check(precio_base>=0), imagen text not null,
 descripcion text not null, activo boolean not null default true
);
create table public.sucursales(id text primary key,nombre text not null,activa boolean not null default true);
create table public.pedidos (
 id uuid primary key default gen_random_uuid(),
 usuario_id uuid not null default auth.uid() references auth.users(id) on delete restrict,
 sucursal_id text not null references public.sucursales(id) on delete restrict,
 nombre text not null, telefono text not null check(telefono ~ '^[67][0-9]{7}$'),
 retiro_at timestamptz not null, total numeric(12,2) not null check(total>=0),
 request_id uuid not null, payload_hash text not null,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 unique(usuario_id,request_id), check(length(nombre) between 2 and 60)
);
create index pedidos_propietario_fecha on public.pedidos(usuario_id,created_at desc);
create table public.pedido_items(
 id uuid primary key default gen_random_uuid(),
 pedido_id uuid not null references public.pedidos(id) on delete cascade,
 producto_id text not null references public.productos(id) on delete restrict,
 cantidad integer not null check(cantidad between 1 and 10),
 configuracion jsonb not null default '{}'::jsonb check(jsonb_typeof(configuracion)='object'),
 precio_unitario numeric(10,2) not null check(precio_unitario>=0)
);
create index pedido_items_padre on public.pedido_items(pedido_id);
create index pedido_items_producto on public.pedido_items(producto_id);

create function public.validar_datos_pedido() returns trigger language plpgsql
set search_path = '' as $$
begin
 new.nombre := regexp_replace(normalize(btrim(new.nombre),NFC),'\s+',' ','g');
 new.telefono := btrim(new.telefono);
 if char_length(new.nombre) not between 2 and 60 or new.nombre !~ '^[[:alpha:]]+([ ''’-][[:alpha:]]+)*$' then
  raise exception 'Escribe un nombre válido de 2 a 60 caracteres.' using errcode='22023';
 end if;
 if new.telefono !~ '^[67][0-9]{7}$' then raise exception 'El celular debe tener 8 dígitos y empezar por 6 o 7.' using errcode='22023'; end if;
 if TG_OP='INSERT' then
  if new.retiro_at <= now() then raise exception 'Elige una fecha y hora de retiro futura.' using errcode='22023'; end if;
 else
  if new.retiro_at is distinct from old.retiro_at and new.retiro_at<=now() then
   raise exception 'Elige una fecha y hora de retiro futura.' using errcode='22023';
  end if;
 end if;
 if TG_OP='INSERT' or new.sucursal_id is distinct from old.sucursal_id then
  if not exists(select 1 from public.sucursales s where s.id=new.sucursal_id and s.activa) then
   raise exception 'Sucursal no disponible.' using errcode='22023';
  end if;
 end if;
 new.updated_at:=now();return new;
end $$;
create trigger pedidos_validar before insert or update on public.pedidos for each row execute function public.validar_datos_pedido();

alter table public.productos enable row level security;
alter table public.sucursales enable row level security;
alter table public.pedidos enable row level security;
alter table public.pedido_items enable row level security;
revoke all on public.productos,public.sucursales,public.pedidos,public.pedido_items from anon,authenticated;
grant usage on schema public to anon,authenticated;
grant select on public.productos,public.sucursales to anon,authenticated;
grant select,delete on public.pedidos to authenticated;
grant update(nombre,telefono,sucursal_id,retiro_at) on public.pedidos to authenticated;
grant select on public.pedido_items to authenticated;
create policy productos_activos on public.productos for select to anon,authenticated using(activo);
create policy sucursales_activas on public.sucursales for select to anon,authenticated using(activa);
create policy pedidos_lectura on public.pedidos for select to authenticated using(usuario_id=(select auth.uid()));
create policy pedidos_edicion on public.pedidos for update to authenticated using(usuario_id=(select auth.uid())) with check(usuario_id=(select auth.uid()));
create policy pedidos_borrado on public.pedidos for delete to authenticated using(usuario_id=(select auth.uid()));
create policy items_propietario on public.pedido_items for select to authenticated using(exists(select 1 from public.pedidos p where p.id=pedido_id and p.usuario_id=(select auth.uid())));

create function public.crear_pedido(p_request_id uuid,p_sucursal_id text,p_nombre text,p_telefono text,p_retiro_at timestamptz,p_items jsonb)
returns uuid language plpgsql security definer set search_path = '' as $$
declare
 v_uid uuid:=auth.uid(); v_id uuid; v_hash text; v_prev public.pedidos%rowtype;
 v_item jsonb; v_cfg jsonb; v_extras jsonb; v_extra text; v_producto public.productos%rowtype;
 v_precio numeric(10,2);v_total numeric(12,2):=0;v_cantidad integer;
 v_lineas jsonb:='[]'::jsonb;
begin
 if v_uid is null then raise exception 'Inicia sesión para guardar tu pedido.' using errcode='42501'; end if;
 if p_request_id is null then raise exception 'Falta identificador del intento.' using errcode='22023';end if;
 if p_sucursal_id is null or p_nombre is null or p_telefono is null or p_retiro_at is null then raise exception 'Completa los datos del pedido.' using errcode='22023';end if;
 v_hash:=md5(jsonb_build_object('sucursal',p_sucursal_id,'nombre',p_nombre,'telefono',p_telefono,'retiro',p_retiro_at,'items',p_items)::text);
 perform pg_advisory_xact_lock(hashtextextended(v_uid::text||p_request_id::text,0));
 select * into v_prev from public.pedidos where usuario_id=v_uid and request_id=p_request_id;
 if found then
  if v_prev.payload_hash is distinct from v_hash then raise exception 'Este intento ya se usó con otros datos. Revisa Mis pedidos.' using errcode='22023';end if;
  return v_prev.id;
 end if;
 if p_items is null or jsonb_typeof(p_items)<>'array' then raise exception 'El pedido debe incluir productos.' using errcode='22023';end if;
 if jsonb_array_length(p_items) not between 1 and 50 then raise exception 'El pedido admite de 1 a 50 líneas.' using errcode='22023';end if;
 for v_item in select value from jsonb_array_elements(p_items) loop
  if jsonb_typeof(v_item)<>'object' then raise exception 'Línea de pedido inválida.' using errcode='22023';end if;
  if exists(select 1 from jsonb_object_keys(v_item) k where k not in ('producto_id','cantidad','configuracion')) then raise exception 'No se permiten campos adicionales ni precios del cliente.' using errcode='22023';end if;
  if jsonb_typeof(v_item->'producto_id') is distinct from 'string' or jsonb_typeof(v_item->'cantidad') is distinct from 'number' or (v_item->>'cantidad') !~ '^[0-9]{1,2}$' then raise exception 'Producto o cantidad inválidos.' using errcode='22023';end if;
  v_cantidad:=(v_item->>'cantidad')::int;
  if v_cantidad not between 1 and 10 then raise exception 'Cantidad permitida: de 1 a 10.' using errcode='22023';end if;
  select * into v_producto from public.productos where id=v_item->>'producto_id' and activo;
  if not found then raise exception 'Producto no disponible.' using errcode='22023';end if;
  v_cfg:=coalesce(v_item->'configuracion','{}'::jsonb);
  if jsonb_typeof(v_cfg)<>'object' then raise exception 'Configuración inválida.' using errcode='22023';end if;
  if exists(select 1 from jsonb_object_keys(v_cfg) k where k not in ('tamano','leche','temperatura','dulzor','extras','notas')) then raise exception 'Opción de configuración desconocida.' using errcode='22023';end if;
  if v_cfg ? 'notas' and (jsonb_typeof(v_cfg->'notas')<>'string' or char_length(v_cfg->>'notas')>300) then raise exception 'Las notas admiten hasta 300 caracteres.' using errcode='22023';end if;
  v_precio:=v_producto.precio_base;
  if v_producto.categoria='desayunos' then
   if (v_cfg-'notas')<>'{}'::jsonb then raise exception 'La personalización de bebidas no aplica a desayunos.' using errcode='22023';end if;
  else
   -- Defaults de un producto añadido sin personalizar: precio base.
   v_cfg:=jsonb_build_object('tamano','pequeno_8oz','leche','entera','temperatura','caliente','dulzor','estandar','extras','[]'::jsonb)||v_cfg;
   if jsonb_typeof(v_cfg->'tamano')<>'string' or (v_cfg->>'tamano') not in ('pequeno_8oz','mediano_12oz','grande_16oz') then raise exception 'Tamaño inválido.' using errcode='22023';end if;
   if jsonb_typeof(v_cfg->'leche')<>'string' or (v_cfg->>'leche') not in ('entera','deslactosada','avena','almendras') then raise exception 'Leche inválida.' using errcode='22023';end if;
   if jsonb_typeof(v_cfg->'temperatura')<>'string' or (v_cfg->>'temperatura') not in ('caliente','frio') then raise exception 'Temperatura inválida.' using errcode='22023';end if;
   if jsonb_typeof(v_cfg->'dulzor')<>'string' or (v_cfg->>'dulzor') not in ('sin_azucar','estandar','stevia') then raise exception 'Dulzor inválido.' using errcode='22023';end if;
   v_extras:=v_cfg->'extras';
   if jsonb_typeof(v_extras)<>'array' then raise exception 'Extras inválidos.' using errcode='22023';end if;
   if jsonb_array_length(v_extras)>4 or exists(select 1 from jsonb_array_elements(v_extras) e where jsonb_typeof(e)<>'string') then raise exception 'Extras inválidos.' using errcode='22023';end if;
   if jsonb_array_length(v_extras)<>(select count(distinct value) from jsonb_array_elements_text(v_extras)) then raise exception 'No se permiten extras duplicados.' using errcode='22023';end if;
   v_precio:=v_precio+case v_cfg->>'tamano' when 'mediano_12oz' then 4 when 'grande_16oz' then 7 else 0 end;
   if v_cfg->>'leche' in ('avena','almendras') then v_precio:=v_precio+3;end if;
   for v_extra in select value from jsonb_array_elements_text(v_extras) loop
    if v_extra not in ('espresso','vainilla','caramelo','crema') then raise exception 'Extra desconocido.' using errcode='22023';end if;
    v_precio:=v_precio+case when v_extra='espresso' then 5 else 4 end;
   end loop;
  end if;
  v_lineas:=v_lineas||jsonb_build_array(jsonb_build_object('producto_id',v_producto.id,'cantidad',v_cantidad,'configuracion',v_cfg,'precio_unitario',v_precio));
  v_total:=v_total+v_precio*v_cantidad;
 end loop;
 insert into public.pedidos(usuario_id,sucursal_id,nombre,telefono,retiro_at,total,request_id,payload_hash)
 values(v_uid,p_sucursal_id,p_nombre,p_telefono,p_retiro_at,v_total,p_request_id,v_hash) returning id into v_id;
 insert into public.pedido_items(pedido_id,producto_id,cantidad,configuracion,precio_unitario)
 select v_id,x.producto_id,x.cantidad,x.configuracion,x.precio_unitario from jsonb_to_recordset(v_lineas) as x(producto_id text,cantidad int,configuracion jsonb,precio_unitario numeric);
 return v_id;
end $$;
revoke all on function public.crear_pedido(uuid,text,text,text,timestamptz,jsonb) from public,anon,authenticated;
grant execute on function public.crear_pedido(uuid,text,text,text,timestamptz,jsonb) to authenticated;
revoke all on function public.validar_datos_pedido() from public,anon,authenticated;
