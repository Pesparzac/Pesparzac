# Manual de planificación de desarrollos

[Índice](../README.md) · [English](en.md)

Pablo Esparza · v1.2 · 20 de octubre de 2026

Una especificación aprobada deja preguntas abiertas. ¿Cuánto costará cada bloque? ¿Qué puede esperar y qué obliga a parar? Uso el plan para dejar esas decisiones por escrito antes de que el agente empiece a programar.

Véase también el [manual de especificación y evolución de productos](../product-specification/es.md).

## 1. Objeto y alcance

Este manual define cómo se planifica, se implementa y se cierra una versión de un producto una vez cerrada su especificación, para que la versión llegue contenida, probada y sin sorpresas.

Se aplica a productos de tamaño medio o grande. El plan de desarrollo es el documento con el que trabaja Claude Code: traduce la especificación en bloques de trabajo, pruebas y puntos de control, y es la fuente principal de tareas de la versión.

**Qué cubre.** El plan de desarrollo y su validación, la estimación de coste (tiempo y consumo de créditos de cada bloque), la implementación por bloques, los avisos que surgen durante ella, las pruebas y sus checkpoints, y el cierre de la versión.

**Qué no cubre.** La especificación: cómo se recogen las cuestiones en el backlog, cómo se decide qué entra y cómo se cierra el documento. Eso está en el Manual de elaboración de documentos de especificación y evolución de productos. La especificación dice qué se hace y por qué; el plan dice cómo, con qué pruebas y a qué coste. Los dos manuales se leen juntos.

## 2. El plan de desarrollo

Claude Code elabora el plan comparando la especificación con el producto en el repositorio, y el responsable del desarrollo lo valida (sección 3). Es un documento a medida de cada versión, corto y ejecutable.

El plan fija, como mínimo:

- **Bloques de trabajo,** en orden. Cada uno indica los cambios de la especificación que cubre (N.º e ID del backlog), su alcance, su tamaño, su riesgo y su coste estimado.
- **Pruebas.** Qué se prueba en cada bloque y en qué checkpoints se pasa la batería completa (sección 7).
- **Base de datos.** Cambios de esquema y de datos guardados, y cómo se migran.
- **Roles y permisos.** Qué roles se tocan y cómo se comprueba.
- **Vuelta atrás.** Cómo se deshace la versión si algo falla tras desplegarla, base de datos incluida.
- **Estimación de coste.** Tiempo y consumo de créditos de cada bloque, y la tolerancia admitida (sección 4).
- **Pendientes de terceros.** Qué necesita validación del departamento usuario del producto, del DPO o de otra persona antes de implementar o desplegar.

Lo que la especificación no fija (pruebas, base de datos, roles y vuelta atrás) lo define el plan. El plan no añade cuestiones que no estén en la especificación: si al compararla con el producto descubre algo que no encaja, lo comunica con el formato de avisos (sección 6) y no lo resuelve por su cuenta. Si el hallazgo es bloqueante, la planificación o el desarrollo se detienen hasta que el responsable decida cómo proceder.

El plan es la fuente principal de tareas. Claude Code trabaja desde él y consulta la especificación sólo como apoyo; el backlog no se lee entero para implementar.

## 3. Validación del plan

Sólo el responsable del desarrollo valida el plan. No hace falta ningún otro paso de aprobación, ni dentro ni fuera del equipo de desarrollo: ningún agente ni informe sustituye su validación y ningún bloque empieza sin ella.

- Claude Code entrega el plan completo y señala al inicio qué partes requieren una decisión o una validación de terceros (departamento usuario, DPO u otros), para que el responsable del desarrollo decida si las recaba antes de empezar o las deja para un checkpoint.
- El responsable del desarrollo puede validar el plan entero, validarlo con cambios o devolverlo. Lo que quita del plan permanece en el backlog.
- Un plan validado no se amplía por iniciativa de Claude Code. Si hay que cambiarlo (un bloque que no cabe, una dependencia nueva), el cambio se comunica con el formato de avisos (sección 6) y entra en vigor cuando el responsable del desarrollo lo decide.
- Las decisiones de versiones anteriores se mantienen: el plan no revierte nada ya implementado salvo que el responsable del desarrollo lo indique.

