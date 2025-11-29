
set.seed(42L)
data.table::setDTthreads(0)
NA_TOKENS <- c("", "NA", "N/A", "S/I", "S/D", "No declarado")

dataset_path <- "censo_data/GTCensus2018.csv"
out_dir <- "outputs"
if (!dir.exists(out_dir)) dir.create(out_dir, recursive = TRUE)

map_vars <- c(
  "DEPARTAMENTO" = "DEPARTAMENTO",
  "AREA" = "AREA",
  "PARENTEZCO" = "PCP5",
  "SEXO" = "PCP6",
  "EDAD" = "PCP7",
  "ETNIA" = "PCP12",
  "IDIOMA_MATERNO" = "PCP15",
  "TIENE_CELULAR" = "PCP26_A",
  "TIENE_COMPU" = "PCP26_B",
  "TIENE_INTERNET" = "PCP26_C",
  "DISC_VISUAL" = "PCP16_A",
  "DISC_AUDITIVA" = "PCP16_B",
  "DISC_MOTORA" = "PCP16_C",
  "DISC_COGNITIVA" = "PCP16_D",
  "DISC_CUIDADO" = "PCP16_E",
  "DISC_COMUNICACION" = "PCP16_F",
  "ASISTE_ESCUELA" = "PCP18",
  "TRABAJO_SEMANA_PASADA" = "PCP27",
  "TOTAL_HIJOS" = "PCP35_A",
  
  # TARGETS
  "ALFABETISMO" = "PCP22",
  "NIVEL_ESTUDIOS" = "PCP17_A",
  "ESTADO_CIVIL" = "PCP34",
  "CATEGORIA_OCUPACIONAL" = "PCP31_D",
  "ES_PEA" = "PEA",
  "HABLA_OTRO_IDIOMA" = "PCP24"
)

cols_to_load <- unname(map_vars)

cat("Iniciando carga con fread...\n")
dt <- fread(
  dataset_path,
  nThread = parallel::detectCores() - 1,
  select = cols_to_load,
  na.strings = NA_TOKENS,
  showProgress = TRUE
)
cat("Dimensiones cargadas:", dim(dt)[1], "filas,", dim(dt)[2], "columnas.\n")

cat("Renombrando columnas...\n")
current_names <- names(dt)
new_names <- names(map_vars)[match(current_names, map_vars)]
setnames(dt, old = current_names, new = new_names)

cat("Aplicando limpieza básica...\n")
numeric_na_codes_vars <- c(
  "TIENE_CELULAR", "TIENE_COMPU", "TIENE_INTERNET", 
  "DISC_VISUAL", "DISC_AUDITIVA", "DISC_MOTORA", 
  "DISC_COGNITIVA", "DISC_CUIDADO", "DISC_COMUNICACION",
  "TOTAL_HIJOS" 
)

dt[, (numeric_na_codes_vars) := lapply(.SD, function(x) {
  fifelse(x %in% c(99L), NA_integer_, as.integer(x))
}), .SDcols = numeric_na_codes_vars]

dt[SEXO == 1 & is.na(TOTAL_HIJOS), TOTAL_HIJOS := 0]

na_summary <- sapply(dt, function(x) sum(is.na(x)))
cat("Resumen de NAs por columna:\n")
print(na_summary)

dt[, CATEGORIA_OCUPACIONAL_TEMP := fifelse(is.na(CATEGORIA_OCUPACIONAL), 
                                           0L, 
                                           CATEGORIA_OCUPACIONAL)]

cat("Generando particiones...\n")
set.seed(2025)

train_index <- createDataPartition(dt$CATEGORIA_OCUPACIONAL_TEMP, p = 0.7, list = FALSE)

dt_train <- dt[train_index, ]
dt_temp  <- dt[-train_index, ]

rm(dt); gc()
rm(train_index); gc()

val_index <- createDataPartition(dt_temp$CATEGORIA_OCUPACIONAL_TEMP, p = 0.5, list = FALSE)

dt_val  <- dt_temp[val_index, ]
dt_test <- dt_temp[-val_index, ]

rm(dt_temp); gc()
rm(val_index); gc()

cat("Guardando archivos Parquet...\n")
write_parquet(dt_train, file.path(out_dir, "censo_train.parquet"), compression = "snappy")
write_parquet(dt_val,   file.path(out_dir, "censo_val.parquet"), compression = "snappy")
write_parquet(dt_test,  file.path(out_dir, "censo_test.parquet"), compression = "snappy")

cat("¡Proceso finalizado! Archivos listos para análisis.\n")

rm(list = ls())
gc()
