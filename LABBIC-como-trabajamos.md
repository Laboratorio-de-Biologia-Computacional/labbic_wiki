---
title: "Cómo trabajamos en el LABBIC"
subtitle: "Guía para colaboradores. Laboratorio de Biología Computacional, INER"
author: "Dra. Yalbi Itzel Balderas-Martínez y equipo"
date: "23 de diciembre de 2026"
lang: es-MX
---

# Bienvenida

Gracias por colaborar con el Laboratorio de Biología Computacional (LABBIC) del
INER. Esta guía explica cómo organizamos, versionamos y compartimos los proyectos.
Con estas reglas, cualquier persona del laboratorio puede entender y continuar el
trabajo de otra, y los proyectos se pueden reproducir y citar.

Si tienes dudas, escribe a la Dra. Yalbi Balderas-Martínez o al equipo del LABBIC.

# 1. Dos capas en cada proyecto

- **Esqueleto reproducible** (raíz del repositorio): el código, el entorno y las
  instrucciones para ejecutar el análisis. Explica cómo se reproduce el proyecto.
- **Capa de conocimiento** (`okf/`): notas breves en markdown que describen los
  datos, los pipelines, los análisis y sus resultados. Explica qué significa el
  proyecto. Usa OKF (Open Knowledge Format), el formato del laboratorio, y es
  obligatoria.

# 2. Estructura de un proyecto

```
<proyecto>/
├── README.md            (bilingüe, español e inglés)
├── LICENSE, LICENSE-data, LICENSE-docs
├── CITATION.cff         (cómo citar el proyecto)
├── data/{raw,processed} (no va en git: está en el NAS y el servidor)
├── metadata/            (sample_sheet.tsv y similares)
├── scripts/{bash,python,R}
├── workflow/            (Snakefile: ordena los pasos del pipeline)
├── containers/          (contenedor Apptainer)
├── envs/                (entornos conda)
├── results/{qc,tables,figures}   (solo archivos pequeños)
├── docs/                (anteproyecto, notas, bitácoras)
├── reference/           (genomas y bases pesadas; no va en git)
└── okf/                 (capa de conocimiento)
```

# 3. Cómo nombramos las cosas

No usamos camelCase, espacios ni acentos en los nombres de archivo.

| Elemento | Convención | Ejemplo |
|:----------------------|:----------------------|:-----------------------------|
| Repositorio | kebab-case | `proyecto-resistencia-bacteriana-ecruz` |
| Guiones del pipeline | número y kebab-case | `20-qc-nanoplot.sh` |
| Figuras, tablas y documentos | kebab-case | `fig1-expresion-global.png` |
| Columnas de tablas | snake_case | `sample_id`, `run_date` |

El repositorio se llama `proyecto-<tema>-<responsable>`. El número de cada guion
(`00`, `10`, `20`) indica el orden en que se ejecuta.

# 4. Los datos no van en git

Los datos crudos y pesados (`fastq`, `fast5`, `pod5`, `bam`, `fasta` y ensamblados)
no se suben a git. La copia maestra está en el NAS del laboratorio y la copia de
trabajo, en el servidor de cómputo.

En git van el código, la documentación, los metadatos y los resultados de menos de
2 MB. Antes de subir una tabla, revisa que no incluya datos que identifiquen a
pacientes.

Cada conjunto de datos se describe en `okf/datasets/` con su ubicación, su suma de
verificación md5 y su accession (por ejemplo, de GEO o SRA) si ya es público.

# 5. Licencias

| Material | Licencia |
|:------------------------------|:-----------|
| Código | MIT |
| Datos y metadatos | CC0-1.0 |
| Texto, figuras y conocimiento | CC-BY-4.0 |

Los repositorios son privados mientras el proyecto está en curso. Se publican
después de una auditoría y con la aprobación de la Dra. Balderas.

# 6. OKF en un minuto

`okf/` contiene notas en markdown. Cada una empieza con un bloque de metadatos, y el
único campo obligatorio es `type`: `Dataset`, `Pipeline`, `Analysis`,
`CellIdentity`, `OpenQuestion` o `Metric`. Los enlaces entre notas forman un grafo.

Las herramientas vienen en el propio repositorio, en `okf/tools/`, y solo necesitan
Python. Para comprobar que las notas cumplen el formato:

```bash
python3 okf/tools/okf_lint.py okf
```

La respuesta debe decir `CONFORME`. Para ver el grafo en el navegador:

```bash
python3 okf/tools/generate_viewer.py okf okf-visor.html
```

# 7. Primera vez: clonar el proyecto

La Dra. Balderas te da acceso al repositorio en GitHub o en el GitLab del
laboratorio. Usa la dirección HTTPS:

```bash
git clone https://gitlab.labbic.com.mx/<grupo>/<proyecto>.git
```

El GitLab del laboratorio no acepta SSH. Entras con tu usuario y un Personal Access
Token con permiso `write_repository`, que se escribe en lugar de la contraseña. Para
no escribirlo cada vez, configura el gestor de credenciales de tu sistema:

| Sistema | Comando |
|:-----------|:--------------------------------------------------------|
| macOS | `git config --global credential.helper osxkeychain` |
| Windows | `git config --global credential.helper manager` |
| Linux | `git config --global credential.helper libsecret` |

# 8. Tu trabajo diario

1. Trae los cambios: `git pull`.
2. Edita dentro de la carpeta que clonaste.
3. Valida las notas: `python3 okf/tools/okf_lint.py okf`.
4. Revisa lo que cambió con `git status` y `git diff`.
5. Haz commit de tus archivos, con un mensaje que diga qué cambió:

   ```bash
   git add scripts/bash/20-qc-nanoplot.sh
   git commit -m "Agrega el control de calidad con NanoPlot"
   ```

6. Sube los cambios con `git push`.

Si el proyecto incluye `sync-to-primary.sh`, usa una copia de trabajo aparte.
Pregunta antes de ejecutarlo.

# 9. Lista de verificación

- [ ] El nombre del repositorio está en kebab-case.
- [ ] El `README.md` está en español y en inglés.
- [ ] Están las tres licencias y `CITATION.cff` con tu nombre y tu ORCID.
- [ ] `okf/` tiene `index.md` y `log.md`, y el validador responde `CONFORME`.
- [ ] Los datos crudos están en el NAS o en el servidor, no en git.
- [ ] Cada archivo de `results/` tiene un guion que lo produce.
