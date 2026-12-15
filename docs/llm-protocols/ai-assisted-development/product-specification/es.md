# Manual de elaboración de documentos de especificación y evolución de productos

[Índice](../README.md) · [English](en.md)

Pablo Esparza · v1.1 · 20 de octubre de 2026

Una revisión de código puede generar más propuestas de las que caben en una versión. Mantengo el backlog separado para que cada cambio tenga un motivo, un responsable de la decisión y un resultado que se pueda comprobar.

Véase también el [manual de planificación de desarrollos](../development-planning/es.md).

## 1. Objeto y alcance

Este manual define cómo se elabora el documento de especificación de una versión y cómo evoluciona un producto entre versiones, para que cada versión sea contenida, controlada y ordenada.

Se aplica a productos de tamaño medio o grande. Durante el desarrollo, y también en los análisis de código posteriores, van surgiendo numerosas cuestiones (errores, peticiones, mejoras, avisos normativos) que no siempre deben abordarse, o al menos no de forma prioritaria ni en la versión en curso. El manual ayuda a mantener el control sobre lo que entra en cada versión: las cuestiones concretas y relevantes se recogen en un backlog, el responsable del desarrollo decide cuáles suben y el resto espera sin perderse. Las recomendaciones genéricas o hipotéticas no se convierten automáticamente en tareas.

**Qué cubre.** La especificación: cómo se recogen las cuestiones en el backlog del producto, cómo se decide qué entra en la versión, cómo se gestiona lo que no entra y cómo se cierra el documento.

**Qué no cubre.** La planificación y la implementación: el plan de desarrollo, las pruebas, las decisiones de base de datos, roles y vuelta atrás, y el cierre de la versión. Todo eso está en el Manual de planificación de desarrollos. La especificación dice qué se hace y por qué; el plan dice cómo, con qué pruebas y a qué coste. Los dos manuales se leen juntos.

## 2. Ciclo de evolución de un producto

Cada versión recorre cuatro pasos, y lo que no se resuelve sigue en el backlog del producto.

```
Backlog ──criba──▶ Especificación ──▶ Plan ──▶ Implementación ──▶ Cierre
   ▲                                                 │               │
   ├──────────────── lo que surge ───────────────────┘               │
   └──────────────── lo no resuelto ─────────────────────────────────┘
```

1. **Especificación.** El responsable del desarrollo, con la ayuda de Claude, hace la criba del backlog del producto (sección 5) y decide qué entra en la versión. Redacta el documento con lo que entra y lo cierra (sección 9).
2. **Plan.** Claude Code compara la especificación con el producto en el repositorio y elabora un plan de desarrollo a medida, que incluye pruebas, base de datos, roles y vuelta atrás. El responsable del desarrollo valida el plan; no hace falta ningún otro paso de aprobación.
3. **Implementación.** Claude Code implementa por bloques siguiendo el plan y comunica los hallazgos concretos con el formato del Manual de planificación de desarrollos. Los avisos no bloqueantes no detienen el trabajo; los bloqueantes exigen detenerlo y esperar una decisión (sección 8).
4. **Cierre.** Cierre corto de la versión, con lo que se desvió de la especificación. Lo implementado pasa a la hoja Implementadas del backlog con su versión; lo que quedó sin resolver sigue en el backlog.

## 3. Estructura del documento de especificación

La especificación de cada versión es un único documento con dos partes, en este orden:

1. **Planteamiento y reglas de trabajo.** Situación del producto, versión de la que se parte, reglas de entrada y condiciones que debe respetar el plan.
2. **Cambios de la versión.** Tabla de las cuestiones que el responsable del desarrollo ha decidido que entran desde el backlog, cada una con su ficha y un resultado verificable (sección 7). La numeración N.º es continua entre versiones y no se reutiliza.

**Qué no lleva.** No fija pruebas, base de datos, roles ni vuelta atrás: los define el plan de desarrollo a partir de la especificación. Tampoco arrastra tareas: lo que no entra permanece en el backlog del producto (sección 5), que es un libro aparte, y la especificación no lo copia.

La plantilla está en el anexo A.

## 4. Reglas de entrada

Entra en una versión sólo lo que el responsable del desarrollo decide de forma explícita. Todo lo demás permanece en el backlog.

