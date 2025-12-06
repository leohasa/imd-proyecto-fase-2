
# IMD Proyecto Fase 2

## Project Overview

This project implements predictive models using census data. It includes data analysis, preprocessing, and machine learning techniques to derive insights from census datasets.

## Requirements R

```
 * Configuración del entorno de desarrollo
 * 
 * Este proyecto fue desarrollado y probado utilizando la imagen Docker `rocker/verse`.
 * Se recomienda utilizar esta imagen para asegurar la compatibilidad y reproducibilidad
 * del entorno de desarrollo.
 * 
 * La imagen rocker/verse incluye:
 * - R
 * - RStudio Server
 * - tidyverse
 * - verse (publicación y herramientas de documentación)
 * 
 * Para más información sobre rocker/verse, visite: https://rocker-project.org/
```

### System Requirements R
- R version 4.0 or higher
- RStudio (recommended)
- Minimum 32GB RAM
- Recommended 32GB RAM

### R Libraries

The following R packages are required:

```r
install.packages(c(
    "parallelly",
    "data.table",
    "rpart.plot",
    "parallel",
    "ggplot2",
    "ranger",
    "arrow",
    "caret",
    "rpart",
    "dplyr",
    "tidyr",
))
```

### Libraries large description
- `parallelly`: For parallel processing capabilities.
- `data.table`: For efficient data manipulation and aggregation.
- `rpart.plot`: For visualizing decision trees.
- `parallel`: To leverage multiple CPU cores for faster computations.
- `ggplot2`: For creating advanced visualizations.
- `ranger`: For fast random forests.
- `arrow`: For data interchange.
- `caret`: For machine learning.
- `rpart`: For recursive partitioning.
- `dplyr`: For data manipulation.
- `tidyr`: For data tidying.

## Requirements Python

```
 * Configuración del entorno de desarrollo
 * 
 * Este proyecto fue desarrollado y probado utilizando la imagen jupyter/datascience-notebook.
 * Se recomienda utilizar esta imagen para asegurar la compatibilidad y reproducibilidad
 * del entorno de desarrollo.
 *
 * La imagen jupyter/datascience-notebook incluye:
 * - Jupyter Notebook
 * - Python
 * - Paquetes populares de ciencia de datos (numpy, pandas, matplotlib, scikit-learn, etc.)
 * Para más información sobre jupyter/datascience-notebook, visite: https://jupyter-docker-stacks.readthedocs.io/en/latest/index.html
```

### System Requirements Python
- Python version 3.7 or higher
- JupyterLab (recommended)
- Minimum 16GB RAM
- Recommended 32GB RAM


### Python Libraries
The following Python packages are required:

```bash
pip install pandas numpy tensorflow
```

## Execution Instructions R Models

### 1. Clone the Repository

```bash
git clone <repository-url>
cd imd-proyecto-fase-2
```

### 2. Descarga de dataset

Descargue el dataset desde https://censo2018.ine.gob.gt/descarga y copie el archivo llamado "PERSONA - BDP.csv" en la carpeta del proyecto dentro de ./censo_data, renombrándolo a GTCensus2018.csv.


### 3. Run the Predictive Models Script

```r
source("predictive_models_census.R")
```

### 4. Expected Output

- Model performance metrics (accuracy, precision, recall)
- Parquet files train, test and validation datasets:
    - /outputs/censo_train.parquet
    - /outputs/censo_val.parquet
    - /outputs/censo_test.parquet


## Execution Instructions Python Models

### 1. Load notebooks to JupyterNotebook or JupyterLab

### 2. Load parquet files to ./outputs folder

### 3. Run the Notebooks