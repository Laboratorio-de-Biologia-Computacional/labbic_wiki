# Convenciones de proyectos — LABBIC (INER)

**Laboratorio de Biología Computacional, INER — Dra. Yalbi Itzel Balderas-Martínez**

Documento de contexto para colaboradores. Describe el estándar con el que se arma,
versiona y publica cualquier proyecto del lab. El estándar está automatizado en el
skill `proyecto-labbic` (`scaffold_project(...)`), pero aquí están las reglas para
entenderlas y aplicarlas a mano.

---

## 1. Modelo de dos capas

Todo proyecto tiene **dos capas complementarias**:

| Capa | Qué es | Dónde | Responde |
|------|--------|-------|----------|
| **Esqueleto reproducible** | Estructura + código + entorno + orquestación + licencias + citación. Alineado a **Noble (2009)**, **Research Compendium** (Marwick et al.) y **FAIR**. | raíz del repo | *¿cómo se ejecuta y reproduce?* |
| **Capa de conocimiento (OKF)** | **Open Knowledge Format v0.1**: grafo de markdown con metadatos (Dublin Core + schema.org/Bioschemas + ontologías). Estándar propio del lab. **Obligatorio.** | `okf/` | *¿qué significa?* |

---

## 2. Estructura de carpetas

```
<proyecto>/
├── README.md            # bilingüe ES/EN
├── LICENSE              # MIT — código
├── LICENSE-data         # CC0-1.0 — datos/metadatos
├── LICENSE-docs         # CC-BY-4.0 — texto/figuras/conocimiento
├── CITATION.cff         # citación (generada desde okf/index.md)
├── .gitignore
├── data/{raw,processed} # NO versionado (NAS + servidor)
├── metadata/            # sample_sheet.tsv — SÍ versionado
├── scripts/{bash,python,R}
├── workflow/            # Snakefile — orquestador
├── containers/          # Apptainer.def (imágenes .sif NO versionadas)
├── envs/                # entornos conda .yml (+ lock)
├── results/{qc,tables,figures}   # solo archivos pequeños
├── docs/                # anteproyecto, notas, planes
├── reference/           # genomas/BD pesadas, NO versionado
└── okf/                 # CAPA DE CONOCIMIENTO (obligatoria)
    ├── index.md · log.md          # nombres reservados
    ├── datasets/                  # nodos Dataset  (CC0-1.0)
    ├── pipelines/                 # nodos Pipeline (↔ reglas Snakefile)
    ├── analyses/                  # nodos Analysis (CC-BY-4.0)
    ├── concepts/                  # CellIdentity / OpenQuestion
    └── metrics/                   # nodos Metric
```

---

## 3. Nomenclatura y casing

**No se usa camelCase.** Reglas por nivel:

| Nivel | Convención | Ejemplo |
|-------|-----------|---------|
| Repositorio / proyecto | `kebab-case` | `proyecto-resistencia-bacteriana-ecruz` |
| Entorno conda | `kebab-case` | `qc-nanopore.yml` |
| Carpetas | `lowercase` / `snake_case` | `results/`, `run_ce9537de/` |
| Scripts bash | prefijo `NN_` + `snake_case` | `20_qc_nanoplot.sh` |
| Scripts python/R | `snake_case`, verbo primero | `collect_qc_summary.py` |
| Documentos | `snake_case` (MAYÚS = hallazgos) | `HALLAZGO_run_ce9537de.md` |
| Metafiles | `UPPERCASE` | `README.md`, `LICENSE`, `CITATION.cff` |
| Variables bash (config) | `UPPER_SNAKE_CASE` | `PROJECT_ROOT`, `SAMPLE_SHEET` |
| Columnas TSV / metadata | `snake_case` | `sample_id`, `run_date` |

**Nombre del repo:** `proyecto-<tema>-<slug>` donde `<slug>` = iniciales del
responsable (`ecruz`, `mmartinez`) o `yalbi`. El prefijo numérico `NN_` de los
scripts codifica el **orden del pipeline** (con huecos: 00, 10, 11, 20…).

**Rol / ubicación:** repo primario en `~/Documents/GitHub/labbic/<rol>/<proyecto>`,
con `<rol>` = `estudiantes` o `yalbi`.

