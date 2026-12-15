# Perfil WordPress

Se aplica cuando la herramienta es un plugin de WordPress (la raíz de la carpeta contiene un `.php` con la cabecera `Plugin Name:`) o un tema (`style.css` con la cabecera `Theme Name:`). Completa el proceso de `SKILL.md`, no lo sustituye. Los 8 ejes, la regla de corte, la regla de alcance y los principios siguen iguales. Este perfil añade subcomprobaciones obligatorias en cada eje, una lista de bloqueantes, dos inventarios, el barrido automático y la revisión incremental.

Las normas que se verifican están en el *Manual de elaboración de plugins de WordPress* (en adelante, *Manual*), la configuración común de los sitios y el manual de acceso de emergencia. Si hay acceso a estos documentos, léelos antes de evaluar. Mandan sobre este resumen si se contradicen.

## Papel del plugin

El papel del componente decide qué se evalúa:

| Papel | Evaluación |
|---|---|
| Plugin de herramienta (`app-<herramienta>`) | 8 ejes completos y toda la lista del *Manual* |
| `plugin de integración` | 8 ejes completos. Su propósito es justo lo que el *Manual* prohíbe a las herramientas (autenticación, llamadas a Graph, filtro de correo), así que esos puntos se juzgan contra su propósito declarado, por la regla de alcance, y no se marcan como incumplimiento del *Manual* |
| `control de integridad` | 8 ejes completos. Su propósito es el control de integridad del site: instalación, activación y carga de plugins y del tema. Bloquear, filtrar plugins y responder 503 se juzgan contra ese propósito declarado. Los puntos del *Manual* que no aplican a un mu-plugin (`uninstall.php`, migraciones, activación) quedan N/A. |
| Tema mínimo propio | 8 ejes completos. Solo `style.css` e `index.php`, sin `functions.php`. Los puntos del *Manual* propios de plugins quedan N/A |

## Entradas

| Tipo de revisión | Necesita |
|---|---|
| Completa | ZIP de producción, nota de versión (se pide; ver abajo), ficha de la herramienta |
| Incremental | Lo anterior, más el ZIP, la nota de versión y el dossier de la versión anterior |

- **Nota de versión: pídela una vez, pero no es obligatoria.** El formato está en el *Manual*, sección *Entrega de versiones*. Si después de pedirla no llega, se hace una **revisión completa como producto nuevo**:
  - No hay revisión incremental ni se hereda nada del dossier anterior, aunque se haya aportado.
  - El propósito sale de la ficha o, si tampoco la hay, del propio plugin (cabecera, `readme.txt`, comentarios), como suposición explícita (`SKILL.md`, paso 1).
  - En el eje 1, la subcomprobación de cambios de la nota queda N/A; las migraciones se contrastan con el código y el `readme`.
  - En el eje 6, la subcomprobación de pruebas en MySQL/MariaDB queda N/A y la prueba pasa al anexo F.
  - El dossier lo dice en *Tipo de revisión* («Completa — sin nota de versión: producto nuevo») y en el *Sumario*.
- **Ficha de la herramienta:** propósito, roles y permisos, datos personales que guarda, quién los ve y retención. Si no existe, pídela. En `plugin de integración` hace de ficha la sección *Propósito declarado* de su nota; sin nota, se aplica lo anterior.
- **Volumen real** (personas usuarias, registros, correos al día): hace falta para el eje 8. Si la ficha no lo dice, pregúntalo.

## Comprobación previa: ZIP limpio

Antes de evaluar nada, extrae el ZIP en una carpeta temporal y comprueba:

1. En la raíz hay **una única carpeta** con el nombre del plugin, sin archivos sueltos al lado.
2. No hay `__MACOSX`, `.git`, `node_modules`, `.DS_Store`, `__pycache__`, `*.pyc`, `*.skill` ni enlaces simbólicos.
3. No hay `data/` de ejemplo (`data/demo.json` o similar).

Si no cumple, **no se evalúa**: se devuelve diciendo qué sobra o qué falta. No se limpia por cuenta propia, porque el ZIP que se evalúa tiene que ser el que se despliega.

## Principio estático, ampliado

- **Permitido:** leer el código; `php -l`; PHP_CodeSniffer con WordPress Coding Standards; PHPCompatibilityWP; `diff`; `grep`; los scripts de la skill, que solo leen archivos.
- **Prohibido:** ejecutar el plugin, cargar WordPress o hacer peticiones a un site.

## Barrido automático

Las herramientas van incluidas en la skill, en un solo archivo (`assets/phpcs/herramientas.tar.gz`, porque la subida de skills limita el número de ficheros), con versiones y hashes fijados (`assets/phpcs/VERSIONES.md`). No hacen falta Composer ni dominios nuevos.