- Ni Claude ni Claude Code añaden cuestiones por iniciativa propia, aunque estén bien razonadas o procedan de un informe de revisión.
- El responsable del desarrollo gestiona cómo introduce las necesidades de desarrollo y su orden de prioridad.
- Las cuestiones válidas que no entran no se pierden: permanecen en el backlog con su clasificación (sección 6). Una sugerencia genérica no tiene por qué convertirse en cuestión del backlog.
- Las decisiones de versiones anteriores se mantienen salvo que el responsable del desarrollo indique lo contrario.
- Los hallazgos concretos que surgen durante la planificación o la implementación siguen el formato y los criterios del Manual de planificación de desarrollos (sección 6): sin incorporación autónoma; si existe un bloqueo acreditado, se detiene el trabajo hasta una decisión expresa. Las recomendaciones genéricas no generan avisos ni tareas.

## 5. El backlog del producto

El backlog es el repositorio vivo de todo lo que está pendiente en un producto. Es un libro de Excel por producto, aparte de la especificación, que se crea desde la misma plantilla para todos los productos y se guarda en la carpeta del producto del repositorio. Lo gestiona el responsable del desarrollo: cualquiera puede anotar una cuestión, pero sólo él decide cuáles entran en una versión. La especificación no lo copia ni lo arrastra: parte de él.

**Estructura del libro.**

- **Hojas.** *En curso* (todo lo abierto), *Implementadas* (con la versión en la que se implementaron) y *Descartadas* (con su motivo). Además, *Resumen* (cuadro de mando) y *Listas* (valores permitidos y definiciones).
- **ID.** Cada cuestión tiene un identificador estable con el prefijo del producto (por ejemplo, ABC-0001). No cambia ni se reutiliza al pasar de una hoja a otra.
- **Campos.** Título, descripción, tipo, origen, prioridad, riesgo, tamaño, estado, fecha de alta, versión prevista, pendiente de y observaciones.
- **Tipo.** Bug, Petición, Mejora técnica, Mejora de funcionalidad o Compliance (sección 7).
- **Origen.** Persona usuaria, Informe de revisión, Validación, Desarrollo o Propia. De dónde llegó exactamente la idea se anota en Observaciones.
- **Estado.** Nueva, Clasificada, En especificación, En desarrollo o Pospuesta.
- **Pendiente de.** Quién debe aportar algo para poder avanzar: el departamento usuario del producto, el equipo técnico, el DPO, Claude Code u otro. Así se ve qué espera validación y de quién.

**Qué lo alimenta.**

- Peticiones de las personas usuarias y necesidades que introduce el responsable del desarrollo.
- Pendientes heredados de versiones anteriores y decisiones sin cerrar.
- Hallazgos concretos y relevantes de informes de revisión (por ejemplo, validación o limpieza de código), una vez filtradas las recomendaciones genéricas y los duplicados.
- Desviaciones respecto a la especificación anterior.
- Pruebas no ejecutadas.
- Hallazgos de barridos y notas que describan un problema o una mejora concreta y accionable.
- Cuestiones concretas de Compliance, incluida la protección de datos, que superen el filtro de la sección 8.
- Funcionalidad nueva aplazada.
- Cuestiones que surgen durante la implementación y no entran en la versión.

**Filtro de alta.** Antes de abrir una entrada nueva, se comprueba que describa una petición, problema o mejora identificable, con un efecto o resultado esperado, que sea relevante para el producto y que no exista ya en el libro. Los informes de Claude, Claude Code o de auditoría son fuentes de candidatos, no listas de tareas que deban importarse íntegramente. Una recomendación genérica de buenas prácticas, una alternativa más prudente sin problema identificado o una sospecha abstracta no generan por sí solas una entrada. Si hay una cuestión válida pero duplicada, se actualiza la existente. Los incidentes de seguridad reales se comunican además por su procedimiento específico, sin quedar reducidos a un registro de backlog.

**Cómo se mantiene.**

- Cada cuestión se clasifica con tipo, prioridad, riesgo y tamaño (sección 6). La prioridad la fija el responsable del desarrollo.
- El estado avanza así: Nueva, Clasificada, En especificación (el responsable del desarrollo la elige en la criba para la versión en preparación, con su versión prevista) y En desarrollo (cuando entra en el plan de la versión). Pospuesta marca lo que el responsable del desarrollo ha visto y aplaza a propósito.
- Al cerrar la versión, lo implementado pasa a la hoja Implementadas con su versión; lo descartado pasa a Descartadas con su motivo, para no reabrirlo sin saberlo; lo que no se resolvió sigue en En curso con el mismo ID.
- Lo que espera algo de otra persona o área se marca en Pendiente de.
- La ficha de cada cambio de la versión (sección 7) cita el ID de la cuestión en el backlog.