## 4. Estimación de coste

El plan estima el coste de cada bloque en tiempo y en consumo de créditos. Es una estimación de referencia, no un compromiso cerrado: puede revisarse puntualmente durante la implementación y se compara con lo real para detectar pronto que la versión se desborda y decidir con tiempo, sin cortar el trabajo a mitad de un bloque.

| Qué se estima | Cómo se expresa | Cuándo se revisa |
| --- | --- | --- |
| Tiempo | Duración prevista de cada bloque, con sus pruebas acotadas, y de cada batería completa | Al cerrar cada bloque y en cada checkpoint (sección 7) |
| Consumo | Créditos de la cuenta previstos por bloque y en total | Al cerrar cada bloque y en cada checkpoint |

- Claude Code propone la estimación en el plan y el responsable del desarrollo la valida con él (sección 3). Ahí fija también la tolerancia: la desviación admitida antes de avisar.
- En cada checkpoint Claude Code reestima lo que falta a la vista de lo gastado y lo compara con la estimación inicial, en una línea: gastado, previsto para lo que queda y desviación total.
- Una reestimación dentro de la tolerancia se anota y no requiere decisión. Fuera de ella, Claude Code avisa con el formato de la sección 6 y el responsable del desarrollo decide: continuar, recortar (lo recortado vuelve al backlog) o aplazar un bloque.
- La estimación inicial no se sobrescribe: se conserva junto a las reestimaciones, para comparar al cierre la estimación con el coste real y afinar las siguientes versiones.
- Superar la tolerancia sin avisar es un fallo del proceso, no del producto.

## 5. Implementación por bloques

Claude Code implementa los bloques en el orden del plan. Cada bloque se cierra entero antes de empezar el siguiente.

- Un bloque termina cuando sus cambios están hechos y sus pruebas acotadas pasan (sección 7). Los fallos ordinarios de las pruebas de ese bloque se corrigen dentro de su alcance. Si se detecta un problema bloqueante, se detiene el desarrollo y se avisa (sección 6); no se arrastra al siguiente bloque en silencio.
- La versión es contenida: sólo se implementa lo que está en el plan validado. Lo que surge se comunica (sección 6) y no se incorpora sin decisión del responsable del desarrollo.
- La versión se despliega una sola vez, completa. No hay mini-despliegues intermedios ni un carril aparte para necesidades urgentes: lo urgente se anota en el backlog y el responsable del desarrollo decide si cambia la versión en curso o entra en la siguiente. Si se trata de un problema bloqueante, prevalece la detención inmediata de la sección 6.
- Nada de lo implementado en versiones anteriores se revierte salvo decisión explícita del responsable del desarrollo.
- Los cambios de base de datos y de roles siguen lo que fija el plan, y su vuelta atrás queda probada antes del despliegue.

## 6. Avisos durante la planificación y la implementación

Lo que surge durante la planificación o la implementación (un error, una dependencia, una mejora evidente, un riesgo) se comunica al responsable del desarrollo cuando constituye una cuestión concreta y accionable. Claude Code no la resuelve por su cuenta ni amplía el plan sin autorización. Antes de emitir un aviso, comprueba que no esté ya recogido y distingue entre avisos **no bloqueantes** y **bloqueantes**.

**Aviso no bloqueante.** Es una mejora opcional, una recomendación, una duda sobre el funcionamiento o un problema que no exige detener el trabajo previsto. Se registra en el backlog si es concreto, relevante y no está duplicado; Claude Code continúa con el plan sin incorporarlo. Que una cuestión tenga prioridad alta o riesgo alto en el backlog no la convierte, por sí solo, en bloqueante.

**Aviso bloqueante.** Es un defecto o incidente respaldado por hechos concretos que hace inseguro o inviable seguir ejecutando el plan sin una decisión previa. Se considera bloqueante cuando se verifica al menos una de estas situaciones:

- **Exposición o acceso no autorizado:** hay evidencia de que datos, funciones o credenciales protegidas están accesibles a personas no autorizadas, o de que los cambios previstos permitirán reproduciblemente ese acceso al desplegarse.
- **Daño a la información:** se ha producido, o una operación prevista provocará de manera demostrable, pérdida, alteración o corrupción de datos que no esté controlada por el plan y sus medidas de recuperación.
- **Impedimento técnico crítico:** no es posible continuar o verificar con seguridad una operación crítica prevista (por ejemplo, una migración de datos sin recuperación fiable).

**No constituyen bloqueo por sí solos** el tratamiento de datos personales, la posibilidad abstracta de un incumplimiento, la ausencia de consentimiento cuando puede existir otra base jurídica, una recomendación de minimización, una duda sobre si un rol debería ver un dato o una alternativa de diseño más restrictiva. La falta de información para valorar estas cuestiones tampoco convierte automáticamente el aviso en bloqueante. Se explican como dudas o recomendaciones, con su gravedad proporcionada, y se gestionan sin detener el desarrollo. Sólo se eleva a bloqueo cuando aparece evidencia suficiente de alguna de las situaciones anteriores; no basta calificar el riesgo como «grave» o «crítico».

**Para justificar un bloqueo, Claude Code debe indicar qué comportamiento se ha observado o reproducido, dónde ocurre, a quién afecta y por qué continuar provocaría o mantendría el problema.** Si no puede identificar esos elementos, no declara un bloqueo basándose únicamente en hipótesis. La sección 8 concreta este criterio para Compliance.

**Ante un aviso bloqueante, Claude Code detiene inmediatamente el desarrollo de la versión:** no sigue con el bloque en curso, no comienza otro ni despliega. Comunica el motivo y las evidencias; no corrige el problema por iniciativa propia. En caso de incidente real en producción, lo comunica además como incidente de seguridad para activar el procedimiento correspondiente, sin sustituirlo por una tarea de backlog.

Cada aviso son pocas líneas, con estos campos:

| Campo | Contenido |
| --- | --- |
| Qué surge | La necesidad o el problema, en una o dos frases |
| Resultado esperado | Qué quedaría resuelto si se aborda |
| Tamaño · Riesgo · Prioridad | Clasificación del Manual de elaboración de documentos de especificación y evolución de productos (sección 6) |
| Efecto en el plan | Bloques afectados y efecto en la estimación de coste (sección 4) |
| Tipo | Bug, Petición, Mejora técnica, Mejora de funcionalidad o Compliance |
| Carácter | Bloqueante o No bloqueante; si es bloqueante, evidencia concreta y causa de la detención |

El responsable del desarrollo decide en uno de tres sentidos:

1. **Entra en la versión.** El plan se ajusta y se valida el cambio (sección 3).
2. **Va al backlog.** Se anota con origen Desarrollo y su clasificación, para la criba de una versión posterior.
3. **Se descarta,** con su motivo.

Para los avisos **no bloqueantes**, mientras no haya decisión, el aviso queda registrado si procede y el desarrollo continúa. Para los **bloqueantes**, la decisión es necesaria antes de reanudar: el responsable indica si se corrige en la versión, si se suspende el trabajo o si puede continuarse porque la causa se ha descartado o ha quedado suficientemente contenida. Posponer o descartar el aviso no autoriza por sí solo a continuar si persiste la causa del bloqueo. La decisión y la autorización para reanudar quedan documentadas en el aviso.

Los avisos de Compliance, incluida la protección de datos, siguen además la sección 8.

## 7. Pruebas y checkpoints

Las pruebas se reparten en dos niveles, para no pagar una batería completa cada vez que se toca algo.

| Nivel | Qué es | Cuándo se pasa |
| --- | --- | --- |
| Pruebas acotadas | Las del área que toca el bloque, más las que protegen lo que podría romper | Al cerrar cada bloque |
| Batería completa | Todas las pruebas del producto. Puede durar desde decenas de minutos hasta más de una hora | Sólo en los checkpoints del plan |

