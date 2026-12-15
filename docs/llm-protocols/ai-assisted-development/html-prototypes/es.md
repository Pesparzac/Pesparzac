# Guía para preparar maquetas HTML convertibles a plugin WordPress

[Índice](../README.md) · [English](en.md)

Pablo Esparza · v2.1 · 10 de octubre de 2026

Una maqueta puede funcionar en el navegador y exigir una reescritura al conectarla al servidor. Por eso separo desde el principio la interfaz, el acceso a los datos y la identidad del usuario.

## Para qué sirve esta guía

El objetivo es reutilizar la interfaz, los estilos y la lógica al [convertir la maqueta en un plugin](../wordpress-plugins/es.md). Sustituir los módulos de datos y usuario y comprobar las integraciones en el servidor.

| En la maqueta | En producción (plugin) |
| --- | --- |
| Los datos se guardan en el navegador (`localStorage`) | Los datos se guardan en la base de datos del site, vía API REST |
| El usuario es simulado | El usuario es el que ha entrado con el proveedor de identidad |
| Los permisos sólo ocultan botones | Los permisos se comprueban en el servidor |
| Un archivo `.html` | Un plugin `app-<herramienta>` con el mismo HTML, CSS y JS |

Esta guía va dirigida a quien prepara maquetas, con o sin ayuda de Claude. Si se trabaja con Claude, basta con adjuntarle este documento y pedirle que lo siga.

**Requisitos y recomendaciones.** Lo que no lleva ninguna marca es un requisito. Los apartados y puntos marcados **Recomendado** (desde la 2.1) no invalidan una maqueta que cumplía la 2.0: evitan los problemas que aparecen cuando una herramienta crece.

## Estructura del archivo

La maqueta es un único archivo HTML autocontenido, pero ordenado en bloques que se puedan separar después en archivos del plugin.

```html
<!-- 1. Ficha de la herramienta (comentario, ver más abajo) -->
<style>   /* 2. Estilos, todos bajo #app-root */          </style>
<div id="app-root"></div>   <!-- 3. Único contenedor de la interfaz -->
<script>  /* 4. AppContext: usuario simulado */         </script>
<script>  /* 5. AppStore: capa de datos */               </script>
<script>  /* 6. Lógica e interfaz de la herramienta */    </script>
```

- Cada bloque en su propia etiqueta, en este orden, y sin mezclar.
- El bloque 6 sólo habla con los datos a través de `AppStore` y con el usuario a través de `AppContext`.
- Sin librerías de CDN. Si hace falta una librería, se incluye copiada dentro del archivo, con su nombre y versión exacta anotados en la ficha. En el plugin se servirá como archivo local.
- Sin llamadas a servicios externos (`fetch` a otras webs, API de Claude, `window.storage`).

## Capa de datos: AppStore

Es la regla más importante: **ninguna parte de la herramienta toca `localStorage` directamente**. Todas las lecturas y escrituras pasan por el módulo `AppStore`, y todas sus funciones son asíncronas desde el primer día. `localStorage` responde al instante, pero el servidor no; si la maqueta se escribe con llamadas síncronas, la conversión obliga a reescribir toda la lógica.

**Modelo de datos**

- Los datos se organizan en colecciones (por ejemplo, `tareas` o `proyectos`) de registros individuales. Nunca un único JSON gigante con todo.
- Cada registro lleva `id`, `created_at`, `updated_at` y `version`. El `id` se genera con `crypto.randomUUID()`.
- Las fechas se guardan en ISO 8601 (`2026-09-27` o `2026-09-27T10:30:00Z`) y los importes y cantidades como números, no como texto formateado.
- Las relaciones entre colecciones se guardan por `id` (`proyecto_id`), no copiando datos.
- Cada colección se declara como compartida (la ven todos los usuarios) o personal (cada usuario ve la suya).

**Implementación de la maqueta**

Sustituir `<herramienta>` por el slug del proyecto. Este ejemplo simula la persistencia local en una sola sesión. En el plugin se sustituye por otro con la misma interfaz que llama a la API REST.

