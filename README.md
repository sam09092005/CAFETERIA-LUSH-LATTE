# Lush Latte · H4 React + Supabase

Código preparado para guardar y gestionar pedidos académicos con Supabase Auth, RLS y una RPC transaccional. Conserva el diseño de Lush Latte y la validación del Debate 3. Sin cobros reales.

**Inicio:** sigue [PASOS_H4.md](PASOS_H4.md). El proyecto remoto fue creado/enlazado por la usuaria, pero falta aplicar el esquema y comprobar el flujo real. No se declara H4 terminada.

## Comandos
```sh
npm install
npm run dev
npm test
npm run test:db
npm run build
```

Configura .env.local a partir de .env.example. Solo URL y clave publicable en React; sin secretos, service_role ni contraseña de base. App con HashRouter: /#/cuenta y /#/mis-pedidos.

## Archivos y evidencia
- Modelo: [.docs/ER-CRUD/Lush_Latte_ER_CRUD.pdf](.docs/ER-CRUD/Lush_Latte_ER_CRUD.pdf)
- [Análisis](.docs/supabase-integration/ANALISIS.md), [Checklist](.docs/supabase-integration/CHECKLIST.md)
- [Pruebas remotas pendientes](.docs/supabase-integration/PRUEBAS_REMOTAS.md)
- [Guía de video](.docs/supabase-integration/GUIA_VIDEO.md)
- Supabase: dos migraciones; la segunda incorpora los datos iniciales. No hay seed automática implícita.
- Tests locales: evidencia/H4-*.txt. PGlite verifica PostgreSQL/RLS local con roles ficticios; no verifica el remoto.

## Uso de IA y límites
La IA ayudó a preparar el modelo, la implementación y las pruebas locales. La usuaria creó y enlazó el proyecto remoto mediante CLI. Debe registrar lo que compruebe realmente en el navegador, tabla Supabase y video; no atribuirse pruebas remotas aún pendientes. La administración, los cobros, la edición de productos de pedidos guardados y los horarios comerciales quedan fuera de H4.

## Identidad y recursos
React + Vite, Tailwind compilado y rutas con HashRouter. Se conservan las fuentes e imágenes locales, los 28 productos y las tres sucursales. La galería original de evidencia/ es histórica del Debate 3 y no muestra los nuevos mensajes ni la integración remota.
