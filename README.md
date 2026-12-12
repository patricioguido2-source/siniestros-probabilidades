[README.md](https://github.com/user-attachments/files/36253720/README.md)
# siniestros-probabilidades# Proyecto 1 · Análisis de siniestros y probabilidades en una aseguradora

Base de datos relacional en **MySQL 8.0** para la compañía ficticia *Seguros Protección Total*:
registra clientes, pólizas, siniestros, ajustadores y pagos, y calcula frecuencias, severidades
y **probabilidades frecuenciales** de ocurrencia a partir del historial de siniestros.

> Enfoque profesional: **cálculo actuarial** (frecuencia, severidad, prima pura, siniestralidad).

## Contenido

| Carpeta / archivo | Descripción |
|---|---|
| `docs/documento_teorico.md` | Porqué, para qué y cómo: marco teórico, modelo E-R, normalización, probabilidad, resultados |
| `sql/01_esquema.sql` | Creación de la base y 8 tablas (PK, FK, UNIQUE, CHECK) |
| `sql/02_datos.sql` | Datos ficticios de prueba |
| `sql/03_consultas.sql` | 15 consultas, DML (INSERT/UPDATE/DELETE), probabilidades y extensión actuarial |
| `sql/04_transacciones.sql` | START TRANSACTION, COMMIT, ROLLBACK y procedimiento con manejo de errores |
| `sql/05_optimizacion.sql` | Índices, vistas y tabla particionada por año |
| `sql/00_ejecutar_todo.sql` | Ejecuta los cinco scripts en orden |
| `data/*.csv` | Los mismos datos de prueba en formato CSV (insumos de datos) |

## Requisitos

- MySQL Server **8.0** o superior (se usan `CHECK` y `CREATE OR REPLACE VIEW`).
- Cliente `mysql` de línea de comandos, MySQL Workbench o DBeaver.
- Un usuario con permiso para crear bases de datos.

## Cómo ejecutarlo (paso a paso)

1. Clona el repositorio y entra a la carpeta de scripts:
   ```bash
   git clone https://github.com/<tu-usuario>/<nombre-del-repo>.git
   cd <nombre-del-repo>/sql
   ```
2. Ejecuta todo con un solo comando (pide tu contraseña):
   ```bash
   mysql -u root -p < 00_ejecutar_todo.sql
   ```
   *(Debe hacerse desde `sql/`, porque `SOURCE` usa rutas relativas.)*
3. O bien ejecuta los scripts uno por uno, en orden `01` → `05`, desde Workbench.
4. Verifica:
   ```sql
   USE Seguros_Proteccion_Total;
   SELECT COUNT(*) FROM Siniestros;   -- 10
   ```

> El script `01` **elimina y recrea** la base `Seguros_Proteccion_Total`. No lo ejecutes si tienes una con ese nombre que quieras conservar.

## Resultados esperados (antes de correr el script 04)

| Tipo de siniestro | Casos | Probabilidad |
|---|---|---|
| Choque | 5 | 0.50 |
| Robo | 2 | 0.20 |
| Incendio | 2 | 0.20 |
| Inundación | 1 | 0.10 |

Total reclamado $400,000 · total pagado $165,000 · promedio reclamado $40,000.
El script `04` agrega pagos de ejemplo, por lo que esos totales cambian después de ejecutarlo.

## Limitaciones

Los datos son ficticios y la muestra es de solo 10 siniestros; las probabilidades describen la
muestra, no el riesgo real de una población.

## Autor

Jaime Patricio Guido Rivera · Administración de Bases de Datos
