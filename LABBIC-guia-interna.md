---
title: "Estándar de proyectos LABBIC — Guía interna"
subtitle: "Laboratorio de Biología Computacional, INER — Dra. Yalbi I. Balderas-Martínez"
author: "Uso interno del laboratorio"
date: "10 de agosto de 2026"
lang: es-MX
---

# 1. Propósito y alcance

Este documento describe, para uso interno, el estándar con el que el LABBIC arma,
versiona, reproduce y publica sus proyectos de bioinformática y genómica. El
estándar está automatizado en el skill `proyecto-labbic` (`scaffold_project(...)`).
Aquí se documentan las reglas, las decisiones de adopción, el funcionamiento del
skill y los pendientes.

# 2. Modelo de dos capas

Todo proyecto tiene dos capas complementarias:

| Capa | Qué es | Dónde | Responde |
|------|--------|-------|----------|
| Esqueleto reproducible | Estructura + código + entorno + orquestación + licencias + citación | raíz del repo | ¿cómo se ejecuta y reproduce? |
| Capa de conocimiento (OKF) | Open Knowledge Format v0.1: grafo de markdown con metadatos | `okf/` | ¿qué significa? |

El esqueleto se alinea a estándares reconocidos de research; la capa de conocimiento
es un estándar propio del lab (OKF). Son capas complementarias, no competidoras.

# 3. Procedencia y alineación con estándares

La estructura se inspira en **Noble (2009)** *"A Quick Guide to Organizing
Computational Biology Projects"*, en el **Research Compendium** (Marwick et al.) y en
los principios **FAIR**, adaptados con la política propia de datos NAS/servidor.

Cobertura tras adoptar el plan (resumen):

| Criterio | Antes | Ahora | Capa que lo entrega |
|----------|-------|-------|---------------------|
| Separación data/scripts/results/docs | Sí | Sí | proyecto-labbic |
| Datos crudos fuera de git | Sí | Sí | proyecto-labbic |
| Entorno + lock | Sí | Sí | proyecto-labbic |
| Orquestador declarativo | Parcial | Sí | Snakefile (<-> OKF) |
| Entorno fuerte (contenedor) | Parcial | Sí | Apptainer (<-> OKF) |
| Proyecto citable (CITATION.cff/DOI) | No | Sí | OKF -> CITATION.cff |
| Licencia estratificada | No | Sí | OKF (dc:license) + repo |
| Política de datos FAIR | Parcial | Sí | OKF (okf/datasets/) |
| Metadatos machine-readable | No | Sí | OKF (frontmatter) |
| Grafo de conocimiento navegable | No | Sí | OKF (visor) |

La política de datos NAS/servidor va más allá de los tres estándares: ninguno
resuelve el almacenamiento de datos pesados fuera del repositorio.

# 4. Decisiones de adopción

1. `okf/` es **obligatorio** en todo proyecto (no solo los que van a publicación).
2. **Licenciamiento estratificado:** código MIT; datos/metadatos CC0-1.0;
   texto/figuras/conocimiento CC-BY-4.0.
3. **DOI** vía **GitHub <-> Zenodo** (los repos son dual remote GitLab + GitHub).
4. **Tests automatizados:** opcionales por el momento.
5. **Proyectos viejos:** se migran al estándar solo cuando se indique
   explícitamente, proyecto por proyecto — nunca de forma automática.

# 5. El skill proyecto-labbic

Se usa llamando al helper cargado en el kernel de Python al abrir el skill:

```python
res = scaffold_project(
    slug="proyecto-<tema>-<slug>",
    lead_name="Nombre Apellido Apellido",
    lead_slug="iniciales",
    role="estudiantes",          # o "yalbi"
    title_es="Título en español",
    title_en="Title in English",
)
print(res["created_path"])
print(res["terminal_commands"])   # bloque para pegar en la Terminal
```

El helper crea las dos capas en `~/Desktop/<slug>`:

- **Esqueleto:** `.gitignore`, `LICENSE`, `LICENSE-data`, `LICENSE-docs`,
  `CITATION.cff`, `README.md` (bilingüe), `workflow/Snakefile`,
  `containers/Apptainer.def`, `envs/environment.yml`, `metadata/sample_sheet.tsv`.
- **Conocimiento:** `okf/index.md`, `okf/log.md`, subcarpetas de nodos y
  `okf/_PLANTILLA-nodo.md.txt` como plantilla.

## Limitaciones del sandbox

El entorno no puede: (1) crear directorios `.git`; (2) escribir el nombre literal
`sync-to-primary.sh` (queda como `_sync-to-primary.sh.txt`); (3) acceder a
`~/Documents/GitHub/`. Esos pasos van en `terminal_commands` e incluyen la
validación `okf/tools/okf_lint.py okf` y el alta del doble remoto (GitLab + GitHub).

# 6. Licenciamiento estratificado

| Material | Licencia | Archivo |
|----------|----------|---------|
| Código | MIT | `LICENSE` |
| Datos / metadatos | CC0-1.0 | `LICENSE-data` |
| Texto / figuras / conocimiento | CC-BY-4.0 | `LICENSE-docs` |

En OKF se aplica por nodo con `dc:license`: nodos `Dataset` -> CC0-1.0; el resto de
nodos -> CC-BY-4.0.