---

## 4. Política de datos (FAIR + NAS/servidor)

- Los datos crudos y pesados (`fastq/fast5/pod5/bam/fasta/…`) **nunca** van en git.
- Viven en el **NAS NASLABBIC** (copia maestra, read-only) y en el **servidor de
  cómputo** (copia de trabajo).
- Cada dataset se documenta como nodo **`okf/datasets/`** con: ruta NAS, ruta
  servidor, **checksum md5** y **accession público** (SRA/ENA, GEO/ArrayExpress,
  Zenodo/FigShare) una vez publicado.
- Esto cumple **FAIR**: Findable (CURIEs + accession), Accessible (repositorio
  público), Interoperable (Dublin Core/schema.org/ontologías), Reusable (CC0).

---

## 5. Licenciamiento estratificado

| Material | Licencia | Archivo |
|----------|----------|---------|
| Código | **MIT** | `LICENSE` |
| Datos / metadatos | **CC0-1.0** | `LICENSE-data` |
| Texto / figuras / conocimiento | **CC-BY-4.0** | `LICENSE-docs` |

En OKF se aplica **por nodo** vía `dc:license`: nodos `Dataset` → CC0-1.0, resto de
nodos → CC-BY-4.0.

---

## 6. Capa de conocimiento OKF (v0.1)

- Directorio `okf/` de archivos markdown con **YAML frontmatter**.
- Único campo **obligatorio**: `type` (`Dataset`, `Pipeline`, `Analysis`,
  `CellIdentity`, `OpenQuestion`, `Metric`).
- `index.md` y `log.md` son **nombres reservados**. Los enlaces markdown entre
  archivos forman el **grafo de conocimiento**.
- Metadatos prefijados: `dc:` (Dublin Core) + `schema:`/`bioschemas:` +
  `ontology:` (CURIEs resolvibles vía `https://bioregistry.io/PREFIJO:ID`).
- Herramientas **vendorizadas en `okf/tools/`** de cada proyecto (autocontenido;
  no hay que instalar nada). Fuente única de verdad para actualizarlas: el repo
  `software/open-knowledge-format/`.
  - `python3 okf/tools/okf_lint.py okf` — valida conformidad (**debe salir CONFORME**).
  - `python3 okf/tools/generate_viewer.py okf okf-visor.html` — genera el visor.

---

## 7. Reproducibilidad y citación

- **Orquestación:** `workflow/Snakefile` (Snakemake). Ejecutar con
  `snakemake --use-conda --cores 8` o `--use-apptainer`.
- **Entorno:** `envs/*.yml` (fijar versiones / lock) + contenedor **Apptainer**
  (`containers/Apptainer.def` → `*.sif`, no versionado).
- **Citación:** `CITATION.cff` generado desde `okf/index.md`. El **DOI** se acuña
  vía **GitHub ↔ Zenodo** (los repos son **dual remote**: GitLab del lab + GitHub).
- **Tests automatizados:** opcionales por el momento.

---

## 8. Flujo de trabajo diario

1. Editar en la **copia de trabajo** `~/Desktop/<proyecto>`.
2. `./sync-to-primary.sh "mensaje"` → rsync al primario + commit (**sin push**).
3. Validar OKF: `python3 okf/tools/okf_lint.py okf`.
4. Revisar (`git log --oneline -3`) y `git push`.

**GitLab del lab:** usar **HTTPS** (el SSH/puerto 22 no responde). Autenticación =
usuario + **Personal Access Token** (`write_repository`) como contraseña. El
proyecto vacío debe existir antes en el GitLab web, en el grupo correcto
(`labbic/<rol>/<slug>`).

---

## 9. Cross-links entre capas (lo que hay que mantener)

- `okf/datasets/` ↔ `data/` + accession + md5
- `okf/pipelines/` ↔ reglas del `workflow/Snakefile` + `scripts/`
- `okf/index.md` ↔ `CITATION.cff`

---

*Estándar automatizado en el skill `proyecto-labbic`. Proyectos anteriores al
estándar se migran progresivamente, no de golpe.*
