---
title: "Cómo trabajamos en el LABBIC"
subtitle: "Guía para colaboradores — Laboratorio de Biología Computacional, INER"
author: "Dra. Yalbi I. Balderas-Martínez y equipo"
date: "10 de agosto de 2026"
lang: es-MX
---

# Bienvenida

Gracias por colaborar con el Laboratorio de Biología Computacional (LABBIC) del
INER. Esta guía resume, en pocas páginas, cómo organizamos, versionamos y
compartimos nuestros proyectos. Seguir estas convenciones hace que cualquier
persona del lab pueda entender y retomar tu trabajo, y que los proyectos sean
reproducibles y citables.

# 1. Dos capas en cada proyecto

Cada proyecto tiene dos capas complementarias:

- **Esqueleto reproducible** (raíz del repo): el código, los datos, el entorno y
  cómo se ejecuta todo. Responde *cómo se reproduce*.
- **Capa de conocimiento** (`okf/`): un pequeño conjunto de notas en markdown que
  describe *qué significa* el proyecto — sus datos, pipelines, análisis y hallazgos
  — como un grafo navegable. Usamos nuestro formato propio, **OKF**. Es obligatorio.

# 2. Estructura de un proyecto

```
<proyecto>/
├── README.md            (bilingüe ES/EN)
├── LICENSE / LICENSE-data / LICENSE-docs
├── CITATION.cff         (cómo citar el proyecto)
├── data/{raw,processed} (NO va en git: vive en el NAS y el servidor)
├── metadata/            (sample_sheet.tsv, etc.)
├── scripts/{bash,python,R}
├── workflow/            (Snakefile: orquesta el pipeline)
├── containers/          (entorno reproducible, Apptainer)
├── envs/                (entornos conda)
├── results/{qc,tables,figures}   (solo archivos pequeños)
├── docs/                (anteproyecto, notas)
├── reference/           (genomas/BD pesadas, NO va en git)
└── okf/                 (capa de conocimiento, obligatoria)
```

# 3. Cómo nombramos las cosas

No usamos camelCase. En resumen:

| Nivel | Convención | Ejemplo |
|-------|-----------|---------|
| Proyecto / repo | kebab-case | `proyecto-resistencia-bacteriana-ecruz` |
| Carpetas | minúsculas / snake_case | `results/`, `run_ce9537de/` |
| Scripts bash | `NN_` + snake_case | `20_qc_nanoplot.sh` |
| Scripts python/R | snake_case | `collect_qc_summary.py` |
| Columnas de tablas | snake_case | `sample_id`, `run_date` |

El nombre del repo es `proyecto-<tema>-<iniciales>` (por ejemplo, tus iniciales
como responsable). El prefijo numérico de los scripts (`00_`, `10_`, `20_`) indica
el orden del pipeline.

# 4. La regla de oro: los datos nunca van en git

Los datos crudos y pesados (`fastq`, `fast5`, `pod5`, `bam`, `fasta`, ensamblados)
**nunca** se suben a git. Viven en:

- el **NAS NASLABBIC** (copia maestra, de solo lectura), y
- el **servidor de cómputo** (copia de trabajo).

En git solo va código, documentación, metadatos y resultados pequeños. Cada dataset
se describe en `okf/datasets/` con su ubicación, su checksum md5 y su accession
público (por ejemplo, GEO o SRA) cuando ya está publicado.

# 5. Licencias

- **Código** -> MIT
- **Datos / metadatos** -> CC0-1.0
- **Texto, figuras y conocimiento** -> CC-BY-4.0

# 6. OKF en un minuto

OKF es una carpeta `okf/` con notas en markdown. Cada nota empieza con un pequeño
bloque de metadatos y su único campo obligatorio es `type` (por ejemplo `Dataset`,
`Pipeline`, `Analysis`). Las notas se enlazan entre sí formando un grafo.

Las herramientas OKF vienen **incluidas en el propio repositorio** (en `okf/tools/`),
así que no tienes que instalar nada. Para comprobar que tu `okf/` está bien hecho:

```bash
python3 okf/tools/okf_lint.py okf     # debe decir: CONFORME
```

Para ver el grafo de forma visual, genera el visor y ábrelo en el navegador:

```bash
python3 okf/tools/generate_viewer.py okf okf-visor.html
```

# 7. Tu flujo diario

1. Edita en tu **copia de trabajo** (`~/Desktop/<proyecto>`).
2. Sincroniza al repo principal y haz commit:

   ```bash
   ./sync-to-primary.sh "mensaje de commit"
   ```

   (esto NO hace push: tú revisas antes).
3. Valida la capa de conocimiento: `python3 okf/tools/okf_lint.py okf`.
4. Revisa (`git log --oneline -3`) y haz `git push`.

## Sobre el GitLab del lab

Usamos **HTTPS** (el acceso por SSH no está disponible). Para autenticarte necesitas
tu usuario de GitLab y un **Personal Access Token** (con permiso
`write_repository`), que se usa en lugar de la contraseña. El proyecto vacío debe
existir antes en el GitLab web, en el grupo correcto (`labbic/<rol>/<proyecto>`).

# 8. Checklist para empezar un proyecto nuevo

- [ ] Nombre `proyecto-<tema>-<iniciales>` en kebab-case.
- [ ] Estructura de carpetas estándar (ver sección 2).
- [ ] `README.md` bilingüe y las tres licencias.
- [ ] `okf/` con `index.md` y `log.md`, validado con `okf/tools/okf_lint.py`.
- [ ] Datos crudos en el NAS/servidor, nunca en git.
- [ ] `CITATION.cff` con tus datos y ORCID.

# 9. ¿Dudas?

Cualquier duda sobre estas convenciones, escríbele a la Dra. Yalbi Balderas-Martínez
o al equipo del LABBIC. Este documento se irá afinando con el tiempo.