# 7. Política de datos (FAIR + NAS/servidor)

Los datos crudos y pesados nunca van en git. Viven en el NAS NASLABBIC (copia
maestra, read-only) y en el servidor de cómputo (copia de trabajo). Cada dataset se
documenta como nodo `okf/datasets/` con ruta, checksum md5 y accession público
(SRA/ENA, GEO/ArrayExpress, Zenodo/FigShare). Esto satisface FAIR: Findable
(CURIEs + accession), Accessible (repositorio público), Interoperable (Dublin
Core/schema.org/ontologías), Reusable (licencia CC0).

# 8. Capa de conocimiento OKF (v0.1)

- Directorio `okf/` de markdown con YAML frontmatter. Único campo obligatorio:
  `type`. `index.md` y `log.md` son nombres reservados. Los enlaces markdown entre
  archivos forman el grafo.
- Vocabulario `type`: `Dataset`, `Pipeline`, `Analysis`, `CellIdentity`,
  `OpenQuestion`, `Metric`.
- Metadatos prefijados: `dc:` (Dublin Core) + `schema:`/`bioschemas:` +
  `ontology:` (CURIEs resolvibles vía `https://bioregistry.io/PREFIJO:ID`).
- Herramientas: `okf_lint.py okf` (valida conformidad; debe salir CONFORME) y
  `generate_viewer.py okf okf-visor.html` (visor interactivo offline).

## 8.1 Distribución de herramientas (gobernanza)

Modelo **vendorizado**: cada proyecto incluye las herramientas OKF en `okf/tools/`,
de modo que cualquier colaborador que clone el repo puede validar/visualizar sin
instalar nada (`python3 okf/tools/okf_lint.py okf`). El scaffold las copia desde la
**fuente única de verdad**, el repo `software/open-knowledge-format/`, que debe
mantenerse versionado. En cambio, **el skill `proyecto-labbic` (scaffolder) es
admin-only**: solo Yalbi lo corre para armar proyectos; los colaboradores no lo
necesitan. Nota de implementación: el readme de `okf/tools/` se escribe como `.txt`
porque `okf_lint.py` valida todo `*.md` bajo `okf/` como nodo.

# 9. Reglas de cross-link entre capas

- `okf/datasets/` <-> `data/` + accession público + checksum md5.
- `okf/pipelines/` <-> reglas del `workflow/Snakefile` + `scripts/`
  (`schema:input/output` del nodo espeja el input/output de la regla).
- `okf/index.md` <-> `CITATION.cff` (mismos campos `dc:`).

# 10. Convenciones de nomenclatura

No se usa camelCase. Reglas por nivel:

| Nivel | Convención | Ejemplo |
|-------|-----------|---------|
| Repositorio / proyecto | kebab-case | `proyecto-resistencia-bacteriana-ecruz` |
| Entorno conda | kebab-case | `qc-nanopore.yml` |
| Carpetas | lowercase / snake_case | `results/`, `run_ce9537de/` |
| Scripts bash | prefijo `NN_` + snake_case | `20_qc_nanoplot.sh` |
| Scripts python/R | snake_case, verbo primero | `collect_qc_summary.py` |
| Documentos | snake_case (MAYÚS = hallazgos) | `HALLAZGO_run_ce9537de.md` |
| Metafiles | UPPERCASE | `README.md`, `LICENSE`, `CITATION.cff` |
| Variables bash (config) | UPPER_SNAKE_CASE | `PROJECT_ROOT` |
| Columnas TSV | snake_case | `sample_id`, `run_date` |

Nombre del repo: `proyecto-<tema>-<slug>`, con `<slug>` = iniciales del responsable
o `yalbi`. El prefijo `NN_` codifica el orden del pipeline (con huecos: 00, 10, 20).

Taxonomía de tipos de proyecto (patrón del nombre): `proyecto-<tema>-<slug>`
(investigación formal, estándar vigente); `<apellido>-<tema>` (análisis de paper);
`<método/dato>-<contexto>` (temático/metodológico); `<curso/evento>-<año>`
(docencia); `<grado>-<método>` (tesis); `<tema>-database` (base de datos).

# 11. Estado actual y pendientes

Cerrado y verificado: licenciamiento estratificado en el bundle OKF de
`alveolar-grn-mice-organoids` (relint CONFORMANT); skill actualizado a dos capas
(`SKILL.md` + `kernel.py`), scaffold probado (15 archivos, `CITATION.cff` YAML
válido, `okf/` conforme).

Pendientes:

1. Retrofit de proyectos viejos al estándar de dos capas (solo bajo indicación).
2. Checksums md5 en los nodos `Dataset`.
3. CI en GitLab: `okf_lint` + validación del `Snakefile` en cada push.
4. ORCID reales en `CITATION.cff` y verificación del split de apellidos.
5. Alta real GitHub <-> Zenodo para acuñar el primer DOI.

# 12. Referencias

- Noble WS (2009). A Quick Guide to Organizing Computational Biology Projects.
  PLoS Comput Biol.
- Marwick B, Boettiger C, Mullen L. Packaging Data Analytical Work Reproducibly
  (Research Compendium).
- Wilkinson MD et al. (2016). The FAIR Guiding Principles. Scientific Data.
- Open Knowledge Format (OKF) v0.1 — estándar interno del LABBIC.