```javascript
const AppStore = (() => {
  const PREFIX = 'app:<herramienta>:';
  const read  = (c) => JSON.parse(localStorage.getItem(PREFIX + c) || '[]');
  const write = (c, rows) => localStorage.setItem(PREFIX + c, JSON.stringify(rows));
  const now   = () => new Date().toISOString();

  return {
    async list(collection, filter = {}) {
      return read(collection).filter(r =>
        Object.entries(filter).every(([k, v]) => r[k] === v));
    },
    async get(collection, id) {
      return read(collection).find(r => r.id === id) || null;
    },
    async create(collection, data) {
      const rows = read(collection);
      const row = { ...data, id: crypto.randomUUID(),
                    created_at: now(), updated_at: now(), version: 1 };
      rows.push(row); write(collection, rows);
      return row;
    },
    async update(collection, id, changes, version) {
      const rows = read(collection);
      const i = rows.findIndex(r => r.id === id);
      if (i < 0) throw new Error('not_found');
      if (rows[i].version !== version) throw new Error('conflict');
      rows[i] = { ...rows[i], ...changes, id, created_at: rows[i].created_at,
                  updated_at: now(), version: version + 1 };
      write(collection, rows);
      return rows[i];
    },
    async remove(collection, id, version) {
      const rows = read(collection);
      const row = rows.find(r => r.id === id);
      if (!row) throw new Error('not_found');
      if (row.version !== version) throw new Error('conflict');
      write(collection, rows.filter(r => r.id !== id));
    }
  };
})();
```

El parámetro `version` de `update` y `remove` sirve para que, en producción, una edición no pise la de otra persona que cambió el mismo registro a la vez. La interfaz de la herramienta debe tratar el error `conflict`, por ejemplo avisando y recargando el registro.

**Recomendado.** En producción el servidor puede devolver más errores que `not_found` y `conflict`: `validation` (con el campo que falla) y `forbidden` (sin permiso). La interfaz los trata también: el primero muestra el mensaje junto al campo y el segundo avisa de que la persona no puede hacer esa acción. Así el cambio al servidor no obliga a tocar la lógica.

## Usuario y permisos: AppContext

La maqueta nunca implementa login, contraseñas ni pantallas de usuario. El usuario actual se obtiene siempre de `AppContext`, que en la maqueta es simulado y en producción lo rellena WordPress con el usuario que ha entrado por el proveedor de identidad.

```javascript
const AppContext = {
  user: { id: 'demo', name: 'Usuario de prueba', email: 'demo@example.org' },
  roles: ['editor'],            // Cambiar aquí para probar otros roles
  can(role) {
    const grants = { admin: ['admin', 'editor', 'lector'], editor: ['editor', 'lector'], lector: ['lector'] };
    return this.roles.some(r => grants[r]?.includes?.(role) || r === role);
  }
};
```

- Usar sólo los roles `admin`, `editor` y `lector`, salvo que la herramienta necesite otro; en ese caso se anota en la ficha.
- La interfaz puede ocultar botones según el rol (`AppContext.can('editor')`), pero eso es sólo comodidad: la comprobación real la hará el servidor.
- Si un registro debe guardar quién lo creó o lo modificó, no lo rellena la interfaz: lo añadirá el servidor. En la maqueta se puede simular dentro de `AppStore`.
- Probar la maqueta cambiando `roles` para verificar que cada rol ve lo que debe.

## Convivir con WordPress

En producción, la herramienta se mostrará dentro de una página de WordPress que ya tiene sus propios estilos y scripts. La maqueta debe estar encapsulada para que no choque con ellos.

**Estilos**

- Todas las reglas CSS empiezan por `#app-root`. Nada de estilos sobre `html`, `body`, `*` o etiquetas sueltas como `h1` o `button` sin el prefijo.
- Las clases llevan el prefijo `app-` (`app-tabla`, `app-boton`).
- Colores, tipografías y espaciados en variables CSS declaradas en `#app-root`, no en `:root`.
- La interfaz se adapta al ancho de su contenedor, no al de la ventana: sin `100vw`, `100vh` ni posiciones fijas a la pantalla completa.

**JavaScript**

- Todo el código dentro de una función autoejecutada o un módulo. Las únicas variables globales permitidas son `AppStore` y `AppContext`.
- La interfaz sólo modifica lo que hay dentro de `#app-root`; nunca `document.body` ni el `<head>`.
- Eventos con `addEventListener`, nunca con atributos `onclick="..."` en el HTML.
- Nada de `document.write` ni de recargar la página completa para refrescar datos.

