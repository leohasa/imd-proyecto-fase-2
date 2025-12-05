out_dir <- "outputs"

cat("Cargando datos para Modelo RF 2...\n")
dt_train <- setDT(read_parquet(file.path(out_dir, "censo_train.parquet")))
dt_test  <- setDT(read_parquet(file.path(out_dir, "censo_test.parquet")))

target <- "ESTADO_CIVIL"
predictores <- c("EDAD", "SEXO", "TOTAL_HIJOS", "AREA")
vars_modelo <- c(target, predictores)

dt_model <- dt_train[, ..vars_modelo]
dt_test_sub <- dt_test[, ..vars_modelo]

vars_factor <- c("ESTADO_CIVIL", "SEXO", "AREA")
dt_model[, (vars_factor) := lapply(.SD, as.factor), .SDcols = vars_factor]
dt_test_sub[, (vars_factor) := lapply(.SD, as.factor), .SDcols = vars_factor]

dt_model <- na.omit(dt_model)
dt_test_sub <- na.omit(dt_test_sub)

cat("Entrenando Random Forest (Estado Civil)...\n")
t_inicio <- Sys.time()

modelo_rf2 <- ranger(
  formula = ESTADO_CIVIL ~ ., 
  data = dt_model,
  num.trees = 200,
  mtry = 2,
  importance = 'impurity',
  probability = TRUE,
  num.threads = parallel::detectCores() - 1,
  verbose = TRUE
)

print(Sys.time() - t_inicio)

cat("Evaluando...\n")
pred_probs <- predict(modelo_rf2, dt_test_sub)$predictions

pred_clase <- apply(pred_probs, 1, which.max) 
levels_target <- levels(dt_model[["ESTADO_CIVIL"]])
pred_clase_factor <- factor(levels_target[pred_clase], levels = levels_target)

matriz <- table(Real = dt_test_sub[["ESTADO_CIVIL"]], Predicho = pred_clase_factor)
accuracy <- sum(diag(matriz)) / sum(matriz)

cat("\n------------------------------------------------")
cat("\nMatriz de Confusión:\n")
print(matriz)
cat("Precisión Global (Accuracy):", round(accuracy * 100, 2), "%\n")
cat("------------------------------------------------\n")

importancia <- sort(modelo_rf2$variable.importance, decreasing = TRUE)
par(mar=c(5,8,4,2))
barplot(importancia, main="Importancia Variables (Estado Civil)", horiz=TRUE, las=1, col="lightgreen")

cat("\nProbando Escenarios...\n")
escenarios <- data.table(
  ID_CASO = c("Joven sin hijos", "Adulto con familia", "Adulto Mayor"),
  EDAD = c(18, 35, 70),
  SEXO = c(1, 2, 2),        # 1=Hombre, 2=Mujer
  TOTAL_HIJOS = c(0, 3, 5),
  AREA = c(1, 2, 2)
)

factor_levels <- lapply(dt_model[, ..vars_factor], levels)
for(col in names(factor_levels)) {
  if(col %in% names(escenarios)) escenarios[, (col) := factor(get(col), levels = factor_levels[[col]])]
}

pred_scen <- predict(modelo_rf2, escenarios)$predictions
clase_final <- colnames(pred_scen)[max.col(pred_scen)]
prob_final <- apply(pred_scen, 1, max)

res <- cbind(escenarios[, .(ID_CASO, EDAD, TOTAL_HIJOS)], 
             Clase_Predicha = clase_final, 
             Certeza = round(prob_final, 3))
print(res)

rm(list = ls())
gc()

