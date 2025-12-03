
out_dir <- "outputs"

cat("Cargando datos para Modelo 3...\n")
dt_train <- setDT(read_parquet(file.path(out_dir, "censo_train.parquet")))
dt_test  <- setDT(read_parquet(file.path(out_dir, "censo_test.parquet")))

vars_modelo <- c("ESTADO_CIVIL", 
                 "EDAD", 
                 "TOTAL_HIJOS", 
                 "SEXO", 
                 "AREA",
                 "NIVEL_ESTUDIOS")

datos_modelo <- dt_train[, ..vars_modelo]

vars_factor <- c("ESTADO_CIVIL", "SEXO", "AREA", "NIVEL_ESTUDIOS")
datos_modelo[, (vars_factor) := lapply(.SD, as.factor), .SDcols = vars_factor]


cat("Entrenando árbol para el Modelo 3...\n")

arbol_3 <- rpart(ESTADO_CIVIL ~ .,
                 data = datos_modelo,
                 method = "class",
                 control = rpart.control(
                   cp = 0.002,
                   xval = 0,
                   maxsurrogate = 0
                   )
                 )

cat("Generando gráfico para el Modelo 3...\n")
rpart.plot(arbol_3,
           type = 3,
           extra = 102,
           under = TRUE,
           faclen = 0,
           main = "Árbol 3: Estado Civil")


cat("Evaluando modelo 3...\n")
dt_test_sub <- dt_test[, ..vars_modelo]
dt_test_sub[, (vars_factor) := lapply(.SD, as.factor), .SDcols = vars_factor]

prediccion <- predict(arbol_3, dt_test_sub, type = "class")
matriz <- table(Real = dt_test_sub$ESTADO_CIVIL, Predicho = prediccion)
accuracy <- sum(diag(matriz)) / sum(matriz)

cat("\n------------------------------------------------")
cat("\nMatriz de Confusión:\n")
print(matriz)
cat("\nPrecisión (Accuracy):", round(accuracy * 100, 2), "%\n")
cat("------------------------------------------------\n")

cat("Evaluando escenarios...\n")
escenarios <- data.table(
  ID_CASO = c("Joven sin hijos", "Adulto con familia", "Adulto Mayor"),
  EDAD = c(18, 35, 70),
  TOTAL_HIJOS = c(0, 3, 5),
  SEXO = c(1, 2, 2),             # 1=Hombre, 2=Mujer
  AREA = c(1, 2, 2),             # 1=Urbano, 2=Rural
  NIVEL_ESTUDIOS = c(4, 5, 1)    # 4=Nivel Medio, 5=Licenciatura, 1=Sin Estudios
)

factor_levels <- lapply(datos_modelo[, ..vars_factor], levels)
for(col in names(factor_levels)) {
  if(col %in% names(escenarios)) escenarios[, (col) := factor(get(col), levels = factor_levels[[col]])]
}


prediccion_probs <- predict(arbol_3, escenarios, type = "prob")
prediccion_clase <- predict(arbol_3, escenarios, type = "class")
resultados <- cbind(escenarios[, .(ID_CASO, EDAD, SEXO, AREA)], 
                    Clase_Predicha = prediccion_clase,
                    Probabilidad = round(prediccion_probs, 3))

cat("\n------------------------------------------------")
cat("\nResultados de Escenarios:\n")
print(resultados)
cat("\n------------------------------------------------n")


rm(list = ls())
gc()
