data.table::setDTthreads(0)

if (!requireNamespace("parallelly", quietly = TRUE)) install.packages("parallelly")
if (!requireNamespace("data.table", quietly = TRUE)) install.packages("data.table")
if (!requireNamespace("parallel", quietly = TRUE)) install.packages("parallel")
if (!requireNamespace("arrow", quietly = TRUE)) install.packages("arrow")
if (!requireNamespace("caret", quietly = TRUE)) install.packages("caret")

library("parallelly")
library("data.table")
library("parallel")
library("arrow")
library("caret")


source("untar_dataset.R", local = TRUE)
source("loading_and_general_preprocessing.R", local = TRUE)