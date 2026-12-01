# Evidencia 07 — Evidencias técnicas del expediente (Actividad 8)

Las evidencias se generaron con `psql` desde `C:\Users\alexd\Downloads\LAB-03-3` usando `-o` (salida en UTF-8). Las horas están en CST (UTC-6).

## Evidencias generadas

| Evidencia | Archivo | Qué demuestra |
|---|---|---|
| E1 | `evidencias/E1-configuracion-registro.txt` | Configuración de registro vigente |
| E2 | `evidencias/E2-privilegios.txt` | Privilegios vigentes sobre tablas |
| E3 | `evidencias/E3-disparadores.txt` | Mecanismo de auditoría de datos habilitado |
| E4 | `evidencias/E4-muestra-auditoria.txt` | Muestra de la auditoría de datos, solo metadatos |
| E5 | `evidencias/E5-bitacora-postgresql.log` y tres archivos rotados | Bitácora de PostgreSQL sin secretos, con hash |
| E6 | `evidencias/E6-mongodb/` | Evidencias de MongoDB copiadas del LAB-02 |

## E1 — Configuración de registro vigente
| name | setting | source |
|---|---|---|
| log_connections | on | configuration file |
| log_disconnections | on | configuration file |
| log_line_prefix | `%m [%p] user=%u db=%d app=%a client=%h ` | configuration file |
| log_min_error_statement | error | default |
| log_statement | mod | configuration file |
| logging_collector | on | configuration file |

Con `log_statement = 'mod'` se registran las sentencias de definición y de modificación, pero no los `SELECT`. El prefijo de cada línea incluye usuario, base, aplicación y cliente.

## E2 — Privilegios vigentes
| grantee | table_schema | table_name | privilegios |
|---|---|---|---|
| app_ventas | public | clientes | SELECT, UPDATE |
| soporte_ana | public | clientes | SELECT |

## E3 — Disparadores
| tgname | tgenabled | tgrelid |
|---|---|---|
| trg_auditoria_clientes | O | clientes |

`tgenabled = O` significa que el disparador está habilitado.

## E4 — Muestra de la auditoría de datos (10 eventos más recientes)
| id_evento | momento | usuario_sesion | aplicacion | operacion | id_cliente |
|---|---|---|---|---|---|
| 20 | 2026-11-30 15:19:37.286309-06 | postgres | pgAdmin 4 - CONN:8601157 | INSERT | 11 |
| 19 | 2026-11-30 15:19:37.286309-06 | postgres | pgAdmin 4 - CONN:8601157 | INSERT | 10 |
| 18 | 2026-11-30 15:14:53.53466-06 | postgres | pgAdmin 4 - CONN:8601157 | INSERT | 9 |
| 17 | 2026-11-30 15:14:53.53466-06 | postgres | pgAdmin 4 - CONN:8601157 | INSERT | 8 |
| 16 | 2026-11-18 16:42:21.160848-06 | postgres | pgAdmin 4 - CONN:5123666 | UPDATE | 3 |
| 15 | 2026-11-18 16:42:21.160848-06 | postgres | pgAdmin 4 - CONN:5123666 | UPDATE | 5 |
| 14 | 2026-11-18 16:42:21.160848-06 | postgres | pgAdmin 4 - CONN:5123666 | UPDATE | 4 |
| 13 | 2026-11-18 16:42:21.160848-06 | postgres | pgAdmin 4 - CONN:5123666 | UPDATE | 2 |
| 12 | 2026-11-18 16:42:21.160848-06 | postgres | pgAdmin 4 - CONN:5123666 | UPDATE | 1 |
| 11 | 2026-11-18 16:40:54.821614-06 | postgres | pgAdmin 4 - CONN:5123666 | UPDATE | 3 |

Los eventos 17 a 20 son cuatro inserciones hechas el 2026-11-30 en dos momentos distintos (15:14 y 15:19): el disparador registró cada alta de cliente con su usuario, aplicación y hora.

## E5 — Bitácora de PostgreSQL sin secretos
Se exportó el archivo vigente y los tres archivos rotados donde están los cambios del LAB-01, con cualquier `PASSWORD '...'` sustituido por `PASSWORD '<REDACTED>'`. La comprobación posterior (búsqueda de `SCRAM-SHA-256$`, `Practica_2026` y contraseñas sin enmascarar) no encontró ninguna coincidencia.

