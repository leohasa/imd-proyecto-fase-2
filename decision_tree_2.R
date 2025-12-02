
out_dir <- "outputs" # Ajusta tu ruta

cat("Cargando datos para Modelo 2...\n")
dt_train <- setDT(read_parquet(file.path(out_dir, "censo_train.parquet")))
dt_test  <- setDT(read_parquet(file.path(out_dir, "censo_test.parquet")))

vars_modelo <- c("NIVEL_ESTUDIOS", 
                 "EDAD", 
                 "DEPARTAMENTO", 
                 "AREA", 
                 "ETNIA", 
                 "ALFABETISMO")

datos_modelo <- dt_train[, ..vars_modelo]

vars_factor <- c("NIVEL_ESTUDIOS", "AREA", "DEPARTAMENTO", "ETNIA", "ALFABETISMO")
datos_modelo[, (vars_factor) := lapply(.SD, as.factor), .SDcols = vars_factor]

cat("Entrenando árbol para el Modelo 2...\n")
arbol_2 <- rpart(NIVEL_ESTUDIOS ~ .,
                  data = datos_modelo,
                  method = "class",
                  control = rpart.control(
                    cp = 0.001,
                    xval = 0,
                    maxsurrogate = 0
                    )
                  )

cat("Generando gráfico para el Modelo 2...\n")
rpart.plot(arbol_2, 
           type = 3, 
           extra = 102, 
           under = TRUE, 
           faclen = 0,
           main = "Árbol 2: Nivel de Estudios")

cat("Evaluando modelo 2...\n")

dt_test_sub <- dt_test[, ..vars_modelo]
dt_test_sub[, (vars_factor) := lapply(.SD, as.factor), .SDcols = vars_factor]

pred <- predict(arbol_2, dt_test_sub, type = "class")
matriz <- table(Real = dt_test_sub$NIVEL_ESTUDIOS, Predicho = pred)
accuracy <- sum(diag(matriz)) / sum(matriz)

cat("\n------------------------------------------------")
cat("\nMatriz de Confusión:\n")
print(matriz)
cat("\nPrecisión (Accuracy):", round(accuracy * 100, 2), "%\n")
cat("------------------------------------------------\n")


cat("Evaluando escenarios...\n")
escenarios <- data.table(
  ID_CASO = c("Joven Urbano Alfabeto", "Anciano Rural Analfabeto"),
  EDAD = c(22, 70),
  AREA = c(1, 2),               # 1=Urbano, 2=Rural
  DEPARTAMENTO = c(1, 16),      # 1=Guatemala, 16=Alta Verapaz
  ETNIA = c(5, 1),              # 5=Ladino, 1=Maya
  ALFABETISMO = c(1, 2)         # 1=Alfabeto, 2=Analfabeto
)

factor_levels <- lapply(datos_modelo[, ..vars_factor], levels)
for(col in names(factor_levels)) {
  if(col %in% names(escenarios)) escenarios[, (col) := factor(get(col), levels = factor_levels[[col]])]
}

prediccion_probs <- predict(arbol_2, escenarios, type = "prob")
prediccion_clase <- predict(arbol_2, escenarios, type = "class")
resultados <- cbind(escenarios[, .(ID_CASO, EDAD, AREA, ETNIA)], 
                    Clase_Predicha = prediccion_clase,
                    Probabilidad = round(prediccion_probs, 3))

cat("\n------------------------------------------------")
cat("\nResultados de Escenarios:\n")
print(resultados)
cat("\n------------------------------------------------n")

rm(list = ls())
gc()
