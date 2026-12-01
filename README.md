# Brecha salarial y retorno a la educación en el Cauca

**Ecuación de Mincer con microdatos de la GEIH 2025-IV (DANE)**

![R](https://img.shields.io/badge/R-4.x-276DC3?logo=r&logoColor=white)
![Datos](https://img.shields.io/badge/datos-GEIH%202025--IV-0b5394)
![Licencia](https://img.shields.io/badge/licencia-MIT-green)

> **English summary.** Mincer earnings equation for workers in Cauca, Colombia, using the
> DANE household survey (GEIH, Q4-2025). The analysis estimates the gender pay gap, the
> return to schooling by sex and education level, and income gaps across socioeconomic
> strata and rural/urban areas. Weighted OLS with robust standard errors, FGLS correction for
> heteroskedasticity, full residual diagnostics and seven robustness checks. Fully
> reproducible in R; a synthetic dataset is included to run the pipeline without downloading
> the survey.

---

## Pregunta

En el Cauca, 4 de cada 5 ocupados son informales y la mayoría gana menos de un salario
mínimo. En ese contexto:

1. ¿Cuánto menos ganan las mujeres que los hombres con igual educación y experiencia?
2. ¿La educación rinde igual para hombres y mujeres, y para cada nivel educativo?
3. ¿Persisten las diferencias de ingreso entre estratos y entre zona rural y urbana
   cuando se compara a personas con el mismo capital humano?

## Hallazgos principales

- **La brecha por sexo no se explica por educación:** las mujeres ocupadas tienen más años
  de estudio que los hombres y aun así ganan menos con igual capital humano.
- **El ingreso salta con el título universitario** (efecto diploma): es relativamente plano
  hasta el bachillerato.
- **La brecha se concentra en los niveles educativos básicos y medios** y desaparece en la
  educación superior.
- **Las diferencias por estrato y zona persisten a igual capital humano**, lo que apunta a
  brechas de oportunidad y no solo de productividad.

## Datos

- **Fuente:** Gran Encuesta Integrada de Hogares (GEIH), cuarto trimestre de 2025, DANE.
  Ocupados del departamento del Cauca.
- **Muestra:** ocupados de 15 a 65 años con ingreso laboral positivo y al menos 5 horas de
  trabajo semanal. El flujo completo de depuración se reporta en el análisis.
- Los microdatos no se incluyen en el repositorio. Ver [`data/README.md`](data/README.md)
  para descargarlos y para la lista de variables.

## Método

| Componente | Detalle |
|---|---|
| Modelo | $\ln y_i = \beta_0 + \beta_1 educ_i + \beta_2 exp_i + \beta_3 exp_i^2 + \gamma\, mujer_i + \theta\,(educ_i \times mujer_i) + z_i'\phi + u_i$ |
| Especificaciones | (1) años de educación, (2) años × sexo, (3) niveles educativos × sexo |
| Controles | Zona y estrato combinados: urbano estratos 1, 2, 3 y 4-6, y rural |
| Estimación | MCO ponderado con factor de expansión, errores robustos HC1 |
| Heterocedasticidad | Breusch-Pagan y White; corrección por MCGF |
| Validación | Jarque-Bera, RESET, distancia de Cook, GVIF, prueba de Chow |
| Robustez | Horas trabajadas, ingreso por hora, MCGF, sin ponderar, winsorizado, sin influyentes, errores agrupados por vivienda |

Las decisiones metodológicas (y por qué la informalidad no entra al modelo) están documentadas
al inicio de [`analysis/mincer_cauca.Rmd`](analysis/mincer_cauca.Rmd).

## Estructura

```
brecha-salarial-cauca/
├── analysis/
│   └── mincer_cauca.Rmd           # análisis completo: depuración, descriptivos, modelos, diagnóstico
├── R/
│   └── funciones.R                # funciones auxiliares (cuantiles ponderados, combinaciones lineales, gráficos)
├── scripts/
│   ├── instalar_paquetes.R        # instala las dependencias
│   └── generar_datos_sinteticos.R # crea una base de prueba con la misma estructura de la GEIH
├── data/
│   └── README.md                  # cómo obtener los microdatos
├── docs/                          # informe final y figuras del README
└── output/                        # se genera al correr el análisis (figuras, tablas LaTeX, resumen)
```

## Cómo replicarlo

```r
# 1. Instalar dependencias
source("scripts/instalar_paquetes.R")

# 2a. Con la base real (ver data/README.md)
rmarkdown::render("analysis/mincer_cauca.Rmd")

# 2b. Sin descargar la GEIH: base sintética de prueba
source("scripts/generar_datos_sinteticos.R")
rmarkdown::render("analysis/mincer_cauca.Rmd",
                  params = list(datos = "data/ejemplo/geih_sintetica.dta"))
```

Abre el proyecto con `brecha-salarial-cauca.Rproj` para que las rutas funcionen. El análisis
genera en `output/` las figuras, ocho tablas en LaTeX y `resumen_resultados.csv`.

> La base sintética solo sirve para comprobar que el código corre: sus resultados **no**
> describen al Cauca.

## Limitaciones

Las estimaciones son asociaciones condicionales, no efectos causales: la GEIH no ofrece un
instrumento para la educación. Tampoco se corrige la selección en la participación laboral
femenina.

## Autor

**José Luis Camacho Mazabuel**. Economista, Maestría en Economía Aplicada (Universidad del Valle).
[LinkedIn](https://linkedin.com/in/jose-camacho-933141272) · [GitHub](https://github.com/JoseLCamacho)
