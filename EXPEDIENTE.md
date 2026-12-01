# Expediente de auditoría interna — Base comercial

Comercializadora Norte S.A. de C.V. Las horas están en CST (UTC-6). Las referencias a líneas corresponden a los archivos de `evidencias/` (las exportaciones conservan la numeración del archivo de log original). Los roles organizacionales (Gerencia Comercial, Auditoría interna, Comité de cambios, Responsable de seguridad de la información) son los propuestos en `evidencias/02-responsables.md`.

## 1. Alcance
| Elemento | Detalle |
|---|---|
| Sistemas | PostgreSQL 18, base `comercial`, en `localhost:5432` (instalación en Windows, ruta `C:/Program Files/PostgreSQL/18/data`, referencia: `evidencias/E5-bitacora-postgresql-2026-11-18.log` línea 264). MongoDB 7, base `comercial`, en `localhost:27017` (contenedor `dba-u3-mongo`, referencia: `evidencias/04-catalogo.md`) |
| Forma de despliegue | PostgreSQL como servicio local; MongoDB Community en contenedor, sin auditoría nativa |
| Periodo revisado | Del 2026-11-17 al 2026-11-30 en PostgreSQL (archivos de log del 17, 18, 25 y 30 de noviembre). En MongoDB, la exportación de `bitacora-mongod.log` y de `system.profile` hecha el 2026-11-24 (UTC) |
| Responsable del expediente | Luis Alejandro Navarrete Díaz (DBA del laboratorio) |
| Limitación de alcance | La misma persona opera la base, genera las evidencias y concilia los cambios (ver sección 9) |

## 2. Configuración de auditoría (A3)
| Mecanismo | Estado verificado | Evidencia |
|---|---|---|
| Colector de logs | `logging_collector = on` | `evidencias/E1-configuracion-registro.txt` |
| Registro de conexiones y desconexiones | `log_connections = on` y `log_disconnections = on`. El primero se activó con `ALTER SYSTEM` el 2026-11-17 a las 19:00:17.627 | E1; `evidencias/E5-bitacora-postgresql-2026-11-17.log` línea 40 |
| Registro de sentencias | `log_statement = mod` (DDL y modificaciones; no registra `SELECT`). Se fijó el 2026-11-18 a las 15:18:14.683 y 15:20:58.731 | E1; `evidencias/E5-bitacora-postgresql-2026-11-18.log` líneas 80 y 81 |
| Prefijo de línea | `%m [%p] user=%u db=%d app=%a client=%h`: cada línea trae usuario, base, aplicación y cliente | E1 |
| Auditoría de datos | Disparador `trg_auditoria_clientes` sobre `clientes`, habilitado (`tgenabled = O`), que escribe en `auditoria.cambios_clientes` | `evidencias/E3-disparadores.txt`; muestra en `evidencias/E4-muestra-auditoria.txt` (eventos 11 a 20) |
| Consulta de la bitácora | Vista `dba.bitacora`, creada el 2026-11-17 a las 19:05:14.361. Lee solo el archivo vigente (84 líneas, todas del 2026-11-30) | `evidencias/E5-bitacora-postgresql-2026-11-17.log` línea 89; `evidencias/06-conciliacion.md` |
| Privilegios vigentes | `app_ventas`: SELECT y UPDATE sobre `clientes`; `soporte_ana`: SELECT | `evidencias/E2-privilegios.txt` |
| Registro de cambios | `gobierno.solicitudes_cambio` con el folio CAM-2026-014 | `sql/04-registro-cambios.sql`; `evidencias/06-conciliacion.md` |
| MongoDB: perfilador | Exportación de `system.profile` (operaciones `update`, `find` y `remove` con usuario, cliente, aplicación y momento) | `evidencias/E6-mongodb/system-profile.json` y `system-profile-actividad3.json` |
| MongoDB: bitácora | Exportación de `mongod` (autenticaciones exitosas y fallidas, cambios del perfilador) | `evidencias/E6-mongodb/bitacora-mongod.log` |
| MongoDB: comparación | Qué eventos se observan en cada escenario (PostgreSQL, MongoDB Community, MongoDB Enterprise) | `evidencias/E6-mongodb/09-comparacion.md` |
| Integridad de las exportaciones | SHA-256 de cada exportación; los hashes se recalcularon al preparar este expediente y coinciden | `evidencias/E5-bitacora-postgresql.sha256`; `evidencias/E6-mongodb/hashes.sha256` |