## Estados, reglas y tamaño (recomendado)

Las herramientas crecen: lo que empieza como una pantalla acaba con varias, y lo que está copiado en dos sitios acaba diferente en cada uno. Estas pautas lo evitan desde la maqueta.

- **Estados y tipos como constantes.** Los valores cerrados (estados de un registro, tipos, acciones) se declaran una vez, dentro del bloque 6, y la lógica usa esa constante. No se escriben como cadenas sueltas repetidas por el código.
- **Reglas de validación en un solo módulo.** Los formatos (IBAN, número de la Seguridad Social, código postal, correo, fechas…) viven en un único objeto dentro del bloque 6, con una función por regla. Si la herramienta acaba teniendo más de una página (por ejemplo, la aplicación y un formulario público), las páginas **comparten** ese módulo: no se copia cada función en cada página, porque las copias terminan divergiendo.
- **El cliente valida por comodidad.** El servidor vuelve a validar siempre. Las reglas que cambian (longitudes, formatos) conviene que las publique el servidor, para que la interfaz las lea en lugar de reescribirlas.
- **Tamaño.** Líneas de hasta unos 120 caracteres. El bloque 6 se divide en secciones comentadas, una por pantalla. Si supera unas 1.500 líneas, al convertir a plugin se separa en archivos por pantalla (CSS y JS fuera del HTML, servidos por el plugin), comprobando antes con el equipo técnico que la política de seguridad del site lo permite.
- **Errores y casos especiales.** La interfaz distingue los errores por su código (ver *Capa de datos*) y no por el texto del mensaje. Los casos por tipo de registro se resuelven con una tabla (qué campos, qué acciones, qué estados admite cada tipo), no con cadenas de `if` repartidas.

## Subida de archivos y fotos (recomendado)

Subir documentos o fotos desde el móvil es de lo que más falla en producción. Si la herramienta lo necesita, la maqueta lo resuelve así:

- **`capture` y `accept` con PDF.** Si el campo admite PDF, no se usa `capture="environment"`: en algunos móviles Android abre sólo la cámara y la persona no puede elegir un archivo. Se ofrecen dos botones (hacer una foto, elegir un archivo) o se omite `capture`.
- **Fotos del móvil.** Pueden llegar en formato HEIC y pesar más que el límite. La interfaz intenta convertirlas a JPEG y reducirlas en el navegador. Si no puede leer un HEIC, lo dice con un mensaje que explica cómo cambiar el formato de la cámara.
- **Límite real.** La interfaz muestra el límite que le informa el servidor (el menor entre el del plugin y los de PHP), no una cifra fija escrita en el HTML.
- **Pruebas.** Antes de dar la maqueta por lista, se prueba con fotos reales desde al menos un iPhone y un Android, con la cámara y con la galería.

## Formularios y páginas públicas

Algunas herramientas necesitan una página abierta a personas sin cuenta, por ejemplo un formulario público de candidatos en `/example-form/`. Es la excepción: la maqueta normal siempre va detrás de sesión.

- Se declara en la ficha: qué ruta pública necesita y qué hace.
- **Los campos del formulario y los parámetros de sus enlaces llevan prefijo propio**: `app_nombre`, nunca `name`, `s`, `p` ni `page_id`. Evitar colisiones con variables reservadas de WordPress tanto en GET como en POST.
- Si hacen falta variables de consulta propias (por ejemplo `app_paso` en un formulario por pasos), se anotan en la ficha para que el equipo técnico las autorice en producción. Las variables del núcleo de WordPress nunca se autorizan.

## Seguridad en el cliente

Todo lo que va en el HTML lo puede leer cualquier usuario con sesión. La maqueta debe estar pensada para que, una vez en producción, un usuario no pueda dañar ni los datos ni a otros usuarios.