- **No se pasa ninguna batería completa al empezar.** El punto de partida es el resultado de la batería final de la versión anterior, recogido en su nota de versión (sección 9). En los primeros bloques sólo se pasan las pruebas acotadas.
- El plan fija los checkpoints, cada uno después de un bloque concreto, y la duración prevista de su batería. El último, justo antes del despliegue, es obligatorio; los intermedios se añaden sólo tras bloques de riesgo alto o que tocan datos guardados, roles o permisos. Por ejemplo, una versión de seis bloques podría tener un checkpoint tras el bloque más arriesgado y otro tras el sexto, antes de desplegar.
- La duración de cada batería se mide al ejecutarla y se anota en el plan, para ajustar la estimación de coste de las siguientes versiones (sección 4).
- En cada checkpoint Claude Code informa en pocas líneas: qué se ha ejecutado, qué ha fallado, qué no se ha podido ejecutar y la comparación con la estimación de coste.
- Los fallos ordinarios que afectan al bloque se corrigen dentro de su alcance. Si el fallo constituye un problema bloqueante, se detiene el desarrollo y se solicita una decisión antes de continuar (sección 6).
- Una prueba no ejecutada no se da por buena: se anota como pendiente en la nota de versión y en el backlog. Si impide verificar un aspecto crítico para la seguridad, los datos o el funcionamiento de la versión, se trata como aviso bloqueante (sección 6).

## 8. Compliance, incluida la protección de datos

El tratamiento de datos personales forma parte normal del funcionamiento de muchos productos y **no es, por sí solo, un hallazgo de Compliance**. Claude Code no debe convertir automáticamente recomendaciones de prudencia, hipótesis de incumplimiento o dudas sobre la conveniencia de un acceso en nuevos requisitos. La identificación de un problema exige señalar el comportamiento concreto y su posible efecto, distinguiendo hechos comprobados de hipótesis.

- **Observación general o recomendación sin problema identificado.** No se abre un aviso ni una entrada en el backlog por la mera existencia de datos personales, por alternativas más restrictivas o por recomendaciones genéricas de buenas prácticas. Tampoco se duplican cuestiones ya registradas.
- **Cuestión concreta no bloqueante.** Si existe una duda razonable sobre legitimación, necesidad de acceso, minimización o interpretación normativa, se comunica brevemente con el contexto y la gravedad proporcionada, y se registra una sola vez en el backlog cuando sea accionable. Claude Code continúa con el plan; no introduce código, controles adicionales ni nuevas exigencias, y no solicita por su cuenta consultas al DPO. El responsable decide si corresponde estudiarla y cuándo.
- **Problema bloqueante.** Sólo se aplica el bloqueo si hay evidencia técnica de exposición o acceso no autorizado, daño a la información u otro impedimento crítico, conforme a los supuestos de la sección 6. Por ejemplo, que un usuario sin autorización pueda consultar datos privados de otros mediante una ruta reproducible, o que una funcionalidad prevista vaya a publicar información privada fuera de sus destinatarios autorizados. En ese caso se detiene el desarrollo y se informa con evidencias para que el responsable decida antes de reanudar.

**La gravedad normativa y la obligación de detener el desarrollo son cuestiones distintas.** Un posible incumplimiento puede merecer análisis o consulta al DPO sin constituir un bloqueo técnico. Del mismo modo, la falta de una decisión normativa no es una prueba de acceso no autorizado. Ante incertidumbre, Claude Code expresa qué desconoce, evita afirmaciones categóricas y no transforma la duda en un incidente grave.

La incorporación, el aplazamiento o el descarte de cuestiones de Compliance corresponde al responsable del desarrollo, que recaba el criterio del DPO u otras personas cuando lo considere necesario. Si se detecta un incidente real que implique datos personales, se comunica por el procedimiento de incidentes que corresponda; la clasificación del backlog no sustituye la gestión del incidente ni las obligaciones legales de evaluación y, en su caso, notificación.

## 9. Cierre de la versión

El cierre es corto y se documenta en dos ficheros: la nota de versión y el readme.txt. No repiten la especificación ni el plan: sólo recogen lo que cambió respecto a ellos.

