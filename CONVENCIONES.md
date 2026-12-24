---
title: "Convenciones de proyectos del LABBIC"
subtitle: "Laboratorio de Biología Computacional, INER"
author: "Dra. Yalbi Itzel Balderas-Martínez"
date: "23 de diciembre de 2026"
lang: es-MX
---

Este documento reúne las reglas con que se organiza, versiona y publica un proyecto
del laboratorio. El skill `proyecto-labbic` crea proyectos nuevos con estas reglas;
aquí se describen para entenderlas y aplicarlas a mano.

# 1. Modelo de dos capas

Todo proyecto tiene dos capas complementarias:

| Capa | Contenido | Ubicación | Pregunta que responde |
|:-----------|:-----------------------|:-----------|:-----------------|
| Esqueleto reproducible | Estructura, código, entorno, orquestación, licencias y citación | raíz del repositorio | ¿Cómo se ejecuta y se reproduce? |
| Conocimiento (OKF) | Notas en markdown con metadatos, enlazadas entre sí | `okf/` | ¿Qué significa? |

El esqueleto se alinea a Noble (2009), al Research Compendium (Marwick y
colaboradores) y a los principios FAIR. OKF (Open Knowledge Format) es el formato
propio del laboratorio; usa Dublin Core, schema.org, Bioschemas y ontologías. La
carpeta `okf/` es obligatoria en todo proyecto.

# 2. Estructura de carpetas

```
<proyecto>/
├── README.md            # bilingüe, español e inglés
├── LICENSE              # MIT: código
├── LICENSE-data         # CC0-1.0: datos y metadatos
├── LICENSE-docs         # CC-BY-4.0: texto, figuras y conocimiento
├── CITATION.cff         # cómo citar el proyecto
├── .gitignore
├── data/{raw,processed} # no se versiona (NAS y servidor)
├── metadata/            # sample_sheet.tsv; sí se versiona
├── scripts/{bash,python,R}
├── workflow/            # Snakefile
├── containers/          # Apptainer.def (los .sif no se versionan)
├── envs/                # entornos conda .yml
├── results/{qc,tables,figures}   # solo archivos pequeños
├── docs/                # anteproyecto, notas, bitácoras
├── reference/           # genomas y bases pesadas; no se versiona
└── okf/                 # capa de conocimiento, obligatoria
    ├── index.md, log.md # nombres reservados
    ├── datasets/        # nodos Dataset (CC0-1.0)
    ├── pipelines/       # nodos Pipeline (reglas del Snakefile)
    ├── analyses/        # nodos Analysis (CC-BY-4.0)
    ├── concepts/        # nodos CellIdentity y OpenQuestion
    ├── metrics/         # nodos Metric
    └── tools/           # okf_lint.py y generate_viewer.py
```

# 3. Nombres

No se usa camelCase, ni espacios ni acentos en nombres de archivo.

| Elemento | Convención | Ejemplo |
|:-------------------|:-----------------------|:-----------------------------|
| Repositorio | kebab-case | `proyecto-resistencia-bacteriana-ecruz` |
| Entorno conda | kebab-case | `qc-nanopore.yml` |
| Guiones del pipeline | número y kebab-case | `20-qc-nanoplot.sh` |
| Módulos de Python que se importan | snake_case | `okf_lint.py` |
| Figuras, tablas y documentos | kebab-case | `fig1-expresion-global.png` |
| Bitácoras | fecha y tema | `bitacora-2026-12-23-estandar.md` |
| Archivos de la raíz | mayúsculas | `README.md`, `LICENSE` |
| Variables de configuración en bash | UPPER_SNAKE_CASE | `SAMPLE_SHEET` |
| Columnas de tablas | snake_case | `sample_id`, `run_date` |

El número de un guion indica su orden en el pipeline (`00`, `10`, `20`); los números
intermedios quedan libres para agregar pasos. Un módulo de Python que se importa
usa guion bajo porque Python no admite guion medio en `import`.

Nombre del repositorio según el tipo de proyecto:

| Tipo | Patrón |
|:------------------------------------------|:-------------------------------------|
| Proyecto de investigación nuevo | `proyecto-<tema>-<responsable>` |
| Análisis ligado a un artículo | `<autor>-<tema>-<enfermedad>` |
| Curso o evento | `<curso>-<año>` |

El repositorio público que acompaña a un artículo lleva todos sus nombres en inglés
(archivos, carpetas, columnas y variables).

# 4. Datos

