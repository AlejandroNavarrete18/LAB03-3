# Evidencia 06 — Registro de cambios y conciliación
 
## Salida
 
**Verificación de la ventana de CAM-2026-014** (resultado del script):
 
| folio | aprobado_por | dentro_de_ventana |
|---|---|---|
| CAM-2026-014 | Comité de cambios | true |
 
**Registro de la solicitud** (`gobierno.solicitudes_cambio`):
 
| folio | aprobado_por | ventana_inicio | ventana_fin |
|---|---|---|---|
| CAM-2026-014 | Comité de cambios | 2026-11-30 16:26:45.87935-06 | 2026-11-30 17:31:45.87935-06 |
 
El `ALTER TABLE clientes ADD COLUMN canal_alta VARCHAR(20)` quedó en la bitácora a las 16:31:45.880 (línea 71 del archivo `postgresql-2026-11-30_150718.log`), dentro de esa ventana, y la columna `canal_alta` existe en `clientes`. La bitácora lo guarda como continuación de la sentencia que empieza en la línea 67 (`INSERT INTO gobierno.solicitudes_cambio`), por eso el filtro no lo lista como fila propia.
 
**Alcance de `dba.bitacora`:** tiene 84 líneas, todas del 2026-11-30, porque lee solo el archivo vigente (`postgresql-2026-11-30_150718.log`), que empezó con el reinicio del servidor. El servidor conserva 166 archivos de log.
 
**Sentencias extraídas de los archivos de log** (42 filas, contraseñas enmascaradas):
 
