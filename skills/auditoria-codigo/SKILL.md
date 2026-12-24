---
name: auditoria-codigo
description: >-
  Auditoría integral y exhaustiva de código SIN reescribirlo (programación,
  depuración, seguridad, reproducibilidad, eficiencia, portabilidad y análisis
  científico/estadístico/bioinformático). Úsalo cuando el usuario pida "auditar",
  "auditoría de código/script/pipeline", "revisa este código", "qué está mal en
  este script", detectar errores, riesgos, errores silenciosos, problemas de
  reproducibilidad, de versiones de anotación, de correspondencia de muestras o
  metodológicos — sobre código R, Python o bash, y en especial RNA-seq, expresión
  diferencial, microarreglos, nanopore y bioinformática en general. NO corrige ni
  reescribe el código: entrega un informe en español clasificado por tipo
  (error confirmado / riesgo / mejora / requiere información), gravedad
  (crítico-alto-medio-bajo) y confianza, con tabla maestra de hallazgos, sección
  de errores silenciosos y veredicto final.
---

# Auditoría integral de código (LABBIC)

Realiza una auditoría exhaustiva de un código **sin modificarlo**. El propósito es
diagnosticar, no corregir: localizar con precisión qué está bien, qué está mal,
dónde, por qué, con qué impacto y en qué orden debe corregirse. La corrección es
una segunda etapa independiente que NO forma parte de este skill.

## Cuándo usarlo

- El usuario pide auditar, revisar o diagnosticar un script, pipeline o repositorio.
- Quiere saber si puede confiar en los resultados que produjo un código.
- Sospecha de un error silencioso, un desalineamiento muestra↔metadata, una
  incompatibilidad de versiones de anotación, o un problema metodológico.

Si lo que el usuario quiere es **corregir u optimizar** el código, esto NO es ese
skill: primero se audita con este, y la corrección es un paso posterior aparte.

## Regla rectora

NO generes una versión corregida, optimizada ni reescrita del código. Solo
diagnostica. Puedes mostrar fragmentos mínimos de código únicamente cuando sean
indispensables para explicar un hallazgo, nunca reconstruir el programa.

## Flujo de trabajo

1. **Pide el código** si no lo han pegado todavía, y la **madurez** del código
   (exploratorio / para publicación / producción), que calibra la gravedad.
2. **Elige el modo** (ver el marco): ESTÁNDAR por defecto; EXHAUSTIVO solo si el
   usuario lo pide explícitamente. La diferencia es el umbral de verificación en
   fuentes externas, no qué secciones se revisan.
3. **Comprende primero el objetivo global** del programa y su flujo completo de
   principio a fin. No evalúes líneas aisladas: un bloque correcto en aislamiento
   puede dar un resultado incorrecto por su interacción con otras partes.
4. **Recorre el checklist mental** (secciones 1–29 del marco). El checklist NO son
   las secciones del informe.
5. **Depura tus hallazgos** (sección 27-BIS: auto-crítica) antes de entregar:
   degrada lo que no puedas demostrar, reclasifica el estilo como mejora, no como
   error.
6. **Entrega el informe** únicamente con el formato A–I de la sección 30, en
   español.

## Marco completo

El marco de auditoría completo —modos, las 29 secciones del checklist, la
clasificación por tipo/gravedad/confianza y el formato obligatorio A–I del
informe— está en:

- `references/marco-auditoria.md`

Léelo y síguelo al pie. Es la misma fuente que el prompt reutilizable del lab en
`labbic_wiki/prompts/auditoria-integral-codigo.md`.

## Prioridades que no se negocian

- **Errores silenciosos** = máxima prioridad (el código corre sin fallar pero el
  resultado es incorrecto): intercambio de muestras, matriz transpuesta, separador
  decimal por locale, orden de factores que cambia el grupo de referencia, RNG no
  reproducible bajo paralelización.
- **No confundir estilo con error.** Clasifica con honestidad; marca la
  incertidumbre; no inventes información que no tienes.
- **Verifica antes de afirmar** que algo es incorrecto/obsoleto: documentación
  oficial o literatura primaria, con la referencia.
- **La seguridad nunca cede ante la automatización.** Si hallas un secreto real,
  repórtalo enmascarado, nunca literal.
