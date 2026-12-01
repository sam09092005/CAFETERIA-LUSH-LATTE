# Lush Latte · Continuar desde el proyecto ya enlazado

## Estado real
El proyecto remoto `lush-latte` se creó mediante CLI y la usuaria verificó `Finished supabase link` para `zjomyvtbfhtzamkbugrq`. Este paquete contiene la integración preparada y comprobada localmente. Aún falta aplicar las migraciones en ese remoto, configurar la clave publicable y probar el flujo real desde el navegador.

## 1. Copiar sin perder el enlace
Haz una copia de seguridad de tu carpeta actual. Copia el CONTENIDO de `codigo-github` de este ZIP dentro de tu `codigo-github` actual y acepta reemplazar los archivos de código. Combina las carpetas: NO elimines tu carpeta `supabase`, su `config.toml` ni `.temp`. El paquete no incluye esos archivos para preservar tu enlace local. Tampoco incluye `.env.local` ni secretos. Si tenías cambios propios posteriores al Debate 3, compáralos antes de reemplazar.

En la terminal de VS Code, verifica que la ruta termine en `codigo-github`. No uses `publicar-netlify`.

```powershell
npm install
```

## 2. Previsualizar y aplicar migraciones
Las dos migraciones crean esquema/permisos/RPC y cargan los 28 productos y tres sucursales. Los datos se incluyen en la segunda migración: no dependemos de que db push ejecute seed.sql.

Primero revisa lo que se aplicará, dirigido explícitamente a tu proyecto:

```powershell
npx supabase db push --dry-run --remote=zjomyvtbfhtzamkbugrq
```

Debe identificar `lush-latte`, la referencia indicada y listar las dos migraciones. Si hay un error de destino, permisos, historial o tablas existentes, detente y revisa; no borres datos ni repitas la creación del proyecto.

Después de revisar, aplica:

```powershell
npx supabase db push --remote=zjomyvtbfhtzamkbugrq
npx supabase migration list --remote=zjomyvtbfhtzamkbugrq
```

No incluyas la contraseña en la línea del comando. Introdúcela solo en el prompt seguro si la solicita. El modo dry-run no valida todo el SQL ni crea tablas. Si estos indicadores no existen en tu CLI, consulta `npx supabase db push --help` y conserva el destino remoto explícito.

## 3. Configurar la conexión de React
En el panel de tu proyecto Supabase, busca Connect o la sección de API keys y copia únicamente la Project URL y la clave PUBLICABLE (`sb_publishable_...`), o una clave legacy `anon` si es la que ofrece el panel. No uses secret ni service_role.

Copia `.env.example` a `.env.local` (en la misma carpeta que package.json). La URL de tu proyecto ya está en el ejemplo. Completa localmente la clave publicable después del signo igual. No añadas comillas innecesarias ni espacios. No compartas contraseñas de la base ni tokens de CLI.

```text
VITE_SUPABASE_URL=https://zjomyvtbfhtzamkbugrq.supabase.co
VITE_SUPABASE_PUBLISHABLE_KEY=TU_CLAVE_PUBLICABLE_LOCAL
```

Variables VITE se incorporan al código del navegador: la clave publicable no es secreta. La seguridad depende de grants, RLS y validación de la RPC. El archivo real se ignora en Git; el ejemplo se puede entregar sin valores privados.

## 4. Preparar usuarios de prueba
Configura en Supabase Auth la URL del sitio de desarrollo (`http://localhost:5173` si es la que muestra Vite) y redirecciones permitidas para esa URL. Si despliegas, añade también tu URL real y revisa/aplica cualquier cambio remoto: editar un archivo local de configuración no cambia la nube.

Ejecuta:

```powershell
npm run dev
```

Abre exactamente la URL que indique Vite. Ve a **Mi cuenta**, crea tu cuenta de cliente y confirma el correo si Supabase lo solicita; después inicia sesión. Es una contraseña de cliente, diferente de la contraseña de la base. Para la prueba de aislamiento se necesita otra cuenta de cliente controlada por ti. No desactives confirmaciones ni uses claves privilegiadas para hacer pasar una prueba.

## 5. Probar y documentar
- Menú: comprobar 28 productos cargados desde Supabase.
- Pedido: elegir producto/configuración, nombre y celular ficticios válidos; seleccionar retiro FUTURO. Guardar. Se mostrará el identificador y total confirmado por el servidor.
- Panel Supabase: comprobar las filas en `pedidos` y `pedido_items` con ese mismo identificador.
- Mis pedidos: recargar; editar contacto o retiro; volver a consultar; eliminar un pedido creado para la prueba y comprobar cascada.
- Probar validación, una solicitud fallida de conexión y recuperación sin éxito falso.
- Con cuenta B, comprobar mediante la interfaz y solicitudes con su sesión que no puede leer/modificar/eliminar pedidos de A. Una consulta filtrada puede devolver vacío y una modificación cero filas: registrar esas respuestas correctamente.
- Registrar resultado real en `.docs/supabase-integration/PRUEBAS_REMOTAS.md`. No sustituirlo por la prueba local.

Controles reproducibles del paquete:

```powershell
npm test
npm run test:db
npm run build
```

`test:db` usa PostgreSQL local en PGlite con roles y usuarios de prueba; no usa tu contraseña ni se conecta al remoto. Los datos de esos tests se descartan. La prueba local verifica SQL y RLS, pero no el despliegue real, Supabase Auth real ni la interfaz en tu navegador.

## 6. GitHub, alojamiento y evidencia
Sube código, migraciones y documentación. Excluye node_modules, dist, .env.local, tokens, contraseñas y supabase/.temp. El enlace local de CLI no es un archivo que deba subirse. Revisa el historial si alguna vez se subieron secretos; .gitignore no los retira.

El profesor acepta ejecución local. Para Netlify, añade las dos variables VITE en su configuración de build y vuelve a desplegar con `npm run build`/directorio `dist`. No subas un build sin variables esperando que aparezcan después; Vite las incorpora al compilar. No está preparado el base path específico de GitHub Pages: usa local o Netlify para esta versión.

Graba el video mostrando un pedido creado en la página, su fila correspondiente en Supabase, persistencia, edición, eliminación de un registro de prueba y un error. El informe procesual se completa con los resultados reales. El modelo PDF incluido contiene el contrato original propuesto, y ANALISIS.md registra las precisiones de implementación.

## Límites
- No procesa pagos ni envía pedidos a una cafetería.
- Edición de pedidos guardados: contacto, sucursal y retiro. Los productos e importes históricos se conservan.
- Los pedidos no tienen estados de preparación ni panel administrativo.
- El registro y la conexión de correo dependen de la configuración y límites de Supabase Auth.
- Pendientes de esta entrega de código: aplicación y verificación remota, configuración de clave, prueba manual de interfaz, publicación, video e informe final con evidencias.