Hashes SHA-256 (`evidencias/E5-bitacora-postgresql.sha256`):

| Archivo | SHA-256 |
|---|---|
| `E5-bitacora-postgresql-2026-11-17.log` | `401dcf793035571c05de3a5a8d90759124a40c10f98108a246eae59c761ebcae` |
| `E5-bitacora-postgresql-2026-11-18.log` | `b2dd438f66c465df1780f9715f75c3a8c6c94a6fa2e6d3995d1e619c0b56794d` |
| `E5-bitacora-postgresql-2026-11-25.log` | `d58b0fdb15075bb7b4561282528299d45d1087b225434d68c5521f3de8d7d821` |
| `E5-bitacora-postgresql.log` (archivo vigente) | `71606f4466266f1ca0fd925b5d38addc19f8653d0a4b5f6d11a2c4f6ba835764` |

**Limitación de las exportaciones rotadas:** se leyeron como `LATIN1` porque contienen caracteres que no son UTF-8, y algunos acentos aparecen alterados (por ejemplo `Â«psqlÂ»`). Las sentencias SQL son ASCII y no se ven afectadas. El archivo vigente se exportó con `pg_current_logfile()`.

## E6 — Evidencias de MongoDB
Copiadas desde `C:\Users\alexd\LAB-02\evidencias` a `evidencias/E6-mongodb/`:

| Archivo | Qué contiene |
|---|---|
| `system-profile.json` | Exportación de `system.profile` tras el reinicio |
| `system-profile-actividad3.json` | Exportación de `system.profile` con las operaciones de la Actividad 3 del LAB-02 |
| `bitacora-mongod.log` | Bitácora de mongod exportada antes del reinicio |
| `hashes.sha256` | Hashes de las exportaciones de MongoDB |
| `09-comparacion.md` | Comparación de los tres escenarios de trazabilidad |

## Respuestas
1. **Compara E2 con la matriz de roles. ¿Coinciden? Si no, ¿es un hallazgo?** Coinciden. La matriz de responsables (`evidencias/02-responsables.md`) asigna a `app_ventas` la lectura y la actualización de `clientes` y a `soporte_ana` solo lectura, y E2 muestra `app_ventas` con SELECT y UPDATE y `soporte_ana` con SELECT. También coincide con los cambios registrados en la bitácora del LAB-01 (`REVOKE UPDATE ON clientes FROM soporte_ana` y `GRANT UPDATE ON clientes TO app_ventas`, 2026-11-18). No es un hallazgo. Dos observaciones: `soporte_ana` sigue vigente, aunque la bitácora tiene dos intentos de `DROP ROLE soporte_ana`, y E2 solo lista privilegios sobre tablas, de modo que no cubre privilegios de esquema ni la pertenencia a roles.
2. **¿Por qué E4 muestra solo metadatos y no `valores_antes` ni `valores_despues`?** Porque esas columnas contienen los datos personales completos del cliente (nombre, correo, RFC, teléfono, etc.). El expediente demuestra que el control funciona (quién, cuándo, desde qué aplicación y qué operación) y no necesita reproducir la tabla de clientes; mostrar esos valores ampliaría la exposición de datos personales sin aportar a la auditoría.
3. **¿Qué evidencia demostraría que E1 estuvo vigente durante todo el periodo revisado y no solo hoy?** E1 solo muestra la configuración de hoy. Para demostrar el periodo completo se necesitan los archivos de bitácora de todo el periodo (exportados con hash) y un registro de los cambios de configuración. Los archivos rotados muestran que la configuración sí cambió durante el periodo: `log_connections = on` se activó con `ALTER SYSTEM` el 2026-11-17 a las 19:00:17.627 y `log_statement = 'mod'` el 2026-11-18 a las 15:18:14.683 y 15:20:58.731. Antes de esas fechas, E1 de hoy no demuestra cómo estaba configurado el registro. Se necesitarían capturas periódicas de E1 con su hash y las solicitudes de cambio de configuración.