```bash
bash <skill>/scripts/preparar_wp.sh                 # una vez por conversación; debe imprimir LISTO (la línea siguiente da las versiones)
python <skill>/scripts/barrido_wp.py <carpeta>      # php -l y phpcs con assets/phpcs.xml, resumido
```

- `preparar_wp.sh` instala `php-cli` con `apt` si falta, comprueba PHP ≥ 7.4 y sus extensiones, verifica el hash del archivo, lo descomprime en una carpeta temporal (`/tmp/autoval-phpcs-<hash>`), verifica cada archivo extraído y comprueba que phpcs ve los estándares. Si ya estaba descomprimido y verificado, lo reutiliza. Su última línea da la versión de PHP y la de cada herramienta: va tal cual al anexo D.
- `barrido_wp.py` agrupa los resultados por regla, con un mensaje de ejemplo y todas las ubicaciones (`archivo: línea`, `línea×n` si una línea tiene varios). Separa los que hay que clasificar de los informativos y avisa si phpcs tuvo errores internos. `--crudo barrido.json` guarda el JSON completo de phpcs, por si hace falta el mensaje exacto de una línea.
- PHP no queda fijado: es el del entorno. Por eso se anota su versión.

**Clasificación.** Revisa cada resultado de `WordPress.Security.*`, `WordPress.DB.*`, `Squiz.PHP.Eval`, `WordPress.PHP.*` y `PHPCompatibility*`:

- **Confirmado:** pasa a su eje con la evidencia (archivo:línea).
- **Falso positivo:** una línea con el motivo (p. ej. «se escapa en la función que llama», «valor de una lista blanca»).

Los de `WordPress.WP.AlternativeFunctions` son informativos: se cuentan, pero no puntúan salvo que revelen algo de otro eje. Si hay muchos resultados iguales, se pueden agrupar por sniff y motivo, siempre que cada línea quede cubierta por un grupo. El anexo D da el recuento de cada tipo y la lista de confirmados.

**Sin herramientas no hay cobertura completa.** Si `preparar_wp.sh` no imprime LISTO (falla `apt`, no coinciden los hashes…) o `barrido_wp.py` sale con 3, el dossier lo dice en el anexo D y en la justificación de Seguridad, y **Seguridad no puede ser ✅** (como mucho ⚠️). `php -l` sí se ejecuta siempre que haya PHP.

## Los 8 ejes en el perfil WordPress

Cada eje se puntúa con el **peor resultado de sus subcomprobaciones**. La regla de corte global no cambia (`SKILL.md`, paso 4).

### 1. Corrección funcional
- Cada cambio de la nota de versión, contrastado con el código.
- El propósito y los roles, contrastados con la ficha.
- Las migraciones hacen lo que dice la nota: versión de esquema propia, `dbDelta` correcto, ejecución en `plugins_loaded`.

### 2. Errores y casos límite
- `WP_Error` y códigos REST correctos: 401 sin sesión, 403 sin permiso, 409 en conflicto de versión.
- Se comprueba lo que devuelve `wp_mail()` y el fallo se muestra en la interfaz.
- Escrituras concurrentes: control de versión con 409.
- La herramienta sigue exigiendo sesión y permisos con `plugin de integración` desactivado.

### 3. Efectos secundarios y reversibilidad
- Migraciones aditivas y repetibles.
- `uninstall.php` no borra datos.
- Volver a la versión anterior funciona con los datos de la nueva.
- Tareas cron, opciones, correos y escrituras fuera de sus tablas.
- **Bloqueante:** el plugin escribe dentro de su propia carpeta (cachés, logs, subidas). Invalida el control de integridad. `inventario_wp.py` lo marca en el inventario de datos.

### 4. Seguridad: nueve frentes

Cada frente lleva su veredicto (✅/⚠️/❌/N/A) en el anexo A. El eje toma el peor.

