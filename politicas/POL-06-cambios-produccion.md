# POL-06 — Cambios en producción

**Objetivo:** que todo cambio en producción esté autorizado, ocurra en su ventana y pueda demostrarse.

**Alcance:** cambios de estructura, privilegios, configuración de registro y datos masivos en el ambiente de producción de la base comercial. Un ambiente es un conjunto aislado de servidores, bases de datos, configuración y datos en el que opera un sistema con una finalidad específica; los ambientes son desarrollo, pruebas y producción, y los cambios en producción son los que afectan los datos reales de los clientes.

**Regla:**
- **Antes:** el cambio tiene una solicitud con folio en `gobierno.solicitudes_cambio`, aprobada por el Comité de cambios y con ventana definida.
- **Durante:** el DBA lo ejecuta con su usuario nominal, solo dentro de la ventana, y no desactiva el disparador `trg_auditoria_clientes` sin folio.
- **Después:** una persona distinta al DBA concilia mensualmente las sentencias de la bitácora con las solicitudes aprobadas, y las diferencias se registran como hallazgos.

**Responsable:** aprueba el Comité de cambios; ejecuta el DBA; concilia Auditoría interna.

**Excepciones:** cambio de emergencia para atender un incidente, autorizado por el Responsable de seguridad de la información y regularizado con solicitud en 2 días hábiles.

**Evidencia:**
- Solicitudes: `gobierno.solicitudes_cambio` (`sql/04-registro-cambios.sql`, folio CAM-2026-014).
- Sentencias ejecutadas: `evidencias/E5-bitacora-postgresql.log`.
- Conciliación: `evidencias/06-conciliacion.md`.
- Acta de la conciliación mensual: hoy no existe.

**Revisión:** cada 6 meses.