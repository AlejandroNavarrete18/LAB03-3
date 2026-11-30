# POL-05 — Uso de datos sensibles

**Objetivo:** reducir el riesgo de exposición o uso indebido de datos personales (RFC, correo, teléfono, nombre).

**Alcance:** columnas de `clientes` clasificadas como dato personal (`evidencias/03-diccionario.md`), las bitácoras y las auditorías que las contienen (CAT-02, CAT-05, CAT-06).

**Regla:** El acceso a datos sensibles completos requiere una justificación escrita aprobada por el propietario del dato; soporte usa la vista enmascarada (Unidad II). Toda extracción de bitácora se revisa y se enmascaran los secretos antes de compartirla, y el expediente no reproduce datos personales completos. El DBA revisa trimestralmente quién tiene acceso (E2).

**Responsable:** decide el propietario del dato; ejecuta el DBA; revisa Auditoría interna.

**Excepciones:** acceso de emergencia para atender un incidente, autorizado por el Responsable de seguridad de la información y regularizado en 2 días hábiles.

**Evidencia:**
- Privilegios vigentes: `evidencias/E2-privilegios.txt`.
- Auditoría de modificaciones de datos personales: `evidencias/E4-muestra-auditoria.txt` y `auditoria.cambios_clientes`.
- Bitácora exportada con el secreto enmascarado: `evidencias/E5-bitacora-postgresql.log`.
- Registro de lecturas de datos sensibles en PostgreSQL: hoy no existe (con `log_statement = 'mod'` los `SELECT` no se registran y no hay pgaudit).
- En MongoDB, el perfilador en nivel 2 registra lecturas, pero solo mientras esté activo: `LAB-02/evidencias/03-perfilador.md`.

**Revisión:** cada 6 meses.
