
out_dir <- "outputs"

cat("Cargando datos para Modelo 1...\n")
dt_train <- setDT(read_parquet(file.path(out_dir, "censo_train.parquet")))
dt_test  <- setDT(read_parquet(file.path(out_dir, "censo_test.parquet")))

vars_modelo <- c("ALFABETISMO", 
                 "EDAD", 
                 "DEPARTAMENTO", 
                 "AREA", 
                 "ETNIA", 
                 "IDIOMA_MATERNO",
                 "NIVEL_ESTUDIOS")

datos_modelo <- dt_train[, ..vars_modelo]

cols_factor <- c("ALFABETISMO", "DEPARTAMENTO", "AREA", "ETNIA", "IDIOMA_MATERNO", "NIVEL_ESTUDIOS")
datos_modelo[, (cols_factor) := lapply(.SD, as.factor), .SDcols = cols_factor]

cat("Entrenando árbol para el Modelo 1...\n")

arbol_1 <- rpart(ALFABETISMO ~ ., 
                 data = datos_modelo, 
                 method = "class",
                 control = rpart.control(
                   cp = 0.001,
                   xval = 0,
                   maxsurrogate = 0
                  )
                )

cat("Generando gráfico para el Modelo 1...\n")
rpart.plot(arbol_1, 
           type = 3, 
           extra = 102, 
           under = TRUE, 
           faclen = 0,
           main = "Árbol 1: Alfabetismo")

cat("Evaluando modelo 1...\n")

dt_test_subset <- dt_test[, ..vars_modelo]
dt_test_subset[, (cols_factor) := lapply(.SD, as.factor), .SDcols = cols_factor]

prediccion <- predict(arbol_1, dt_test_subset, type = "class")
matriz <- table(Real = dt_test_subset$ALFABETISMO, Predicho = prediccion)
accuracy <- sum(diag(matriz)) / sum(matriz)

cat("\n------------------------------------------------")
cat("\nMatriz de Confusión:\n")
print(matriz)
cat("\nPrecisión (Accuracy):", round(accuracy * 100, 2), "%\n")
cat("------------------------------------------------\n")


cat("Evaluando escenarios...\n")
escenarios <- data.table(
  ID_CASO = c("Caso 1: Alta Probabilidad", "Caso 2: Riesgo Alto", "Caso 3: Caso Borde"),
  EDAD = c(25, 75, 45),
  DEPARTAMENTO = factor(c(1, 16, 13)),      # 1=Guatemala, 16=Alta Verapaz, 13=Huehue
  AREA = factor(c(1, 2, 2)),                # 1=Urbano, 2=Rural
  ETNIA = factor(c(5, 1, 1)),               # 5=Ladino, 1=Maya
  IDIOMA_MATERNO = factor(c(25, 17, 12)),   # 25=Español, 17=Q'eqchi', 12=Mam
  NIVEL_ESTUDIOS = factor(c(6, 1, 3))       # 6=Maestría, 1=Ninguno, 3=Primaria
)

factor_levels_list <- lapply(datos_modelo[, ..cols_factor], levels)
for(col in cols_factor) {
  if(col %in% names(escenarios)) escenarios[, (col) := factor(get(col), levels = factor_levels_list[[col]])]
}

prediccion_probs <- predict(arbol_1, escenarios, type = "prob")
prediccion_clase <- predict(arbol_1, escenarios, type = "class")
resultados <- cbind(escenarios[, .(ID_CASO, EDAD, AREA, NIVEL_ESTUDIOS)], 
                    Clase_Predicha = prediccion_clase,
                    Probabilidad = round(prediccion_probs, 3))

cat("\n------------------------------------------------")
cat("\nResultados de Escenarios:\n")
print(resultados)
cat("\n------------------------------------------------n")


rm(list = ls())
gc()



