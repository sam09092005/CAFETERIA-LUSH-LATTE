# Lush Latte · H4 · Checklist de integración

Estado: preparación de requisitos. Actualizado el 23/11/2026.

- [x] Revisar el proyecto base. Evidencia: package.json, src/data/products.js, src/components/OrderForm.jsx y src/logic.js del ZIP preparado para Debate 3. Stack React + Vite; 28 productos; tres sucursales; confirmación simulada.
- [x] Elaborar el modelo ER/CRUD para este proyecto. Evidencia: ../ER-CRUD/Lush_Latte_ER_CRUD.pdf. Documento de requisitos propuestos, no esquema remoto.
- [ ] Validar el PDF y la correspondencia contra la versión del código donde se ejecutará el prompt. El código pudo cambiar después del ZIP revisado.
- [x] Cuenta y organización creadas por la usuaria; evidencia observada en capturas del panel y CLI.
- [x] Usuaria autenticó CLI 3.3.0 y creó lush-latte por CLI en organización gratuita, región sa-east-1. Evidencia: salida de projects create.
- [x] Enlace local mostrado por la usuaria: Finished supabase link, destino lush-latte (zjomyvtbfhtzamkbugrq).
- [ ] Crear, aplicar y comprobar migraciones, grants, RLS, función transaccional y semillas.
- [ ] Configurar SDK, variables, .env.example y protección de secretos.
- [ ] Integrar Auth: registro, inicio, cierre y sesión expirada.
- [ ] Productos: consultar catálogo remoto. C/U/D del cliente no aplican al alcance; deben denegarse.
- [ ] Sucursales: consultar catálogo remoto. C/U/D del cliente no aplican; deben denegarse.
- [ ] Pedidos: crear con ítems de forma atómica.
- [ ] Pedidos e ítems: consultar solo los del propietario.
- [ ] Pedidos: actualizar campos permitidos y comprobar filas afectadas.
- [ ] Pedidos: eliminar un registro propio de prueba y comprobar cascada de ítems.
- [ ] Verificar persistencia tras recarga, formatos, manipulación de precios y fallo parcial.
- [ ] Probar acceso permitido/denegado con dos cuentas y sin sesión.
- [ ] Probar carga, vacío, error de conexión, reintento e idempotencia.
- [ ] Ejecutar pruebas del proyecto y compilación; registrar salida y límites.
- [ ] Subir código sin secretos y preparar evidencia local/URL, video e informe procesual.

## Paquete de integración preparado
- [x] Implementar migraciones y cargar datos en PostgreSQL local de prueba; 11 casos dentro de una suite (12 tests contabilizados), todos aprobados.
- [x] Preparar SDK, Auth, catálogo remoto, formulario y CRUD de Mis pedidos; 20 pruebas JS y compilación aprobadas.
- [ ] Aplicar y comprobar migraciones en el Supabase real de la usuaria.
- [ ] Configurar clave publicable local y probar Auth, CRUD, permisos y errores desde el navegador real.

La implementación local está preparada; las casillas anteriores de integración/verificación remota permanecen pendientes hasta tener evidencia. Próxima acción vigente: copiar los archivos combinando con la carpeta existente y ejecutar el dry-run indicado en PASOS_H4.md.
