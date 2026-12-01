# LAB-03 — Políticas prácticas, gobierno de datos y evidencias

**Materia:** Gestión de Seguridad y Desempeño de Bases de Datos
**Unidad:** III — Auditoría, trazabilidad y gobierno práctico de datos
**Temas:** 3.2 Conservación de bitácoras · 3.3 Políticas prácticas de datos · 3.4 Gobierno práctico de datos
**Modalidad:** práctica individual
**Autor:** Luis Alejandro Navarrete Díaz
**Fecha de entrega:** 2026-11-30

---

## 1. Descripción

Este laboratorio completa la pregunta de la unidad: _¿cómo se demuestra, con evidencia verificable, qué ocurrió en una base de datos y quién es responsable de qué?_

Sobre la base `comercial` de **Comercializadora Norte S.A. de C.V.** (construida en LAB-01 y LAB-02) se construyeron los elementos mínimos de gobierno práctico de datos y se relacionaron con las evidencias técnicas de bitácora y auditoría, para integrarlos en un **expediente de auditoría interna** (evidencia oficial de la Unidad III).

## 2. Entorno

| Componente | Detalle |
|---|---|
| PostgreSQL | Servidor local `localhost:5432`, base `comercial` (esquemas `public`, `auditoria`, `dba`, `gobierno`). Cliente: `psql` y pgAdmin 4 |
| MongoDB 7 | Contenedor `dba-u3-mongo`, `localhost:27017`, base `comercial` (referencia del LAB-02) |
| Sistema | Windows; horas de las evidencias en CST (UTC-6) |
| Configuración de registro | `logging_collector = on`, `log_connections = on`, `log_disconnections = on`, `log_statement = mod` |

> **Nota de versión:** la guía fue verificada con PostgreSQL 16; el catálogo de este laboratorio registra el servidor como PostgreSQL 18. Los comandos usados son compatibles con ambas versiones.

## 3. Estructura del repositorio

```
LAB-03-3/
├── EXPEDIENTE.md                  # Expediente de auditoría interna (evidencia oficial)
├── README.md                      # Este archivo
├── sql/
│   ├── 01-verificaciones-calidad.sql
│   ├── 02-comentarios-diccionario.sql
│   ├── 03-inventario-tablas.sql
│   └── 04-registro-cambios.sql
├── politicas/
│   ├── POL-01-Acceso.md
│   ├── POL-02-respaldo.md
│   ├── POL-03-retencion.md
│   ├── POL-04-restauracion.md
│   ├── POL-05-datos-sensibles.md
│   └── POL-06-cambios-produccion.md
└── Evidencias/
    ├── 01-calidad.md
    ├── 02-responsables.md
    ├── 03-diccionario.md
    ├── 04-catalogo.md
    ├── 05-conservacion.md
    ├── 06-conciliacion.md
    ├── 07-evidencias-tecnicas.md
    ├── diccionario-clientes.csv
    ├── E1-configuracion-registro.txt
    ├── E2-privilegios.txt
    ├── E3-disparadores.txt
    ├── E4-muestra-auditoria.txt
    ├── E5-bitacora-postgresql.log            # archivo vigente
    ├── E5-bitacora-postgresql-2026-11-17.log # archivos rotados
    ├── E5-bitacora-postgresql-2026-11-18.log
    ├── E5-bitacora-postgresql-2026-11-25.log
    ├── E5-bitacora-postgresql.sha256
    └── E6-mongodb/
        ├── 09-comparacion.md
        ├── bitacora-mongod.log
        ├── system-profile.json
        ├── system-profile-actividad3.json
        └── hashes.sha256
```

## 4. Actividades y entregables

| # | Actividad | Entregables |
|---|---|---|
| 1 | Calidad de datos desde la operación | `Evidencias/01-calidad.md`, `sql/01-verificaciones-calidad.sql` |
| 2 | Propietarios, custodios y usuarios | `Evidencias/02-responsables.md` |
| 3 | Diccionario de datos operativo (`COMMENT`) | `sql/02-comentarios-diccionario.sql`, `Evidencias/diccionario-clientes.csv`, `Evidencias/03-diccionario.md` |
| 4 | Catálogo mínimo de datos (6 conjuntos, 2 motores) | `sql/03-inventario-tablas.sql`, `Evidencias/04-catalogo.md` |
| 5 | Criterio de conservación (7 tipos de registro) | `Evidencias/05-conservacion.md` |
| 6 | Seis políticas prácticas de datos | `politicas/POL-01` … `POL-06` |
| 7 | Registro de cambios y conciliación | `sql/04-registro-cambios.sql`, `Evidencias/06-conciliacion.md` |
| 8 | Evidencias técnicas E1–E6 | `Evidencias/E1` … `E6`, `Evidencias/07-evidencias-tecnicas.md` |
| 9 | Integración del expediente | `EXPEDIENTE.md` |