## 3. Bitácora interpretada (A3, A5)
Cada evento se interpreta con: quién, cuándo, desde dónde, qué ocurrió, tipo de evento y qué prueba.

### Evento 1 — Incidente del RFC de María García (cliente 3)
- **Quién:** el usuario de base de datos `app_ventas` (una cuenta de aplicación; la bitácora no identifica a la persona).
- **Cuándo:** 2026-11-18 a las 15:59:34.955 y de nuevo a las 16:13:22.109.
- **Desde dónde:** `client=127.0.0.1`, aplicación `appventas-web` en la primera sesión y `app-ventas-web` en la segunda; autenticación `scram-sha-256` con TLS 1.3 (líneas 263 a 265 y 312 a 314).
- **Qué ocurrió:** `UPDATE clientes SET rfc = 'GAMA780912ZZZ' WHERE id = 3`. El RFC vigente del cliente 3 es `GAMA780912GHI`, que `postgres` restauró después (líneas 351, 360 y 380).
- **Tipo de evento:** modificación de datos (DML) sobre un dato fiscal.
- **Qué prueba:** que la cuenta `app_ventas` (con UPDATE concedido, E2) cambió el RFC dos veces, sin solicitud de cambio, y que la bitácora permite atribuir el cambio a una cuenta, un cliente y una hora. No prueba qué persona estaba detrás de la aplicación. Cita: `evidencias/E5-bitacora-postgresql-2026-11-18.log` líneas 266 y 315.

### Evento 2 — Desactivación del disparador de auditoría por `postgres`
- **Quién:** `postgres` (propietario de la tabla).
- **Cuándo:** 2026-11-18 a las 16:27:33.842, 16:29:12.552, 16:30:11.321 y 16:35:05.178.
- **Desde dónde:** `client=::1`, aplicación `pgAdmin 4 - CONN:5123666`.
- **Qué ocurrió:** `ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes`. En la línea 350 la misma sentencia incluye `DISABLE`, el `UPDATE` del RFC de `id = 3` a `GAMA780912GHI` y `ENABLE`; en las líneas 359 y 379 el `UPDATE` queda entre un `DISABLE` y un `ENABLE` separados (líneas 360 y 380).
- **Tipo de evento:** cambio de estructura (DDL) que afecta un control de auditoría.
- **Qué prueba:** que el administrador puede apagar la auditoría de datos y que los `UPDATE` hechos en ese momento no quedan en `auditoria.cambios_clientes`, aunque la bitácora de PostgreSQL sí conserva la sentencia. Ninguno tiene folio. Cita: `E5-bitacora-postgresql-2026-11-18.log` líneas 350 a 352, 359 a 361, 362 a 368 y 379 a 381.

### Evento 3 — Intentos rechazados de `app_ventas`
- **Quién:** `app_ventas`.
- **Cuándo:** 2026-11-18 a las 16:27:02.513 y 16:34:43.590.
- **Desde dónde:** `client=127.0.0.1`, aplicaciones `appventas-web` y `app-ventas-web`.
- **Qué ocurrió:** intentó `DELETE FROM auditoria.cambios_clientes` y `ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes`. El motor respondió `permission denied for schema auditoria` y `must be owner of table clientes`.
- **Tipo de evento:** intento de manipulación de la evidencia, bloqueado por privilegios (errores de autorización).
- **Qué prueba:** que la separación de privilegios funciona contra la cuenta de aplicación, y que la cuenta intentó alterar el control. Cita: `E5-bitacora-postgresql-2026-11-18.log` líneas 339 a 346 y 372 a 377.