| Frente | Qué se comprueba |
|---|---|
| a. Entrada | Saneado y validación de todo `$_GET`, `$_POST`, `$_REQUEST`, `$_COOKIE`, `$_SERVER` y del cuerpo REST (`args` con `validate_callback` y `sanitize_callback`, o equivalente) |
| b. Salida | `esc_html`, `esc_attr`, `esc_url`, `wp_kses` en todo lo que se pinta, incluido lo que pasa a JS (`wp_json_encode`, `wp_add_inline_script`) |
| c. SQL | `$wpdb->prepare()` en toda consulta con variables. Columnas y orden dinámicos solo desde una lista blanca. Tablas con `$wpdb->prefix` |
| d. Autorización | `current_user_can()` con permisos propios de la herramienta (no roles ni grupos de Entra). `permission_callback` con permiso propio en cada ruta REST. Propiedad de los registros comprobada en el servidor (403). La página de la herramienta pide sesión y envía `nocache_headers()` |
| e. CSRF | Nonce y permiso en cada acción que cambia estado: admin-post, AJAX y REST con cookie (`X-WP-Nonce`) |
| f. Superficie directa | `ABSPATH` en todos los PHP. Ningún PHP pensado para abrirse por URL. `app/` bloqueada con `.htaccess`. Las páginas públicas redirigen a la herramienta. `wp_ajax_nopriv_*` y rutas REST sin sesión, solo si la ficha las declara |
| g. Suplantación | La autoría la pone el servidor y los campos internos que llegan del navegador se descartan |
| h. Secretos y terceros | Sin secretos en el código. Sin CDN, fuentes externas ni llamadas remotas no declaradas. Tipografía incluida con sus licencias |
| i. Datos personales (ENS) | Lo que guarda coincide con la ficha. Sin datos de personas en el plugin. La exportación queda reservada al administrador |

**Bloqueantes.** Cualquiera de estos es ❌ directo en Seguridad, y por tanto NO_APROBADO:

1. SQL con datos de usuario sin `prepare()`.
2. Ruta REST que escribe con `permission_callback` vacío o `__return_true`.
3. Acción que cambia estado sin nonce o sin comprobación de permiso.
4. PHP accesible por URL que hace algo más que cortar el acceso.
5. `eval`, `assert` con cadena, `create_function`, `unserialize` sobre datos de usuario, o `include`/`require` con ruta variable controlable.
6. Secretos escritos en el código.

A estos se suma el bloqueante del eje 3 (escritura en la propia carpeta), que también da NO_APROBADO. La lista es cerrada: un hallazgo grave que no esté en ella se puntúa con el criterio normal del eje.

Para el bloqueante 4: un `uninstall.php` que corta con `WP_UNINSTALL_PLUGIN` en lugar de `ABSPATH` no hace nada al abrirlo por URL. Se anota en el frente f según el *Manual*, pero no es bloqueante.

### 5. Mantenibilidad
- Prefijos propios en funciones, clases, opciones, tablas, ganchos y metadatos.
- Estructura legible y comentarios donde la lógica no es obvia.
- Mensajes de error comprensibles para quien usa la herramienta (usuarios con manejo ofimático desigual).

### 6. Dependencias y portabilidad
- Compatible con PHP 7.4 y 8.x (PHPCompatibility).
- `Requires at least`, `Requires PHP` y `Update URI: false` en la cabecera.
- MySQL o MariaDB, no solo SQLite, en las pruebas declaradas.
- No depende de ningún otro plugin propio.
- Sin `vendor/` sin versiones fijadas.

### 7. Sobreingeniería y ruido de generación
- Lo de siempre (`references/ins-ejes.md`): verbosidad, redundancia, código muerto, contradicciones entre comentarios y código.
- Además, reinventar lo que WordPress ya resuelve: autenticación o sesiones propias, capa de base de datos en lugar de `$wpdb`, enrutado propio en lugar de la API REST, cifrado casero, plantillas propias de correo de bajo nivel en lugar de `wp_mail()`. En `plugin de integración`, lo que es su propósito declarado no cuenta como reinvención.

### 8. Rendimiento y coste computacional
- Opciones con autoload grandes.
- Consultas dentro de bucles.
- Tablas sin índice para los filtros que se usan.
- Trabajo pesado en `init` o `plugins_loaded` en cada petición.
- Llamadas remotas al cargar una página.
- CSS y JS cargados fuera de la página de la herramienta.
- Respuestas REST sin paginar.

La severidad se calibra con el volumen real de la herramienta. Si la ficha no lo da, pregúntalo.

### Lista del *Manual* asignada a ejes

| Punto del *Manual* | Eje |
|---|---|
| `Update URI: false` | 6 |
| `ABSPATH` en todos los PHP | 4f |
| Sin dependencias de otros plugins propios | 6 |
| `$wpdb->prefix` y `prepare()` | 4c |
| Migraciones en `plugins_loaded`, aditivas y repetibles | 3 (y 1 si no hacen lo que dice la nota) |
| `uninstall.php` no borra datos | 3 |
| Permisos y rol propios, sin depender de Entra ID | 4d |
| `permission_callback` con permiso propio | 4d |
| Autoría puesta por el servidor | 4g |
| Control de versiones con 409 | 2 |
| Propiedad comprobada en el servidor (403) | 4d |
| Nonce y permiso en acciones de administración | 4e |
| Página con sesión y `nocache_headers()` | 4d |
| Páginas públicas que redirigen a la herramienta | 4f |
| Sin dependencias externas y tipografía con licencias | 4h y 6 |
| Sin datos de personas; `data/` fuera del ZIP | 4i y comprobación previa |
| Sin secretos | 4h (bloqueante) |
| `app/` bloqueada por `.htaccess` | 4f |
| Sin plugin de caché en el site | Fuera del plugin (lista del site) |
| Correo solo con `wp_mail()`, sin fijar remitente, comprobando el resultado y HTML por cabecera | 2 y 7 |
| La ficha declara los datos personales | 4i |
| Nota de versión y pruebas en MySQL/MariaDB | Entradas y 6 |
| No escribe en su propia carpeta | 3 (bloqueante) |
| Ningún PHP accesible por URL | 4f (bloqueante) |