## 5. Políticas prácticas

| ID | Política |
|---|---|
| POL-01 | Acceso |
| POL-02 | Respaldo |
| POL-03 | Retención |
| POL-04 | Restauración |
| POL-05 | Uso de datos sensibles |
| POL-06 | Cambios en producción |

Cada política sigue la plantilla de la guía (objetivo, alcance, regla verificable, responsable, excepciones, evidencia y revisión). POL-02 y POL-04 fijan reglas de decisión; el procedimiento técnico se define en la Unidad V.

## 6. Resultados destacados

- **Expediente (`EXPEDIENTE.md`):** integra configuración de auditoría, **5 eventos de bitácora interpretados** (incluido el incidente del RFC de María García, cliente 3), elementos de gobierno, conservación, políticas, conciliación, **11 hallazgos** (H-01 a H-11) con severidad y decisión requerida, limitaciones (verificadas vs. documentadas no practicadas) e índice de evidencias con hash.
- **Calidad de datos:** duplicados por correo, RFC incompleto o ausente, correo inválido, edad fuera de rango y datos incompletos. El `INSERT` de la Actividad 1 se ejecutó dos veces (ids 8–9 y 10–11), comprobado con `auditoria.cambios_clientes`. Los registros **no se eliminaron**, por indicación de la guía.
- **Responsables:** el DBA es **custodio**, nunca propietario. La evidencia (`auditoria.cambios_clientes`, bitácoras) tiene un propietario independiente de quien opera `clientes`.
- **Conservación:** 12 meses para accesos, modificaciones de datos, bitácora de mongod y `system.profile`; 24 meses para cambios de privilegios y estructura, auditoría de datos e instantáneas de privilegios. Los plazos legales quedan como _"a confirmar con el área jurídica"_.
- **Conciliación:** solo existe una solicitud registrada (`CAM-2026-014`, columna `canal_alta`), ejecutada dentro de su ventana. Los demás cambios no tienen folio y se clasifican como preparación del laboratorio o como hallazgos.
- **Hallazgos de mayor severidad (Alta):** auditoría de datos desactivada cuatro veces con `postgres` sin folio (H-02), contraseñas en texto claro en los logs (H-05) y RFC del cliente 3 alterado sin solicitud (H-07).
- **Limitaciones declaradas:** lecturas no auditadas sin `pgaudit`; el disparador puede desactivarse; MongoDB Community sin auditoría nativa; una sola persona opera, genera evidencia y concilia.

## 7. Integridad de las evidencias

Las bitácoras exportadas llevan hash SHA-256:

- PostgreSQL: `Evidencias/E5-bitacora-postgresql.sha256`
- MongoDB: `Evidencias/E6-mongodb/hashes.sha256`

Verificación (Git Bash / Linux):

```bash
cd Evidencias
sha256sum -c E5-bitacora-postgresql.sha256
cd E6-mongodb
sha256sum -c hashes.sha256
```

Verificación (PowerShell):

```powershell
Get-FileHash .\Evidencias\E5-bitacora-postgresql.log -Algorithm SHA256
```

> Las exportaciones de PostgreSQL tienen las contraseñas sustituidas por `<REDACTED>`; por eso el hash corresponde a la copia enmascarada y no al archivo original del servidor.

## 8. Cómo reproducir

Con la sesión de administrador de `psql` abierta sobre `comercial`:

```bash
psql -U postgres -d comercial -f sql/01-verificaciones-calidad.sql
psql -U postgres -d comercial -f sql/02-comentarios-diccionario.sql
psql -U postgres -d comercial -f sql/03-inventario-tablas.sql
psql -U postgres -d comercial -f sql/04-registro-cambios.sql
```

> Los identificadores de evento y las fechas serán distintos en otro equipo. Los scripts de la Actividad 1 y 7 modifican datos y estructura (`INSERT`, `CREATE SCHEMA gobierno`, `ALTER TABLE clientes`); no los ejecutes sobre un entorno que no sea de práctica.

## 9. Privacidad

El expediente demuestra que los controles funcionan y **no reproduce la tabla de clientes**. La muestra de auditoría (E4) contiene solo metadatos, sin `valores_antes` ni `valores_despues`, y las bitácoras exportadas tienen las contraseñas enmascaradas.

## 10. Referencias

- REF-U3-01 — Oracle. _Database Concepts 21c_, "Data Dictionary and Dynamic Performance Views".
- REF-U3-02 — IBM. "What Is a Data Catalog?".
- REF-U3-03 — NIST. _SP 800-92: Guide to Computer Security Log Management_.
- REF-U3-10 — DAMA International. _DAMA-DMBOK_, 2.ª ed.
- REF-U3-14 — PostgreSQL Documentation, `COMMENT`.
- REF-U3-15 — PostgreSQL Documentation, `information_schema.columns`.
- REF-U3-18 — PostgreSQL Documentation, "System Administration Functions".