### Evento 4 — Cambio autorizado: columna `canal_alta`
- **Quién:** `postgres`.
- **Cuándo:** 2026-11-30 a las 16:31:45.880.
- **Desde dónde:** `client=::1`, aplicación `pgAdmin 4 - CONN:9179309`.
- **Qué ocurrió:** `ALTER TABLE clientes ADD COLUMN canal_alta VARCHAR(20)`, registrado como continuación del `INSERT INTO gobierno.solicitudes_cambio` de la línea 67.
- **Tipo de evento:** cambio de estructura en producción, con folio.
- **Qué prueba:** que el cambio ocurrió dentro de la ventana de CAM-2026-014 (16:26:45 a 17:31:45, aprobado por el Comité de cambios). Es el único cambio con folio. Cita: `E5-bitacora-postgresql.log` líneas 67 a 71; `evidencias/06-conciliacion.md`.

### Evento 5 — Contraseña en la bitácora
- **Quién:** `postgres`.
- **Cuándo:** 2026-11-18 a las 15:06:28.960.
- **Desde dónde:** `client=::1`, aplicación `pgAdmin 4 - CONN:8090263`.
- **Qué ocurrió:** `CREATE ROLE rol_temporal LOGIN PASSWORD '...'`. El archivo de log original conservó la contraseña; la exportación la sustituye por `<REDACTED>`.
- **Tipo de evento:** creación de un rol (DDL) con exposición de un secreto.
- **Qué prueba:** que `log_statement = mod` registra el secreto en texto claro y que las bitácoras solo pueden compartirse tras enmascararlas. Cita: `E5-bitacora-postgresql-2026-11-18.log` línea 43.

## 4. Elementos de gobierno (A1, A2)
| Elemento | Contenido | Evidencia |
|---|---|---|
| Responsables | Propietario, custodio, usuarios y aprobadores de 5 conjuntos de datos. El DBA es custodio de todos; ninguna bitácora ni auditoría tiene como propietario a quien opera `clientes` | `evidencias/02-responsables.md` |
| Catálogo | 6 conjuntos de datos en 2 motores: CAT-01 clientes, CAT-02 auditoría de clientes, CAT-03 registro de cambios, CAT-04 clientes (MongoDB), CAT-05 perfilado, CAT-06 bitácora de PostgreSQL. `clientes` tiene 9 filas estimadas y `auditoria.cambios_clientes` 20 | `evidencias/04-catalogo.md`; `sql/03-inventario-tablas.sql` |
| Diccionario | Columnas de `clientes` (tipo, longitud, nulos, descripción con `COMMENT`), complementadas con clasificación, finalidad, control y regla de calidad. La exportación contiene 10 columnas; `canal_alta` se agregó después (2026-11-30 16:31:45) y no aparece en ella | `evidencias/03-diccionario.md`; `evidencias/diccionario-clientes.csv`; `sql/02-comentarios-diccionario.sql` |
| Calidad de datos | 6 hallazgos (C1 a C6) con la decisión asignada a Gerencia Comercial | `evidencias/01-calidad.md` |

## 5. Conservación (A3)
Criterio razonado de `evidencias/05-conservacion.md`. Los plazos dependientes de una obligación normativa son “plazo a confirmar con el área jurídica”; los periodos son propuestas, no plazos legales.
| Registro | Periodo propuesto | Sensibilidad |
|---|---|---|
| Accesos de PostgreSQL | 12 meses | Media |
| Cambios de privilegios y estructura | 24 meses | Alta |
| Modificaciones de datos (`log_statement = 'mod'`) | 12 meses | Alta |
| `auditoria.cambios_clientes` | 24 meses (datos personales anonimizados al eliminar al cliente) | Alta |
| Bitácora de mongod | 12 meses | Media |
| `system.profile` | 12 meses (exportado con hash) | Alta |
| Instantáneas de privilegios (MongoDB) | 24 meses | Alta |

Situación observada: el servidor conservaba 166 archivos de log al revisar (`evidencias/06-conciliacion.md`), sin un periodo de conservación documentado antes de esta unidad.

