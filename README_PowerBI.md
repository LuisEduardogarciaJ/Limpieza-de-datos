# 📊 Power BI — Sistema de Reportes Comerciales

**Proyecto de portafolio · Matemática Algorítmica · IPN ESFM**

Dashboard ejecutivo de ventas con actualización automática semanal.  
Construido con Power BI Desktop, Python y GitHub Actions.

---

## 🚀 Demo rápida

> Abre `PowerBI_Dashboard.html` en tu navegador para una vista previa interactiva del reporte mientras construyes el `.pbix` en Power BI Desktop.

---

## 📁 Estructura del proyecto

```
PowerBI_Reportes_Comerciales/
│
├── 📊 Reportes_Comerciales.pbix     ← archivo Power BI principal
│
├── 📁 data/
│   ├── ventas.csv                   ← 9,371 transacciones 2023-2024
│   ├── empleados.csv                ← 10 vendedores con metas
│   ├── presupuesto.csv              ← presupuesto mensual por región/categoría
│   └── calendario.csv               ← tabla de fechas (731 días)
│
├── 📁 queries/
│   ├── medidas_DAX.dax              ← 18 medidas DAX documentadas
│   └── power_query_M.pq             ← código M de transformación
│
├── 📁 scripts/
│   └── auto_refresh.py              ← actualiza los CSV automáticamente
│
├── 📁 .github/workflows/
│   └── auto_refresh.yml             ← GitHub Actions: refresh cada lunes
│
├── 📋 docs/Guia_PowerBI_GitHub.docx ← guía completa paso a paso
└── PowerBI_Dashboard.html           ← preview interactiva en el navegador
```

---

## 🛠️ Cómo usar este proyecto

### Opción A — Solo ver la demo (sin Power BI)
```bash
# Abrir directamente en el navegador
open PowerBI_Dashboard.html   # Mac
start PowerBI_Dashboard.html  # Windows
```

### Opción B — Construir el .pbix completo
1. Instalar [Power BI Desktop](https://powerbi.microsoft.com/desktop/) (gratis)
2. Leer `docs/Guia_PowerBI_GitHub.docx` — guía paso a paso completa
3. Conectar los CSV de `/data/` como fuentes de datos
4. Pegar las medidas de `queries/medidas_DAX.dax`
5. Pegar las consultas de `queries/power_query_M.pq`

### Opción C — Actualizar datos automáticamente
```bash
pip install pandas numpy
python scripts/auto_refresh.py          # ejecutar ahora
python scripts/auto_refresh.py --watch  # cada lunes 6:30 AM
```

---

## 📊 Modelo de Datos

```
Calendario ──────────────┐
  [Fecha] (PK)           │  Relación uno-a-muchos
                         ↓
ventas ──────────────> [Fecha]   (tabla de hechos, 9,371 filas)
                     > [Vendedor] ─── empleados
                                        [Vendedor] (PK)

presupuesto ──────────> Calendario[Fecha]
```

**Star schema:** 1 tabla de hechos + 3 dimensiones.

---

## ⚙️ Medidas DAX implementadas

| Grupo | Medida | Descripción |
|---|---|---|
| Base | `Ventas Total` | `SUM(ventas[venta_total])` |
| Base | `Utilidad Total` | `SUM(ventas[utilidad])` |
| Base | `Total Transacciones` | `COUNTROWS(ventas)` |
| Ratios | `Margen Bruto %` | `DIVIDE([Utilidad], [Ventas], 0)` |
| Ratios | `Ticket Promedio` | `DIVIDE([Ventas], [Transacciones], 0)` |
| Ratios | `Cumplimiento %` | Ventas / Presupuesto |
| KPI | `Semáforo` | `SWITCH(TRUE(), ...)` 🟢🟡🔴 |
| Tiempo | `Ventas Año Anterior` | `SAMEPERIODLASTYEAR(...)` |
| Tiempo | `Variación YoY %` | Crecimiento vs año anterior |
| Tiempo | `Ventas YTD` | `DATESYTD(...)` |
| Tiempo | `Variación MoM %` | `DATEADD(..., -1, MONTH)` |
| Análisis | `Ranking Vendedor` | `RANKX(ALL(...), ..., DESC, Dense)` |
| Análisis | `Participación %` | vs total con `ALL()` |
| Avanzado | `Ventas Top N` | `TOPN` + parámetro dinámico |

---

## 🔄 Auto-Refresh — Cómo funciona

```
GitHub Actions (cada lunes 6:30 AM)
        ↓
auto_refresh.py actualiza los CSV
        ↓
git commit + push automático
        ↓
Power BI Service detecta cambios
        ↓
Dashboard actualizado sin intervención manual
```

Para activar: solo habilitar GitHub Actions en tu fork del repositorio.

---

## 📋 Páginas del reporte

| Página | Visualizaciones |
|---|---|
| **Resumen Ejecutivo** | 6 KPI cards · gráfica de línea 2023 vs 2024 · barras presupuesto · dona categorías |
| **Análisis Regional** | Mapa de árbol · barras cumplimiento · tabla con formato condicional · mapa de calor |
| **Por Categoría** | Gráfica combinada barras+línea · dona · tabla con progress bars |
| **Fuerza de Ventas** | Ranking · meta vs real · semáforos · tabla de detalle |
| **Análisis de Tiempo** | YoY · YTD · MoM · tendencia acumulada |

---

## 🎯 Habilidades demostradas

- **Power Query (M):** transformación, limpieza, tipos, columnas calculadas
- **DAX:** `CALCULATE`, `RANKX`, `SAMEPERIODLASTYEAR`, `TOPN`, `SWITCH`, `VAR`
- **Modelado:** star schema, tabla de fechas, relaciones activas/inactivas
- **Automatización:** Python scheduler + GitHub Actions pipeline
- **Visualización:** formato condicional, íconos, tooltips personalizados

---

## 🛠️ Stack

`Power BI Desktop` · `DAX` · `Power Query M` · `Python 3` · `GitHub Actions` · `pandas`

---

*Matemática Algorítmica · IPN ESFM · Pon tu nombre y LinkedIn aquí*
