-- Script 03: 15 consultas DML + operaciones de modificación + probabilidades
USE Seguros_Proteccion_Total;

-- C1. Todos los clientes
SELECT * FROM Clientes;

-- C2. Pólizas con sus clientes
SELECT c.nombre, c.apellido, p.numero_poliza, p.prima, p.suma_asegurada
FROM Clientes c INNER JOIN Polizas p ON c.id_cliente = p.id_cliente;

-- C3. Pólizas contratadas por tipo de seguro
SELECT t.nombre AS tipo_seguro, COUNT(p.id_poliza) AS total_polizas
FROM Tipos_Poliza t LEFT JOIN Polizas p ON t.id_tipo_poliza = p.id_tipo_poliza
GROUP BY t.nombre;

-- C4. Siniestros con monto mayor a $30,000
SELECT * FROM Siniestros WHERE monto_reclamado > 30000;

-- C5. Siniestros con el nombre del cliente
SELECT s.id_siniestro, c.nombre, c.apellido, s.fecha_siniestro, s.monto_reclamado
FROM Siniestros s
INNER JOIN Polizas p  ON s.id_poliza = p.id_poliza
INNER JOIN Clientes c ON p.id_cliente = c.id_cliente;

-- C6. Siniestros por tipo
SELECT t.nombre, COUNT(s.id_siniestro) AS cantidad
FROM Tipos_Siniestro t LEFT JOIN Siniestros s ON t.id_tipo_siniestro = s.id_tipo_siniestro
GROUP BY t.nombre;

-- C7. Total reclamado
SELECT SUM(monto_reclamado) AS total_reclamado FROM Siniestros;

-- C8. Total pagado
SELECT SUM(monto_pago) AS total_pagado FROM Pagos;

-- C9. Promedio reclamado
SELECT AVG(monto_reclamado) AS promedio_reclamado FROM Siniestros;

-- C10. Siniestro de mayor monto
SELECT * FROM Siniestros ORDER BY monto_reclamado DESC LIMIT 1;

-- C11. Siniestros pendientes
SELECT s.id_siniestro, s.fecha_siniestro, s.monto_reclamado, e.nombre AS estado
FROM Siniestros s INNER JOIN Estados_Siniestro e ON s.id_estado = e.id_estado
WHERE e.nombre = 'Pendiente';

-- C12. Total recibido por cada cliente
SELECT c.id_cliente, c.nombre, c.apellido, SUM(pg.monto_pago) AS total_recibido
FROM Clientes c
INNER JOIN Polizas p     ON c.id_cliente = p.id_cliente
INNER JOIN Siniestros s  ON p.id_poliza = s.id_poliza
INNER JOIN Pagos pg      ON s.id_siniestro = pg.id_siniestro
GROUP BY c.id_cliente, c.nombre, c.apellido;

-- C13. Casos asignados a cada ajustador
SELECT a.nombre, a.apellido, COUNT(s.id_siniestro) AS casos_asignados
FROM Ajustadores a LEFT JOIN Siniestros s ON a.id_ajustador = s.id_ajustador
GROUP BY a.id_ajustador, a.nombre, a.apellido;

-- C14. Siniestros superiores al promedio (subconsulta)
SELECT id_siniestro, monto_reclamado FROM Siniestros
WHERE monto_reclamado > (SELECT AVG(monto_reclamado) FROM Siniestros);

-- C15. Porcentaje de siniestros por categoría
SELECT t.nombre, COUNT(s.id_siniestro) AS cantidad,
       ROUND(COUNT(s.id_siniestro) * 100.0 / (SELECT COUNT(*) FROM Siniestros), 2) AS porcentaje
FROM Tipos_Siniestro t LEFT JOIN Siniestros s ON t.id_tipo_siniestro = s.id_tipo_siniestro
GROUP BY t.id_tipo_siniestro, t.nombre;

-- ---------------------------------------------------------------------
-- DML de modificación (se identifica al cliente por correo, no por id)
-- ---------------------------------------------------------------------
INSERT INTO Clientes (nombre,apellido,correo,telefono,fecha_registro)
VALUES ('Luis','Perez','luis@email.com','4431001006','2026-05-10');

UPDATE Clientes SET telefono = '4432002000' WHERE correo = 'luis@email.com';

-- Se puede borrar porque no tiene pólizas relacionadas (integridad referencial)
DELETE FROM Clientes WHERE correo = 'luis@email.com';

-- ---------------------------------------------------------------------
-- Probabilidad frecuencial por tipo de siniestro: P(A) = casos favorables / total
-- ---------------------------------------------------------------------
SELECT t.nombre AS tipo_siniestro,
       COUNT(s.id_siniestro) AS casos,
       ROUND(COUNT(s.id_siniestro) * 1.0   / (SELECT COUNT(*) FROM Siniestros), 4) AS probabilidad,
       ROUND(COUNT(s.id_siniestro) * 100.0 / (SELECT COUNT(*) FROM Siniestros), 2) AS porcentaje
FROM Tipos_Siniestro t LEFT JOIN Siniestros s ON t.id_tipo_siniestro = s.id_tipo_siniestro
GROUP BY t.id_tipo_siniestro, t.nombre;

-- ---------------------------------------------------------------------
-- Extensión actuarial: frecuencia, severidad, prima pura y razón de
-- siniestralidad (reclamado / prima) por tipo de póliza.
-- Se agrega primero por póliza para no duplicar primas al unir con siniestros.
-- ---------------------------------------------------------------------
SELECT tp.nombre AS tipo_poliza,
       COUNT(*)                                         AS polizas_expuestas,
       SUM(x.n_sin)                                     AS siniestros,
       ROUND(SUM(x.n_sin) / COUNT(*), 4)                AS frecuencia,
       ROUND(SUM(x.reclamado) / NULLIF(SUM(x.n_sin),0), 2) AS severidad_media,
       ROUND(SUM(x.reclamado) / COUNT(*), 2)            AS prima_pura_observada,
       ROUND(AVG(x.prima), 2)                           AS prima_promedio_cobrada,
       ROUND(SUM(x.reclamado) / SUM(x.prima), 4)        AS razon_siniestralidad
FROM (
    SELECT p.id_poliza, p.id_tipo_poliza, p.prima,
           COUNT(s.id_siniestro)             AS n_sin,
           COALESCE(SUM(s.monto_reclamado),0) AS reclamado
    FROM Polizas p LEFT JOIN Siniestros s ON p.id_poliza = s.id_poliza
    GROUP BY p.id_poliza, p.id_tipo_poliza, p.prima
) x
INNER JOIN Tipos_Poliza tp ON tp.id_tipo_poliza = x.id_tipo_poliza
GROUP BY tp.id_tipo_poliza, tp.nombre;
