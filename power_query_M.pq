// =============================================================================
// POWER QUERY — Consultas M para las 4 tablas del modelo
// Power BI Desktop · Sistema de Reportes Comerciales
// =============================================================================
// CÓMO USAR:
//   1. En Power BI Desktop → Transformar datos (Power Query Editor)
//   2. Para cada consulta: Nueva consulta → Consulta en blanco
//   3. Vista → Editor avanzado → Pegar el código M
//   4. Cambiar la ruta del archivo en cada consulta
//   5. Clic en Cerrar y aplicar
// =============================================================================


// ─────────────────────────────────────────────────────────────────────────────
// CONSULTA 1 — ventas
// Tabla principal de hechos: 9,371 registros
// ─────────────────────────────────────────────────────────────────────────────
let
    // PASO 1: Conectar al archivo CSV
    // ⚠️ CAMBIAR esta ruta a donde guardaste el proyecto
    Origen = Csv.Document(
        File.Contents("C:\PowerBI_Reportes_Comerciales\data\ventas.csv"),
        [ Delimiter=",", Columns=11, Encoding=65001, QuoteStyle=QuoteStyle.None ]
    ),

    // PASO 2: Promover la primera fila como encabezado
    EncabezadoPromovido = Table.PromoteHeaders( Origen, [PromoteAllScalars=true] ),

    // PASO 3: Establecer tipos de datos correctos
    TiposCambiados = Table.TransformColumnTypes( EncabezadoPromovido, {
        {"folio",        Int64.Type},
        {"fecha",        type date},
        {"vendedor",     type text},
        {"region",       type text},
        {"nivel",        type text},
        {"categoria",    type text},
        {"cantidad",     Int64.Type},
        {"precio_unit",  type number},
        {"venta_total",  type number},
        {"costo_total",  type number},
        {"utilidad",     type number}
    }),

    // PASO 4: Limpiar espacios en columnas de texto
    TextoLimpio = Table.TransformColumns( TiposCambiados, {
        {"vendedor",  Text.Trim},
        {"region",    Text.Trim},
        {"nivel",     Text.Trim},
        {"categoria", Text.Trim}
    }),

    // PASO 5: Estandarizar Región con formato Title Case
    RegionEstandarizada = Table.TransformColumns( TextoLimpio, {
        {"region", Text.Proper}
    }),

    // PASO 6: Filtrar solo filas con venta_total > 0 (eliminar errores)
    SinNulos = Table.SelectRows( RegionEstandarizada,
        each [venta_total] > 0 and [folio] <> null
    ),

    // PASO 7: Agregar columna de Año para filtros rápidos
    ConAño = Table.AddColumn( SinNulos, "Año",
        each Date.Year([fecha]), Int64.Type
    ),

    // PASO 8: Agregar columna de Mes_Num para ordenamiento
    ConMes = Table.AddColumn( ConAño, "Mes_Num",
        each Date.Month([fecha]), Int64.Type
    ),

    // PASO 9: Renombrar columnas al español estándar
    Renombrado = Table.RenameColumns( ConMes, {
        {"folio",       "Folio"},
        {"fecha",       "Fecha"},
        {"vendedor",    "Vendedor"},
        {"region",      "Región"},
        {"nivel",       "Nivel"},
        {"categoria",   "Categoría"},
        {"cantidad",    "Cantidad"},
        {"precio_unit", "Precio Unitario"},
        {"venta_total", "Venta Total"},
        {"costo_total", "Costo Total"},
        {"utilidad",    "Utilidad"}
    })

in
    Renombrado