**Si se vuelve inmanejable.** La hoja Resumen muestra las cuestiones abiertas por estado, tipo y prioridad. Antes de dedicar desarrollo a reducir el backlog, se revisan duplicados, cuestiones obsoletas y recomendaciones que no superan el filtro de alta. Si sigue habiendo trabajo relevante acumulado, el responsable decide si conviene reservar una versión para abordarlo.

## 6. Clasificación de cuestiones

Toda cuestión del backlog y toda ficha de cambio se clasifica con tres valores independientes: tamaño, riesgo y prioridad. La clasificación ayuda a decidir; no decide por sí sola.

| Valor | Qué mide | Escala |
| --- | --- | --- |
| Tamaño | Cuánto trabajo supone | **S:** cambio puntual (un texto, una regla, una validación). **M:** afecta a una pantalla o a un flujo. **L:** afecta a varias pantallas, a un flujo completo o exige trabajo sobre datos |
| Riesgo | Cuánto afecta al resto del código y si puede provocar problemas | **Bajo:** aislado y fácil de probar. **Medio:** toca código o reglas compartidas por varios flujos. **Alto:** toca datos guardados, permisos, seguridad o integraciones externas |
| Prioridad | Cuánto importa resolverlo | **Alta:** bloquea el trabajo de las personas usuarias o puede dañar datos. **Media:** tiene apaño, pero con coste para quien lo usa. **Baja:** mejora o limpieza |

Se anota en una línea, por ejemplo «M · Medio · Alta». La prioridad la fija el responsable del desarrollo. Las escalas son orientativas: el plan de desarrollo las concreta con el coste real al comparar con el producto. **Riesgo alto y prioridad alta no significan, por sí solos, aviso bloqueante.** La obligación de detener el desarrollo se determina exclusivamente conforme a los criterios del Manual de planificación de desarrollos (sección 6).

## 7. Ficha de cada cambio

Cada cambio de la versión ocupa una fila de la tabla de cambios, con estos campos. Tipo, origen, tamaño, riesgo y prioridad se copian del backlog. El texto es breve: la especificación concreta qué resultado se espera, sin indicar cómo implementarlo ni qué pruebas técnicas ejecutar; eso corresponde al plan.

| Campo | Contenido |
| --- | --- |
| N.º | Número correlativo que continúa el de la versión anterior y no se reutiliza |
| ID backlog | Identificador de la cuestión en el backlog (por ejemplo, ABC-0012), para localizarla al cerrar la versión |
| Tipo | **Bug:** el producto hace algo distinto de lo especificado. **Petición:** capacidad nueva que hoy no existe y alguien necesita para trabajar. **Mejora técnica:** backend, rendimiento, limpieza de código, pruebas pendientes. **Mejora de funcionalidad:** cambia o mejora algo que ya existe, sin ser una capacidad nueva. **Compliance:** requisito o aviso normativo, incluida la protección de datos (sección 8) |
| Qué cambia | Descripción breve de lo que cambia |
| Problema que resuelve | Qué falla o qué falta hoy |
| Criterio de aceptación | Una condición breve y comprobable para dar el cambio por realizado; pueden ser varias si el cambio lo necesita, sin describir pruebas técnicas |
| Fuera de alcance (si procede) | Qué comportamiento relacionado no debe cambiarse, sólo cuando exista riesgo real de interpretación |
| Origen | Origen del backlog (persona usuaria, informe de revisión, validación, desarrollo o propia) y, si hace falta, de qué informe, nota o prueba procede |
| Tamaño · Riesgo · Prioridad | Clasificación de la sección 6 |
| Aclaración pendiente | Sólo si falta aclarar el modo de funcionamiento o la implementación; en blanco si no hace falta |

## 8. Compliance, incluida la protección de datos

Tratar datos personales es una parte ordinaria de muchos productos y **no constituye por sí solo un hallazgo de Compliance**. Claude y Claude Code deben distinguir entre hechos comprobados, dudas razonables y recomendaciones de prudencia, sin atribuir automáticamente gravedad máxima a cualquier acceso o tratamiento de datos. La gravedad normativa de una cuestión y su carácter bloqueante para el desarrollo son distintos.

