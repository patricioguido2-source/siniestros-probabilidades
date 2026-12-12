# Documento teórico y metodológico
## Análisis de siniestros y probabilidades en una aseguradora

**Autor:** Jaime Patricio Guido Rivera · **Gestor:** MySQL 8.0 · **Enfoque:** cálculo actuarial

---

## 1. ¿Por qué? (problemática y contexto)

Una aseguradora gestiona clientes, pólizas, reclamaciones y pagos. Si esa información vive en
archivos aislados aparecen **duplicados, errores de captura, pagos inconsistentes** y es difícil
consultar el historial de un asegurado. Además, sin análisis estadístico de los siniestros no se
sabe cuáles ocurren con más frecuencia ni cuánto dinero representan, lo que impide evaluar el
riesgo, constituir reservas y fijar primas.

En la práctica actuarial, la calidad de cualquier modelo (tarificación, reservas, solvencia)
depende de la **calidad y estructura de los datos** de origen. Por eso este proyecto parte del
diseño correcto de la base de datos antes de calcular probabilidades.

## 2. ¿Para qué? (objetivo e impacto)

**Objetivo general.** Diseñar e implementar una base de datos relacional que centralice la
información de siniestros y permita calcular frecuencias, severidades y probabilidades de ocurrencia.

**Objetivos específicos.**
1. Modelar las operaciones de una aseguradora con un diagrama entidad-relación.
2. Normalizar hasta 3FN para eliminar redundancia.
3. Implementar integridad (PK, FK, UNIQUE, NOT NULL, CHECK).
4. Obtener información con consultas SQL (joins, agregaciones, subconsultas).
5. Garantizar consistencia con transacciones.
6. Mejorar el rendimiento con índices, vistas y particionamiento.
7. Calcular probabilidades frecuenciales y métricas actuariales básicas.

**Impacto.** Un esquema único y consistente reduce errores, y las consultas de frecuencia y
severidad son el insumo directo del cálculo de la prima pura y del análisis de siniestralidad.

## 3. ¿Cómo? (fundamento teórico y metodología)

### 3.1 Modelo relacional y normalización

El modelo tiene ocho entidades: `Clientes`, `Tipos_Poliza`, `Polizas`, `Tipos_Siniestro`,
`Ajustadores`, `Estados_Siniestro`, `Siniestros` y `Pagos`. Todas las relaciones son 1:N.

```text
Clientes 1─N Polizas N─1 Tipos_Poliza
Polizas  1─N Siniestros
Siniestros N─1 Tipos_Siniestro | N─1 Ajustadores | N─1 Estados_Siniestro
Siniestros 1─N Pagos
```

- **1FN:** valores atómicos, sin grupos repetitivos (un teléfono por celda, una póliza por fila).
- **2FN:** todo atributo depende de la clave completa; los datos de pólizas no se mezclan con los de clientes.
- **3FN:** sin dependencias transitivas; el nombre del tipo de póliza, del tipo de siniestro y del
  estado se guardan en tablas catálogo y se refieren por llave foránea.

### 3.2 Integridad

`PRIMARY KEY` identifica registros; `FOREIGN KEY` asegura que no existan siniestros sin póliza;
`UNIQUE` evita correos y números de póliza duplicados; `CHECK` valida reglas de negocio
(`prima > 0`, `fecha_fin > fecha_inicio`, `fecha_reporte >= fecha_siniestro`, `monto_pago > 0`).
Los montos usan `DECIMAL` y no `FLOAT` para evitar errores de redondeo binario.

### 3.3 Transacciones

Una transacción es una unidad de trabajo con propiedades **ACID** (atomicidad, consistencia,
aislamiento, durabilidad). Se usan `START TRANSACTION`, `COMMIT` y `ROLLBACK`, y un procedimiento
almacenado con `EXIT HANDLER FOR SQLEXCEPTION` que revierte la operación ante cualquier error.

### 3.4 Fundamento estadístico: probabilidad frecuencial

Con registros históricos, la probabilidad de un evento $A$ se estima como

$$P(A)=\frac{\text{casos favorables}}{\text{total de casos}}$$

Por la ley de los grandes números, esta frecuencia relativa converge a la probabilidad real al
crecer el tamaño de la muestra; con muestras pequeñas es solo una descripción de los datos.

Métricas actuariales adicionales que calcula el proyecto, para un grupo de pólizas expuestas $n$:

- **Frecuencia:** $\hat\lambda = N/n$ (siniestros por póliza).
- **Severidad media:** $\hat\mu = \dfrac{\sum X_i}{N}$ (monto medio por siniestro).
- **Prima pura:** $\hat\lambda\cdot\hat\mu$ (costo esperado de siniestros por póliza).
- **Razón de siniestralidad:** $\dfrac{\sum X_i}{\sum \text{primas}}$.

### 3.5 Metodología paso a paso

1. Análisis de requerimientos y definición de entidades.
2. Diseño E-R y normalización a 3FN.
3. Implementación física en MySQL 8.0 (`sql/01_esquema.sql`).
4. Carga de datos ficticios (`sql/02_datos.sql`, `data/*.csv`).
5. Consultas de análisis y cálculo de probabilidades (`sql/03_consultas.sql`).
6. Transacciones y manejo de errores (`sql/04_transacciones.sql`).
7. Optimización con índices, vistas y particionamiento (`sql/05_optimizacion.sql`).

**Particionamiento.** Se aplica a una tabla de bitácora histórica separada, porque MySQL no
admite llaves foráneas en tablas particionadas; así se conserva la integridad de las tablas operativas.

## 4. Resultados

| Tipo de siniestro | Casos | Probabilidad |
|---|---|---|
| Choque | 5 | 0.50 |
| Robo | 2 | 0.20 |
| Incendio | 2 | 0.20 |
| Inundación | 1 | 0.10 |
| **Total** | **10** | **1.00** |

Total reclamado: \$400,000 · total pagado: \$165,000 · promedio reclamado: \$40,000.
Los choques son el evento más frecuente de la muestra. La diferencia entre reclamado y pagado
no es deuda: hay reclamaciones pendientes, en revisión, aprobadas o rechazadas.

## 5. Limitaciones

- Datos ficticios y muestra de 10 siniestros: no permiten inferir el riesgo real.
- La razón de siniestralidad del script es ilustrativa; los siniestros cubren pocos meses y las
  primas son anuales. Un análisis real requeriría **exposición al riesgo** (años-póliza) y periodos más amplios.
- No se modelan deducibles, coaseguro ni reaseguro.

## 6. Referencias

- Oracle. (s. f.). *MySQL 8.0 Reference Manual*. https://dev.mysql.com/doc/refman/8.0/en/
- Elmasri, R., & Navathe, S. B. (2016). *Fundamentals of Database Systems* (7.ª ed.). Pearson.
- Ross, S. M. (2014). *Introduction to Probability Models* (11.ª ed.). Academic Press.