| Archivo | Línea | Momento | Usuario | Sentencia |
|---|---|---|---|---|
| 2026-11-17_000000 | 40 | 2026-11-17 19:00:17.627 | postgres | `ALTER SYSTEM SET log_connections = on;` |
| 2026-11-17_000000 | 89 | 2026-11-17 19:05:14.361 | postgres | `CREATE OR REPLACE VIEW dba.bitacora AS` |
| 2026-11-18_000000 | 40 | 2026-11-18 15:06:15.141 | postgres | `REVOKE UPDATE ON clientes FROM soporte_ana;` |
| 2026-11-18_000000 | 41 | 2026-11-18 15:06:18.204 | postgres | `GRANT UPDATE ON clientes TO app_ventas;` |
| 2026-11-18_000000 | 42 | 2026-11-18 15:06:20.143 | postgres | `ALTER TABLE clientes ADD COLUMN segmento VARCHAR(20);` |
| 2026-11-18_000000 | 43 | 2026-11-18 15:06:28.960 | postgres | `CREATE ROLE rol_temporal LOGIN PASSWORD '<REDACTED>';` |
| 2026-11-18_000000 | 44 | 2026-11-18 15:06:40.363 | postgres | `DROP ROLE rol_temporal;` |
| 2026-11-18_000000 | 80 | 2026-11-18 15:18:14.683 | postgres | `ALTER SYSTEM SET log_statement = 'mod';` |
| 2026-11-18_000000 | 81 | 2026-11-18 15:20:58.731 | postgres | `ALTER SYSTEM SET log_statement = 'mod';` |
| 2026-11-18_000000 | 86 | 2026-11-18 15:24:00.479 | postgres | `REVOKE UPDATE ON clientes FROM soporte_ana;` |
| 2026-11-18_000000 | 93 | 2026-11-18 15:24:03.578 | postgres | `REVOKE UPDATE ON clientes FROM soporte_ana;` |
| 2026-11-18_000000 | 94 | 2026-11-18 15:24:06.465 | postgres | `GRANT UPDATE ON clientes TO app_ventas;` |
| 2026-11-18_000000 | 95 | 2026-11-18 15:24:07.680 | postgres | `ALTER TABLE clientes ADD COLUMN segmento VARCHAR(20);` |
| 2026-11-18_000000 | 98 | 2026-11-18 15:24:12.586 | postgres | `CREATE ROLE rol_temporal LOGIN PASSWORD '<REDACTED>';` |
| 2026-11-18_000000 | 99 | 2026-11-18 15:24:13.744 | postgres | `DROP ROLE rol_temporal;` |
| 2026-11-18_000000 | 111 | 2026-11-18 15:27:56.848 | postgres | `DROP ROLE soporte_ana;` |
| 2026-11-18_000000 | 118 | 2026-11-18 15:29:25.110 | postgres | `DROP ROLE soporte_ana;` |
| 2026-11-18_000000 | 145 | 2026-11-18 15:44:29.335 | postgres | `CREATE SCHEMA auditoria;` |
| 2026-11-18_000000 | 146 | 2026-11-18 15:44:30.936 | postgres | `REVOKE ALL ON SCHEMA auditoria FROM PUBLIC;` |
| 2026-11-18_000000 | 147 | 2026-11-18 15:44:32.945 | postgres | `CREATE TABLE auditoria.cambios_clientes ( id_evento BIGSERIAL PRIMARY KEY,` |
| 2026-11-18_000000 | 163 | 2026-11-18 15:47:48.923 | postgres | `CREATE SCHEMA auditoria;` |
| 2026-11-18_000000 | 166 | 2026-11-18 15:47:51.433 | postgres | `REVOKE ALL ON SCHEMA auditoria FROM PUBLIC;` |
| 2026-11-18_000000 | 197 | 2026-11-18 15:49:29.882 | postgres | `CREATE SCHEMA auditoria;` |
| 2026-11-18_000000 | 200 | 2026-11-18 15:49:36.643 | postgres | `REVOKE ALL ON SCHEMA auditoria FROM PUBLIC;` |
| 2026-11-18_000000 | 201 | 2026-11-18 15:49:40.691 | postgres | `CREATE TABLE auditoria.cambios_clientes ( id_evento BIGSERIAL PRIMARY KEY,` |
| 2026-11-18_000000 | 253 | 2026-11-18 15:55:15.707 | postgres | `REVOKE ALL ON FUNCTION auditoria.registrar_cambio_cliente() FROM PUBLIC;` |
| 2026-11-18_000000 | 277 | 2026-11-18 16:11:18.201 | postgres | `CREATE OR REPLACE FUNCTION auditoria.registrar_cambio_cliente()` |
| 2026-11-18_000000 | 300 | 2026-11-18 16:11:20.801 | postgres | `REVOKE ALL ON FUNCTION auditoria.registrar_cambio_cliente() FROM PUBLIC;` |
| 2026-11-18_000000 | 301 | 2026-11-18 16:11:23.025 | postgres | `CREATE TRIGGER trg_auditoria_clientes` |
| 2026-11-18_000000 | 342 | 2026-11-18 16:27:02.518 | app_ventas | `ALTER TABLE clientes DISABLE` |
| 2026-11-18_000000 | 350 | 2026-11-18 16:27:33.842 | postgres | `ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes;` |
| 2026-11-18_000000 | 359 | 2026-11-18 16:29:12.552 | postgres | `ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes;` |
| 2026-11-18_000000 | 361 | 2026-11-18 16:29:18.907 | postgres | `ALTER TABLE clientes ENABLE TRIGGER trg_auditoria_clientes;` |
| 2026-11-18_000000 | 362 | 2026-11-18 16:30:11.321 | postgres | `ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes;` |
| 2026-11-18_000000 | 368 | 2026-11-18 16:34:05.778 | postgres | `ALTER TABLE clientes ENABLE TRIGGER trg_auditoria_clientes;` |
| 2026-11-18_000000 | 375 | 2026-11-18 16:34:43.595 | app_ventas | `ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes` |
| 2026-11-18_000000 | 379 | 2026-11-18 16:35:05.178 | postgres | `ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes;` |
| 2026-11-18_000000 | 381 | 2026-11-18 16:35:09.103 | postgres | `ALTER TABLE clientes ENABLE TRIGGER trg_auditoria_clientes;` |
| 2026-11-18_000000 | 483 | 2026-11-18 16:52:34.112 | postgres | `ALTER USER "postgres" PASSWORD '<REDACTED>'` |
| 2026-11-25_000000 | 349 | 2026-11-30 15:04:27.460 | postgres | `ALTER USER postgres WITH PASSWORD '<REDACTED>';` |
| 2026-11-30_150718 | 8 | 2026-11-30 15:07:54.873 | postgres | `ALTER USER "postgres" PASSWORD '<REDACTED>'` |
| 2026-11-30_150718 | 53 | 2026-11-30 16:30:00.192 | postgres | `CREATE SCHEMA gobierno;` |
 
## Conciliación
Solo existe una solicitud registrada (CAM-2026-014). El registro de cambios se creó el 2026-11-30 a las 16:30, por lo que todos los cambios anteriores a esa fecha no podían tener folio.
 
