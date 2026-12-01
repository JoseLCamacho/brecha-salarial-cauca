# Instala los paquetes que usa el análisis (solo los que falten)
paquetes <- c("haven", "dplyr", "ggplot2", "scales", "sandwich", "lmtest",
              "here", "rmarkdown", "knitr", "survey")
faltan <- setdiff(paquetes, rownames(installed.packages()))
if (length(faltan) > 0) install.packages(faltan)
cat("Paquetes listos.\n")
