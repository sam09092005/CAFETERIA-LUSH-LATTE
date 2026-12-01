# Pruebas reales de H4 · Por completar

No ejecutadas en el remoto desde este paquete. Usar registros ficticios y nunca adjuntar secretos. Registrar fecha, usuario de prueba A/B (sin contraseñas), código de pedido, operación, resultado esperado, obtenido y evidencia.

| Prueba | Esperado | Obtenido | Evidencia |
|---|---|---|---|
| Crear desde React | Pedido e ítems guardados con total calculado | PENDIENTE | |
| Recargar | Pedido vuelve a consultarse desde Supabase | PENDIENTE | |
| Editar contacto/retiro | Guarda y persiste al consultar | PENDIENTE | |
| Eliminar pedido de prueba | Borrado y cascada de ítems | PENDIENTE | |
| Entrada inválida | No guarda; mensaje claro | PENDIENTE | |
| Error de red | Sin éxito falso; conserva formulario | PENDIENTE | |
| Usuario B intenta leer/modificar/eliminar pedido de A | Sin acceso a datos ajenos, sin cambios | PENDIENTE | |
| Sesión cerrada intenta crear | Denegado en servidor | PENDIENTE | |
| Precio manipulado / petición inválida | Rechazo o cálculo autorizado; sin guardado parcial | PENDIENTE | |

No usar el SQL Editor privilegiado como única prueba de RLS. La verificación con dos usuarios debe ejecutarse con sesiones normales de cliente.
