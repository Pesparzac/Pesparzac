# Manual de elaboración de plugins de WordPress

[Índice](../README.md) · [English](en.md)

Pablo Esparza · v2.1 · 10 de octubre de 2026

Ocultar un botón en la maqueta es fácil. Lo que quiero comprobar antes de publicar es que el servidor rechaza la misma operación si falta el permiso, incluso cuando la petición llega por otra vía.

## Alcance

Usar este manual al desarrollar o revisar cada versión de una aplicación instalada en su propia instancia de WordPress. Partir de la [maqueta HTML](../html-prototypes/es.md) y su ficha `APP-SPEC`. Consultar el [modelo de arquitectura](../wordpress-architecture/es.md) para delimitar las responsabilidades del alojamiento y del sitio.

El plugin debe ser autocontenido. El sitio gestiona la autenticación y los controles comunes. La aplicación comprueba sesión, permisos, ámbito y propiedad sin depender de que otro plugin privado esté activo. Los apartados marcados como recomendados orientan la evolución de proyectos grandes. El resto son requisitos de este modelo.

## Estructura y cabecera

```text
app-example/
├── app-example.php
├── uninstall.php
├── readme.txt
├── app/index.html
└── assets/fonts/
```

Sustituir `example` por un slug único. Conservar la carpeta y el fichero principal entre versiones. El ZIP debe contener una única carpeta raíz, sin enlaces simbólicos, metadatos del sistema ni historial Git. No escribir cachés, archivos, registros ni subidas en la carpeta del plugin. Usar la base de datos o almacenamiento protegido.

Completar la cabecera con las versiones mínimas realmente probadas. Para plugins de distribución privada, este modelo utiliza `Update URI: false` para evitar colisiones con el directorio público. Definir cómo se distribuyen las actualizaciones propias.

```php
<?php
/**
 * Plugin Name: Example App
 * Version: 1.0.0
 * Requires at least: <wordpress-version>
 * Requires PHP: <php-version>
 * Author: <author>
 * Update URI: false
 */
if ( ! defined( 'ABSPATH' ) ) exit;
```

Proteger cada fichero PHP contra el acceso directo. En `uninstall.php` comprobar además `WP_UNINSTALL_PLUGIN`. Exponer las operaciones a través de WordPress.

## Base de datos

- Utilizar tablas con nombres propios, por ejemplo `$wpdb->prefix . 'example_items'`. Aplicar `dbDelta()` y `$wpdb->get_charset_collate()`. Comprobar la compatibilidad con `utf8mb4`.
- Guardar la versión del esquema en una opción propia. Comprobarla en `plugins_loaded` para cubrir las actualizaciones que mantienen activo el plugin. Usar migraciones aditivas y repetibles. Verificar que la versión anterior pueda interpretar los nuevos datos.
- Preparar los valores variables con `$wpdb->prepare()`. Limitar los identificadores a una lista permitida. Registrar autor, fecha de creación, última modificación, quién la realizó y versión.
- Al desinstalar retirar roles y permisos propios. Conservar los datos para reinstalación según la política de conservación. Evitar acciones de vaciado o reposición de ejemplos sobre datos reales. Reservar la exportación de copias al administrador autorizado.

**Recomendado.** Ejecutar las migraciones bajo un bloqueo con caducidad que sólo libera su propietario. Comprobar cada resultado antes de subir la versión del esquema. Si algo falla, registrar el error sin datos personales y esperar un intervalo o un reintento manual. Evitar reintentos en cada petición.

## Roles y permisos

Definir capacidades propias como `example_use` y `example_admin`. Crear un rol de aplicación y asignar las capacidades necesarias al administrador. Gestionar las asignaciones en WordPress. La identidad externa acredita quién entra. Comprobar por separado qué puede hacer sobre cada objeto.

Si sólo el creador puede borrar una ficha, devolver 403 al resto aunque la interfaz oculte el botón. Para integraciones externas, solicitar permisos específicos y evitar reutilizar credenciales de inicio de sesión.

**Recomendado.** Comprobar que la cuenta de la aplicación sigue activa en cada operación protegida, incluso si conserva el rol o la sesión.

## API REST

