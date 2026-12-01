# Datos

Los microdatos de la GEIH no se incluyen en el repositorio por su tamaño y porque se
distribuyen desde el portal del DANE.

## Cómo obtenerlos

1. Entrar al catálogo de microdatos del DANE: <https://microdatos.dane.gov.co/>
2. Buscar **Gran Encuesta Integrada de Hogares (GEIH) 2025** y descargar los meses de
   octubre, noviembre y diciembre.
3. Unir los módulos de cada mes por las llaves del hogar y la persona, apilar los tres
   meses y filtrar el departamento del Cauca (código 19).
4. Guardar el resultado como `data/GEIH_2025_T4_Cauca.dta`.

## Variables que usa el análisis

| Variable | Descripción |
|---|---|
| `DIRECTORIO` | Identificador de la vivienda |
| `MES` | Mes de la encuesta |
| `FEX_C18` | Factor de expansión mensual (se divide entre 3 para el trimestre) |
| `bsex` | Sexo (1 = hombre, 0 = mujer) |
| `area` | Zona (1 = urbano, 0 = rural) |
| `P6040` | Edad |
| `anoeduca` | Años de educación aprobados |
| `NivEduc` | Nivel educativo alcanzado |
| `exper` | Experiencia potencial (edad − educación − 6) |
| `estrato` | Estrato socioeconómico de la vivienda |
| `Inglab` | Ingreso laboral mensual |
| `Horatsem` | Horas trabajadas a la semana |
| `P6920` | Cotiza a pensión (1 sí, 2 no, 3 pensionado) |
| `P6430` | Posición ocupacional |
| `P7090` | Quiere trabajar más horas |
| `etnia` | Pertenencia étnica |

`anoeduca`, `NivEduc`, `exper`, `Inglab`, `Horatsem`, `bsex`, `area` y `etnia` son variables
construidas a partir de los módulos originales de la GEIH.

## Base de prueba

`scripts/generar_datos_sinteticos.R` crea `data/ejemplo/geih_sintetica.dta` con las mismas
variables y valores simulados, para correr el análisis sin descargar la encuesta.