## 6. Políticas (A4)
| Política | Regla (resumen) | Evidencia nombrada |
|---|---|---|
| POL-01 Acceso | Todo acceso o cambio de privilegios requiere solicitud aprobada por el propietario; revisión mensual de GRANT y REVOKE | `E2-privilegios.txt`, `E5-bitacora-postgresql.log`, `06-conciliacion.md`, `gobierno.solicitudes_cambio`. El acta de revisión hoy no existe |
| POL-02 Respaldo | Respaldo diario por motor, almacenado fuera del servidor, con prueba trimestral por una persona distinta al DBA | Hashes de `E5-bitacora-postgresql.sha256` y `E6-mongodb/hashes.sha256`. El registro de respaldos y el acta de prueba hoy no existen (Unidad V) |
| POL-03 Retención | Datos mientras exista la relación; bitácoras 12 o 24 meses | `05-conservacion.md`, `04-catalogo.md`. El acta de eliminación hoy no existe |
| POL-04 Restauración | Solicitud aprobada por el propietario y el Comité de cambios; no sobrescribe `auditoria.*` | `gobierno.solicitudes_cambio`. El registro de restauraciones hoy no existe (Unidad V) |
| POL-05 Datos sensibles | Acceso con justificación aprobada; soporte con vista enmascarada; bitácoras enmascaradas antes de compartirse | `E2`, `E4`, `E5-bitacora-postgresql.log`. El registro de lecturas hoy no existe |
| POL-06 Cambios en producción | Solicitud con folio y ventana, ejecución dentro de la ventana y conciliación mensual | `gobierno.solicitudes_cambio` (CAM-2026-014), `E5-bitacora-postgresql.log`, `06-conciliacion.md`. El acta de conciliación mensual hoy no existe |

Detalle completo en `politicas/POL-01-Acceso.md` a `politicas/POL-06-cambios-produccion.md`.

## 7. Conciliación de cambios (A5)
Resultado de `evidencias/06-conciliacion.md`:
- Solo existe una solicitud registrada, CAM-2026-014. El registro de cambios se creó el 2026-11-30 a las 16:30, por lo que los cambios anteriores no podían tener folio.
- El filtro extrajo 42 sentencias de estructura y privilegios de los archivos de log; ninguna tiene folio. La única sentencia con folio es `ALTER TABLE clientes ADD COLUMN canal_alta` (CAM-2026-014), que el filtro no lista como fila propia porque la bitácora la guarda como continuación de la línea 67.
- Los cambios sin folio se clasifican como preparación del laboratorio (configuración del registro, vista `dba.bitacora`, privilegios, columna `segmento`, roles `rol_temporal` y `soporte_ana`, esquema, función y disparador de auditoría) y como hallazgos reales (desactivación del disparador, contraseñas en los archivos de log, cambios de contraseña de `postgres` sin solicitud).
- Los intentos de `app_ventas` contra la auditoría fueron rechazados por el motor (hallazgo H-06).

