# Evidencia 02 — Propietarios, custodios y usuarios

Matriz de la Unidad II ampliada con las figuras de la sección 4.2 y con los objetos de esta unidad. Los roles organizacionales son propuestos para la práctica.

| Conjunto de datos | Propietario | Custodio | Usuarios autorizados | Quién aprueba accesos | Quién aprueba correcciones |
|---|---|---|---|---|---|
| `comercial.public.clientes` (PostgreSQL) | Gerencia Comercial | DBA | Aplicación de ventas (`app_ventas`); soporte (`soporte_ana`, solo lectura) | Gerencia Comercial | Gerencia Comercial |
| `auditoria.cambios_clientes` (PostgreSQL) | Auditoría interna | DBA | Auditoría interna (lectura); DBA (administración, sin modificar registros) | Auditoría interna | Nadie corrige registros: es evidencia; cualquier excepción la aprueba Auditoría interna |
| Bitácora de PostgreSQL (archivos de log y `dba.bitacora`) | Responsable de seguridad de la información | DBA | Auditoría interna; DBA responsable de seguridad | Responsable de seguridad de la información | Nadie corrige: se conserva tal cual; los secretos se enmascaran solo en copias |
| `comercial.clientes` (MongoDB) | Gerencia Comercial | DBA | Aplicación de la tienda en línea (`app_ventas`) | Gerencia Comercial | Gerencia Comercial |
| `comercial.system.profile` (MongoDB) | Responsable de seguridad de la información | DBA | Auditoría interna; DBA | Responsable de seguridad de la información | Nadie corrige: se exporta y se conserva con hash |

## Respuestas
1. **¿Por qué el propietario de `auditoria.cambios_clientes` no debería ser el mismo que opera `clientes`?** Por separación de funciones: quien opera los datos podría alterar o borrar la evidencia de sus propios cambios. En el LAB-01 se vio que el disparador de auditoría puede desactivarse. La evidencia debe depender de un responsable independiente (Auditoría interna), y el DBA solo la custodia.
2. **¿Quién debería poder leer las bitácoras y la vista `dba.bitacora`?** Solo Auditoría interna y el DBA responsable de seguridad, con acceso mínimo, y no la aplicación ni soporte. En el LAB-01 se observó que la bitácora contiene secretos: la sentencia `CREATE ROLE ... PASSWORD` dejó una contraseña en texto claro; además registra sentencias con datos personales.
3. **¿Qué ocurre si nadie tiene asignada la responsabilidad de un dato?** Nadie decide quién accede, cuándo se corrige o cuánto se conserva, y nadie responde por un cambio indebido. Es el problema inicial de la unidad: "¿quién cambió el RFC?" y "¿quién decide si puede cambiarse?" quedan sin respuesta, y el riesgo no lo acepta nadie.
