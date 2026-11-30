# POL-01 — Acceso

**Objetivo:** reducir el riesgo de accesos no autorizados o excesivos a la base comercial.

**Alcance:** bases `comercial` de PostgreSQL y de MongoDB, ambiente de producción (según la definición de ambiente de la Unidad I, ver POL-06); usuarios de aplicación, de soporte y administradores.

**Regla:** Todo acceso o cambio de privilegios requiere una solicitud registrada en `gobierno.solicitudes_cambio` y aprobada por el propietario del dato (Gerencia Comercial para `clientes`). El DBA revisa mensualmente la bitácora de `GRANT` y `REVOKE` y la concilia con las solicitudes aprobadas; trimestralmente, Auditoría interna compara los privilegios vigentes (E2) con la matriz de responsables.

**Responsable:** decide el propietario del dato; ejecuta el DBA; concilia una persona distinta al DBA (Auditoría interna).

**Excepciones:** acceso de emergencia para atender un incidente, autorizado por el Responsable de seguridad de la información y regularizado con solicitud en un máximo de 2 días hábiles.

**Evidencia:**
- Privilegios vigentes: `evidencias/E2-privilegios.txt`.
- Líneas `statement: GRANT/REVOKE` de la bitácora: `evidencias/E5-bitacora-postgresql.log` y `evidencias/06-conciliacion.md`.
- Solicitudes aprobadas: tabla `gobierno.solicitudes_cambio` (`sql/04-registro-cambios.sql`).
- Acta de la revisión mensual y de la revisión trimestral de privilegios: hoy no existe.
- En MongoDB: instantáneas de privilegios (`LAB-02/evidencias/07-privilegios-control-compensatorio.md`); hoy no existe un registro de quién cambió privilegios (limitación de Community).

**Revisión:** cada 6 meses por el propietario, el DBA y Auditoría interna.
