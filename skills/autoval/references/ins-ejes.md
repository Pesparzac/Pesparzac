# Los 8 ejes de evaluación

Cada eje se puntúa de forma independiente. No mezcles evidencias entre ejes (p. ej., un error de manejo de excepciones no es un problema de seguridad salvo que exponga algo sensible).

## Regla de alcance (aplica a los 8 ejes)

Antes de puntuar cualquier problema detectado, pregúntate: **¿el escenario en el que se manifiesta está dentro del alcance de uso declarado en el propósito?**

- **Sí, y no está gestionado** → cuenta como problema real, se puntúa con ⚠️/❌ normalmente.
- **No, o exige asumir un mal uso/caso no descrito en el propósito** → no se puntúa. Se anota en la sección "Observaciones fuera de alcance" del dossier, sin icono de veredicto, para que decida el humano si le importa.

Esta regla existe para evitar el sesgo típico de sobre-prevención: señalar como fallo cualquier cosa que "en teoría" podría pasar, sin acotarla contra el uso real previsto. Ejemplo: no validar que un CSV subido por usuarios externos no esté vacío → dentro de alcance, cuenta. No proteger contra overflow de buffer en un script que procesa listas internas de <100 elementos → fuera de alcance salvo que el propósito diga lo contrario.

## 1. Corrección funcional
¿El código/fórmulas hacen lo que el propósito declarado dice que deben hacer?
- Compara paso a paso la lógica con el propósito.
- Señala si hay lógica muerta, ramas que nunca se alcanzan, o un desajuste claro entre lo declarado y lo implementado.
- **Si la tecnología es una skill (SKILL.md):** comprueba "referencias huérfanas" — ficheros que el `SKILL.md` menciona (en `references/`, `scripts/`, `assets/`) pero que no existen o no se incluyen junto a la herramienta. Una referencia huérfana significa que la skill no puede hacer lo que dice que hace en cuanto alguien siga esa referencia: ❌ si el fichero ausente es necesario para el proceso que la skill describe (una plantilla, un script que manda ejecutar); ⚠️ si es accesorio —un ejemplo, un anexo— y la skill sigue siendo operativa sin él.
- ⚠️ si hay ambigüedad razonable; ❌ si hay una discrepancia clara y demostrable.

## 2. Errores y casos límite
¿Qué pasa con input vacío, nulo, fuera de rango, tipo incorrecto, o un recurso externo no disponible (archivo ausente, red caída, celda vacía) **dentro del alcance de uso declarado**?
- Busca bloques `try/except`, `On Error`, validaciones de tipo/rango, gestión de `#N/A`/`#REF!` en fórmulas.
- Su ausencia total ante un caso dentro de alcance es ❌; manejo parcial (cubre los casos obvios pero no todos) es ⚠️.
- Recuerda: casos que exigen asumir un uso fuera del propósito declarado no se puntúan aquí (ver "Regla de alcance" arriba).

## 3. Efectos secundarios y reversibilidad
¿Qué toca fuera de su input/output declarado? ¿Escribe archivos, borra datos, envía correos/peticiones, modifica hojas de cálculo externas?
- Idempotencia: ejecutar dos veces, ¿duplica registros, reenvía notificaciones, corrompe estado?
- ❌ si hay una operación destructiva sin confirmación/backup y sin ser idempotente. ⚠️ si el efecto secundario existe pero está controlado (logs, dry-run, confirmación).

## 4. Seguridad
- Credenciales/API keys hardcodeadas o en texto plano.
- Concatenación de input de usuario en comandos de sistema, SQL, o `eval`/`Application.Run` dinámico (inyección).
- Permisos solicitados más amplios de lo necesario (p.ej., acceso de escritura a todo el disco para leer un CSV).
- Dependencias de fuentes no verificadas.
- Cualquiera de los anteriores presente y explotable = ❌. Riesgo teórico pero de baja explotabilidad = ⚠️.

## 5. Mantenibilidad
- Nombres de variables/funciones claros, comentarios donde la lógica no es obvia, estructura modular razonable para el tamaño de la herramienta.
- No evalúes aquí verbosidad, duplicidad ni contradicciones internas — eso pertenece al eje 7 (Sobreingeniería y ruido de generación).

## 6. Dependencias y portabilidad
- Qué versión de lenguaje/librería/aplicación asume, y si eso está fijado (`requirements.txt`, versión de Excel, referencias VBA) o es implícito y frágil.
- ❌ si depende de algo obsoleto/sin soporte o de una ruta/entorno hardcodeado que rompe la portabilidad. ⚠️ si las dependencias existen pero no están documentadas/fijadas.

## 7. Sobreingeniería y ruido de generación
Eje calibrado para el caso de uso principal de esta skill: herramientas generadas por IA, donde estos defectos son especialmente frecuentes por la naturaleza iterativa/aditiva de la generación.

