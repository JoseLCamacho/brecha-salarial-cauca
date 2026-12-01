# ==============================================================================
# Funciones auxiliares del análisis de la ecuación de Mincer (GEIH 2025-IV, Cauca)
# Se cargan desde analysis/mincer_cauca.Rmd con source().
# ==============================================================================

# ---- Formato para texto y gráficos ----
num   <- function(x, d = 1) format(round(x, d), big.mark = ".", decimal.mark = ",",
                                   nsmall = d, trim = TRUE)
pesos <- scales::label_number(prefix = "$", big.mark = ".", decimal.mark = ",")

# ---- Formato para tablas de LaTeX: coma decimal {,} y signo menos ----
fx <- function(x, d = 3) {
  s <- formatC(x, format = "f", digits = d, big.mark = ".", decimal.mark = ",")
  s <- gsub(",", "{,}", s, fixed = TRUE)
  sub("^-", "$-$", s)
}
fp <- function(p) ifelse(p < 0.001, "$<${}0{,}001", fx(p, 3))
fi <- function(n) format(n, big.mark = ".", trim = TRUE)
estrellas <- function(p) ifelse(p < 0.01, "***", ifelse(p < 0.05, "**", ifelse(p < 0.1, "*", "")))
fila  <- function(etq, val) paste0(etq, " & ", paste(val, collapse = " & "), " \\\\")
grupo <- function(titulo, ncol) paste0("\\multicolumn{", ncol, "}{l}{\\textit{", titulo, "}} \\\\")

# ---- De log-puntos a porcentaje exacto ----
pct <- function(b) 100 * (exp(b) - 1)

# ---- Cuantil ponderado ----
wq <- function(x, w, p) {
  ok <- is.finite(x) & is.finite(w); x <- x[ok]; w <- w[ok]
  if (length(x) == 0) return(NA_real_)
  o <- order(x); x <- x[o]; w <- w[o]
  x[which(cumsum(w) / sum(w) >= p)[1]]
}

# ---- Combinación lineal de coeficientes con su error (estimación, error, p-valor) ----
comb <- function(m, V, pesos_c) {
  g <- setNames(rep(0, length(coef(m))), names(coef(m)))
  g[names(pesos_c)] <- pesos_c
  est <- sum(g * coef(m))
  se  <- sqrt(as.numeric(t(g) %*% V %*% g))
  c(estimacion = est, error = se, p_valor = 2 * pt(-abs(est / se), df.residual(m)))
}

# ---- Cajas ponderadas para violín + caja (bigotes 1,5 RIC acotados a p1-p99) ----
cajas_pond <- function(d, var, ..., log = FALSE) {
  d %>%
    group_by(...) %>%
    summarise(n       = n(),
              q1      = wq({{ var }}, w, 0.25),
              mediana = wq({{ var }}, w, 0.50),
              q3      = wq({{ var }}, w, 0.75),
              min_d   = wq({{ var }}, w, 0.01),
              max_d   = wq({{ var }}, w, 0.99),
              media   = if (log) exp(weighted.mean(log({{ var }}), w)) else weighted.mean({{ var }}, w),
              .groups = "drop") %>%
    mutate(ric  = if (log) log(q3) - log(q1) else q3 - q1,
           ymin = if (log) pmax(min_d, exp(log(q1) - 1.5 * ric)) else pmax(min_d, q1 - 1.5 * ric),
           ymax = if (log) pmin(max_d, exp(log(q3) + 1.5 * ric)) else pmin(max_d, q3 + 1.5 * ric))
}

violin_caja <- function(d, cajas, x, y, colores) {
  list(
    geom_violin(data = d, aes(x = {{ x }}, y = {{ y }}, fill = {{ x }}, weight = w),
                color = NA, alpha = 0.45, scale = "width", width = 0.8, adjust = 1.2),
    geom_errorbar(data = cajas, inherit.aes = FALSE,
                  aes(x = {{ x }}, ymin = ymin, ymax = ymax), width = 0.08, linewidth = 0.6),
    geom_boxplot(data = cajas, inherit.aes = FALSE, stat = "identity",
                 aes(x = {{ x }}, ymin = ymin, lower = q1, middle = mediana, upper = q3, ymax = ymax),
                 width = 0.16, fill = "white", color = "black", linewidth = 0.6),
    geom_point(data = cajas, inherit.aes = FALSE, aes(x = {{ x }}, y = media),
               shape = 23, size = 4.5, fill = "gold", color = "black"),
    geom_text(data = cajas, inherit.aes = FALSE, aes(x = {{ x }}, y = media, label = etq_media),
              nudge_x = 0.2, hjust = 0, size = 3.4, fontface = "bold"),
    scale_fill_manual(values = colores)
  )
}
