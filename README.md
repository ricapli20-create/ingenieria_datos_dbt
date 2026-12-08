# Proyecto dbt: integración de datos con Airbyte, MotherDuck y dbt

Trabajo práctico de la asignatura **Introducción a la Integración de Datos** (Maestría en Análisis de Datos e Inteligencia Artificial).
Profesor: Rodrigo Manuel Parra Zacarías. Estudiante: Richard Capli.

## Objetivo

Transformar con dbt los datos que Airbyte cargó en MotherDuck desde dos fuentes, organizados en tres capas (staging, intermediate y marts), hasta obtener tablas OBT listas para el análisis.

## Arquitectura

```text
GitHub API (octocat/Hello-World) --+
                                   +--> Airbyte --> MotherDuck (airbyte_curso.main) --> dbt
PokeAPI (Pokemon Ditto) -----------+

dbt: main_staging (views) --> main_intermediate (views) --> main_marts (tables)
```

| Capa | Esquema en MotherDuck | Materialización | Función |
|---|---|---|---|
| Fuentes (raw) | `main` | Tablas de Airbyte | Datos originales; dbt solo los lee con `source()` |
| Staging | `main_staging` | view | Uno a uno con cada tabla: renombrar, tipar y limpiar |
| Intermediate | `main_intermediate` | view | Lectura de JSON, UNNEST y joins |
| Marts | `main_marts` | table | OBT con columnas de negocio para el consumo |

## Modelos

| Modelo | Capa | Descripción |
|---|---|---|
| `stg_github__commits` | staging | Commits del repositorio, con nombres en snake_case y `loaded_at` |
| `stg_github__branches` | staging | Ramas del repositorio e indicador `is_protected` |
| `stg_pokeapi__pokemon` | staging | Pokémon con altura en metros y peso en kilogramos |
| `int_commits_enriched` | intermediate | Datos del commit extraídos del JSON (mensaje, autor, fechas UTC), número de padres y join con las ramas (`is_branch_head`) |
| `int_pokemon_enriched` | intermediate | Tipos principal y secundario, cantidad de habilidades y estadísticas base mediante UNNEST |
| `obt_commits` | marts | OBT de commits con atributos de calendario y `commit_type` (initial, regular, merge) |
| `obt_pokemon` | marts | OBT de Pokémon con `power_tier` (Legendary, Strong, Normal) e `is_dual_type` |

Las fuentes se declaran en `models/staging/_sources.yml` (fuentes `github` y `pokeapi`). Las dependencias entre modelos usan `ref()`, por lo que dbt construye el DAG automáticamente.

## Linaje (DAG)

![DAG del proyecto](evidencias/paso11_dag.png)

## Hallazgo de calidad de datos

Los tres commits cargados pertenecen a la rama `master`. El último commit de `master` (7fd1a60) está cargado, pero los últimos commits de las ramas `test` (b3cbd5b) y `octocat-patch-1` (b1b3f97) no lo están, porque la sincronización de Airbyte solo leyó la rama principal. Por eso los commits solo pueden atribuirse a `master`. El modelo `int_commits_enriched` lo deja explícito con `is_branch_head`.

## Cómo ejecutar

Requisitos: Python 3.12 y una cuenta de MotherDuck con la base `airbyte_curso` cargada por Airbyte.

```bash
python -m venv ~/dbt_env
source ~/dbt_env/bin/activate
pip install -r requirements.txt
```

Perfil de conexión en `~/.dbt/profiles.yml`, fuera del repositorio y sin el token:

```yaml
ingenieria_datos_dbt:
  target: dev
  outputs:
    dev:
      type: duckdb
      path: "md:airbyte_curso"
      schema: main
      threads: 1
```

El token de MotherDuck se lee de la variable de entorno `motherduck_token`:

```bash
export motherduck_token="<tu_token>"
```

Comandos principales:

```bash
dbt debug                    # verifica la conexión
dbt run                      # construye los 7 modelos
dbt docs generate            # genera la documentación
dbt docs serve --port 8001   # sirve la documentación y el DAG
```

## Evidencias

- `evidencias/paso10_dbt_run.txt`: salida de `dbt run` (PASS=7).
- `evidencias/paso11_dbt_docs_generate.txt`: salida de `dbt docs generate`.
- `evidencias/paso11_dag.png`: captura del DAG.

## Versiones

dbt-core 1.12.8, dbt-duckdb 1.11.1 y DuckDB 2.0.1 (ver `requirements.txt`).

## Tarea 6 - Calidad y testing de datos

Fecha: 08/12/2026

### Resultados

- 7 modelos dbt documentados.
- 100 de 100 columnas documentadas.
- 8 tests genericos.
- 5 tests de dbt-expectations.
- 2 tests singulares personalizados.
- 15 pruebas de calidad aprobadas.
- dbt build: PASS=22, WARN=0, ERROR=0, SKIP=0.
- Tiempo de ejecucion de dbt build: 23.71 segundos.

### Dependencias

- dbt-expectations 0.10.10
- dbt-date 0.21.0

### Ejecucion

    dbt deps
    dbt build
    dbt docs generate
    dbt docs serve --port 8001

### Evidencias

- [Ejecucion completa](evidencias/t6_paso08_dbt_build.png)
- [DAG actualizado](evidencias/t6_paso09_dag.png)
- [Documentacion](evidencias/t6_paso09_documentacion.png)
- [Tests genericos](evidencias/t6_paso05_tests_genericos.png)
- [Tests dbt-expectations](evidencias/t6_paso06_expectations.png)
- [Tests singulares](evidencias/t6_paso07_tests_singulares.png)

### Limitaciones

La extraccion de commits disponible corresponde a la rama
master. Las pruebas aprobadas no garantizan la cobertura
completa de todas las ramas del repositorio.