## 8. Hallazgos
| ID | Hallazgo | Fuente | Severidad | Impacto | Recomendación | Decisión requerida de |
|---|---|---|---|---|---|---|
| H-01 | Calidad de datos: duplicados (1, 8, 10 y 9, 11), RFC incompleto o ausente, correo y edad inválidos, teléfono y código postal incompletos. Los ids 10 y 11 provienen de una segunda ejecución del `INSERT` y no se eliminaron | `evidencias/01-calidad.md`; `E4-muestra-auditoria.txt` (eventos 17 a 20) | Media | Facturas con RFC erróneo, clientes contactados dos veces, estadísticas distorsionadas | Corregir con solicitud de cambio; agregar `UNIQUE`, `CHECK` y `NOT NULL` como restricciones | Gerencia Comercial; Comité de cambios para las restricciones |
| H-02 | La auditoría de datos se desactivó cuatro veces con `postgres`, sin folio. Mientras está desactivada, los cambios en `clientes` no quedan en `auditoria.cambios_clientes` | `E5-bitacora-postgresql-2026-11-18.log` líneas 350, 359, 362 y 379; `06-conciliacion.md` | Alta | Cambios de datos sin rastro en la auditoría; el propietario técnico puede apagar su propio control | Que desactivar un disparador requiera folio (POL-06); alertar sobre `DISABLE TRIGGER` en la bitácora; revisión por una persona distinta al DBA | Auditoría interna y Comité de cambios |
| H-03 | Cambios de configuración, privilegios y estructura en producción sin solicitud de cambio (todos menos `canal_alta`) | `06-conciliacion.md` | Media | No se puede demostrar que los cambios estaban autorizados | Registrar toda solicitud en `gobierno.solicitudes_cambio` y conciliar mensualmente | Comité de cambios |
| H-04 | Huecos de evidencia: `log_statement` no era `mod` antes del 2026-11-18 15:18; la vista `dba.bitacora` aparece solo como `CREATE OR REPLACE`; `dba.bitacora` lee solo el archivo vigente (84 líneas frente a 166 archivos); las exportaciones rotadas se leyeron como `LATIN1` y algunos acentos se alteraron | `06-conciliacion.md` (respuesta 3); `07-evidencias-tecnicas.md`; `E5-bitacora-postgresql-2026-11-17.log` línea 89 | Media | Los cambios previos a esas fechas no se pueden conciliar | Fijar la configuración de registro desde la instalación y exportar todos los archivos con hash | Responsable de seguridad de la información |
| H-05 | Contraseñas en texto claro en los archivos de log (`CREATE ROLE ... PASSWORD`, `ALTER USER postgres PASSWORD`). Solo las copias exportadas están enmascaradas | `E5-bitacora-postgresql-2026-11-18.log` líneas 43 y 483; `...-2026-11-25.log` línea 349; `E5-bitacora-postgresql.log` línea 8 | Alta | Cualquiera con acceso a los logs obtiene credenciales | Cambiar las contraseñas expuestas, restringir la lectura de los logs y evitar sentencias con contraseña (usar `\password`) | Responsable de seguridad de la información |
| H-06 | `app_ventas` intentó borrar `auditoria.cambios_clientes` y desactivar el disparador; el motor rechazó ambos intentos | `E5-bitacora-postgresql-2026-11-18.log` líneas 339 a 346 y 372 a 377 | Media | La cuenta de aplicación intentó alterar la evidencia; el control funcionó, pero el intento no se escaló | Alertar sobre errores de autorización en `auditoria`; revisar el uso de la cuenta con el propietario | Gerencia Comercial y Responsable de seguridad de la información |
| H-07 | Incidente del RFC: `app_ventas` cambió el RFC del cliente 3 dos veces sin solicitud; `postgres` lo restauró con el disparador desactivado | `E5-bitacora-postgresql-2026-11-18.log` líneas 266, 315, 350 a 352, 360 y 380 | Alta | Dato fiscal alterado sin autorización; la restauración no quedó en la auditoría | Aprobar por el propietario toda corrección de RFC y hacerla con la auditoría activa | Gerencia Comercial |
| H-08 | Las lecturas de datos personales no se registran en PostgreSQL (`log_statement = mod` y sin `pgaudit`) | `E1-configuracion-registro.txt`; `E6-mongodb/09-comparacion.md` | Media | No se puede demostrar quién consultó datos sensibles | Evaluar `pgaudit` para las columnas sensibles | Responsable de seguridad de la información |
| H-09 | MongoDB Community no tiene auditoría nativa: el perfilador es efímero (1 MB), no guarda el valor anterior y no registra cambios de privilegios; solo existen las instantáneas | `E6-mongodb/09-comparacion.md`; `E6-mongodb/system-profile.json` | Media | Trazabilidad parcial en MongoDB | Exportar el perfilador con hash de forma periódica o evaluar auditoría nativa | Responsable de seguridad de la información |
| H-10 | Respaldo y restauración sin registro ni actas de prueba | `politicas/POL-02-respaldo.md`; `politicas/POL-04-restauracion.md` | Media | No se puede demostrar que existen respaldos válidos | Definir los procedimientos y el registro en la Unidad V | Propietarios de los datos |
| H-11 | `soporte_ana` sigue vigente en E2 aunque la bitácora tiene dos sentencias `DROP ROLE soporte_ana` | `E2-privilegios.txt`; `E5-bitacora-postgresql-2026-11-18.log` líneas 111 y 118 | Baja | Estado de privilegios distinto de la intención del cambio | Confirmar con el propietario si el rol debe existir | Gerencia Comercial |