| Momento (bitácora) | Usuario | Sentencia | Folio que lo autoriza | ¿Autorizado? | Hallazgo |
|---|---|---|---|---|---|
| 2026-11-17 19:00:17.627 | postgres | `ALTER SYSTEM SET log_connections = on` | — | No | H-03 (Media): cambio de configuración del registro sin solicitud. No hay evidencia de que las conexiones se registraran antes de esta fecha (H-04) |
| 2026-11-18 15:18:14.683 y 15:20:58.731 | postgres | `ALTER SYSTEM SET log_statement = 'mod'` (dos veces) | — | No | H-03 (Media): cambio de configuración del registro sin solicitud |
| 2026-11-17 19:05:14.361 | postgres | `CREATE OR REPLACE VIEW dba.bitacora` | — | No | H-03 (Baja): creación de la vista que lee la bitácora. Solo aparece la sentencia `CREATE OR REPLACE`; no aparece una sentencia `CREATE VIEW` anterior (H-04) |
| 2026-11-18 15:06:15.141, 15:24:00.479 y 15:24:03.578 | postgres | `REVOKE UPDATE ON clientes FROM soporte_ana` | — | No | H-03 (Media): cambio de privilegios sin solicitud registrada |
| 2026-11-18 15:06:18.204 y 15:24:06.465 | postgres | `GRANT UPDATE ON clientes TO app_ventas` | — | No | H-03 (Media): cambio de privilegios sin solicitud registrada |
| 2026-11-18 15:06:20.143 y 15:24:07.680 | postgres | `ALTER TABLE clientes ADD COLUMN segmento VARCHAR(20)` | — | No | H-03 (Media): cambio de estructura sin solicitud registrada |
| 2026-11-18 15:06:28.960 y 15:24:12.586 | postgres | `CREATE ROLE rol_temporal LOGIN PASSWORD '<REDACTED>'` | — | No | H-03 y H-05 (Alta): creación de rol sin solicitud; la sentencia dejó la contraseña en el archivo de log |
| 2026-11-18 15:06:40.363 y 15:24:13.744 | postgres | `DROP ROLE rol_temporal` | — | No | H-03 (Baja): eliminación de un rol temporal sin solicitud |
| 2026-11-18 15:27:56.848 y 15:29:25.110 | postgres | `DROP ROLE soporte_ana` | — | No | H-03 (Media): eliminación de un rol con acceso a `clientes` sin solicitud; la sentencia aparece dos veces |
| 2026-11-18 15:44:29.335, 15:47:48.923 y 15:49:29.882 | postgres | `CREATE SCHEMA auditoria`, `REVOKE ALL ON SCHEMA auditoria FROM PUBLIC` y `CREATE TABLE auditoria.cambios_clientes` | — | No | H-03 (Media): creación del esquema y de la tabla de auditoría sin solicitud; las sentencias se repiten en la bitácora (`CREATE SCHEMA auditoria` aparece tres veces) |
| 2026-11-18 15:55:15.707, 16:11:18.201, 16:11:20.801 y 16:11:23.025 | postgres | `CREATE OR REPLACE FUNCTION auditoria.registrar_cambio_cliente()`, `REVOKE ALL ON FUNCTION ... FROM PUBLIC` y `CREATE TRIGGER trg_auditoria_clientes` | — | No | H-03 (Media): creación del mecanismo de auditoría de datos sin solicitud |
| 2026-11-18 16:27:02.518 y 16:34:43.595 | app_ventas | `ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes` | — | No | H-06 (Media): un usuario de aplicación intentó desactivar el disparador de auditoría y el motor lo rechazó (`ERROR:  must be owner of table clientes`, `E5-bitacora-postgresql-2026-11-18.log` líneas 344 y 376). En las dos sesiones también intentó `DELETE FROM auditoria.cambios_clientes` y fue rechazado (`permission denied for schema auditoria`, líneas 340 y 373). El control funcionó, pero el intento es una señal de uso indebido de la cuenta |
| 2026-11-18 16:27:33.842, 16:29:12.552, 16:30:11.321 y 16:35:05.178 | postgres | `ALTER TABLE clientes DISABLE TRIGGER trg_auditoria_clientes` | — | No | H-02 (Alta): se desactivó la auditoría de datos cuatro veces sin solicitud de cambio (líneas 350, 359, 362 y 379). Las entradas de las líneas 350 y 362 incluyen en la misma sentencia `DISABLE`, `UPDATE` y `ENABLE` |
| 2026-11-18 16:29:18.907, 16:34:05.778 y 16:35:09.103 | postgres | `ALTER TABLE clientes ENABLE TRIGGER trg_auditoria_clientes` | — | No | H-02: reactivación del disparador sin solicitud |
| 2026-11-18 16:52:34.112 | postgres | `ALTER USER "postgres" PASSWORD '<REDACTED>'` | — | No | H-03 y H-05: cambio de la contraseña del DBA sin solicitud; la sentencia dejó el valor en el archivo de log |
| 2026-11-30 15:04:27.460 | postgres | `ALTER USER postgres WITH PASSWORD '<REDACTED>'` | — | No | H-03 y H-05: cambio de la contraseña del DBA sin solicitud; la sentencia dejó el valor en el archivo de log |
| 2026-11-30 15:07:54.873 | postgres | `ALTER USER "postgres" PASSWORD '<REDACTED>'` | — | No | H-03 y H-05: cambio de la contraseña del DBA sin solicitud; la bitácora conserva el hash de la contraseña |
| 2026-11-30 16:30:00.192 | postgres | `CREATE SCHEMA gobierno`, `REVOKE ALL ON SCHEMA gobierno FROM PUBLIC` y `CREATE TABLE gobierno.solicitudes_cambio` | — | No | H-03 (Baja): son los cambios que crean el propio registro de cambios; no pueden tener folio anterior |
| 2026-11-30 16:31:45.880 | postgres | `ALTER TABLE clientes ADD COLUMN canal_alta VARCHAR(20)` | CAM-2026-014 | Sí | — (ejecutado dentro de la ventana 16:26:45 a 17:31:45) |
 
