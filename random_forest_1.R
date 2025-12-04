out_dir <- "outputs"

dt_train <- setDT(read_parquet(file.path(out_dir, "censo_train.parquet")))
dt_test  <- setDT(read_parquet(file.path(out_dir, "censo_test.parquet")))

vars_modelo <- c("NIVEL_ESTUDIOS", "EDAD", "AREA", "DEPARTAMENTO", "ETNIA", "ALFABETISMO")

dt_model <- dt_train[, ..vars_modelo]
dt_test_sub <- dt_test[, ..vars_modelo]

vars_factor <- c("NIVEL_ESTUDIOS", "AREA", "DEPARTAMENTO", "ETNIA", "ALFABETISMO")
dt_model[, (vars_factor) := lapply(.SD, as.factor), .SDcols = vars_factor]
dt_test_sub[, (vars_factor) := lapply(.SD, as.factor), .SDcols = vars_factor]

cat("Limpiando NAs para Random Forest...\n")
dt_model <- na.omit(dt_model)
dt_test_sub <- na.omit(dt_test_sub)

cat("Entrenando Random Forest con 'ranger'...\n")

t_inicio <- Sys.time()

modelo_rf1 <- ranger(
  formula = NIVEL_ESTUDIOS ~ ., 
  data = dt_model,
  num.trees = 200,
  mtry = 2,
  importance = 'impurity',
  probability = TRUE,
  num.threads = parallel::detectCores() - 1,
  verbose = TRUE
)

print(Sys.time() - t_inicio)

cat("Evaluando modelo...\n")

predicciones <- predict(modelo_rf1, dt_test_sub)$predictions

pred_clase <- apply(predicciones, 1, which.max) 
levels_target <- levels(dt_model[["NIVEL_ESTUDIOS"]])
pred_clase_factor <- factor(levels_target[pred_clase], levels = levels_target)

matriz <- table(Real = dt_test_sub[["NIVEL_ESTUDIOS"]], Predicho = pred_clase_factor)
accuracy <- sum(diag(matriz)) / sum(matriz)

cat("\n------------------------------------------------")
cat("\nMatriz de Confusión:\n")
print(matriz)
cat("\nPrecisión Global (Accuracy):", round(accuracy * 100, 2), "%\n")
cat("------------------------------------------------\n")


cat("\nImportancia de Variables:\n")
importancia <- sort(modelo_rf1$variable.importance, decreasing = TRUE)
par(mar=c(5,8,4,2))
barplot(importancia, main="Importancia de Variables (RF)", horiz=TRUE, las=1, col="steelblue")


cat("\n=== PRUEBA DE ESCENARIOS ===\n")

# Escenarios Lógicos:
escenarios_rf1 <- data.table(
  ID_CASO = c("Joven Urbano Alfabeto", "Anciano Rural Analfabeto"),
  EDAD = c(22, 70), 
  AREA = c(1, 2), 
  DEPARTAMENTO = c(1, 16), 
  ETNIA = c(5, 1), 
  ALFABETISMO = c(1, 2)
)

factor_levels <- lapply(dt_model[, ..vars_factor], levels) 

for(col in names(factor_levels)) {
  if(col %in% names(escenarios_rf1)) {
    escenarios_rf1[, (col) := factor(get(col), levels = factor_levels[[col]])]
  }
}

pred_escenarios <- predict(modelo_rf1, escenarios_rf1)$predictions
clase_final <- colnames(pred_escenarios)[max.col(pred_escenarios)]
prob_final <- apply(pred_escenarios, 1, max)

resultados_rf <- cbind(escenarios_rf1[, .(ID_CASO, EDAD, AREA, ALFABETISMO)], 
                       Clase_Predicha = clase_final[1:nrow(escenarios_rf1)],
                       Probabilidad = round(prob_final, 3)) 
print(resultados_rf)


rm(list = ls())
gc()