- **Exceso de líneas/verbosidad**: ¿el tamaño del código es proporcionado a la complejidad real del problema? Señala bloques que reimplementan algo que una función estándar de la librería/lenguaje ya resuelve, o lógica expandida innecesariamente en vez de reutilizada.
- **Complejidad innecesaria**: capas de abstracción, clases, parámetros de configuración o generalización especulativa que no tienen un caso de uso real dentro del propósito declarado (p. ej., un sistema de plugins para una tarea que solo se ejecuta de una forma).
- **Redundancia**: lógica duplicada o copiada-pegada con pequeñas variaciones en vez de una única función reutilizada; funciones distintas que hacen lo mismo.
- **Contradicciones internas**: un comentario o docstring que describe un comportamiento distinto al que implementa el código; restos de versiones anteriores (código muerto, ramas obsoletas) típicos de generación por sucesivas correcciones.
- Marca ❌ solo si el volumen o la complejidad no se justifica por el problema real — código muerto, funciones duplicadas con variaciones mínimas, o contradicciones claras entre lo que dice un comentario/docstring y lo que hace el código; ⚠️ si el ruido es notable pero cada bloque sigue siendo identificable y atribuible a una única versión coherente de la lógica. No penalices estructura extensa que sí está justificada por la complejidad real del propósito declarado.

## 8. Rendimiento y coste computacional
¿La herramienta consume más tiempo, memoria o llamadas a recursos externos de lo razonable para el volumen de datos que maneja dentro del alcance declarado?

- Señales detectables en análisis estático, sin necesidad de ejecutar la herramienta: bucles que iteran de forma fija cuando una condición de parada más ajustada (p. ej. un `while` con corte explícito) evitaría iteraciones innecesarias; fórmulas volátiles (`HOY()`, `ALEATORIO()`, `INDIRECTO()`...) aplicadas sobre rangos completos de columna en vez de al rango real de datos; formato condicional en Excel aplicado sobre rangos excesivos o de forma redundante entre reglas; llamadas a API dentro de un bucle sin agrupación por lotes ni límite de frecuencia; consultas repetidas que podrían resolverse en una sola.
- **Distinción con el eje 7:** el eje 7 evalúa si hay más código o complejidad de la necesaria por generación iterativa (verbosidad, redundancia, contradicciones entre versiones); este eje evalúa si ese código, tal y como está, es costoso de *ejecutar*. Son preguntas independientes: un bucle puede ser conciso y no redundante (eje 7 limpio) y aun así recorrer más elementos de los necesarios (eje 8 con hallazgo), o al revés, un patrón ineficiente que no proviene de ruido de generación sino de una elección de diseño puntual. Si el mismo fragmento incumple los dos, anótalo en ambos con su propia justificación, sin contarlo como un único hallazgo.
- **Calibración por volumen:** a diferencia de otros ejes, este depende de un dato que el código no siempre expone — cuántos datos maneja la herramienta en la práctica. Si el propósito declarado no lo precisa y el patrón detectado es ambiguo (intrascendente con pocos datos, severo con muchos), pregunta al usuario si puede aportar datos reales o realistas de volumen antes de cerrar el veredicto — p. ej., el calendario real de un servicio si es una plantilla de calendarios, o una muestra del tipo de datos que gestionaría si es una herramienta de gestión. Esto no es ejecutar la herramienta (el código sigue sin correrse): es contexto para dimensionar la severidad de un patrón ya detectado por lectura. Si no se puede obtener el dato, indícalo como suposición explícita en el dossier en vez de asumir en silencio un volumen pequeño o grande.
- ❌ si el patrón es claramente inadecuado para el volumen conocido o declarado, o degrada mal incluso con crecimiento moderado (p. ej. complejidad cuadrática sobre datos que previsiblemente crecerán). ⚠️ si el patrón es mejorable pero no compromete el uso dentro del volumen conocido/declarado, o si la severidad depende de un volumen que no se ha podido determinar ni preguntando al usuario.

## Mapa de módulos (arquitectura)

Reglas de agrupación para el segundo diagrama del dossier (ver `references/tlp-dossier.md`):

- **Máximo 8 agrupaciones visibles.** Cada una es un módulo/fichero individual, o un grupo de módulos afines por propósito cuando hay muchos del mismo tipo (p. ej. "módulos de validación (4)" en vez de cuatro subgraphs sueltos). Superado el límite, agrupa por propósito o capa — nunca recortes sin más.
- **Máximo 5 nodos internos por agrupación**: solo funciones/procedimientos/fórmulas que un mantenedor necesitaría ver para orientarse — puntos de entrada, transformaciones centrales al propósito, ramas de decisión relevantes. Los helpers triviales (wrappers, getters, formateo) no se dibujan; si sobran, se resumen en un nodo "resto de funciones auxiliares (N)".
- **Fuentes de datos y sistemas externos** (ficheros, APIs, bases de datos, hojas externas) van fuera de las agrupaciones. Si hay varias del mismo tipo, se agrupan igual que los módulos ("ficheros de configuración (3)").
- El criterio de agrupación es a discreción de quien analiza, pero debe quedar explícito en el nombre del grupo — nunca una agrupación muda tipo "otros".
