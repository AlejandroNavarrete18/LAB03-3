# POL-02 — Respaldo

**Objetivo:** reducir el riesgo de perder datos por fallas, errores o incidentes.

**Alcance:** bases `comercial` de PostgreSQL (esquemas `public`, `auditoria` y `gobierno`) y de MongoDB, y las bitácoras exportadas con su hash; ambiente de producción.

**Regla:** Se respalda diariamente la base comercial de cada motor y las exportaciones de bitácora, y los respaldos se guardan fuera del servidor que los genera. Cada trimestre una persona distinta al DBA verifica, con una prueba de restauración en un ambiente de pruebas, que el respaldo sirve. El procedimiento técnico se definirá en la Unidad V.

**Responsable:** decide el propietario del dato (frecuencia y alcance); ejecuta el DBA; verifica Auditoría interna.

**Excepciones:** omitir un respaldo por mantenimiento programado, autorizado por el propietario del dato y con una solicitud de cambio.

**Evidencia:**
- Registro de respaldos ejecutados: hoy no existe (se diseñará en la Unidad V).
- Acta de la prueba trimestral de restauración: hoy no existe.
- Hashes de las bitácoras exportadas: `evidencias/E5-bitacora-postgresql.sha256` y los hashes de `evidencias/E6-mongodb/`.

**Revisión:** cada 12 meses, o ante un cambio de motor, de volumen o de criticidad de los datos.
