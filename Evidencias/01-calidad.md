# Evidencia 01 — Calidad de datos desde la operación
 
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
| 10 | Ana Lopez | LOAA850315AB |
| 11 | Jorge Díaz | |
 
4- Correo con formato no válido
| id | nombre | correo |
| :---: | :--- | :--- |
| 9 | Jorge Díaz | sin-correo |
| 11 | Jorge Díaz | sin-correo |
 
5- Edad fuera de rango
| id | nombre | edad |
| :---: | :--- | :---: |
| 9 | Jorge Díaz | -3 |
| 11 | Jorge Díaz | -3 |
 
6- Completitud
| total | sin_telefono | sin_rfc |
| :---: | :---: | :---: |
| 9 | 0 | 2 |
 
## Verificación contra la tabla
Se contrastaron las salidas anteriores con el contenido real de `clientes` (`SELECT id, nombre, correo, rfc, edad FROM clientes ORDER BY id`, 9 filas):
 
| id | nombre | correo | rfc | edad |
| :---: | :--- | :--- | :--- | :---: |
| 1 | Ana López | ana.lopez@example.test | LOAA850315ABC | 41 |
| 2 | Carlos Pérez | carlos.perez@example.test | PECA900720DEF | 35 |
| 3 | María García | maria.garcia@example.test | GAMA780912GHI | 47 |
| 4 | Luis Torres | luis.torres@example.test | TOLU920201JKL | 34 |
| 5 | Laura Sánchez | laura.sanchez@example.test | SALA880525MNO | 38 |
| 8 | Ana Lopez | ANA.LOPEZ@example.test | LOAA850315AB | 41 |
| 9 | Jorge Díaz | sin-correo | (nulo) | -3 |
| 10 | Ana Lopez | ANA.LOPEZ@example.test | LOAA850315AB | 41 |
| 11 | Jorge Díaz | sin-correo | (nulo) | -3 |
 
Resultado de la verificación:
- Los registros 10 y 11 repiten a los registros 8 y 9. La auditoría de datos muestra que las altas ocurrieron en dos momentos distintos: ids 8 y 9 el 2026-11-30 a las 15:14:53 y ids 10 y 11 a las 15:19:37 (`evidencias/E4-muestra-auditoria.txt`, eventos 17 a 20). Es decir, el `INSERT` de la Actividad 1 se ejecutó dos veces. Por indicación de la guía no se eliminaron.
- Como 10 y 11 tienen los mismos errores que 8 y 9, las consultas de RFC, correo y edad deben devolver los ids 8, 9, 10 y 11 (RFC) y 9 y 11 (correo y edad). Las tablas 3, 4 y 5 de esta evidencia se corrigieron para incluirlos; la completitud (9 registros, 2 sin RFC) y los duplicados (1, 8, 10 y 9, 11) ya coincidían con la tabla.
- El registro 1 (`Ana López`) tiene el RFC completo `LOAA850315ABC` (13 caracteres); los registros 8 y 10 tienen el mismo correo normalizado y un RFC distinto e incompleto (`LOAA850315AB`, 12 caracteres). Las dos versiones del mismo cliente no coinciden.
## Hallazgos
| # | Hallazgo | Registros | Regla de calidad | ¿Quién decide la corrección? | Acción propuesta |
|---|----------|-----------|------------------|------------------------------|------------------|
| C1 | Posibles clientes duplicados: mismo correo normalizado (`ana.lopez@example.test` en los ids 1, 8 y 10; `sin-correo` en los ids 9 y 11). Los ids 10 y 11 provienen de una segunda ejecución del `INSERT` | 1, 8, 10 y 9, 11 | Unicidad del correo (normalizado a minúsculas) | Gerencia Comercial (propietario) | Confirmar con el cliente cuál registro es el válido; fusionar o dar de baja los duplicados con solicitud de cambio |
| C2 | RFC incompleto (`LOAA850315AB`, 12 caracteres, sin homoclave completa) y distinto del RFC del registro 1 (`LOAA850315ABC`) | 8, 10 | Formato del RFC | Gerencia Comercial, con Facturación | Obtener el RFC correcto del cliente y corregirlo con solicitud de cambio |
| C3 | RFC ausente (nulo) | 9, 11 | RFC obligatorio para facturación (completitud) | Gerencia Comercial | Capturar el RFC con el cliente o decidir si el registro debe existir |
| C4 | Correo con formato no válido (`sin-correo`) | 9, 11 | Formato del correo | Gerencia Comercial | Solicitar un correo válido al cliente |
| C5 | Edad fuera de rango (`-3`) | 9, 11 | Edad entre 18 y 120 años | Gerencia Comercial | Verificar la edad con el cliente o dejarla vacía hasta confirmarla |
| C6 | Teléfono (`667`) y código postal (`8000`) incompletos, y ciudad escrita de dos formas (`Culiacan` y `Culiacán`), según los valores de `sql/01-verificaciones-calidad.sql`. Las verificaciones de la guía no detectan estos casos | 8 a 11 (teléfono y código postal: 9 y 11; ciudad: 8 y 10 frente a 9 y 11) | Longitud del teléfono, 5 dígitos del código postal y valores únicos de ciudad | Gerencia Comercial | Completar con el cliente y normalizar la ciudad con un catálogo |
 
## Respuestas
1. **¿Por qué el DBA no debe corregir por su cuenta el RFC del registro 8?** Porque el DBA es custodio, no propietario: puede detectar que el RFC está incompleto (aquí, además, el registro 1 muestra un RFC completo distinto), pero no decide cuál es el valor correcto. Un RFC es un dato fiscal; corregirlo sin la decisión del propietario (Gerencia Comercial) y sin respaldo del cliente puede introducir un valor falso, afectar facturas y dejar un cambio sin autorización. La corrección debe pedirla y aprobarla el propietario, y ejecutarse con una solicitud de cambio.
2. **Restricciones que habrían evitado cada hallazgo:**
   - C1: `UNIQUE` sobre `lower(correo)` (índice único).
   - C2: `CHECK` con el formato del RFC.
   - C3: `NOT NULL` en `rfc`, si el negocio decide que es obligatorio.
   - C4: `CHECK` con el formato del correo.
   - C5: `CHECK (edad BETWEEN 18 AND 120)`.
   - C6: `CHECK` con la longitud del teléfono y del código postal, y una tabla de ciudades con llave foránea.
   **Quién debe aprobar:** el propietario (Gerencia Comercial) define la regla de negocio, y el Comité de cambios aprueba su implementación en producción (POL-06). El DBA la ejecuta. Con datos ya inválidos, primero hay que corregirlos o agregar la restricción como `NOT VALID`.
3. **Mecanismo del LAB-01 (Parte B) que dejará evidencia:** el disparador `trg_auditoria_clientes` registra el cambio en `auditoria.cambios_clientes` (quién, cuándo, aplicación, operación y valores antes y después). Además, con `log_statement = 'mod'` el `UPDATE` queda en la bitácora de PostgreSQL. El disparador no deja evidencia si se desactiva (ver `EXPEDIENTE.md`, hallazgo H-02).
 