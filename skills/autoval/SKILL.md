---
name: "autoval"
description: Audita y valida herramientas de automatización (scripts, macros/VBA, hojas de cálculo con fórmulas complejas, skills de Claude, flujos no-code y plugins de WordPress) mediante análisis estático, con dossier técnico y veredicto. Úsala solo cuando se nombre explícitamente Autoval, por ejemplo «Autoval» o «Analizar con autoval». No la uses para peticiones genéricas de revisar, auditar o validar si no se menciona Autoval.
---

# AutoVal — Validador de herramientas de automatización

Analiza estáticamente cualquier herramienta de automatización y produce (1) un dossier técnico y (2) un veredicto de aprobación. **No ejecuta la herramienta bajo análisis** — todo el juicio se basa en lectura del código/estructura, nunca en correrlo.

**Alcance principal:** pensada especialmente para herramientas generadas por IA (código, macros, flujos), donde son frecuentes defectos como sobreingeniería, verbosidad o contradicciones internas fruto de la generación iterativa. Es aplicable a herramientas de origen humano, pero el eje 7 (ver abajo) está calibrado para ese caso de uso principal.

## Invocación

La skill solo se usa cuando se nombra Autoval. La petición decide qué se hace:

| Petición | Qué hace |
|---|---|
| «Autoval» o «Analizar con autoval» | Proceso completo y dossier. No escribe en la herramienta. |

## Proceso

1. **Recibir input**: la herramienta (código, fichero, o su contenido) + una descripción de su propósito declarado por quien la pide. **Si falta el propósito y no es posible obtenerlo de la herramienta a analizar** (a través de comentarios de código, introducción en el `SKILL.md`, etc.), **pregúntalo** — sin saber "qué debería hacer" no se puede juzgar si "hace lo correcto". Cuando el propósito se deduzca de la propia herramienta en vez de declararlo quien la pide, dilo en el dossier como suposición explícita, citando de dónde sale: un propósito inferido del contenido debilita el eje 1 (se estaría contrastando el código contra su propia documentación) y desactiva la parte del eje 7 que busca contradicciones entre lo que dice un comentario y lo que hace el código. Si esa debilidad afecta a algún hallazgo, pide confirmación del propósito antes de cerrar el veredicto. Cuando el propósito fije un valor que el código usa como constante de validación (una longitud máxima, un formato, un rango), pide un par de ejemplos reales antes de darlo por bueno: si la especificación está equivocada, el código la cumple perfectamente y el análisis no detecta nada. Si el archivo no puede leerse (corrupto, formato dañado, encoding roto), no continúes con el análisis normal: genera un dossier mínimo que documente el problema de lectura, marca cada eje como N/A y el veredicto global como NO_APROBADO — no se puede validar lo que no se puede leer.
2. **Identificar tecnología**: lenguaje/formato (Python, JS, VBA, fórmulas de Excel, SKILL.md, JSON de flujo no-code, etc.). Esto determina cómo leer el archivo.

   **Perfil WordPress.** Si la raíz de la carpeta contiene un `.php` con la cabecera `Plugin Name:` (plugin) o un `style.css` con la cabecera `Theme Name:` (tema), es un componente de WordPress: lee `references/ins-perfil-wp.md` antes de seguir y aplícalo en todos los pasos que quedan (entradas y ZIP limpio, barrido automático, subcomprobaciones y bloqueantes por eje, inventarios, revisión incremental). El dossier sigue `references/tlp-dossier-wp.md`. Con cualquier otra tecnología, ignora el perfil.
3. **Evaluar los 8 ejes** (ver `references/ins-ejes.md` para las instrucciones detalladas de cada uno con ejemplos). Para cada eje, asigna un veredicto discreto — ✅ / ⚠️ / ❌ / N/A — con una justificación de una línea basada en evidencia concreta del código (cita la línea o fragmento relevante, no una impresión general). **Regla de alcance, aplica a los 8 ejes**: un problema solo puntúa si el escenario en el que se manifiesta está dentro del alcance de uso declarado en el propósito. Si exige asumir un mal uso o un caso no descrito en el propósito, no lo puntúes — anótalo sin veredicto en "Observaciones fuera de alcance" (ver `references/tlp-dossier.md`) para que decida el humano:
   - Corrección funcional
   - Errores y casos límite
   - Efectos secundarios y reversibilidad
   - Seguridad
   - Mantenibilidad
   - Dependencias y portabilidad
   - Sobreingeniería y ruido de generación
   - Rendimiento y coste computacional
