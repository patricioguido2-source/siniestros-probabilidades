-- Script 04: transacciones y control de errores
-- NOTA: el ejemplo COMMIT modifica los datos (agrega un pago de $30,000),
-- por eso este script se ejecuta DESPUÉS del análisis del script 03.
USE Seguros_Proteccion_Total;

-- 1) START TRANSACTION + COMMIT: registrar un pago y actualizar el estado
START TRANSACTION;
INSERT INTO Pagos (id_siniestro,fecha_pago,monto_pago,metodo_pago)
VALUES (3,'2026-05-25',30000,'Transferencia');
UPDATE Siniestros SET id_estado = 5 WHERE id_siniestro = 3;
COMMIT;

-- 2) ROLLBACK: la modificación se cancela y se conserva el valor original
START TRANSACTION;
UPDATE Siniestros SET monto_reclamado = 100000 WHERE id_siniestro = 1;
SELECT id_siniestro, monto_reclamado AS monto_dentro_de_la_transaccion FROM Siniestros WHERE id_siniestro = 1;
ROLLBACK;
SELECT id_siniestro, monto_reclamado AS monto_despues_del_rollback FROM Siniestros WHERE id_siniestro = 1;

-- 3) Procedimiento almacenado con manejo de errores
DROP PROCEDURE IF EXISTS RegistrarPago;
DELIMITER //
CREATE PROCEDURE RegistrarPago(IN p_siniestro INT, IN p_monto DECIMAL(14,2))
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    START TRANSACTION;
    INSERT INTO Pagos (id_siniestro,fecha_pago,monto_pago,metodo_pago)
    VALUES (p_siniestro, CURRENT_DATE(), p_monto, 'Transferencia');
    COMMIT;
END //
DELIMITER ;

-- Prueba: pago válido y pago inválido (monto negativo => CHECK falla => ROLLBACK)
CALL RegistrarPago(8, 10000);
-- CALL RegistrarPago(8, -500);   -- descomentar para ver el error y el rollback
