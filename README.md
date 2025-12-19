# rk.lavaan: Structural Equation Modeling for RKWard

![Version](https://img.shields.io/badge/Version-0.0.1-blue.svg)
![License](https://img.shields.io/badge/License-GPL--3-green.svg)
![R Version](https://img.shields.io/badge/R-%3E%3D%203.0.0-lightgrey.svg)

**rk.lavaan** is an RKWard plugin that provides a graphical interface for **[`lavaan`](https://lavaan.ugent.be/)** (Latent Variable Analysis), the gold standard for Structural Equation Modeling in R. It allows researchers to specify models using standard syntax, fit them using various estimators, and visualize the results using **[`semPlot`](https://github.com/SachaEpskamp/semPlot)**.

## Features

This package installs a new submenu in RKWard: **Analysis > Structural Equation Modeling (lavaan)**.

*   **Fit SEM/CFA Models:**
    *   **Functions:** Support for `cfa()`, `sem()`, and `growth()`.
    *   **Syntax:** Dedicated text area to write standard lavaan formulas (e.g., `Factor =~ x1 + x2`).
    *   **Estimators:** ML, GLS, WLS, Robust ML (MLM, MLR).
    *   **Output:** Comprehensive summary including Fit Measures (CFI, TLI, RMSEA), Standardized Solutions, and R-squared.

*   **Path Diagrams:**
    *   Automatically generate path diagrams for fitted models.
    *   **Visualizer:** A dedicated component to tweak graph layouts (Tree, Circle, Spring), edge labels (Coefficients, Names), and display options (Residuals, Intercepts).

## Requirements

1.  A working installation of **RKWard**.
2.  The following R packages:
    ```R
    install.packages(c("lavaan", "semPlot"))
    ```
3.  The R package **`devtools`** (for installation from source).

## Installation

1.  Open R in RKWard.
2.  Run the following commands in the R console:

```R
local({
## Preparar
require(devtools)
## Computar
  install_github(
    repo="AlfCano/rk.lavaan"
  )
## Imprimir el resultado
rk.header ("Resultados de Instalar desde git")
})
```
3.  Restart RKWard to ensure the new menu items appear correctly.

## Usage & Examples

We will perform a Confirmatory Factor Analysis (CFA) using the `HolzingerSwineford1939` dataset, which measures mental ability in children.

### Step 0: Load Data
Run this code in the RKWard console to load the library and dataset:

```R
library(lavaan)
data("HolzingerSwineford1939")
```

### Example 1: Fit a CFA Model
1.  Navigate to **Analysis > Structural Equation Modeling (lavaan) > Fit SEM Model**.
2.  **Dataframe:** Select `HolzingerSwineford1939`.
3.  **Model Syntax:** Copy and paste the following (or use the default provided):
    ```r
    visual =~ x1 + x2 + x3
    textual =~ x4 + x5 + x6
    speed =~ x7 + x8 + x9
    ```
    *(Note: You can use newlines or semicolons to separate formulas)*.
4.  **Analysis Function:** Select **"CFA"**.
5.  **Output Options:** Check **"Show Fit Measures"** and **"Show Standardized Solutions"**.
6.  **Plotting:** Check **"Plot Path Diagram"** to see the graph immediately.
7.  **Save Fit Object as:** `sem_fit`.
8.  Click **Submit**.
    *   *Result:*
        *   **Text:** A summary showing the Model Fit (e.g., CFI ~0.931) and factor loadings.
        *   **Plot:** A path diagram showing the 3 latent factors and their indicators.

### Example 2: Customize the Path Diagram
If you want to tweak the look of the graph generated in Example 1:

1.  Navigate to **Analysis > Structural Equation Modeling (lavaan) > SEM Path Diagram**.
2.  **Select Fitted Model:** Choose `sem_fit`.
3.  **Edge Labels:** Select **"Standardized (std)"** to see the correlation strengths.
4.  **Layout Style:** Select **"Tree (Hierarchical)"**.
5.  **Graph Settings:** Uncheck "Show Residuals" for a cleaner look.
6.  Click **Submit**.
    *   *Result:* A clean, publication-ready path diagram.

## Author

**Alfonso Cano Robles**
*   Email: alfonso.cano@correo.buap.mx

Assisted by Gemini, a large language model from Google.
