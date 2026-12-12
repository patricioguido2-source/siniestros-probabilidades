-- Script 02: datos de prueba (ficticios)
USE Seguros_Proteccion_Total;

INSERT INTO Clientes (nombre, apellido, correo, telefono, fecha_registro) VALUES
('Carlos','Ramirez','carlos@email.com','4431001001','2026-01-10'),
('Ana','Lopez','ana@email.com','4431001002','2026-01-12'),
('Miguel','Torres','miguel@email.com','4431001003','2026-02-01'),
('Laura','Hernandez','laura@email.com','4431001004','2026-02-05'),
('Jose','Martinez','jose@email.com','4431001005','2026-02-10');

INSERT INTO Tipos_Poliza (nombre, descripcion) VALUES
('Automovil','Proteccion de vehiculos'),
('Vida','Proteccion de vida'),
('Hogar','Proteccion de viviendas'),
('Salud','Gastos medicos');

INSERT INTO Polizas (id_cliente,id_tipo_poliza,numero_poliza,fecha_inicio,fecha_fin,prima,suma_asegurada) VALUES
(1,1,'AUT001','2026-01-01','2027-01-01',8500,300000),
(2,1,'AUT002','2026-01-01','2027-01-01',9200,350000),
(3,3,'HOG001','2026-02-01','2027-02-01',6000,500000),
(4,2,'VID001','2026-02-01','2027-02-01',7500,800000),
(5,1,'AUT003','2026-03-01','2027-03-01',8800,320000);

INSERT INTO Tipos_Siniestro (nombre,descripcion) VALUES
('Choque','Colision entre vehiculos'),
('Robo','Robo de bienes asegurados'),
('Incendio','Danos ocasionados por fuego'),
('Inundacion','Danos por acumulacion de agua');

INSERT INTO Ajustadores (nombre,apellido,correo) VALUES
('Pedro','Gomez','pedro@seguros.com'),
('Maria','Sanchez','maria@seguros.com');

INSERT INTO Estados_Siniestro (nombre) VALUES
('Pendiente'),('En revision'),('Aprobado'),('Rechazado'),('Pagado');

INSERT INTO Siniestros (id_poliza,id_tipo_siniestro,id_ajustador,id_estado,fecha_siniestro,fecha_reporte,monto_reclamado,descripcion) VALUES
(1,1,1,5,'2026-03-01','2026-03-02',25000,'Choque frontal'),
(2,1,2,5,'2026-03-05','2026-03-06',40000,'Colision lateral'),
(3,3,1,3,'2026-03-10','2026-03-11',80000,'Incendio en vivienda'),
(4,2,2,5,'2026-03-15','2026-03-16',50000,'Robo de pertenencias'),
(5,1,1,2,'2026-04-01','2026-04-02',30000,'Choque por alcance'),
(1,4,2,3,'2026-04-05','2026-04-06',20000,'Inundacion de cochera'),
(2,1,1,5,'2026-04-10','2026-04-11',15000,'Choque menor'),
(3,3,2,1,'2026-04-15','2026-04-16',60000,'Incendio menor'),
(4,2,1,4,'2026-05-01','2026-05-02',45000,'Robo de equipo'),
(5,1,2,5,'2026-05-05','2026-05-06',35000,'Colision trasera');

INSERT INTO Pagos (id_siniestro,fecha_pago,monto_pago,metodo_pago) VALUES
(1,'2026-03-15',25000,'Transferencia'),
(2,'2026-03-20',40000,'Transferencia'),
(4,'2026-03-25',50000,'Transferencia'),
(7,'2026-04-25',15000,'Transferencia'),
(10,'2026-05-20',35000,'Transferencia');
