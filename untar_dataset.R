
directorio_destino <- "censo_data"
archivo_comprimido <- "GTCensus2018.tar.xz"
archivo_extraido_ruta_final <- file.path(directorio_destino, "GTCensus2018.csv")

if (file.exists(archivo_extraido_ruta_final)) {
  cat("El archivo ya existe en la ubicación destino:", normalizePath(archivo_extraido_ruta_final), "\n")
} else {
  tryCatch({
    if (!dir.exists(directorio_destino)) {
      dir.create(directorio_destino, recursive = TRUE)
      cat("Directorio de destino creado:", directorio_destino, "\n")
    }
  }, error = function(e) {
    stop("Error al crear el directorio de destino: ", e$message)
  })
  
  
  tryCatch({
    cat("Iniciando descompresión...\n")
    untar(archivo_comprimido, exdir = directorio_destino)
    cat("Archivo descomprimido .\n")
  }, error = function(e) {
    warning("Error durante la descompresión: ", e$message)
    stop("Proceso detenido debido a error de descompresión.")
  })
  
  print(paste("Proceso completado exitosamente. Archivo final ubicado en:", normalizePath(archivo_extraido_ruta_final)))
}