- Los datos crudos y pesados (`fastq`, `fast5`, `pod5`, `bam`, `fasta` y similares)
  no se suben a git.
- La copia maestra está en el NAS del laboratorio y la copia de trabajo, en el
  servidor de cómputo. Los respaldos se guardan en el NAS.
- Cada conjunto de datos se describe en un nodo de `okf/datasets/` con su ubicación,
  su suma de verificación md5 y, si ya es público, su accession (GEO, SRA, ENA,
  ArrayExpress, Zenodo o FigShare).
- Los archivos de más de 2 MB no se versionan. Una excepción se declara en el
  `.gitignore` con su motivo.
- Todo archivo versionado en `results/` debe tener un guion que lo produzca.

# 5. Licencias

| Material | Licencia | Archivo |
|:------------------------------|:-----------|:---------------|
| Código | MIT | `LICENSE` |
| Datos y metadatos | CC0-1.0 | `LICENSE-data` |
| Texto, figuras y conocimiento | CC-BY-4.0 | `LICENSE-docs` |

En OKF la licencia se declara en cada nodo con `dc:license`: CC0-1.0 en los nodos
`Dataset` y CC-BY-4.0 en los demás. Una copia derivada (*fork*) conserva la licencia
del proyecto original.

# 6. Capa de conocimiento OKF

La versión vigente es la v0.1.

- Cada nodo es un archivo markdown con un bloque YAML al inicio. El único campo
  obligatorio es `type`: `Dataset`, `Pipeline`, `Analysis`, `CellIdentity`,
  `OpenQuestion` o `Metric`.
- Los enlaces entre archivos forman el grafo de conocimiento.
- Los metadatos llevan prefijo: `dc:`, `schema:`, `bioschemas:` y `ontology:`. Los
  identificadores se escriben como `PREFIJO:ID` y se resuelven en
  `https://bioregistry.io/PREFIJO:ID`.
- Las herramientas se incluyen en `okf/tools/` de cada proyecto y solo necesitan
  Python. No se editan ahí: se actualizan desde el repositorio
  `open-knowledge-format`.

```bash
python3 okf/tools/okf_lint.py okf
python3 okf/tools/generate_viewer.py okf okf-visor.html
```

El primer comando debe responder `CONFORME`. El segundo genera un visor que se abre
en el navegador.

La v0.2 está en revisión. Agrega reglas para convertir un `okf/` a RDF y consultarlo
con SPARQL, y no cambia los proyectos que cumplen la v0.1.

# 7. Reproducibilidad y citación

- **Orquestación:** `workflow/Snakefile`, con `snakemake --use-conda --cores 8`.
- **Entorno:** `envs/*.yml` con versiones fijas y contenedor Apptainer.
- **Citación:** `CITATION.cff`, con los mismos datos que `okf/index.md`. El DOI se
  obtiene al conectar GitHub con Zenodo.
- **Pruebas automatizadas:** opcionales por el momento.

# 8. Repositorios y remotos

- Cada repositorio tiene dos remotos: `origin` es GitHub y `gitlab` es el GitLab del
  laboratorio. Los cambios se suben a los dos.
- La rama principal se llama `main`.
- Los remotos usan HTTPS. El GitLab del laboratorio no acepta SSH; se entra con el
  usuario y un Personal Access Token con permiso `write_repository`.
- Todo repositorio nuevo es privado. Se hace público solo después de una auditoría y
  con la aprobación de la Dra. Balderas.

# 9. Trabajo diario

1. Traer los cambios: `git pull`.
2. Editar dentro del repositorio clonado.
3. Validar la capa de conocimiento: `python3 okf/tools/okf_lint.py okf`.
4. Revisar con `git status` y `git diff`, y hacer commit solo de los archivos propios.
5. Subir a los dos remotos: `git push origin main` y `git push gitlab main`.

Algunos proyectos usan una copia de trabajo separada del repositorio. En ese caso
incluyen `sync-to-primary.sh`, que copia los cambios al repositorio y hace commit sin
subirlo.

# 10. Correspondencia entre las dos capas

Al cambiar un elemento se revisa el otro:

| En `okf/` | En el esqueleto |
|:------------------|:-----------------------------------------------------|
| `datasets/` | `data/`, md5 y accession |
| `pipelines/` | reglas del `workflow/Snakefile` y guiones de `scripts/` |
| `index.md` | `CITATION.cff` |

Los proyectos anteriores a este estándar se migran uno por uno, cuando la
Dra. Balderas lo indica.
