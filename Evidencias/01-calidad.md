# Evidencia 01 — Calidad de datos desde la operación

## Comandos ejecutados
Script `sql/01-verificaciones-calidad.sql` (inserta dos registros con errores y ejecuta cinco verificaciones). Los registros **no se eliminaron**: forman parte de los hallazgos.

## Salida
```
1- Registros capturados con errores
INSERT 0 2

Query returned successfully in 43 msec.
```
2- Posibles duplicados por correo
| correo_normalizado | registros | ids |
| :--- | :---: | :--- |
| sin-correo | 2 | 9, 11 |
| ana.lopez@example.test | 3 | 1, 8, 10 |

3- RFC con formato no válido o ausente
| id | nombre | rfc |
| :---: | :--- | :--- |
| 8 | Ana Lopez | LOAA850315AB |
| 9 | Jorge Díaz | |

4- Correo con formato no válido
| id | nombre | correo |
| :---: | :--- | :--- |
| 9 | Jorge Díaz | sin-correo |

5- Edad fuera de rango
| id | nombre | edad |
| :---: | :--- | :---: |
| 9 | Jorge Díaz | -3 |

6 - Completitud
| total | sin_telefono | sin_rfc |
| :---: | :---: | :---: |
| 9 | 0 | 2 |
## Hallazgos
(Los ids de los registros son los de tu salida; ajusta si los tuyos difieren: duplicado = ids 1 y 7, registro con errores = id 8.)

| # | Hallazgo | Registros | Regla de calidad | ¿Quién decide la corrección? | Acción propuesta |
|---|----------|-----------|------------------|------------------------------|------------------|
| C1 | Posible cliente duplicado (mismo correo en mayúsculas y minúsculas) | 1, 8,10 | Unicidad del correo (normalizado a minúsculas) | Gerencia Comercial (propietario) | Confirmar con el cliente cuál registro es el válido, fusionar o dar de baja el duplicado con solicitud de cambio |
| C2 | RFC incompleto (`LOAA850315AB`, 12 caracteres sin homoclave completa) | 8 | Formato del RFC | Gerencia Comercial, con Facturación | Obtener el RFC correcto del cliente y corregirlo con solicitud de cambio |
| C3 | RFC ausente (nulo) | 9 | RFC obligatorio para facturación (completitud) | Gerencia Comercial | Capturar el RFC con el cliente o decidir si el registro debe existir |
| C4 | Correo con formato no válido (`sin-correo`) | 9 | Formato del correo | Gerencia Comercial | Solicitar un correo válido al cliente |
| C5 | Edad fuera de rango (`-3`) | 9 | Edad entre 18 y 120 años | Gerencia Comercial | Verificar la edad con el cliente o dejarla vacía hasta confirmarla |

## Respuestas
1. **¿Por qué el DBA no debe corregir por su cuenta el RFC del registro 7?** Porque el DBA es custodio, no propietario: puede detectar que el RFC está incompleto, pero no decide cuál es el valor correcto. Un RFC es un dato fiscal; corregirlo sin la decisión del propietario (Gerencia Comercial) y sin respaldo del cliente puede introducir un valor falso, afectar facturas y dejar un cambio sin autorización. La corrección debe pedirla y aprobarla el propietario, y ejecutarse con una solicitud de cambio.
2. **Restricciones que habrían evitado cada hallazgo:**
   - C1: `UNIQUE` sobre `lower(correo)` (índice único).
   - C2: `CHECK` con el formato del RFC.
   - C3: `NOT NULL` en `rfc`, si el negocio decide que es obligatorio.
   - C4: `CHECK` con el formato del correo.
   - C5: `CHECK (edad BETWEEN 18 AND 120)`.

   **Quién debe aprobar:** el propietario (Gerencia Comercial) define la regla de negocio, y el Comité de cambios aprueba su implementación en producción (POL-06). El DBA la ejecuta. Con datos ya inválidos, primero hay que corregirlos o agregar la restricción como `NOT VALID`.
3. **Mecanismo del LAB-01 (Parte B) que dejará evidencia:** el disparador `trg_auditoria_clientes` registra el cambio en `auditoria.cambios_clientes` (quién, cuándo, aplicación, operación y valores antes y después). Además, con `log_statement = 'mod'` el `UPDATE` queda en la bitácora de PostgreSQL.
