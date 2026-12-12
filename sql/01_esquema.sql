-- =====================================================================
-- Proyecto 1: Siniestros y probabilidades en aseguradoras
-- Script 01: creación de la base de datos y las tablas (MySQL 8.0)
-- =====================================================================
DROP DATABASE IF EXISTS Seguros_Proteccion_Total;
CREATE DATABASE Seguros_Proteccion_Total CHARACTER SET utf8mb4;
USE Seguros_Proteccion_Total;

CREATE TABLE Clientes (
    id_cliente     INT AUTO_INCREMENT PRIMARY KEY,
    nombre         VARCHAR(100) NOT NULL,
    apellido       VARCHAR(100) NOT NULL,
    correo         VARCHAR(120) NOT NULL UNIQUE,
    telefono       VARCHAR(15),
    fecha_registro DATE NOT NULL
);

CREATE TABLE Tipos_Poliza (
    id_tipo_poliza INT AUTO_INCREMENT PRIMARY KEY,
    nombre         VARCHAR(60) NOT NULL UNIQUE,
    descripcion    VARCHAR(200)
);

CREATE TABLE Polizas (
    id_poliza      INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente     INT NOT NULL,
    id_tipo_poliza INT NOT NULL,
    numero_poliza  VARCHAR(30) NOT NULL UNIQUE,
    fecha_inicio   DATE NOT NULL,
    fecha_fin      DATE NOT NULL,
    prima          DECIMAL(12,2) NOT NULL,
    suma_asegurada DECIMAL(14,2) NOT NULL,
    FOREIGN KEY (id_cliente)     REFERENCES Clientes(id_cliente),
    FOREIGN KEY (id_tipo_poliza) REFERENCES Tipos_Poliza(id_tipo_poliza),
    CHECK (prima > 0),
    CHECK (suma_asegurada > 0),
    CHECK (fecha_fin > fecha_inicio)
);

CREATE TABLE Tipos_Siniestro (
    id_tipo_siniestro INT AUTO_INCREMENT PRIMARY KEY,
    nombre            VARCHAR(60) NOT NULL UNIQUE,
    descripcion       VARCHAR(200)
);

CREATE TABLE Ajustadores (
    id_ajustador INT AUTO_INCREMENT PRIMARY KEY,
    nombre       VARCHAR(100) NOT NULL,
    apellido     VARCHAR(100) NOT NULL,
    correo       VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE Estados_Siniestro (
    id_estado INT AUTO_INCREMENT PRIMARY KEY,
    nombre    VARCHAR(40) NOT NULL UNIQUE
);

CREATE TABLE Siniestros (
    id_siniestro      INT AUTO_INCREMENT PRIMARY KEY,
    id_poliza         INT NOT NULL,
    id_tipo_siniestro INT NOT NULL,
    id_ajustador      INT,
    id_estado         INT NOT NULL,
    fecha_siniestro   DATE NOT NULL,
    fecha_reporte     DATE NOT NULL,
    monto_reclamado   DECIMAL(14,2) NOT NULL,
    descripcion       VARCHAR(250),
    FOREIGN KEY (id_poliza)         REFERENCES Polizas(id_poliza),
    FOREIGN KEY (id_tipo_siniestro) REFERENCES Tipos_Siniestro(id_tipo_siniestro),
    FOREIGN KEY (id_ajustador)      REFERENCES Ajustadores(id_ajustador),
    FOREIGN KEY (id_estado)         REFERENCES Estados_Siniestro(id_estado),
    CHECK (monto_reclamado > 0),
    CHECK (fecha_reporte >= fecha_siniestro)
);

CREATE TABLE Pagos (
    id_pago      INT AUTO_INCREMENT PRIMARY KEY,
    id_siniestro INT NOT NULL,
    fecha_pago   DATE NOT NULL,
    monto_pago   DECIMAL(14,2) NOT NULL,
    metodo_pago  VARCHAR(40) NOT NULL,
    FOREIGN KEY (id_siniestro) REFERENCES Siniestros(id_siniestro),
    CHECK (monto_pago > 0)
);
