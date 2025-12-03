
out_dir <- "outputs"

# 1. Carga y Selección
cat("Cargando datos para Modelo 4...\n")
dt_train <- setDT(read_parquet(file.path(out_dir, "censo_train.parquet")))
dt_test  <- setDT(read_parquet(file.path(out_dir, "censo_test.parquet")))

vars_modelo <- c("CATEGORIA_OCUPACIONAL", 
                 "EDAD", 
                 "ETNIA", 
                 "SEXO", 
                 "AREA",
                 "NIVEL_ESTUDIOS")

datos_modelo <- dt_train[, ..vars_modelo]

vars_factor <- c("CATEGORIA_OCUPACIONAL", "SEXO", "NIVEL_ESTUDIOS", "AREA", "ETNIA")
datos_modelo[, (vars_factor) := lapply(.SD, as.factor), .SDcols = vars_factor]

cat("Entrenando árbol para el Modelo 4...\n")
arbol_4 <- rpart(CATEGORIA_OCUPACIONAL ~ ., data = datos_modelo, method = "class",
                  control = rpart.control(cp = 0.0005, xval = 0, maxsurrogate = 0))

cat("Generando gráfico para el Modelo 4...\n")
rpart.plot(arbol_4, type = 3, extra = 102, under = TRUE, faclen = 0, main = "Árbol 4: Cat. Ocupacional")

# 4. Evaluación
cat("Evaluando...\n")
dt_test_sub <- dt_test[, ..vars_modelo]
dt_test_sub[, (vars_factor) := lapply(.SD, as.factor), .SDcols = vars_factor]

pred <- predict(arbol_4, dt_test_sub, type = "class")
matriz <- table(Real = dt_test_sub$CATEGORIA_OCUPACIONAL, Predicho = pred)
acc <- sum(diag(matriz)) / sum(matriz)
cat("Accuracy:", round(acc*100, 2), "%\n")
print(matriz)


cat("Evaluando modelo 4...\n")
escenarios <- data.table(
  ID_CASO = c("Profesional Urbano", "Trabajador Rural"),
  EDAD = c(30, 45),
  SEXO = c(2, 1),                # 1=Hombre, 2=Mujer
  NIVEL_ESTUDIOS = c(6, 3),      # 6=Maaestría, 3=Primaria      
  AREA = c(1, 2),                # 1=Urbano, 2=Rural
  ETNIA = c(5, 1)                # 5=Ladino, 1=Maya
)

factor_levels <- lapply(datos_modelo[, ..vars_factor], levels)
for(col in names(factor_levels)) {
  if(col %in% names(escenarios)) escenarios[, (col) := factor(get(col), levels = factor_levels[[col]])]
}

prediccion_probs <- predict(arbol_4, escenarios, type = "prob")
prediccion_clase <- predict(arbol_4, escenarios, type = "class")
resultados <- cbind(escenarios[, .(ID_CASO, EDAD, SEXO, AREA)], 
                    Clase_Predicha = prediccion_clase,
                    Probabilidad = round(prediccion_probs, 3))

cat("\n------------------------------------------------")
cat("\nResultados de Escenarios:\n")
print(resultados)
cat("\n------------------------------------------------n")

rm(list = ls())
gc()
