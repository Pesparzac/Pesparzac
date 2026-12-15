# Guía de estilo para la creación de skills

[Índice](../README.md) · [English](en.md)

Pablo Esparza · v1.1 · 15 de diciembre de 2026

La primera pregunta que me hago al compartir una skill es si funcionará fuera de la conversación en la que la creé. Para averiguarlo, reviso qué la activa, qué recursos necesita y cómo responde cuando falta alguno.

## Índice

1. [Objeto y ámbito de aplicación](#1-objeto-y-ámbito-de-aplicación)
2. [Esquema de una skill](#2-esquema-de-una-skill)
3. [Convenciones de nomenclatura](#3-convenciones-de-nomenclatura)
4. [Criterios de organización](#4-criterios-de-organización)
5. [Coherencia y resolución de conflictos](#5-coherencia-y-resolución-de-conflictos)
6. [Portabilidad y dependencias](#6-portabilidad-y-dependencias)
7. [Mantenimiento y validación](#7-mantenimiento-y-validación)
8. [Lista de comprobación](#8-lista-de-comprobación)

## 1. Objeto y ámbito de aplicación

Esta guía establece una estructura común para las skills creadas o incorporadas en el entorno corporativo. Su finalidad es que sean comprensibles, mantenibles, portables y autosuficientes, con independencia de quién las haya desarrollado.

Aplicar estos criterios a nuevas skills, ampliaciones relevantes, reestructuraciones y skills recibidas de terceros antes de su incorporación al entorno corporativo.

La organización debe ser proporcional a la complejidad real. Una skill sencilla, compacta y compuesta únicamente por instrucciones en lenguaje natural puede mantenerse íntegramente en `SKILL.md`. Separar contenido cuando exista código ejecutable, recursos independientes o documentación suficientemente extensa, especializada o condicional como para que la división mejore la claridad, el mantenimiento o el uso del contexto.

### 1.1. Principios generales

- **Separación de responsabilidades.** Asignar a cada fichero una función definida y mantener cada regla en una única fuente.
- **Divulgación progresiva.** El agente debe cargar únicamente la información necesaria en cada fase.
- **Ejecución fiable.** Utilizar scripts cuando la automatización mediante código aporte precisión o repetibilidad.
- **Autosuficiencia.** Incluir o declarar todos los recursos y dependencias necesarios, sin depender del contexto personal del creador.

### 1.2. Aplicación del protocolo

Las instrucciones en infinitivo y las formulaciones con «debe» establecen requisitos de aplicación. Las expresiones «se recomienda» y «puede» identifican recomendaciones y opciones, respectivamente. Los ejemplos ilustran los criterios de organización. Sus nombres, formatos y secuencias se aplican exclusivamente al supuesto descrito.

Los prefijos `ins-`, `tlp-` y `ref-` y el estado `BLOQUEADA` son convenciones de este protocolo. En inglés, el estado equivalente es `BLOCKED`. Al cambiar el idioma de la salida de una integración existente, mantener los prefijos y el código de estado acordados.

## 2. Esquema de una skill

Clasificar los ficheros de acuerdo con su finalidad dentro del flujo de trabajo. Utilizar únicamente los elementos necesarios para la ejecución de la skill. No crear carpetas vacías ni ficheros auxiliares sin una función definida.

```text
nombre-skill/
├── SKILL.md
├── agents/                 metadatos opcionales específicos de la plataforma
├── references/
│   ├── ins-*.md
│   ├── tlp-*.*
│   └── ref-*.md
├── scripts/
│   └── *
└── assets/
    └── *
```

`SKILL.md` es el único fichero obligatorio. El resto de la estructura es opcional.

| Elemento | Función | Cuándo utilizarlo |
| --- | --- | --- |
| `SKILL.md` | Define la finalidad y dirige el flujo de trabajo. | Siempre. |
| `references/ins-*` | Instrucciones operativas auxiliares. | Cuando determinadas instrucciones sean extensas, especializadas o condicionales. |
| `references/tlp-*` | Plantillas o estructuras lógicas que el agente debe consultar o completar. | Cuando sea necesario fijar un formato de datos o contenido. |
| `references/ref-*` | Documentación de consulta: políticas, guías, glosarios, especificaciones o ejemplos aprobados. | Cuando el agente necesite información de dominio para decidir o redactar. |
| `scripts/` | Scripts y demás código ejecutable que automatizan operaciones de la skill. | Cuando la automatización aporte fiabilidad, precisión o reutilización. |
| `assets/` | Recursos que se copian, incorporan o transforman para producir el resultado. | Cuando se necesiten imágenes, fuentes, documentos base u otros materiales de salida. |
| `agents/` | Metadatos de interfaz o políticas de invocación específicos de una plataforma. | Sólo cuando la plataforma de destino los admita o exija. |

## 3. Convenciones de nomenclatura

### 3.1. Nombre de la skill

Utilizar un nombre breve y orientado a la acción o al resultado.

- Letras minúsculas, números y guiones.
- Palabras separadas por guiones.
- Sin espacios, tildes ni caracteres especiales.
- Evitar términos genéricos que dificulten identificar su función.

Para cumplir la [especificación Agent Skills](https://agentskills.io/specification), hacer coincidir `name` con el nombre de la carpeta. Utilizar entre 1 y 64 caracteres, sin guiones consecutivos ni guiones al principio o al final.

Son ejemplos de denominaciones válidas `generar-informe-mensual`, `clasificar-documentos`, `convertir-imagenes`.

### 3.2. Nombres de ficheros

Respetar los nombres fijos que exija el formato, como `SKILL.md`. Para los demás ficheros, utilizar nombres descriptivos, estables y en minúsculas, con palabras separadas por guiones. Dentro de `references/`, aplicar estos prefijos.

| Prefijo | Contenido | Ejemplo |
| --- | --- | --- |
| `ins-` | Instrucciones operativas | `ins-reglas-redaccion.md` |
| `tlp-` | Plantilla o estructura reutilizable | `tlp-datos-informe.json` |
| `ref-` | Documentación de referencia | `ref-identidad-corporativa.md` |

Los prefijos complementan la clasificación por carpetas. No la sustituyen.

En `scripts/` y `assets/`, utilizar nombres funcionales y descriptivos. Aplicar también `tlp-` en `assets/` cuando el recurso sea inequívocamente una plantilla de salida, por ejemplo `assets/tlp-informe-corporativo.docx`.

## 4. Criterios de organización

### 4.1. SKILL.md como orquestador principal

`SKILL.md` debe permitir al agente comprender qué hace la skill y cómo ejecutar su flujo de trabajo. Incluir los siguientes elementos.

- El frontmatter.
- El propósito y las condiciones de activación.
- Las entradas admitidas y el resultado esperado.
- El flujo principal.
- Las decisiones, restricciones y comprobaciones esenciales.
- Los enlaces a los recursos auxiliares y la indicación de cuándo utilizarlos.

En el formato Agent Skills, incluir `name` y `description` en la cabecera YAML. La descripción debe tener entre 1 y 1024 caracteres. Añadir los campos específicos que requiera el destino. Si se utiliza otro formato, comprobar sus requisitos.

```yaml
---
name: generar-informe-reunion
description: Genera informes estructurados a partir de notas o transcripciones. Usar cuando se solicite documentar formalmente una reunión.
---
```

La descripción debe expresar tanto la función como las situaciones en las que debe activarse la skill. Algunas plataformas utilizan este campo para decidir si deben cargarla.

Mantener `SKILL.md` tan breve como permita la complejidad real. No fragmentarlo si contiene un único flujo compacto en lenguaje natural. Cuando se traslade contenido a otro fichero, enlazarlo e indicar la fase o condición en la que debe consultarse o ejecutarse.

No incorporar en `SKILL.md` scripts completos, imágenes codificadas en base64, plantillas extensas, documentación detallada o ejemplos voluminosos. Pueden incluirse fragmentos mínimos cuando sean necesarios para explicar una invocación o una estructura.

En una skill modular, reservar a `SKILL.md` la selección de la ruta de ejecución, la secuencia de las fases, la aceptación de los resultados y la decisión de continuar, repetir o interrumpir el proceso. Los módulos deben devolver el control al orquestador al finalizar su intervención.

Para cada llamada, indicar la condición de activación, la ruta del fichero, las entradas necesarias, la operación encomendada y el resultado que permite avanzar. Cuando un mismo módulo admita distintos modos de ejecución, especificar el modo aplicable en cada llamada.

### 4.2. References y divulgación progresiva

Separar en `references/` únicamente el contenido que el agente necesite consultar y que resulte más claro o eficiente fuera de `SKILL.md`.

- `ins-*` contiene procedimientos detallados, reglas operativas, excepciones o controles.
- `tlp-*` contiene estructuras que el agente debe leer, completar o utilizar como patrón lógico.
- `ref-*` contiene información de dominio que orienta las decisiones, pero no constituye por sí misma un procedimiento.

Evitar duplicar reglas y cargar todas las referencias por defecto. Cada recurso debe enlazarse desde `SKILL.md` o desde otro fichero relevante, indicando cuándo debe leerse. Evitar cadenas profundas de referencias.

Cuando una referencia extensa lo necesite, incorporar un índice o términos de búsqueda que faciliten localizar la información.

### 4.3. Clasificación de plantillas

La palabra «plantilla» no determina por sí sola la ubicación. Clasificar cada fichero por la función que cumple.

| Función | Ubicación | Ejemplo |
| --- | --- | --- |
| El agente la consulta o completa como estructura lógica. | `references/` | `references/tlp-datos-informe.json` |
| Se copia, rellena o transforma para producir el entregable. | `assets/` | `assets/tlp-informe-corporativo.docx` |
| Es código ejecutable. | `scripts/` | `scripts/generar-informe.js` |
| Sólo documenta un formato, modelo o contrato. | `references/` | `references/ref-modelo-datos.md` |

Para decidir dónde guardar un fichero, identificar qué hará el agente con él.

- Si el agente debe leerlo para razonar, ubicarlo en `references/`.
- Si debe utilizarlo como material para construir el resultado, ubicarlo en `assets/`.
- Si debe ejecutarlo, ubicarlo en `scripts/`.

Cuando la plataforma o una dependencia requiera un directorio `templates/`, conservar en él las plantillas afectadas y documentar su uso. Evitar la coexistencia de copias funcionalmente equivalentes en distintas carpetas.

### 4.4. Scripts

Guardar en `scripts/` los scripts y demás código ejecutable que automatizan operaciones de la skill. El carácter repetitivo, determinista o sensible a errores ayuda a decidir si conviene automatizar una operación. No convierte cualquier fichero relacionado con ella en un script.

El código ejecutable debe cumplir estos requisitos.

- Recibir entradas explícitas y producir salidas predecibles.
- Resolver sus recursos mediante rutas relativas a la propia skill.
- Funcionar con independencia del directorio de trabajo desde el que se invoque.
- Gestionar los errores de forma comprensible.
- Declarar o documentar sus dependencias.
- Evitar valores corporativos ocultos.
- Probarse antes de distribuir la skill.

### 4.5. Assets

Guardar en `assets/` imágenes, logotipos, iconos, fuentes, cabeceras, fondos, plantillas de documentos, proyectos base y demás recursos utilizados directamente para construir el resultado.

No guardar en esta carpeta scripts, instrucciones para el agente ni documentación que deba cargarse como contexto. Evitar incrustar recursos binarios en Markdown o código cuando puedan conservarse como ficheros independientes.

### 4.6. Agents

`agents/` contiene configuración específica de la plataforma, no instrucciones funcionales de la skill. `SKILL.md` constituye el núcleo portable y dirigido al agente.

En las plataformas compatibles puede utilizarse `agents/openai.yaml` para metadatos de interfaz y políticas de invocación. Su nombre identifica la plataforma que interpreta el fichero, no un modelo concreto. Otros entornos pueden requerir formatos diferentes.

### 4.7. Ejemplo de organización modular

El siguiente ejemplo corresponde a una skill de elaboración de informes de reunión a partir de notas o transcripciones. Se contemplan dos salidas posibles, una relación de acuerdos y un informe completo.

```text
generar-informe-reunion/
├── SKILL.md
├── references/
│   ├── ins-extraccion.md
│   ├── ins-revision.md
│   ├── ref-estilo.md
│   └── tlp-datos-informe.json
├── scripts/
│   └── generar-informe.js
└── assets/
    ├── tlp-informe.docx
    └── logotipo.png
```

| Fase | Instrucción del orquestador | Resultado exigido |
| --- | --- | --- |
| Identificación | Comprobar la disponibilidad de la fuente y determinar la salida solicitada. | Fuente legible y alcance definido. |
| Extracción | Aplicar `references/ins-extraccion.md` y completar una copia de `references/tlp-datos-informe.json`. | Datos estructurados y contrastables con la fuente. |
| Relación de acuerdos | Si se solicita únicamente la relación, extraer los acuerdos de los datos estructurados y pasar a revisión. | Relación de acuerdos sin generación del documento completo. |
| Informe completo | Aplicar `references/ref-estilo.md` a la redacción y ejecutar `scripts/generar-informe.js` con los datos preparados. El script utiliza los recursos de `assets/`. | Documento generado a partir de la plantilla de salida. |
| Revisión y cierre | Aplicar `references/ins-revision.md` en el modo correspondiente a la salida solicitada. | Resultado contrastado con la fuente e incidencias identificadas. |

La modificación del logotipo afecta al recurso gráfico. La modificación del criterio de identificación de acuerdos corresponde al módulo de extracción. En ambos casos, comprobar las salidas que dependan del elemento modificado.

## 5. Coherencia y resolución de conflictos

### 5.1. Fuente de referencia

Mantener cada regla en el fichero responsable de su aplicación. Remitir a dicho fichero desde los demás componentes. Cuando la ejecución requiera que varios componentes apliquen un mismo criterio, utilizar una fuente común o establecer una comprobación de coherencia entre ellos.

Distinguir las fuentes que acreditan hechos, los procedimientos que determinan su tratamiento y los recursos que definen su presentación. Los ejemplos, los datos de prueba y los valores de muestra de una plantilla carecen de carácter normativo.

### 5.2. Procedimiento ante contradicciones

1. Identificar las disposiciones incompatibles, los ficheros afectados y la decisión que depende de ellas. Revisar también los valores predeterminados del código y de las plantillas.
2. Comprobar el ámbito de aplicación, la vigencia y la autoridad de cada fuente. Aplicar la prioridad expresamente establecida para el proceso. La ubicación del fichero y su fecha de modificación no determinan por sí solas su prevalencia.
3. Si la prioridad permite resolver la discrepancia, aplicar el criterio vigente. Si persiste la incompatibilidad, interrumpir la fase afectada e identificar la decisión que debe adoptar el responsable del proceso.
4. Durante el mantenimiento, corregir la causa en el componente correspondiente y retirar las instrucciones obsoletas. Conservar constancia de la decisión cuando afecte al comportamiento de la skill.
5. Repetir las pruebas de las rutas afectadas e incorporar un caso de regresión que permita detectar la reaparición del conflicto.

**Ejemplo de aplicación.** Si el procedimiento de extracción exige consignar como pendiente una fecha no acordada y el generador introduce automáticamente la fecha de ejecución, eliminar la sustitución automática. Validar un caso con fecha expresa y otro sin fecha. Contrastar en ambos casos la fuente, los datos intermedios y el documento final.

### 5.3. Estado de ejecución y vigencia de los resultados

En procesos que requieran persistencia, utilizar un expediente identificado de forma inequívoca. Delimitar las secciones que puede modificar cada módulo y verificar el destino antes de aceptar la devolución. Reservar al orquestador la actualización del estado global.

Distinguir el estado de ejecución del resultado de la revisión. Una revisión completada puede emitir un dictamen desfavorable. Establecer para estos casos la fase responsable de la corrección, la comprobación posterior y el límite de repeticiones. Evitar la repetición automática de operaciones bloqueadas sin haber resuelto la causa.

Cuando se modifique una entrada o una decisión previamente consolidada, invalidar los resultados dependientes y reanudar el proceso desde la primera fase afectada. Mantener los resultados independientes que conserven su validez.

## 6. Portabilidad y dependencias

### 6.1. Recursos y entorno de ejecución

Una skill corporativa debe incluir o declarar todo lo necesario para ejecutarse. Evitar la dependencia de los siguientes elementos locales o personales.

- La conversación o el contexto personal de su creador.
- Rutas locales absolutas o directorios de trabajo concretos.
- Imágenes, colores, plantillas o convenciones no incluidas.
- Paquetes instalados manualmente sin documentar.
- Nombres o conocimientos exclusivos del equipo original.

Incluir dentro de la skill los recursos reutilizables cuando su licencia y confidencialidad lo permitan. Documentar las dependencias externas que no puedan incluirse.

Las dependencias necesarias para ejecutar código deben estar declaradas, permitir su comprobación antes de iniciar el proceso y producir un error claro cuando no estén disponibles. Indicar versiones o restricciones cuando puedan afectar al resultado. Evitar la instalación improvisada de paquetes durante el flujo normal.

Si falta un recurso imprescindible para la salida solicitada, detener la ruta afectada y devolver `BLOQUEADA`. Identificar el recurso, la fase y lo necesario para reanudarla. No inventar el recurso ni sustituirlo silenciosamente.

En el ejemplo de la sección 4.7, si falta `assets/tlp-informe.docx`, el informe completo queda bloqueado. Si sólo se pide la relación de acuerdos, continuar hasta la revisión sin exigir esa plantilla.

No incorporar credenciales ni secretos en ningún fichero de la skill. Obtenerlos mediante el mecanismo seguro de la plataforma de ejecución.

### 6.2. Compatibilidad entre modelos y plataformas

Redactar las instrucciones funcionales de manera que puedan interpretarse sin acceso a conversaciones previas, preferencias personales o configuraciones implícitas. Mantener una terminología estable para los ficheros, campos, estados y operaciones. Definir los términos específicos del proceso cuando su significado condicione la ejecución.

Separar los requisitos funcionales de los mecanismos propios de cada plataforma. Identificar las capacidades necesarias para cada ruta y comprobar su disponibilidad antes de utilizarla. La ausencia de una capacidad opcional sólo debe afectar a las rutas que dependan de ella.

Para cada modelo y entorno de destino, comprobar con los mismos casos de prueba la activación, la selección de módulos, el tratamiento de excepciones y el cumplimiento de los criterios de aceptación. Admitir diferencias de redacción cuando no alteren el contenido exigido, la decisión adoptada o la estructura de salida.

## 7. Mantenimiento y validación

### 7.1. Modificación de una skill existente

Conservar la identidad, el alcance y el comportamiento previsto durante una reestructuración. Documentar por separado los cambios funcionales. Antes de trasladar o eliminar un recurso, identificar sus consumidores y actualizar las rutas, las llamadas y las dependencias afectadas.

Registrar la versión distribuida, los cambios introducidos y las pruebas realizadas en el sistema de control documental o de versiones utilizado por la organización. Mantener el historial de modificaciones separado de las instrucciones de ejecución.

### 7.2. Comprobaciones previas a la distribución

| Comprobación | Criterio de aceptación |
| --- | --- |
| Estructura | La cabecera es válida para el destino. Las referencias se resuelven y los ficheros cumplen la función asignada. |
| Activación y alcance | La skill distingue una petición aplicable de otra similar fuera de alcance. |
| Ejecución | Cada variante produce la salida prevista y utiliza únicamente los recursos necesarios. |
| Incidencias | La ausencia de datos opcionales, la falta de una entrada obligatoria y las contradicciones reciben el tratamiento definido. |
| Portabilidad | La ejecución desde otro directorio, con rutas que incluyen espacios, localiza los recursos y conserva los originales. |
| Regresión | Los casos previamente válidos mantienen el resultado esperado, salvo los cambios funcionales documentados. |
| Resultado final | Los datos, la estructura y la presentación se han contrastado con las fuentes y los requisitos de salida. |

Registrar para cada prueba la versión de la skill, el modelo y entorno utilizados, la entrada, el resultado esperado, el resultado observado y las incidencias. Identificar las comprobaciones pendientes. Limitar las conclusiones de compatibilidad a las configuraciones efectivamente probadas.

## 8. Lista de comprobación

Aplicar la siguiente lista antes de distribuir la skill.

### 8.1. Estructura y contenido

- [ ] El nombre es claro, breve y estable.
- [ ] La descripción define la función y las condiciones de activación.
- [ ] `SKILL.md` permite comprender y ejecutar el flujo.
- [ ] La skill sólo se ha dividido cuando la separación aporta valor.
- [ ] Sólo existen los ficheros y carpetas necesarios.
- [ ] Cada fichero está clasificado y nombrado según su función.
- [ ] Se han eliminado las duplicidades y resuelto las contradicciones entre instrucciones, plantillas y código.
- [ ] Cada recurso auxiliar está enlazado y tiene una condición de uso definida.

### 8.2. Código y recursos

- [ ] Los scripts están en `scripts/`, utilizan rutas portables y gestionan los errores relevantes.
- [ ] Las dependencias están declaradas.
- [ ] Los recursos de salida están en `assets/` y no permanecen incrustados innecesariamente.
- [ ] La skill incluye o declara todos los recursos corporativos necesarios.
- [ ] No existen secretos ni credenciales dentro de la skill.

### 8.3. Validación

- [ ] La estructura formal de la skill es válida para la plataforma de destino.
- [ ] El flujo completo y los scripts se han probado con datos representativos.
- [ ] Se han comprobado entradas incompletas y escenarios sin datos opcionales cuando resulten aplicables.
- [ ] Se ha comprobado el contenido y la presentación del resultado final.
- [ ] No quedan ficheros temporales o de prueba.
- [ ] Se han registrado la versión, las configuraciones probadas y las limitaciones detectadas.