| No hacer | Hacer en su lugar |
| --- | --- |
| Insertar datos con `innerHTML` | `textContent`, o crear los elementos con `document.createElement` |
| Guardar claves, contraseñas o tokens en el código | Nada sensible en el cliente; si hace falta, lo gestiona el servidor |
| Usar `eval`, `new Function` o `setTimeout` con texto | Funciones normales |
| Confiar en que la interfaz valide los datos | Validar también en la interfaz, sabiendo que el servidor volverá a validar |
| Usar datos reales en la maqueta | Datos de ejemplo inventados |
| Filtrar por permisos sólo ocultando elementos | Ocultar en la interfaz y anotar en la ficha quién puede hacer qué, para que el servidor lo aplique |

La regla de `innerHTML` es la que más se incumple y la más peligrosa: un texto introducido por un usuario con código dentro se ejecutaría en el navegador de todos los demás. Se aplica también a los textos de ayuda, a las iniciales de un nombre y a cualquier valor que viene del servidor.

## Ficha de la herramienta

La maqueta empieza con un comentario que describe la herramienta. Es la información que se usa para crear las tablas, los endpoints y los permisos del plugin, así que debe estar completa y al día.

```html
<!--
APP-SPEC
Herramienta:   <nombre>            Slug: <herramienta>
Versión:       0.1                 Responsable: <persona>
Descripción:   <una frase sobre qué resuelve>

Roles:
  admin   – <qué puede hacer>
  editor  – <qué puede hacer>
  lector  – <qué puede hacer>

Colecciones:
  proyectos (compartida)
    titulo        texto, obligatorio
  tareas (compartida)
    titulo        texto, obligatorio, máx. 200
    proyecto_id id -> proyectos
    responsable   texto
    fecha_limite  fecha
    estado        lista: pendiente | en_curso | hecho
    importe       número, 2 decimales
  preferencias (personal)
    vista         lista: tabla | tarjetas

Permisos por colección:
  proyectos  leer: lector+   crear/editar: editor+   borrar: admin
  preferencias  leer/editar: sólo propietario
  tareas   leer: lector+   crear/editar: editor+   borrar: admin

Rutas públicas:      ninguna | <ruta, p. ej. /example-form/ y qué hace>
Variables propias en rutas públicas: ninguna | <p. ej. app_paso>
Datos personales:    ninguno | <qué datos guarda, quién los ve, cuánto tiempo, quién puede exportarlos>
Librerías incluidas: ninguna | <nombre> <versión exacta>
Exportaciones:       CSV de tareas
-->
```

## Lista de comprobación antes de entregar

Una maqueta está lista para convertir cuando cumple todos estos puntos.

- [ ] Empieza con la ficha `APP-SPEC` completa: roles, colecciones con sus campos y tipos, y permisos.
- [ ] Está ordenada en los seis bloques de la estructura, en su orden.
- [ ] Buscar `localStorage` en el archivo sólo da resultados dentro de `AppStore`.
- [ ] Todas las llamadas a `AppStore` usan `await` y la interfaz trata los errores `not_found` y `conflict`.
- [ ] Cada registro tiene `id`, `created_at`, `updated_at` y `version`; fechas en ISO 8601 e importes como números.
- [ ] No hay login ni pantallas de usuario; el usuario viene de `AppContext`.
- [ ] Se ha probado cambiando los roles de `AppContext`.
- [ ] Todo el CSS está bajo `#app-root` y las clases llevan el prefijo `app-`.
- [ ] Sólo hay dos variables globales: `AppStore` y `AppContext`.
- [ ] No hay `innerHTML` con datos, `eval`, atributos `onclick` ni claves en el código.
- [ ] No hay librerías de CDN ni llamadas a servicios externos.
- [ ] Sólo contiene datos de ejemplo inventados.
- [ ] La ficha declara las rutas públicas y los datos personales que guarda, o dice «ninguno».
- [ ] Si hay formulario público, todos sus campos y parámetros llevan prefijo propio (`app_`).

**Recomendado (desde la 2.1)**

- [ ] Los estados y tipos están declarados como constantes, no como cadenas sueltas.
- [ ] Las reglas de validación están en un único módulo (compartido si hay más de una página).
- [ ] Las líneas no pasan de unos 120 caracteres y el bloque 6 está dividido en secciones por pantalla.
- [ ] La interfaz trata también los errores `validation` y `forbidden`, por su código y no por el texto.
- [ ] Si hay subida de archivos: sin `capture` junto a `accept` con PDF, con el límite que da el servidor y probada en un iPhone y un Android.
