# Evidencia 03 — Diccionario de datos operativo

## Comandos ejecutados
1. Script `sql/02-comentarios-diccionario.sql`: `COMMENT` en la tabla y en todas sus columnas, consulta del diccionario y verificación de los `COMMENT` en la bitácora.
2. Exportación a CSV desde PowerShell: `evidencias/diccionario-clientes.csv`.

## Salida
## Diccionario: metadatos estructurales + comentarios
| # | columna | tipo | longitud | nulo | default | descripcion |
| :---: | :--- | :--- | :---: | :---: | :--- | :--- |
| 1 | id | bigint | | NO | nextval('clientes_id_seq'::regclass) | Identificador interno del cliente. Generado por el sistema. |
| 2 | nombre | character varying | 120 | NO | | Nombre completo. Dato personal identificador directo. |
| 3 | correo | character varying | 150 | NO | | Correo de contacto. Dato personal. Uso: notificaciones al cliente. |
| 4 | telefono | character varying | 20 | YES | | Teléfono de contacto. Dato personal. Uso: contacto con el cliente. |
| 5 | rfc | character varying | 13 | YES | | RFC del cliente. Dato personal. Uso: facturación. Cambios auditados en auditoria.cambios_clientes. |
| 6 | edad | integer | | YES | | Edad en años cumplidos. Dato personal. Uso: analítica agregada. |
| 7 | ciudad | character varying | 80 | YES | | Ciudad de residencia del cliente. Dato personal (ubicación). Uso: logística y analítica agregada. |
| 8 | codigo_postal | character varying | 10 | YES | | Código postal del cliente. Dato personal (ubicación). Uso: envíos y facturación. |
| 9 | fecha_alta | date | | YES | CURRENT_DATE | Fecha en que se registró el cliente. Dato operativo. Uso: antigüedad y analítica. |
| 10 | segmento | character varying | 20 | YES | | Segmento comercial asignado al cliente. Dato operativo interno. Uso: campañas y analítica agregada. |

## Los COMMENT quedaron en la bitácora? (log_statement = 'mod')

| id | fecha | comentario |
| :---: | :--- | :--- |
| 31 | 2026-11-30 15:36:50.958 | COMMENT ON TABLE clientes IS 'Clientes de Comercializadora N |

## Diccionario completado
Columnas del motor: `evidencias/diccionario-clientes.csv`. Lo que el motor no conoce:

| Columna | Clasificación (Unidad II) | Finalidad | Control aplicado | ¿Cambios auditados? | Regla de calidad |
|---|---|---|---|---|---|
| id | Identificador interno | Identificar el registro | Generado por el sistema (secuencia); no acepta nulos | Sí, LAB-01 Parte B | Único y no nulo (clave) |
| nombre | Dato personal (identificador directo) | Identificación del cliente | Privilegios mínimos (E2); no acepta nulos | Sí, LAB-01 Parte B | No nulo; máximo 120 caracteres |
| correo | Dato personal | Notificaciones al cliente | Privilegios mínimos (E2); no acepta nulos | Sí, LAB-01 Parte B | No nulo; formato de correo y único en minúsculas (C1, C4) |
| telefono | Dato personal | Contacto con el cliente | Privilegios mínimos (E2) | Sí, LAB-01 Parte B | Opcional; si existe, 10 dígitos |
| rfc | Dato personal | Facturación | Vista enmascarada para soporte (U2) | Sí, LAB-01 Parte B | Acepta nulos en el motor; para facturar debe ser obligatorio y con formato RFC (C2, C3) |
| edad | Dato personal | Analítica agregada | Privilegios mínimos (E2) | Sí, LAB-01 Parte B | Opcional; si existe, entre 18 y 120 (C5) |
| ciudad | Dato personal (ubicación) | Logística y analítica agregada | Privilegios mínimos (E2) | Sí, LAB-01 Parte B | Opcional; máximo 80 caracteres |
| codigo_postal | Dato personal (ubicación) | Envíos y facturación | Privilegios mínimos (E2) | Sí, LAB-01 Parte B | Opcional; 5 dígitos (el motor acepta hasta 10, por eso entró `8000`) |
| fecha_alta | Dato operativo | Antigüedad y analítica | Valor por defecto del sistema (`CURRENT_DATE`) | Sí, LAB-01 Parte B | No futura |
| segmento | Dato operativo interno | Campañas y analítica agregada | Privilegios mínimos (E2) | Sí, LAB-01 Parte B | Valores del catálogo de segmentos; máximo 20 caracteres |
## Respuestas
1. **Ventaja de guardar el significado en `COMMENT`:** el significado viaja con el objeto (se conserva en respaldos y migraciones), se consulta con SQL desde el propio motor (`col_description`) y es más difícil que quede desactualizado que un documento aparte; cualquiera con acceso a la base puede entender qué es cada columna.
2. **¿Quedaron registrados los `COMMENT` en la bitácora? ¿Con qué nivel de `log_statement`?** Sí, con `log_statement = 'mod'`: este nivel registra las sentencias de definición (DDL), entre ellas `COMMENT ON`, y las de modificación de datos. La salida de la consulta sobre `dba.bitacora` (arriba) lo demuestra.
3. **Información del diccionario que debe mantenerse fuera del motor:** la clasificación formal aprobada y su vigencia, la finalidad y base de uso aprobada, los propietarios por nombre y puesto, y el historial de decisiones y aprobaciones. Un `COMMENT` puede ser modificado por quien tenga privilegios sobre el objeto y no registra quién aprobó qué, por lo que esa información necesita versionado y aprobación independiente.