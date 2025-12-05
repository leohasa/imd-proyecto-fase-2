
out_dir <- "outputs"

cat("Cargando datos para Modelo RF 3...\n")
dt_train <- setDT(read_parquet(file.path(out_dir, "censo_train.parquet")))
dt_test  <- setDT(read_parquet(file.path(out_dir, "censo_test.parquet")))

target <- "CATEGORIA_OCUPACIONAL"
predictores <- c("EDAD", "SEXO", "NIVEL_ESTUDIOS", "AREA", "ETNIA")
vars_modelo <- c(target, predictores)

dt_model <- dt_train[, ..vars_modelo]
dt_test_sub <- dt_test[, ..vars_modelo]

vars_factor <- c("CATEGORIA_OCUPACIONAL", "SEXO", "NIVEL_ESTUDIOS", "AREA", "ETNIA")
dt_model[, (vars_factor) := lapply(.SD, as.factor), .SDcols = vars_factor]
dt_test_sub[, (vars_factor) := lapply(.SD, as.factor), .SDcols = vars_factor]

dt_model <- na.omit(dt_model)
dt_test_sub <- na.omit(dt_test_sub)

cat("Entrenando Random Forest (Cat. Ocupacional)...\n")
t_inicio <- Sys.time()

modelo_rf3 <- ranger(
  formula = CATEGORIA_OCUPACIONAL ~ ., 
  data = dt_model,
  num.trees = 200,
  mtry = 2,
  importance = 'impurity',
  num.threads = parallel::detectCores() - 1,
  probability = TRUE, 
  verbose = TRUE
)

print(Sys.time() - t_inicio)

cat("Evaluando...\n")
pred_probs <- predict(modelo_rf3, dt_test_sub)$predictions

pred_clase <- apply(pred_probs, 1, which.max) 
levels_target <- levels(dt_model[["CATEGORIA_OCUPACIONAL"]])
pred_clase_factor <- factor(levels_target[pred_clase], levels = levels_target)

matriz <- table(Real = dt_test_sub[["CATEGORIA_OCUPACIONAL"]], Predicho = pred_clase_factor)
accuracy <- sum(diag(matriz)) / sum(matriz)

cat("\n------------------------------------------------")
cat("\nMatriz de Confusión:\n")
print(matriz)
cat("Precisión Global (Accuracy):", round(accuracy * 100, 2), "%\n")
cat("------------------------------------------------\n")


importancia <- sort(modelo_rf3$variable.importance, decreasing = TRUE)
par(mar=c(5,10,4,2)) 
barplot(importancia, main="Importancia (Cat. Ocupacional)", horiz=TRUE, las=1, col="orange")


cat("\nProbando Escenarios...\n")
escenarios <- data.table(
  ID_CASO = c("Profesional Urbano", "Trabajador Rural"),
  EDAD = c(30, 45),
  SEXO = c(2, 1),                # 1=Hombre, 2=Mujer
  NIVEL_ESTUDIOS = c(6, 3),      # 6=Maaestría, 3=Primaria      
  AREA = c(1, 2),                # 1=Urbano, 2=Rural
  ETNIA = c(5, 1)                # 5=Ladino, 1=Maya
)


factor_levels <- lapply(dt_model[, ..vars_factor], levels)
for(col in names(factor_levels)) {
  if(col %in% names(escenarios)) escenarios[, (col) := factor(get(col), levels = factor_levels[[col]])]
}

pred_scen <- predict(modelo_rf3, escenarios)$predictions
clase_final <- colnames(pred_scen)[max.col(pred_scen)]
prob_final <- apply(pred_scen, 1, max)

res <- cbind(escenarios[, .(ID_CASO, EDAD, NIVEL_ESTUDIOS)], 
             Clase_Predicha = clase_final, 
             Certeza = round(prob_final, 3))
print(res)

rm(list = ls())
gc()

