# Lush Latte · Análisis inicial de requisitos H4

## Estado
Requisitos propuestos a partir del proyecto preparado para el Debate 3. No hay esquema remoto creado ni integración implementada en este paquete.

## Fuente de la aplicación
ZIP: Lush_Latte_Codigo_y_Publicacion.zip. src/data/products.js contiene 28 productos con IDs de texto. OrderForm.jsx define tres sucursales y personalización; su controlador aún confirma sin persistencia remota. src/logic.js almacena el carrito en estado React y calcula importes en el navegador. Hay que conservar campos estructurados al enviar la configuración.

## Documento rector
../ER-CRUD/Lush_Latte_ER_CRUD.pdf. Es un modelo creado para Lush Latte, no un modelo suministrado por el docente. El modelo debe ser revisado frente a cualquier versión más reciente del repositorio antes de aplicar cambios.

| Páginas PDF | Entidad/regla | Operaciones requeridas | Flujo | Verificación pendiente |
|---|---|---|---|---|
| 2-3 | productos | R público de activos | Menú y configurador | Catálogo remoto correcto; escritura del cliente denegada |
| 2-3 | sucursales | R público de activas | Retiro | IDs reales; asignaciones válidas |
| 2, 4, 6 | pedidos | C/R/U/D propios | Pedido y nueva vista Mis pedidos | Guardado, recarga, edición limitada, borrado y aislamiento A/B |
| 2, 4-6 | pedido_items | C interno; R propio; D en cascada | Carrito y detalle | Precio calculado en servidor, FK, 1+ ítems, cantidades 1-10 |
| 5-6 | configuración y RPC | Creación transaccional | Confirmar pedido | Configuración permitida, atomicidad, propietario e idempotencia |
| 7 | interfaz/error | Carga, vacío, error y reintento | Flujos anteriores | Sin éxito falso, conserva formulario y evita duplicados |

## Decisiones del modelo
Cuatro tablas públicas con RLS y auth.users gestionada por Auth. Los catálogos son de lectura para el cliente; se mantienen mediante semillas/migraciones autorizadas. No se añade panel administrativo. El CRUD del cliente se concentra en pedidos. La actualización inicial modifica contacto, sucursal y retiro; no modifica la composición ni los importes del pedido guardado.

Reglas nuevas propuestas: cantidades enteras 1-10, notas hasta 300 caracteres, fecha de retiro futura al crear/cambiar, identificador de reintento por usuario. Los recargos y las opciones existentes se conservan, se validan y se calculan en servidor.

El PDF especifica tipos, claves, nulabilidad, restricciones y borrado. En las migraciones se concretarán los índices, nombres de constraints y políticas. Toda diferencia que cambie el contrato debe documentarse y mantenerse consistente con el modelo.

## Bloqueos
La usuaria ya creó cuenta y proyecto, y mostró el enlace CLI correcto. Falta aplicar el esquema en remoto, configurar URL/clave publicable en React y verificar Auth, CRUD y permisos reales. No se ha recibido un enlace actual de GitHub.

## Evidencia
La preparación de este documento no demuestra H4 completa. Guardar resultados reales y capturas después de ejecutar la integración y sus pruebas.


## Implementación preparada · 23/11/2026
- Se añadieron las cuatro tablas, políticas/grants y RPC transaccional en 20261123233000_lush_h4.sql; catálogo inicial en la segunda migración. No se aplicaron al proyecto remoto desde este entorno.
- Campo técnico adicional `pedidos.payload_hash`: huella del contenido de creación para distinguir reintento idéntico de reutilización incompatible de request_id. No es editable por el cliente.
- Las notas se conservan por línea en configuracion; la preferencia de pago de la interfaz es ilustrativa y no se almacena en H4.
- En React, src/lib/supabase.js centraliza cliente, src/lib/orders.js CRUD y comprobación de filas, AppData.jsx catálogo/sesión, Account.jsx acceso y MyOrders.jsx consulta/edición/borrado. OrderForm.jsx conserva configuración estructurada y confirma solo después de RPC + consulta.
- Se conservan colores, fuentes e imágenes. Hero usa el catálogo activo al añadir; el servidor es autoridad de precios.
- Verificación ejecutada localmente: npm test, npm run test:db (PGlite con roles simulados) y compilación. Salidas en evidencia/H4-*.txt. No equivalen a prueba remota o de navegador.
- La usuaria mostró creación por CLI y Finished supabase link para zjomyvtbfhtzamkbugrq. Falta comprobar el esquema aplicado, variables, Auth real y CRUD desde React.

## Precisión del modelo
Se añade la columna interna pedidos.payload_hash (text, NN, escrita solo por RPC) para comparar el contenido original de un request_id durante los reintentos. No altera las relaciones ni las operaciones de usuario descritas por el PDF. Las semillas se distribuyen como migración idempotente de datos para que la carga remota sea explícita. La preferencia de pago se conserva como ilustración en pantalla y no se almacena ni procesa.