1. **Nota de versión.** Una página con: qué se implementó (N.º e ID del backlog), desviaciones respecto a la especificación, pruebas ejecutadas y no ejecutadas (con el resultado de la última batería completa, que es el punto de partida de la versión siguiente), estimación de coste inicial frente a coste real, avisos pendientes de decisión, bloqueos surgidos y cómo se resolvieron, y Compliance registrado.
2. **readme.txt.** Documentación de referencia del producto, que viaja con él. Se actualiza en cada versión con lo que esta cambia, incluido su registro de cambios.

Al cerrar se actualiza el backlog (sección 5 del Manual de elaboración de documentos de especificación y evolución de productos):

- Lo implementado pasa a la hoja Implementadas con la versión.
- Lo descartado pasa a Descartadas con su motivo.
- Lo que no se resolvió, los avisos y las pruebas no ejecutadas siguen en En curso con su ID, listos para la siguiente criba.

No se despliega ni se da por cerrada una versión con un bloqueo sin resolver o sin una decisión documentada que permita continuar de forma segura (sección 6).

El responsable del desarrollo da por cerrada la versión. Una versión cerrada no se reabre: lo que falte es una cuestión del backlog.

## 10. Relación con la especificación y con `CLAUDE.md`

Una vez validado el plan, la especificación queda como documento de apoyo y el plan como fuente principal de tareas.

- Claude Code trabaja desde el plan y consulta la especificación sólo cuando le haga falta.
- El backlog es un libro aparte: se actualiza al cerrar y no se lee entero para implementar.
- `CLAUDE.md` recoge, de forma resumida, las reglas que Claude Code debe tener presentes en cada sesión: nada entra sin decisión del responsable del desarrollo; el plan sólo lo valida él; las recomendaciones genéricas no generan avisos ni backlog; los avisos no bloqueantes concretos se registran una sola vez y el trabajo continúa sin incorporarlos; sólo un problema respaldado por evidencias técnicas según la sección 6 detiene el desarrollo hasta una decisión expresa; la batería completa sólo se pasa en los checkpoints del plan; y los avisos de Compliance, incluida la protección de datos, se registran sin implementarse por iniciativa del agente (sección 8).

## Anexo A. Plantilla del plan de desarrollo

Esqueleto para abrir el plan de una versión. Claude Code lo rellena y el responsable del desarrollo lo valida.

```markdown
# Plan de desarrollo <producto> <versión>

<fecha> · <autor>

## 1. Alcance
Especificación de partida: <documento y versión>.
Cambios cubiertos: <N.º e ID del backlog>.
Pendientes de terceros: <qué y de quién>.

## 2. Bloques
| Bloque | Cambios (N.º · ID) | Alcance | Tamaño · Riesgo | Coste estimado (tiempo · créditos) |
| --- | --- | --- | --- | --- |

## 3. Pruebas y checkpoints
Punto de partida: <resultado de la batería final de la versión anterior>.
| Checkpoint | Después del bloque | Batería | Duración prevista |
| --- | --- | --- | --- |

## 4. Base de datos y roles
Cambios de esquema y de datos. Roles y permisos afectados.

## 5. Vuelta atrás
Cómo se deshace la versión, base de datos incluida.

## 6. Estimación de coste
| Concepto | Estimación inicial | Tolerancia |
| --- | --- | --- |
| Tiempo | | |
| Consumo (créditos) | | |
```

## Anexo B. Plantilla del aviso durante la implementación

```markdown
Aviso <n.º> · <producto> <versión> · <fecha>
Qué surge: <una o dos frases>
Resultado esperado: <qué quedaría resuelto>
Tamaño · Riesgo · Prioridad: <S|M|L> · <Bajo|Medio|Alto> · <Alta|Media|Baja>
Efecto en el plan: <bloques y estimación de coste>
Tipo: <Bug|Petición|Mejora técnica|Mejora de funcionalidad|Compliance>
Carácter: <Bloqueante|No bloqueante> · <evidencia técnica y operación afectada, si es bloqueante>
Decisión: <pendiente | entra | backlog | descartado> · <motivo y autorización para reanudar, si había bloqueo>
```