| Control | Criterio |
| --- | --- |
| Autorización | Cada ruta privada utiliza `permission_callback` y `current_user_can()` con una capacidad propia. Comprobar también el objeto y el ámbito. |
| Identidad | Obtener de la sesión quién crea, edita, asigna o elimina. Descartar los campos internos enviados por el cliente. |
| Entrada | Lista cerrada de colecciones y acciones, tamaño máximo por registro e identificadores validados, por ejemplo `^[A-Za-z0-9_-]{1,100}$`. |
| Concurrencia | Exigir la versión leída al modificar o borrar. Comprobarla en la misma operación SQL (`UPDATE … WHERE version = %d`). Si ha cambiado, responder 409 con la versión actual. Revelar autor y fecha sólo a quien pueda verlos. |
| Errores | Usar 400 para entrada inválida, 401 sin sesión, 403 sin permiso, 409 para conflictos y 413 por exceso de tamaño. Omitir detalles internos. |

En la aplicación web usar cookie de sesión y el nonce `wp_rest` en `X-WP-Nonce`. En acciones administrativas, comprobar permiso y nonce con `check_admin_referer()` para este último. La comprobación de permisos sigue siendo necesaria.

**Recomendado.** Declarar `args` en `register_rest_route()` con validación y saneamiento por tipo. Devolver errores de subida en JSON cuando sea posible. Si el servidor corta la petición antes de ejecutar el plugin, mostrar un mensaje legible en la interfaz. Publicar el menor límite efectivo entre aplicación, PHP y servidor.

## Página de la aplicación y acceso

Servir la interfaz a través de WordPress. Sin sesión usar `auth_redirect()` y sin permiso devolver 403. Entregar la URL de la API, el nonce y los datos mínimos del usuario mediante `wp_json_encode()` con `JSON_HEX_TAG | JSON_HEX_AMP` en el contexto de script adecuado. Aplicar `nocache_headers()` y restringir los marcos al mismo origen.

En un sitio dedicado, dirigir las páginas editoriales a la aplicación. Tras el acceso, enviar al usuario a la herramienta y al administrador al escritorio. Conservar las excepciones públicas declaradas.

## Formularios públicos

Documentar cada excepción en la ficha y en la configuración del sitio. Delimitar su ruta y operación. Mantener fuera las áreas administrativas y las rutas privadas. Prefijar campos y parámetros (`app_nombre`, `app_paso`) para evitar colisiones con WordPress. Declarar las variables admitidas y comprobar con y sin sesión tanto los envíos válidos como el rechazo de parámetros inesperados.

## Aspecto y archivos

- Mantener la interfaz independiente del tema. Incluir tipografías locales `woff2` con sus licencias y evitar CDN o recursos externos. Si se usa el acceso local de WordPress, aplicar el estilo de la aplicación.
- Considerar descargables los recursos estáticos. Proteger la interfaz privada y los datos frente al acceso directo. Mantener las credenciales en el mecanismo seguro del entorno.
- No incluir datos personales reales en ejemplos, HTML ni comentarios. Reservar `data/demo.json` y su cargador para pruebas con datos ficticios. Excluir `data/` del ZIP de producción. Los catálogos no personales autorizados pueden precargarse.

## Caché y correo

Evitar la caché de página completa en estos sitios. Verificar las cabeceras de página y API con sesión. Optimizar consultas y respuestas sin cambios antes de añadir caché. Comprobar el aislamiento entre usuarios.

Usar `wp_mail()` y delegar el transporte y el remitente en el sitio. Utilizar `Reply-To` cuando proceda. Para HTML añadir `Content-Type: text/html; charset=UTF-8` a cada envío sin alterar filtros globales. Respetar los límites de adjuntos y frecuencia del proveedor. Evitar envíos masivos. Si `wp_mail()` da como resultado `false`, informar del fallo y registrar los reintentos necesarios. La aceptación del mensaje no garantiza su entrega.

## Datos personales y auditoría

Declarar los datos, lectores, plazos, exportaciones y acceso a las copias. Ajustar la trazabilidad a la sensibilidad. Conservar autoría y versión por registro y, para datos de mayor sensibilidad, un historial de servidor con actor, momento y operación.

