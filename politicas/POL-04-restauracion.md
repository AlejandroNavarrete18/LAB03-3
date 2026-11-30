# POL-04 — Restauración

**Objetivo:** evitar que una restauración pierda datos o evidencia, o se haga sin autorización.

**Alcance:** restauración de las bases `comercial` de PostgreSQL y de MongoDB en cualquier ambiente.

**Regla:** Toda restauración en producción requiere una solicitud registrada en `gobierno.solicitudes_cambio`, aprobada por el propietario del dato y por el Comité de cambios, y se ejecuta dentro de su ventana. Antes se prueba el respaldo en un ambiente de pruebas, y la restauración no puede sobrescribir `auditoria.*` ni las bitácoras posteriores al respaldo. El procedimiento técnico se definirá en la Unidad V.

**Responsable:** autoriza el propietario del dato junto con el Comité de cambios; ejecuta el DBA; valida el resultado el propietario.

**Excepciones:** restauración urgente por caída del servicio, autorizada por el Responsable de seguridad de la información y regularizada con solicitud en 2 días hábiles.

**Evidencia:**
- Solicitud aprobada: `gobierno.solicitudes_cambio` (`sql/04-registro-cambios.sql`).
- Acta de validación posterior a la restauración: hoy no existe.
- Registro de restauraciones ejecutadas: hoy no existe (se diseñará en la Unidad V).

**Revisión:** cada 12 meses, junto con POL-02.