## Inventarios

Ejecuta `python scripts/inventario_wp.py <carpeta>` (`--json` para JSON). Saca tres bloques:

- **Superficie expuesta:** REST, admin-post, AJAX (con `nopriv` marcado como «SÍ»), shortcodes, páginas de administración, reglas de reescritura, manejadores de `template_redirect`, `init`, `parse_request`, `admin_init`, `wp_loaded`, `login_init` y `wp` que leen la petición, comandos WP-CLI, PHP sin corte de `ABSPATH` y `.htaccess`.
- **Datos:** tablas propias, opciones, metadatos de usuario y de entrada, transients y escrituras de archivos, con lo que borra `uninstall.php`.
- **Avisos:** cron, llamadas remotas, correo, funciones peligrosas, `include` con variable, SQL sin `prepare`, URL externas en recursos. Son pistas para los ejes y no se copian al dossier.

El script lee, no entiende. Sigue las funciones propias dos niveles y resuelve constantes simples y bucles `foreach` sobre listas literales. Para pasar las tablas al dossier (anexos B y C):

1. **Revisa cada fila** contra el código: «revisar» y «(completar)» se rellenan leyendo, y una celda que el script dedujo mal se corrige.
2. **Busca lo que falte**: ganchos con nombre calculado, rutas que se registran fuera de `register_rest_route`, almacenes con nombre en variable. Lo que añadas a mano se marca «(añadido a mano)».
3. Quita la columna «Nota del script» o conviértela en observación.

Las columnas del dossier son exactamente las de `references/tlp-dossier-wp.md`.

## Revisión incremental

**Pasos:**

1. **Cadena.** Si no se acredita que el ZIP anterior corresponde al dossier anterior, o falta la nota de la versión nueva o el ZIP, la nota o el dossier anteriores, se hace una revisión completa (sin nota de la versión nueva, como producto nuevo).
2. **Diferencias mecánicas.** `python scripts/diferencias_wp.py <anterior> <nueva>`: archivos nuevos, borrados y modificados, fragmentos con la función que los contiene y porcentaje de líneas cambiadas.
3. **Cruce con la nota.** Todo archivo modificado que la nota no menciona es un **cambio no declarado**: se lee y se anota en el anexo E.
4. **Lectura dirigida.** Lee los fragmentos cambiados y la función completa que los contiene. De cada función modificada, busca sus llamadas (`grep -n "nombre_funcion"`) y revisa esos puntos.
5. **Barridos completos.** PHP_CodeSniffer y PHPCompatibility sobre todo el plugin, y los dos inventarios regenerados completos. Compara con los del dossier anterior: **toda fila nueva o distinta se revisa a fondo**, esté donde esté.

El código que no cambia **hereda** el veredicto del dossier anterior. Los ejes se puntúan sobre el plugin completo, sumando lo heredado y lo revisado.

### Umbrales (único sitio donde se fijan; valores iniciales, revisables)

| Revisión completa obligatoria cuando… | Umbral |
|---|---|
| Es la primera vez que el plugin pasa por el perfil WordPress (línea base, sin inventarios en el dossier anterior) | — |
| Falla la cadena del paso 1 | — |
| No se aporta la nota de versión de la versión nueva (revisión como producto nuevo) | — |
| Cambia más de un tercio de las líneas (`porcentaje_total` de `diferencias_wp.py`) | > 33,3 % |
| Cambian piezas centrales de seguridad: comprobación de permisos, saneado de entrada, acceso a datos o autenticación | cualquier cambio |
| Es una versión mayor | 2.0, 3.0… |
| Ha pasado tiempo desde la última revisión completa | > 12 meses |

**Declaración obligatoria en el dossier:** tipo de revisión, motivo, y qué se ha leído en profundidad (archivos y funciones). Así quien lo lea sabe cuánto cubre.

**Límite asumido:** un fallo del código heredado que la revisión anterior no vio sigue sin verse hasta la siguiente revisión completa. Lo compensan los barridos automáticos y la revisión anual.