Los hallazgos se registran tal como se observaron; ninguno se corrigió sin dejar registro.

## 9. Limitaciones conocidas y riesgos aceptados (A6)
| Limitación | Estado | Quién debería aceptar el riesgo |
|---|---|---|
| La auditoría puede ser desactivada por el administrador (`DISABLE TRIGGER`) | **Verificado** (líneas 350, 359, 362 y 379 del log del 2026-11-18) | Auditoría interna |
| Las lecturas no se auditan sin `pgaudit` | **Verificado** (E1: `log_statement = mod`; `09-comparacion.md`) | Responsable de seguridad de la información |
| MongoDB Community sin auditoría nativa; el perfilador solo retiene 1 MB y no guarda el valor anterior | **Verificado** (`09-comparacion.md`; `system-profile.json`) | Responsable de seguridad de la información |
| Los logs contienen secretos en texto claro; las exportaciones se enmascaran solo en copias | **Verificado** (línea 43 del log del 2026-11-18) | Responsable de seguridad de la información |
| E1 muestra la configuración de hoy, no demuestra el periodo completo | **Verificado** (los cambios del 17 y 18 de noviembre aparecen en los logs) | Auditoría interna |
| `dba.bitacora` solo lee el archivo vigente | **Verificado** (84 líneas frente a 166 archivos) | Responsable de seguridad de la información |
| Las exportaciones rotadas tienen acentos alterados por codificación | **Verificado** (`07-evidencias-tecnicas.md`) | Responsable de seguridad de la información |
| La misma persona opera, genera evidencia y concilia | **Verificado** en este laboratorio | Auditoría interna |
| La conciliación depende de `log_statement`; lo ocurrido antes del 2026-11-18 15:18 no es verificable | **Verificado** (`06-conciliacion.md`, respuesta 3) | Auditoría interna |
| Auditoría nativa de MongoDB Enterprise/Atlas | **Documentado, no practicado** | Responsable de seguridad de la información |
| `pgaudit` | **Documentado, no practicado** | Responsable de seguridad de la información |
| Respaldo, restauración y sus actas | **Documentado, no practicado** (Unidad V) | Propietarios de los datos |
| Plazos legales de conservación | **Documentado, no practicado**: pendientes de confirmar con el área jurídica | Área jurídica |

## 10. Índice de evidencias
| Archivo | Contenido | SHA-256 |
|---|---|---|
| `evidencias/01-calidad.md` | Hallazgos de calidad de datos | — |
| `evidencias/02-responsables.md` | Propietarios, custodios y usuarios | — |
| `evidencias/03-diccionario.md` | Diccionario complementado | — |
| `evidencias/04-catalogo.md` | Catálogo mínimo | — |
| `evidencias/05-conservacion.md` | Criterio de conservación | — |
| `evidencias/06-conciliacion.md` | Registro de cambios y conciliación | — |
| `evidencias/07-evidencias-tecnicas.md` | Descripción de E1 a E6 | — |
| `evidencias/diccionario-clientes.csv` | Diccionario exportado | — |
| `evidencias/E1-configuracion-registro.txt` | Configuración de registro | — |
| `evidencias/E2-privilegios.txt` | Privilegios vigentes | — |
| `evidencias/E3-disparadores.txt` | Disparadores | — |
| `evidencias/E4-muestra-auditoria.txt` | Muestra de la auditoría de datos | — |
| `evidencias/E5-bitacora-postgresql-2026-11-17.log` | Bitácora del 17 de noviembre | `401dcf793035571c05de3a5a8d90759124a40c10f98108a246eae59c761ebcae` |
| `evidencias/E5-bitacora-postgresql-2026-11-18.log` | Bitácora del 18 de noviembre | `b2dd438f66c465df1780f9715f75c3a8c6c94a6fa2e6d3995d1e619c0b56794d` |
| `evidencias/E5-bitacora-postgresql-2026-11-25.log` | Bitácora del 25 de noviembre | `d58b0fdb15075bb7b4561282528299d45d1087b225434d68c5521f3de8d7d821` |
| `evidencias/E5-bitacora-postgresql.log` | Bitácora vigente (2026-11-30) | `71606f4466266f1ca0fd925b5d38addc19f8653d0a4b5f6d11a2c4f6ba835764` |
| `evidencias/E5-bitacora-postgresql.sha256` | Hashes de E5 | — |
| `evidencias/E6-mongodb/system-profile.json` | Perfilador tras el reinicio | `f845f2e7d8e876377174154a36fc8377aab72170a962984b8fc4944069c01b88` |
| `evidencias/E6-mongodb/system-profile-actividad3.json` | Perfilador de la Actividad 3 del LAB-02 | `74af1399842ae2258be31acc0344a498af3334d30e5496416a8a0bd68832da00` |
| `evidencias/E6-mongodb/bitacora-mongod.log` | Bitácora de mongod | `f44fbb676fbabb2c1054583c41af86e1ab709bcfffc6de2288c3155e11f30342` |
| `evidencias/E6-mongodb/hashes.sha256` | Hashes de MongoDB | — |
| `evidencias/E6-mongodb/09-comparacion.md` | Comparación de escenarios | — |
| `politicas/POL-01-Acceso.md` a `politicas/POL-06-cambios-produccion.md` | Seis políticas | — |
| `sql/01-verificaciones-calidad.sql`, `sql/02-comentarios-diccionario.sql`, `sql/03-inventario-tablas.sql`, `sql/04-registro-cambios.sql` | Scripts | — |