// ─────────────────────────────────────────────────────────────────────────────
// CONSULTA 2 — empleados
// Tabla de dimensión: 10 vendedores
// ─────────────────────────────────────────────────────────────────────────────
let
    Origen = Csv.Document(
        File.Contents("C:\PowerBI_Reportes_Comerciales\data\empleados.csv"),
        [ Delimiter=",", Encoding=65001 ]
    ),
    EncabezadoPromovido = Table.PromoteHeaders( Origen, [PromoteAllScalars=true] ),
    TiposCambiados = Table.TransformColumnTypes( EncabezadoPromovido, {
        {"id_emp",        Int64.Type},
        {"nombre",        type text},
        {"region",        type text},
        {"nivel",         type text},
        {"salario",       type number},
        {"ingreso",       type date},
        {"meta_mensual",  type number}
    }),

    // Agregar columna Meta Anual (calculada en Power Query, no en DAX)
    ConMetaAnual = Table.AddColumn( TiposCambiados, "Meta Anual",
        each [meta_mensual] * 12, type number
    ),

    // Clasificar por nivel para ordenamiento
    ConOrdenNivel = Table.AddColumn( ConMetaAnual, "Orden Nivel",
        each if [nivel] = "Sr" then 1 else 2, Int64.Type
    ),

    Renombrado = Table.RenameColumns( ConOrdenNivel, {
        {"id_emp",       "ID Empleado"},
        {"nombre",       "Vendedor"},
        {"region",       "Región"},
        {"nivel",        "Nivel"},
        {"salario",      "Salario Mensual"},
        {"ingreso",      "Fecha Ingreso"},
        {"meta_mensual", "Meta Mensual"}
    })

in
    Renombrado


// ─────────────────────────────────────────────────────────────────────────────
// CONSULTA 3 — presupuesto
// Tabla de presupuesto mensual por región y categoría
// ─────────────────────────────────────────────────────────────────────────────
let
    Origen = Csv.Document(
        File.Contents("C:\PowerBI_Reportes_Comerciales\data\presupuesto.csv"),
        [ Delimiter=",", Encoding=65001 ]
    ),
    EncabezadoPromovido = Table.PromoteHeaders( Origen, [PromoteAllScalars=true] ),
    TiposCambiados = Table.TransformColumnTypes( EncabezadoPromovido, {
        {"año",          Int64.Type},
        {"mes",          Int64.Type},
        {"region",       type text},
        {"categoria",    type text},
        {"presupuesto",  type number}
    }),

    // Crear columna Fecha para relacionar con Calendario
    ConFecha = Table.AddColumn( TiposCambiados, "Fecha",
        each #date( [año], [mes], 1 ), type date
    ),

    Renombrado = Table.RenameColumns( ConFecha, {
        {"año",         "Año"},
        {"mes",         "Mes"},
        {"region",      "Región"},
        {"categoria",   "Categoría"},
        {"presupuesto", "Presupuesto"}
    })

in
    Renombrado


// ─────────────────────────────────────────────────────────────────────────────
// CONSULTA 4 — calendario
// Tabla de fechas — OBLIGATORIA para inteligencia de tiempo en DAX
// Alternativa: crear directamente en DAX con la fórmula del archivo .dax
// ─────────────────────────────────────────────────────────────────────────────
let
    Origen = Csv.Document(
        File.Contents("C:\PowerBI_Reportes_Comerciales\data\calendario.csv"),
        [ Delimiter=",", Encoding=65001 ]
    ),
    EncabezadoPromovido = Table.PromoteHeaders( Origen, [PromoteAllScalars=true] ),
    TiposCambiados = Table.TransformColumnTypes( EncabezadoPromovido, {
        {"Fecha",         type date},
        {"Año",           Int64.Type},
        {"Mes_Num",       Int64.Type},
        {"Mes_Nombre",    type text},
        {"Mes_Corto",     type text},
        {"Trimestre",     type text},
        {"Semana",        Int64.Type},
        {"Dia_Semana",    type text},
        {"Es_FinSemana",  Int64.Type},
        {"Año_Mes",       type text},
        {"Año_Trim",      type text}
    }),

    // Ordenar por fecha ascendente (obligatorio para inteligencia de tiempo)
    Ordenado = Table.Sort( TiposCambiados, {{"Fecha", Order.Ascending}} )

in
    Ordenado


// =============================================================================
// AUTO-REFRESH CON PARÁMETRO DE RUTA
// =============================================================================
// Para evitar cambiar la ruta manualmente en cada consulta,
// crear un Parámetro en Power Query:
//
//   1. Administrar parámetros → Nuevo parámetro
//   2. Nombre: RutaBase
//   3. Tipo: Texto
//   4. Valor actual: C:\PowerBI_Reportes_Comerciales\data\
//
// Luego en cada consulta reemplazar la ruta hardcoded por:
//   File.Contents( RutaBase & "ventas.csv" )
//
// Así solo cambias UN parámetro y todas las consultas se actualizan.
