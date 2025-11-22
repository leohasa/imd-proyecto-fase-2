data.table::setDTthreads(0)

if (!requireNamespace("parallelly", quietly = TRUE)) install.packages("parallelly")
if (!requireNamespace("data.table", quietly = TRUE)) install.packages("data.table")
if (!requireNamespace("parallel", quietly = TRUE)) install.packages("parallel")
if (!requireNamespace("arrow", quietly = TRUE)) install.packages("arrow")

library("parallelly")
library("data.table")
library("parallel")
library("arrow")


source("untar_dataset.R", local = TRUE)