4. **Calcular el veredicto global** con la regla de corte fija (no discrecional):
   - **NO_APROBADO**: cualquier ❌ en *Seguridad* o en *Efectos secundarios y reversibilidad*.
   - **APROBADO_CON_RESERVAS**: cualquier ❌ en el resto de ejes, o ≥2 ⚠️ en total.
   - **APROBADO**: sin ❌ y ≤1 ⚠️.

   Excepción única, ya fijada en el paso 1: un archivo que no se puede leer es NO_APROBADO aunque no haya ningún ❌ —todos los ejes quedan N/A—, porque no se puede validar lo que no se puede leer. Fuera de ese caso, la regla no admite matices.
5. **Generar el dossier** (plantilla completa en `references/tlp-dossier.md`), incluyendo los dos diagramas Mermaid: **Flujo** (qué pasa cuando se ejecuta) y **Mapa de módulos** (cómo está organizado el código — módulos, funciones clave, fuentes de datos; reglas de agrupación en `references/ins-ejes.md`).
6. **Entregar**: el dossier en la propia conversación y ofrecer la generación de un fichero. Si el usuario acepta, pregunta si lo quiere en Markdown (preferido) o PDF. Markdown es el preferido porque conserva los dos diagramas Mermaid tal cual; para PDF hay que rasterizarlos antes (p. ej. con `mermaid-cli`) o saldrán como dos bloques de código sin dibujar.

## Principios que no deben romperse

- **Estático, nunca ejecución.** No corras el script, no abras el Excel con una app que evalúe fórmulas, no invoques la skill que estás analizando. Si necesitas saber qué haría con un input concreto, razónalo leyendo el código. Las herramientas que solo leen el código sí se pueden usar: comprobadores de sintaxis (`php -l`), analizadores como PHP_CodeSniffer, `diff`, `grep` y los scripts de esta skill.
- **El análisis no toca el archivo del usuario.** El dossier se entrega siempre sin pedir permiso, porque no modifica nada del usuario.
- **Evidencia, no impresión.** Cada veredicto de eje debe apoyarse en algo señalable del contenido analizado (una línea, una fórmula, una ausencia constatada de manejo de errores). "Parece razonable" no es una justificación válida. Antes de dar un eje por bueno, descarta explícitamente estas racionalizaciones si aparecen en tu propio razonamiento — son disciplina interna, nunca deben aparecer en el dossier: *"ya entiendo la lógica general"* (sin haber mirado los casos límite), *"esta función/paso es simple, no hace falta profundizar"*, *"la llamada a la API/librería externa seguro que está bien"*, *"reconozco este nombre/marca por algo externo al propio análisis"* (cualquier asociación de un nombre, marca o entidad con conocimiento externo al fichero analizado no cuenta como evidencia; si cambiaría la severidad de un hallazgo, decláralo como suposición explícita en el dossier en vez de aplicarla en silencio).
- **La regla de corte del veredicto global es fija.** No la reinterpretes caso a caso aunque el resultado te parezca severo o laxo — si crees que la regla necesita cambiar, dilo al usuario en vez de saltártela.
- **Formato del dossier fijo, sin narrativa añadida.** Nada de prosa extensa fuera de la plantilla — la ficha técnica debe poder leerse en menos de dos minutos.

## Referencias

- `references/ins-ejes.md` — Instrucciones detalladas de los 8 ejes: qué comprobar y ejemplos de veredicto por tecnología.
- `references/tlp-dossier.md` — Plantilla exacta del dossier (incluye ejemplo de diagrama Mermaid).
- `references/ins-perfil-wp.md` y `references/tlp-dossier-wp.md` — Perfil WordPress: solo se cargan cuando la herramienta es un plugin o un tema de WordPress. Usa `scripts/inventario_wp.py`, `scripts/diferencias_wp.py`, `scripts/preparar_wp.sh`, `scripts/barrido_wp.py` y `assets/phpcs.xml`.
- `assets/phpcs/` — PHP_CodeSniffer y los estándares del barrido en un solo archivo (`herramientas.tar.gz`, con versiones fijadas, licencias y hashes), que `preparar_wp.sh` descomprime en una carpeta temporal. Versiones y procedimiento de actualización en `assets/phpcs/VERSIONES.md`. Se ejecutan, no se leen.