## Respuestas
1. **¿Qué cambios de la bitácora no tienen folio?** Todos menos `canal_alta` (CAM-2026-014). Se clasifican así:
   - **Preparación del laboratorio (LAB-01):** la configuración del registro (`log_connections`, `log_statement`), la vista `dba.bitacora`, los cambios de privilegios sobre `clientes`, la columna `segmento`, los roles `rol_temporal` y `soporte_ana`, y la creación del esquema, la tabla, la función y el disparador de auditoría. Son anteriores al registro de cambios (no podían tener folio), pero se documentan como hallazgo H-03 porque en producción habrían requerido solicitud.
   - **Hallazgos reales:** la desactivación y reactivación del disparador `trg_auditoria_clientes` (H-02), las contraseñas que quedaron en los archivos de log (H-05) y los cambios de contraseña del DBA sin solicitud (H-03).
2. **¿Qué tan grave es la desactivación del disparador y qué distingue las líneas de `app_ventas` de las de `postgres`?** Es grave (Alta): `trg_auditoria_clientes` es el control que registra quién cambió los datos de `clientes`, y mientras está desactivado los cambios no quedan en `auditoria.cambios_clientes`. `postgres` lo desactivó cuatro veces desde pgAdmin (líneas 350, 359, 362 y 379), sin folio, y en esos periodos ejecutó `UPDATE clientes SET rfc = 'GAMA780912GHI' WHERE id = 3` (líneas 351, 360, 363 y 380). La duración exacta no puede calcularse con la bitácora, porque las entradas de las líneas 350-352 y 362-365 contienen `DISABLE`, `UPDATE` y `ENABLE` en una sola sentencia; los intervalos comprobables entre sentencias separadas son 16:29:12.552 a 16:29:18.907 (6,4 s) y 16:35:05.178 a 16:35:09.103 (3,9 s). La diferencia entre las líneas de `app_ventas` (342 y 375) y las de `postgres` es el resultado: `app_ventas` no es propietario de la tabla y el motor rechazó su sentencia (`must be owner of table clientes`, líneas 344 y 376); `postgres` es el propietario y la ejecutó. Ninguna de las dos tiene folio.
3. **¿Qué limitación tiene esta conciliación si `log_statement` estuvo en `none` durante algún periodo?** Los cambios hechos en ese periodo no aparecen en la bitácora y la conciliación no puede detectarlos: solo se concilia lo que quedó registrado. En este caso, la bitácora muestra que `log_connections` se activó con `ALTER SYSTEM` el 2026-11-17 a las 19:00:17.627 y que `log_statement = 'mod'` se fijó el 2026-11-18 a las 15:18:14.683 y 15:20:58.731 (`E5-bitacora-postgresql-2026-11-17.log` línea 40 y `E5-bitacora-postgresql-2026-11-18.log` líneas 80 y 81). Los cambios anteriores a esas fechas no son verificables con esta evidencia, y la creación de la vista `dba.bitacora` aparece solo como `CREATE OR REPLACE VIEW` (línea 89 del archivo del 2026-11-17), sin una sentencia `CREATE VIEW` previa. La conciliación debe declarar estos huecos como limitación y no como ausencia de cambios.
4. **¿Quién debería realizar la conciliación: el DBA que hizo los cambios u otra persona?** Otra persona, por separación de funciones: Auditoría interna o el responsable de seguridad de la información, con la extracción que prepara el DBA. Quien ejecutó los cambios no debe validar que estaban autorizados. En este laboratorio una sola persona actúa como DBA y como conciliador, y por eso la conciliación se declara como limitación en el expediente.