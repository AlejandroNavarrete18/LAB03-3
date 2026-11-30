# POL-03 — Retención

**Objetivo:** conservar la evidencia el tiempo necesario para auditar y eliminar los datos personales cuando ya no se justifican.

**Alcance:** datos de clientes (`clientes` en PostgreSQL y MongoDB) y las bitácoras de ambos motores, incluida `auditoria.cambios_clientes`.

**Regla:** Los datos de clientes se conservan mientras exista la relación comercial. Las bitácoras de accesos, de modificaciones de datos y de mongod se conservan 12 meses; las de cambios de privilegios y de estructura, la auditoría de datos (`auditoria.cambios_clientes`) y las instantáneas de privilegios se conservan 24 meses (`evidencias/05-conservacion.md`). Al eliminar a un cliente se anonimizan los valores personales de su auditoría y se conservan los metadatos. Los plazos legales deben confirmarse con el área jurídica.

**Responsable:** decide el propietario del dato y del registro (Gerencia Comercial, Auditoría interna, Responsable de seguridad de la información); ejecuta el DBA; el área jurídica confirma los plazos legales.

**Excepciones:** conservación ampliada por una investigación o requerimiento legal, autorizada por el área jurídica y registrada.

**Evidencia:**
- Criterio de conservación: `evidencias/05-conservacion.md`.
- Catálogo con la conservación de cada conjunto de datos: `evidencias/04-catalogo.md`.
- Hashes de las exportaciones: `evidencias/E5-bitacora-postgresql.sha256` y los de `evidencias/E6-mongodb/`.
- Acta de eliminación o anonimización al vencer el plazo: hoy no existe.

**Coherencia con otras políticas:** el plazo mínimo de 12 meses cubre lo que POL-05 necesita para investigar un acceso a datos sensibles; ninguna eliminación de auditoría ocurre antes de ese plazo.

**Revisión:** cada 12 meses, o cuando cambie una obligación legal.