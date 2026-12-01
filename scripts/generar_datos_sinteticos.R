# ==============================================================================
# Genera una base SINTÉTICA con la misma estructura de variables que usa el análisis
# (GEIH 2025-IV, Cauca), para probar el código sin descargar los microdatos del DANE.
#
# Los valores son simulados: NO reproducen los resultados del informe y no deben
# usarse para sacar conclusiones sobre el Cauca.
#
# Uso (desde la raíz del proyecto):  Rscript scripts/generar_datos_sinteticos.R
# ==============================================================================

library(haven)
library(here)

set.seed(2025)
n <- 3500

bsex   <- rbinom(n, 1, 0.55)                     # 1 = hombre, 0 = mujer
area   <- rbinom(n, 1, 0.55)                     # 1 = urbano, 0 = rural
edad   <- sample(15:70, n, replace = TRUE)
mujer  <- 1 - bsex

# Años de educación: más bajos en la zona rural, algo más altos para las mujeres
educ_lat <- 7 + 3 * area + 1 * mujer + rnorm(n, 0, 3.5)
anoeduca <- pmin(pmax(round(educ_lat), 0), 21)
anoeduca <- pmin(anoeduca, pmax(edad - 6, 0))

NivEduc <- cut(anoeduca, c(-Inf, 5, 9, 11, 14, 16, Inf), labels = FALSE) + 1   # 2 a 7
NivEduc[anoeduca == 0] <- 1
exper <- edad - anoeduca - 6

# Estrato: solo para urbanos (en la zona rural casi todos son estrato 1 o no tienen dato)
estrato <- ifelse(area == 1,
                  sample(1:6, n, replace = TRUE, prob = c(.35, .30, .20, .09, .04, .02)),
                  ifelse(runif(n) < .7, 1, NA))
estrato[area == 1 & runif(n) < 0.005] <- NA      # algunos urbanos sin estrato

# Horas semanales
Horatsem <- round(pmin(pmax(rnorm(n, 44 - 6 * mujer, 12), 2), 90))

# Ecuación de ingresos simulada (parámetros ilustrativos)
universitaria <- as.integer(NivEduc >= 6)
lingreso <- 11.9 + 0.07 * anoeduca + 0.03 * mujer * anoeduca + 0.35 * universitaria +
  0.035 * exper - 0.0006 * exper^2 - 0.30 * mujer - 0.25 * (1 - area) +
  0.08 * pmax(ifelse(is.na(estrato), 1, estrato) - 1, 0) +
  0.6 * log(Horatsem / 44) + rnorm(n, 0, 0.6)
Inglab <- round(exp(lingreso), -3)
Inglab[runif(n) < 0.05] <- 0                      # ocupados sin ingreso reportado

geih_sintetica <- data.frame(
  DIRECTORIO = sample(1:1800, n, replace = TRUE),
  MES        = sample(10:12, n, replace = TRUE),
  bsex, area,
  P6040      = edad,
  anoeduca, exper, NivEduc, estrato, Horatsem, Inglab,
  P6920      = sample(1:3, n, replace = TRUE, prob = c(.2, .78, .02)),   # 1 cotiza, 2 no, 3 pensionado
  P6430      = sample(c(1, 2, 3, 4, 5, 8), n, replace = TRUE, prob = c(.25, .04, .03, .6, .04, .04)),
  P7090      = sample(1:2, n, replace = TRUE, prob = c(.3, .7)),
  etnia      = rbinom(n, 1, 0.47),
  FEX_C18    = round(runif(n, 50, 400) * ifelse(area == 0, 3, 1), 4)  # los rurales pesan más
)

dir.create(here("data", "ejemplo"), showWarnings = FALSE, recursive = TRUE)
write_dta(geih_sintetica, here("data", "ejemplo", "geih_sintetica.dta"))
cat("Base sintética guardada en data/ejemplo/geih_sintetica.dta (", n, "registros )\n")
