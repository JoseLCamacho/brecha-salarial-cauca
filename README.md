# Brecha salarial y retorno a la educación en el Cauca

**Ecuación de Mincer con microdatos de la GEIH 2025-IV (DANE)**

![R](https://img.shields.io/badge/R-4.x-276DC3?logo=r&logoColor=white)
![Datos](https://img.shields.io/badge/datos-GEIH%202025--IV-0b5394)
![Licencia](https://img.shields.io/badge/licencia-MIT-green)

### 📊 [Ver el informe completo con todas las gráficas y tablas](https://joselcamacho.github.io/brecha-salarial-cauca/)

> **English summary.** Mincer earnings equation for 2,654 workers in Cauca, Colombia (DANE
> household survey, Q4-2025). Women earn 31% less than men with the same schooling, experience
> and location, but the gap vanishes among university graduates. Schooling pays more for women
> (8.6% per year vs. 5.6%), and a university degree more than doubles earnings. Weighted OLS with
> robust errors, FGLS, full diagnostics and seven robustness checks; fully reproducible in R.

---

## El contexto

En el Cauca, **4 de cada 5 ocupados no cotizan a pensión** y **7 de cada 10 ganan menos de un
salario mínimo**. Casi 6 de cada 10 trabajan en la zona rural y el ingreso laboral mediano es de
**$850.000 al mes**. En ese mercado laboral, ¿cuánto rinde estudiar y cuánto pesa ser mujer?

## Cinco hallazgos

### 1. La brecha de género desaparece con el título universitario

Con igual experiencia, zona y estrato, las mujeres ganan entre **33 % y 46 % menos** que los
hombres en todos los niveles educativos, desde primaria hasta técnica. Entre universitarios y
posgraduados la diferencia cae a 3 % – 5 % y **deja de ser estadísticamente significativa**.

![Brecha por nivel educativo](docs/img/brecha_por_nivel.png)

### 2. Las mujeres estudian más, pero ganan menos

Las mujeres ocupadas tienen **1,7 años más de educación** que los hombres y aun así ganan 17 %
menos al mes. Al comparar personas con la misma educación, experiencia y ubicación, la brecha
sube a **31 %**.

### 3. Buena parte de la brecha está en las horas, sobre todo entre quienes no cotizan a pensión

Las mujeres trabajan 23 horas menos al mes y, por hora, ganan prácticamente lo mismo que los
hombres. La diferencia se concentra entre quienes no cotizan a pensión: una de cada cuatro
mujeres en esa situación trabaja menos de 86 horas al mes, y una de cada cinco quisiera trabajar
más. Entre las que sí cotizan, la jornada es casi igual a la de los hombres.

![Horas trabajadas según cotización a pensión y sexo](docs/img/horas_cotizacion.png)

### 4. La educación rinde más para ellas, y el diploma universitario pesa

Cada año adicional de educación aumenta el ingreso **8,6 % para las mujeres y 5,6 % para los
hombres** (diferencia significativa, p = 0,03). Pero el ingreso no crece de forma pareja: terminar
la media no paga más que la secundaria, mientras que el **título universitario duplica el ingreso**
(+113 % frente a primaria) y el posgrado lo multiplica casi por cuatro.

![Educación e ingreso por sexo](docs/img/educ_ingreso.png)

### 5. El estrato y la zona pesan tanto como la educación

Con el mismo capital humano, un trabajador de estratos 4 a 6 gana **147 % más** que uno de
estrato 1, y un trabajador rural gana **24 % menos**. Las mujeres rurales son las más
afectadas: su ingreso medio es de $490.000 y el 87 % gana menos del mínimo.

![Ingreso por zona y sexo](docs/img/ingreso_zona.png)

## Resultados principales

| Indicador | Resultado |
|---|---:|
| Ocupados en la muestra | 2.654 |
| Brecha bruta mujeres vs. hombres | −17,3 % |
| Brecha con igual educación, experiencia, zona y estrato | **−31,0 %** |
| Retorno a un año de educación (promedio) | 6,8 % |
| Retorno a la educación: hombres / mujeres | 5,6 % / **8,6 %** |
| Prima del título universitario vs. primaria o menos | **+113 %** |
| Zona rural vs. urbano estrato 1 | −23,7 % |
| Urbano estratos 4-6 vs. estrato 1 | +147,5 % |

Todas las cifras de la tabla son significativas al 1 %, con errores robustos. Los resultados
mantienen su signo y su significancia en siete especificaciones alternativas: controlando por
horas, con ingreso por hora, MCGF, sin ponderar, winsorizando, sin observaciones influyentes y con
errores agrupados por vivienda.

## Método

| Componente | Detalle |
|---|---|
| Datos | GEIH 2025-IV (DANE). Ocupados del Cauca de 15 a 65 años con ingreso laboral positivo |
| Modelo | $\ln y_i = \beta_0 + \beta_1 educ_i + \beta_2 exp_i + \beta_3 exp_i^2 + \gamma\, mujer_i + \theta\,(educ_i \times mujer_i) + z_i'\phi + u_i$ |
| Especificaciones | (1) años de educación, (2) años × sexo, (3) niveles educativos × sexo |
| Controles | Zona y estrato combinados: urbano estratos 1, 2, 3 y 4-6, y rural |
| Estimación | MCO ponderado con factor de expansión, errores robustos HC1 |
| Heterocedasticidad | Breusch-Pagan y White; corrección por MCGF |
| Validación | Jarque-Bera, RESET, distancia de Cook, GVIF, prueba de Chow |

Las decisiones metodológicas están documentadas al inicio de
[`analysis/mincer_cauca.Rmd`](analysis/mincer_cauca.Rmd). Por ejemplo, la cotización a pensión no
entra como control porque es un canal del efecto de la educación: estudiar más facilita conseguir
un empleo en el que se cotiza.

## Cómo replicarlo

```r
source("scripts/instalar_paquetes.R")
rmarkdown::render("analysis/mincer_cauca.Rmd")    # requiere data/GEIH_2025_T4_Cauca.dta
```

Los microdatos no se incluyen en el repositorio: [`data/README.md`](data/README.md) explica
cómo descargarlos del DANE. Para probar el código sin descargarlos hay una base sintética:

```r
source("scripts/generar_datos_sinteticos.R")
rmarkdown::render("analysis/mincer_cauca.Rmd", params = list(datos = "data/ejemplo/geih_sintetica.dta"))
```

## Estructura

```
├── analysis/mincer_cauca.Rmd       # análisis completo
├── R/funciones.R                   # funciones auxiliares
├── scripts/                        # instalación y base sintética de prueba
├── data/README.md                  # cómo obtener los microdatos
└── docs/                           # informe publicado (index.html) y figuras
```

## Limitaciones

Las estimaciones son asociaciones condicionales, no efectos causales: la GEIH no ofrece un
instrumento para la educación. Tampoco se corrige la selección en la participación laboral
femenina.

## Autor

**José Luis Camacho Mazabuel**. Economista, Maestría en Economía Aplicada (Universidad del Valle).
[LinkedIn](https://linkedin.com/in/jose-camacho-933141272) · [GitHub](https://github.com/JoseLCamacho)