**Recomendado.** Distinguir acciones anónimas, de usuario, de sistema y de línea de comandos. En cambios por WP-CLI identificar al usuario del sistema que ejecutó la operación.

## Organización del código y errores (recomendado)

1. **Errores.** Usar excepciones propias con código, estado HTTP y contexto. Convertir a `WP_Error` en un único punto cuando la interfaz de WordPress lo requiera. Adaptar los errores en los límites REST, WP-CLI, cron y hooks. Modelar las decisiones de negocio previsibles con reglas. Respetar la sintaxis de la versión mínima de PHP.
2. **Transacciones.** Centralizar inicio, confirmación y reversión. Para anidamiento usar niveles y `SAVEPOINT` en motores compatibles. Aplazar los efectos externos hasta después de confirmar o definir cómo compensarlos.
3. **Concurrencia y ámbito.** Centralizar el control de versión en la capa de datos y la autorización por acción y objeto en una política común. Pasar el contexto de auditoría explícitamente, sin estado global mutable.
4. **Tamaño.** Revisar clases de más de unas 800 líneas, funciones de más de 60 o con más de 25 ramas. Justificar las excepciones en la nota de versión. Separar utilidades por responsabilidad y evitar dependencias circulares, código muerto y llamadas construidas dinámicamente.
5. **Datos.** Agrupar SQL en la capa de datos. Cargar relaciones por lotes. Definir estados y tipos como constantes y conservar un registro compartido de validadores por tipo.
6. **Migraciones y carga.** Asociar cada versión con una función que devuelva su resultado. Separar las definiciones de tablas extensas. Usar carga automática de clases. Si se reutiliza un esqueleto versionado, incorporar el código necesario al paquete y registrar la versión de origen.

## Entregar de versiones

Entregar el ZIP limpio, el `readme.txt` actualizado y una nota que permita desplegar, verificar y revertir la versión. Conservar el paquete revisado y devolver al repositorio de origen los ajustes realizados durante la integración.

```text
Versión y versión anterior
Versiones de los manuales y del esqueleto utilizado
Cambios funcionales
Esquema anterior y nuevo, datos y migración
Roles, permisos y rutas modificados
Pasos manuales y comprobaciones posteriores
Vuelta atrás del código y los datos
Pruebas, número, resultado y entorno (PHP, WordPress y motor SQL)
Comprobaciones pendientes en destino
```

## Lista de comprobación y pruebas mínimas

- [ ] Cabecera completa, ruta estable, ZIP limpio, PHP protegido y sin escrituras en la carpeta del plugin.
- [ ] La aplicación funciona de forma autónoma y conserva sus controles aunque falten otros plugins privados.
- [ ] Tablas con prefijo, consultas preparadas, migraciones repetibles y conservación de registros al actualizar y desinstalar.
- [ ] Actualización sobre la versión anterior con datos sintéticos en MySQL o MariaDB. WordPress y PHP actuales con `WP_DEBUG` sin avisos del plugin.
- [ ] Rutas privadas con permisos propios. Verificados 401 sin sesión, 403 fuera de ámbito y 409 en ediciones simultáneas.
- [ ] El servidor fija autoría, descarta campos internos y comprueba permisos y nonce en administración.
- [ ] Interfaz privada sin acceso directo ni caché compartida. Páginas públicas y formularios probados con parámetros válidos e inesperados.
- [ ] Recursos y licencias locales, sin secretos, datos reales ni ejemplos en producción.
- [ ] Correo probado con el remitente configurado y un fallo visible. Datos personales y exportaciones declarados.
- [ ] Revisión del paquete y nota de versión con pruebas y pendientes.

**Recomendado**

- [ ] Probar con la versión mínima de PHP y entregar la batería o documentar su ejecución.
- [ ] Comprobar que una migración fallida conserva la versión y que una escritura fallida no deja datos parciales ni archivos huérfanos.
- [ ] Verificar la pérdida de acceso de cuentas desactivadas y las subidas desde iPhone y Android, con límites y errores legibles.
- [ ] Revisar los límites de tamaño, las dependencias, el gestor de transacciones y la centralización de errores, validación, permisos y versiones.
