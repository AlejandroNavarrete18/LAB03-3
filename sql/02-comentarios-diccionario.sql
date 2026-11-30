-- LAB-03 Actividad 3 — Diccionario de datos operativo dentro del motor
-- Alumno: Navarrete Diaz Luis Alejandro Navarrete Diaz
--   psql -U postgres -d comercial -a -f sql\02-comentarios-diccionario.sql

COMMENT ON TABLE clientes IS 'Clientes de Comercializadora Norte. Propietario: Gerencia Comercial. Custodio: DBA. Clasificación: confidencial (contiene datos personales).';
COMMENT ON COLUMN clientes.id IS 'Identificador interno del cliente. Generado por el sistema.';
COMMENT ON COLUMN clientes.nombre IS 'Nombre completo. Dato personal identificador directo.';
COMMENT ON COLUMN clientes.correo IS 'Correo de contacto. Dato personal. Uso: notificaciones al cliente.';
COMMENT ON COLUMN clientes.telefono IS 'Teléfono de contacto. Dato personal. Uso: contacto con el cliente.';
COMMENT ON COLUMN clientes.rfc IS 'RFC del cliente. Dato personal. Uso: facturación. Cambios auditados en auditoria.cambios_clientes.';
COMMENT ON COLUMN clientes.edad IS 'Edad en años cumplidos. Dato personal. Uso: analítica agregada.';
COMMENT ON COLUMN clientes.ciudad IS 'Ciudad de residencia del cliente. Dato personal (ubicación). Uso: logística y analítica agregada.';
COMMENT ON COLUMN clientes.codigo_postal IS 'Código postal del cliente. Dato personal (ubicación). Uso: envíos y facturación.';
COMMENT ON COLUMN clientes.fecha_alta IS 'Fecha en que se registró el cliente. Dato operativo. Uso: antigüedad y analítica.';
COMMENT ON COLUMN clientes.segmento IS 'Segmento comercial asignado al cliente. Dato operativo interno. Uso: campañas y analítica agregada.';

-- Diccionario: metadatos estructurales + comentarios
SELECT c.ordinal_position AS pos,
       c.column_name AS columna,
       c.data_type AS tipo,
       c.character_maximum_length AS longitud,
       c.is_nullable AS acepta_nulos,
       c.column_default AS valor_por_defecto,
       col_description('public.clientes'::regclass, c.ordinal_position) AS descripcion
FROM information_schema.columns c
WHERE c.table_schema = 'public' AND c.table_name = 'clientes'
ORDER BY c.ordinal_position;

-- Los COMMENT quedaron en la bitácora? (log_statement = 'mod')
SELECT num, substr(linea, 1, 23) AS momento, substring(linea from 'statement: (.{0,60})') AS sentencia
FROM dba.bitacora WHERE linea ~ 'statement: COMMENT ON' ORDER BY num;
