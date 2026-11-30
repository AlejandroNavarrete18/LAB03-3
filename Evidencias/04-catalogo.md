# Evidencia 04 — Catálogo mínimo de datos


## Salida
| esquema | tabla | propietario_tecnico | filas_estimadas | tamano | descripcion |
| :--- | :--- | :--- | :---: | :---: | :--- |
| auditoria | cambios_clientes | postgres | 20 | 64 kB | |
| public | clientes | postgres | 9 | 24 kB | Clientes de Comercializadora Norte. Propietario: Gerencia Comercial. Custodio: DBA. Clasificación: confidencial (contiene datos personales). |


## Catálogo
| ID | Conjunto de datos | Motor | Ubicación | Propietario | Custodio | Clasificación | Contiene datos personales | Finalidad | Conservación | Diccionario |
|---|---|---|---|---|---|---|---|---|---|---|
| CAT-01 | Clientes | PostgreSQL 18 | localhost:5432 / comercial / public.clientes | Gerencia Comercial | DBA | Confidencial | Sí | Operación comercial y facturación | Mientras dure la relación comercial; plazo posterior a confirmar con el área jurídica | `diccionario-clientes.csv` |
| CAT-02 | Auditoría de clientes | PostgreSQL 18 | localhost:5432 / comercial / auditoria.cambios_clientes | Auditoría interna | DBA | Confidencial | Sí (valores antes y después) | Trazabilidad de cambios en clientes | 24 meses; datos personales anonimizados al eliminar al cliente (ver 05-conservacion.md) | No tiene diccionario en este laboratorio |
| CAT-03 | Registro de cambios | PostgreSQL 18 | localhost:5432 / comercial / gobierno.solicitudes_cambio | Comité de cambios | DBA | Interna | No | Evidencia de cambios autorizados (POL-06) | 24 meses | `COMMENT ON TABLE` en el motor |
| CAT-04 | Clientes (tienda) | MongoDB 7 | localhost:27017 (contenedor `dba-u3-mongo`) / comercial / clientes | Gerencia Comercial | DBA | Confidencial | Sí | Catálogo de la tienda en línea | Mientras dure la relación comercial; plazo posterior a confirmar con el área jurídica | No tiene diccionario en este laboratorio |
| CAT-05 | Perfilado | MongoDB 7 | localhost:27017 (contenedor `dba-u3-mongo`) / comercial / system.profile | Responsable de seguridad de la información | DBA | Confidencial | Sí (filtros y valores de consultas) | Trazabilidad de operaciones en MongoDB | Exportación con hash; 12 meses | No aplica (estructura fija del motor, REF-U3-16) |
| CAT-06 | Bitácora de PostgreSQL | PostgreSQL 18 | localhost:5432 / archivos de log del servidor y `dba.bitacora` | Responsable de seguridad de la información | DBA | Confidencial | Sí (sentencias y, a veces, secretos) | Trazabilidad de accesos, cambios y modificaciones | Según 05-conservacion.md | No aplica (formato definido por `log_line_prefix`) |

## Respuestas
1. **¿Por qué CAT-02 y CAT-05 contienen datos personales aunque su propósito sea la auditoría?** Porque guardan copias de los datos que auditan: CAT-02 guarda los valores antes y después de cada cambio de `clientes` (RFC, correo, etc.) y CAT-05 guarda los filtros y valores de las operaciones (por ejemplo, el RFC en un `$set`). Por eso deben tener la misma clasificación, el mismo control de acceso y una retención coherente con la de `clientes`.
2. **¿Qué pasa si CAT-01 y CAT-04 tienen propietarios distintos y el RFC de un cliente difiere entre motores?** Nadie tiene la autoridad para decidir cuál es el valor correcto, y el DBA no puede decidirlo. Habría que escalar el caso, definir un propietario único (o una fuente de verdad) y registrar la decisión. Mientras tanto, se corre el riesgo de facturar o notificar con un dato erróneo. Aquí se asigna el mismo propietario (Gerencia Comercial) para evitarlo.
3. **¿Qué información del catálogo cambia con más frecuencia y quién debe actualizarla?** Filas y tamaño (cambian a diario; los actualiza el DBA con el inventario de tablas), y usuarios autorizados, finalidad y clasificación cuando hay nuevos usos o cambios de estructura (los decide y actualiza el propietario, con apoyo del DBA). El catálogo se revisa cada vez que una solicitud de cambio agregue, elimine o modifique un conjunto de datos.