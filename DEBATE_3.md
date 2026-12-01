# Debate 3 · Decisión técnica aplicada

## Mejora aplicada
Validación del nombre y celular antes de confirmar el pedido de demostración.

## Riesgo inicial
El formulario original usaba required y type="tel", pero confirmaba directamente con setConfirmed(true). Un nombre formado por espacios o un teléfono con letras podía pasar esos controles. Estos datos no servirían para identificar o contactar al cliente.

## Implementación
Se añadió src/orderValidation.js y se integró en src/components/OrderForm.jsx. El nombre se recorta y normaliza: 2 a 60 caracteres, letras Unicode, tildes, espacios, guion y apóstrofo. El celular debe tener 8 dígitos y empezar por 6 o 7, sin +591. Esta es una regla del prototipo y no verifica que el número exista. Ante errores no se confirma el pedido y se muestra ayuda junto al campo, con role="alert" y aria-invalid. Se conserva required como validación nativa.

## Pruebas ejecutadas
13/11/2026: npm test aprobó 16 pruebas: 6 existentes y 10 nuevas. Las nuevas cubren nombre vacío de contenido, letras en celular, longitudes incorrectas, prefijo incorrecto, datos válidos, espacios, tildes, guion, apóstrofo y +591. La salida real está en evidencia/pruebas-debate3.txt. npm run build terminó correctamente.

## Resultado y alcance
La función de validación rechazó los casos inválidos y aceptó los válidos probados. La integración compila. La prueba manual de mensajes en navegador queda pendiente; no se presenta como ejecutada. Es un prototipo sin backend: no guarda pedidos ni cobra. Si se incorpora un servidor debe validar también los datos del lado del servidor.

## Caso límite propuesto para responder en el debate
Probaría un nombre válido de exactamente 60 letras y un celular de 8 dígitos que empiece por 6. Después añadiría una letra al nombre. Esperaría que la primera entrada se acepte y la de 61 caracteres se bloquee con un mensaje claro. Este par exacto se propone como prueba adicional.

## Estado de publicación
Código actualizado preparado localmente. GitHub: pendiente de crear/subir. Netlify: la URL original existe pero no se desplegó esta mejora. Las capturas heredadas de evidencia/ muestran la versión anterior del ZIP, no los nuevos mensajes. No se ha implementado RLS ni autenticación.
