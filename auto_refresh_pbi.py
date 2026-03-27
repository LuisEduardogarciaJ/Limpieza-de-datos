"""
auto_refresh.py
===============
Actualiza automáticamente los CSV que consume Power BI Desktop.

USO:
    python auto_refresh.py          # ejecutar ahora (modo manual)
    python auto_refresh.py --watch  # modo automático (cada lunes 6:30 AM)

CÓMO CONECTA CON POWER BI:
    1. Este script regenera los CSV en la carpeta /data/
    2. Power BI Desktop → Inicio → Actualizar   (un click)
    3. Power BI Service → Actualización programada → automático diario
"""

import sys, os, time, json, logging
from datetime import datetime, date
from pathlib import Path

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s  %(message)s",
    datefmt="%H:%M:%S",
    handlers=[logging.StreamHandler()]
)
log = logging.getLogger(__name__)

BASE = Path(__file__).parent


def actualizar_datos():
    """
    Regenera los archivos CSV con datos frescos.
    En tu empresa real, aquí conectarías a:
      - SQL Server / MySQL
      - SAP RFC
      - API del ERP
      - OneDrive / SharePoint
    """
    import pandas as pd, sqlite3

    log.info("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    log.info(" AUTO-REFRESH  Power BI — Datos Comerciales")
    log.info(f" {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    log.info("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")

    data_dir = BASE / "data"

    # ── 1. Leer fuente de datos ───────────────────────────────
    # Aquí tu fuente real: pd.read_sql("SELECT...", engine)
    db_path = data_dir / "ventas.db"
    if not db_path.exists():
        log.error(f"  No se encontró {db_path}")
        log.error("  Ejecuta primero: python scripts/generar_datos.py")
        return False

    conn = sqlite3.connect(db_path)
    df_v = pd.read_sql("SELECT * FROM ventas", conn)
    df_e = pd.read_sql("SELECT * FROM empleados", conn)
    df_p = pd.read_sql("SELECT * FROM presupuesto", conn)
    conn.close()
    log.info(f"  ✓ Datos leídos: {len(df_v):,} ventas")

    # ── 2. Limpiar y preparar ──────────────────────────────────
    df_v = df_v[['folio','fecha','vendedor','region','nivel',
                  'categoria','cantidad','precio_unit',
                  'venta_total','costo_total','utilidad']].copy()
    df_v['fecha'] = pd.to_datetime(df_v['fecha']).dt.strftime('%Y-%m-%d')

    # ── 3. Guardar CSVs actualizados ───────────────────────────
    df_v.to_csv(data_dir / "ventas.csv",      index=False, encoding='utf-8-sig')
    df_e.to_csv(data_dir / "empleados.csv",   index=False, encoding='utf-8-sig')
    df_p.to_csv(data_dir / "presupuesto.csv", index=False, encoding='utf-8-sig')

    # Calendario siempre fijo
    fechas = pd.date_range('2023-01-01', '2024-12-31')
    cal = pd.DataFrame({
        'Fecha':      fechas.strftime('%Y-%m-%d'),
        'Año':        fechas.year,
        'Mes_Num':    fechas.month,
        'Mes_Nombre': fechas.strftime('%B'),
        'Mes_Corto':  fechas.strftime('%b'),
        'Trimestre':  'T' + fechas.quarter.astype(str),
        'Semana':     fechas.isocalendar().week.astype(int),
        'Dia_Semana': fechas.strftime('%A'),
        'Es_FinSemana': (fechas.dayofweek >= 5).astype(int),
        'Año_Mes':    fechas.strftime('%Y-%m'),
        'Año_Trim':   fechas.year.astype(str) + '-T' + fechas.quarter.astype(str),
    })
    cal.to_csv(data_dir / "calendario.csv", index=False, encoding='utf-8-sig')
    log.info("  ✓ CSVs actualizados")

    # ── 4. Registrar en historial ──────────────────────────────
    hist_path = BASE / "logs" / "historial.json"
    hist_path.parent.mkdir(exist_ok=True)
    historial = []
    if hist_path.exists():
        historial = json.loads(hist_path.read_text())
    historial.append({
        "timestamp":   datetime.now().isoformat(),
        "registros":   len(df_v),
        "status":      "ok"
    })
    hist_path.write_text(json.dumps(historial[-100:], indent=2))
    log.info(f"  ✓ Historial: {len(historial)} ejecuciones registradas")

    log.info(" ✅ Refresh completado. Abre Power BI → Inicio → Actualizar")
    log.info("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\n")
    return True


def watch_mode():
    """Ejecuta el refresh cada lunes a las 6:30 AM."""
    log.info(" Modo automático activo — corre cada lunes 06:30 AM")
    log.info(" Presiona Ctrl+C para detener\n")

    while True:
        now = datetime.now()
        # Lunes = 0, hora 6, minuto 30
        if now.weekday() == 0 and now.hour == 6 and 30 <= now.minute < 31:
            actualizar_datos()
            time.sleep(70)   # esperar para no ejecutar dos veces
        time.sleep(60)


if __name__ == "__main__":
    if "--watch" in sys.argv:
        watch_mode()
    else:
        ok = actualizar_datos()
        sys.exit(0 if ok else 1)
