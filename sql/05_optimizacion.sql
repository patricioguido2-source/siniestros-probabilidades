-- Script 05: índices, vistas y particionamiento
USE Seguros_Proteccion_Total;

CREATE INDEX idx_fecha_siniestro ON Siniestros(fecha_siniestro);
CREATE INDEX idx_monto_siniestro ON Siniestros(monto_reclamado);
CREATE INDEX idx_tipo_siniestro  ON Siniestros(id_tipo_siniestro);
CREATE INDEX idx_pago_siniestro  ON Pagos(id_siniestro);
-- (Polizas.id_cliente ya tiene índice implícito por su FOREIGN KEY)

CREATE OR REPLACE VIEW Vista_Siniestros AS
SELECT s.id_siniestro, c.nombre, c.apellido, p.numero_poliza,
       t.nombre AS tipo_siniestro, s.fecha_siniestro, s.monto_reclamado, e.nombre AS estado
FROM Siniestros s
INNER JOIN Polizas p  ON s.id_poliza = p.id_poliza
INNER JOIN Clientes c ON p.id_cliente = c.id_cliente
INNER JOIN Tipos_Siniestro t ON s.id_tipo_siniestro = t.id_tipo_siniestro
INNER JOIN Estados_Siniestro e ON s.id_estado = e.id_estado;

CREATE OR REPLACE VIEW Vista_Resumen_Pagos AS
SELECT id_siniestro, SUM(monto_pago) AS total_pagado
FROM Pagos GROUP BY id_siniestro;

-- Tabla histórica particionada por año (MySQL no permite FK en tablas particionadas)
DROP TABLE IF EXISTS Bitacora_Siniestros;
CREATE TABLE Bitacora_Siniestros (
    id_evento    BIGINT NOT NULL AUTO_INCREMENT,
    fecha_evento DATE NOT NULL,
    id_siniestro INT NOT NULL,
    tipo_evento  VARCHAR(60) NOT NULL,
    descripcion  VARCHAR(250),
    PRIMARY KEY (id_evento, fecha_evento)
)
PARTITION BY RANGE (YEAR(fecha_evento)) (
    PARTITION p2026 VALUES LESS THAN (2027),
    PARTITION p2027 VALUES LESS THAN (2028),
    PARTITION p2028 VALUES LESS THAN (2029),
    PARTITION p_futuro VALUES LESS THAN MAXVALUE
);

-- Comprobación de que el optimizador usa los índices
EXPLAIN SELECT * FROM Siniestros WHERE monto_reclamado > 30000;
SELECT * FROM Vista_Siniestros;