- **Observación general o recomendación sin problema identificado.** No genera aviso ni entrada en el backlog. Incluye consejos genéricos de minimización, alternativas de diseño más restrictivas o hipótesis abstractas de incumplimiento. Tampoco se vuelven a registrar cuestiones ya tratadas.
- **Cuestión concreta no bloqueante.** Una duda razonable sobre legitimación, necesidad de un acceso, destinatarios o interpretación normativa se expone brevemente, distinguiendo lo que se sabe de lo que falta por determinar. Sólo se registra una vez en el backlog si es relevante, accionable y no está duplicada. No detiene la planificación ni la implementación, no añade requisitos o código y no desencadena por iniciativa del agente consultas al DPO. El responsable decide si es necesario estudiarla y cuándo.
- **Problema bloqueante.** Exige evidencia técnica concreta de exposición o acceso no autorizado, daño a la información u otro impedimento crítico que haga inseguro o inviable continuar, según la sección 6 del Manual de planificación de desarrollos v1.2. Claude Code debe indicar qué se observa o reproduce, dónde, a quién afecta y por qué continuar mantendría o provocaría el problema. En ese caso detiene la planificación o el desarrollo y espera una decisión expresa antes de reanudar.

No bastan para declarar un bloqueo la existencia de datos personales, la ausencia de consentimiento cuando podría existir otra base jurídica, la duda sobre si un equipo debería acceder a un determinado dato ni la falta de información para pronunciarse sobre ello. **La incertidumbre no se convierte automáticamente en incidente ni en bloqueo.** Tampoco se considera autorización para continuar el mero hecho de posponer una cuestión cuando exista un bloqueo acreditado.

La incorporación, el aplazamiento o el descarte de una cuestión de Compliance corresponde al responsable del desarrollo, que solicitará el criterio del DPO u otras personas cuando sea necesario. Ninguna decisión del agente sustituye las obligaciones legales aplicables. **Si se identifica un incidente real en producción, se comunica por el procedimiento de incidentes correspondiente**, sin esperar a la siguiente versión ni tratarlo sólo como una tarea de backlog. Las decisiones de versiones anteriores se mantienen salvo cambio expreso del responsable.

## 9. Cierre de la especificación

Antes de cerrar el documento se hace la criba del backlog y el responsable del desarrollo decide qué sube a la versión.

1. Se repasan las cuestiones abiertas del backlog (hoja En curso) con su clasificación; las Pospuestas sólo se reabren si hay novedades, dependencia relevante o decisión del responsable. No se incorporan recomendaciones genéricas que no superaron el filtro de alta.
2. El responsable del desarrollo decide cuáles suben, por prioridad o porque encajan por tamaño y riesgo. Las que suben pasan a estado En especificación, con su versión prevista, y a la tabla de cambios con su ficha; el resto continúa en el backlog.
3. Se revisa el conjunto, incluidos los criterios de aceptación y las exclusiones cuando procedan. Si la suma de tamaños y riesgos hace dudar de que la versión siga siendo contenida, se recorta antes de cerrar y las recortadas vuelven a su estado anterior.
4. Se cierra el documento y el responsable del desarrollo se lo lleva a Claude Code para elaborar el plan de desarrollo.

## 10. Relación con el plan y con `CLAUDE.md`

Una vez cerrada, la especificación es documento de apoyo: la fuente principal de tareas de cada versión es su plan de desarrollo.

- Claude Code compara la especificación con el producto en el repositorio y elabora el plan a medida. De la especificación toma lo que necesita para ello.
- Durante la implementación trabaja desde el plan y consulta la especificación sólo cuando le haga falta como apoyo.
- `CLAUDE.md` se encarga de que la lectura de documentación no se detenga más de lo necesario donde no corresponde. El backlog es un libro aparte y no se lee entero para implementar: Claude Code trabaja desde el plan.
- `CLAUDE.md` recoge además, de forma resumida, las reglas que Claude Code debe tener presentes en cada sesión: nada entra sin decisión del responsable (sección 4); las recomendaciones genéricas no generan tareas; los hallazgos no se duplican; los avisos concretos no bloqueantes se gestionan sin ampliar la versión ni detener el trabajo; y los bloqueantes acreditados obligan a detenerlo hasta decisión expresa. Para Compliance se aplica la sección 8, coherente con el Manual de planificación de desarrollos v1.2.

## Anexo A. Plantilla del documento de especificación

Esqueleto para abrir la especificación de una versión. El documento tiene dos partes: las tareas pendientes no se copian, viven en el backlog del producto.

```markdown
# Especificación <producto> <versión>

<fecha> · <autor>

## 1. Planteamiento y reglas de trabajo
Situación del producto. Versión de la que se parte.
Reglas de entrada. Condiciones para el plan.
Backlog de partida: <libro y fecha de la criba>.

## 2. Cambios de la versión
| N.º | ID backlog | Tipo | Qué cambia | Problema que resuelve | Criterio de aceptación | Fuera de alcance (si procede) | Origen | Tamaño · Riesgo · Prioridad | Aclaración pendiente |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
```