## Anexo — Preguntas de reflexión
1. **¿Por qué el gobierno de datos no es “burocracia” en el contexto del problema inicial?** El problema inicial era no poder responder quién cambió el RFC y quién decide si puede cambiarse. Sin propietario, política y evidencia, esas preguntas no tienen respuesta. Aquí el incidente del cliente 3 (H-07) solo pudo atribuirse a una cuenta y a una hora gracias a la bitácora, y no se puede calificar de indebido sin una política escrita (POL-06).
2. **¿Qué diferencia hay entre el propietario técnico de una tabla y el propietario del dato?** El propietario técnico (`pg_get_userbyid`, aquí `postgres`) es quien posee el objeto en el motor y puede, por ejemplo, desactivar el disparador. El propietario del dato (Gerencia Comercial) decide para qué se usa, quién accede y cuándo se corrige o elimina. En este expediente `postgres` pudo apagar la auditoría (H-02) sin que ninguna decisión del propietario del dato lo respaldara.
3. **¿Por qué una política sin evidencia no supera una auditoría?** Porque una afirmación no demuestra que el control exista y funcione. POL-01 exige revisar mensualmente GRANT y REVOKE, pero hoy no existe un acta de esa revisión; solo la parte respaldada por la bitácora y `gobierno.solicitudes_cambio` es demostrable.
4. **¿Qué parte del expediente sería la más difícil de mantener actualizada?** La conciliación y las exportaciones con hash, porque dependen de una extracción periódica y de que alguien distinto al DBA las revise. Lo resolvería programando la exportación mensual de los logs con hash, registrando cada solicitud en `gobierno.solicitudes_cambio` desde el inicio y asignando la revisión a Auditoría interna.
5. **¿Qué hallazgo tiene mayor impacto y por qué?** H-02 (auditoría de datos desactivada): afecta al control del que dependen los demás hallazgos, ya que mientras el disparador está apagado los cambios en `clientes` (incluida la restauración del RFC de H-07) no quedan en la auditoría de datos. Le sigue H-05 (contraseñas en los logs), porque expone credenciales.
6. **¿Por qué documentar una limitación es preferible a ocultarla?** Porque la auditoría la encontrará de todos modos y una limitación declarada con su responsable de aceptación demuestra control del riesgo, mientras que una oculta desacredita el resto de la evidencia. En este expediente la limitación de la misma persona como DBA y conciliador, y el hueco de `log_statement` anterior al 18 de noviembre, se declaran en la sección 9.