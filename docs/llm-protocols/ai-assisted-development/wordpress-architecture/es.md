# Modelo de desarrollo y despliegue de aplicaciones corporativas sobre WordPress

[Índice](../README.md) · [English](en.md)

Pablo Esparza · v2.0 · 19 de octubre de 2026

Antes de elegir una plataforma para una aplicación interna, me pregunto qué tendremos que mantener cuando esté en producción. Esta guía explica cuándo aprovecho lo que ya ofrece WordPress y qué me llevaría a elegir Laravel.

Documento de referencia para aplicaciones internas y portales. Verificar cada despliegue por separado. Para implementar el componente funcional, consultar el [manual de plugins](../wordpress-plugins/es.md).

## 1. Resumen ejecutivo

Este modelo utiliza WordPress como **plataforma base de ejecución de aplicaciones PHP**, no necesariamente como gestor de contenidos. Cada aplicación se despliega en una instancia limpia, con un tema mínimo, un conjunto deliberadamente reducido de plugins transversales —seguridad e integración OpenID Connect (OIDC) con un proveedor de identidad— y **un plugin propio que concentra la funcionalidad de negocio**. Las entidades funcionales se almacenan en **tablas SQL específicas**, sin usar `wp_posts` y `wp_postmeta` como base principal de los procesos corporativos.

El planteamiento aporta una ventaja operativa considerable: el hosting gestionado puede permitir aprovisionar WordPress mediante un asistente y el equipo puede poner en marcha nuevas aplicaciones sin reconstruir desde cero todo el arranque, gestión básica de usuarios, sesiones y extensibilidad de una aplicación PHP. El desarrollo se apoya en **Claude Code y Codex**, siempre sobre código versionado y con controles de calidad.

**Orientación vigente:** conservar WordPress como opción preferente cuando sus servicios nativos, la sencillez de despliegue y el alojamiento existente proporcionen suficiente capacidad y seguridad. Considerar Laravel para aplicaciones nuevas cuando existan necesidades concretas de arquitectura, despliegue, workers, integración o mantenimiento que justifiquen su mayor esfuerzo inicial. No migrar por principio ni atribuir mejoras de rendimiento automáticas al cambio de framework.

El principal riesgo a gestionar no es el número bruto de registros SQL, sino la **seguridad de los flujos funcionales, la integridad y concurrencia de los datos, la trazabilidad, la calidad del código, el aislamiento operativo y la recuperación ante incidentes**.

## 2. Objetivos y principios

1. **Simplicidad de puesta en marcha.** Instalar y mantener aplicaciones sin montar una plataforma específica desde cero para cada iniciativa.
2. **Baja carga operativa.** Aprovechar la administración del hosting y funcionalidades maduras de WordPress allí donde aportan valor.
3. **Separación funcional.** Reservar al plugin de negocio las reglas, servicios, procesos y acceso a datos propios.
4. **Seguridad por diseño.** No confundir autenticación SSO con autorización; validar en servidor y por objeto cada operación sensible.
5. **SQL adecuado al dominio.** Modelar entidades en tablas específicas con tipos, índices, restricciones y transacciones apropiadas.
6. **Desarrollo controlado con IA.** Agentes para acelerar construcción, pruebas y revisión; decisiones y criterios de aceptación bajo responsabilidad del equipo técnico.
7. **Evolución incremental.** Medir antes de optimizar, corregir antes de reescribir y evitar infraestructura innecesaria.
8. **Portabilidad razonable.** Minimizar acoplamiento de la lógica de negocio a hooks, globals o pantallas de WordPress cuando hacerlo tenga un beneficio real.

## 3. Arquitectura de referencia

```mermaid
flowchart TD
    U[Usuarios corporativos] --> ID[SSO OIDC]
    ID --> WP[Instancia WordPress]
    H[Hosting: PHP + SQL + operación] --> WP
    WP --> T[Tema mínimo]
    WP --> S[Controles transversales de seguridad]
    WP --> P[Plugin funcional propio]
    P --> API[Endpoints y presentación]
    API --> B[Servicios y reglas de negocio]
    B --> D[(Tablas SQL propias)]
    B --> F[Documentos y archivos]
    B --> J[Tareas, avisos e integraciones]
    P --> A[Autorización funcional y auditoría]
    A --> D
```

Este diagrama indica **responsabilidades lógicas**, no garantías automáticamente proporcionadas por los plugins instalados. La seguridad de un endpoint depende también de su implementación en el plugin funcional.

### 3.1. Componentes del estándar

| Componente | Papel esperado | Precaución |
|---|---|---|
| Hosting gestionado | Aprovisionamiento y ejecución de WordPress, PHP y SQL | Verificar recursos, cron, copias, aislamiento entre sitios y recuperación; no asumir prestaciones no comprobadas |
| WordPress actualizado | Bootstrap, sistema local de usuarios/sesiones, hooks, REST y herramientas operativas | Reducir exposición y mantener core actualizado |
| Tema mínimo | Evitar funcionalidades y dependencias visuales superfluas | Verificar qué tema está activo y qué código carga realmente |
| Plugin de seguridad propio/transversal | Endurecimiento y mecanismos comunes | Auditar implementación, compatibilidad y cobertura; no presupone seguridad del código funcional |
| Plugin OIDC | Autenticación corporativa y SSO | Comprobar validación del proveedor, asociación de identidades, cuentas privilegiadas, bypass y revocación |
| Plugin funcional por aplicación | API, UI, reglas, permisos, datos, documentos y procesos | Evitar concentrar toda la lógica en callbacks o clases gigantes |
| Tablas SQL propias | Persistencia estructurada de negocio | Índices, unicidad, transacciones, esquema versionado y consultas eficientes |
| Git y agentes de IA | Trazabilidad, generación, revisión y pruebas | Revisiones, regresión y separación entre analizar y modificar |

### 3.2. Fronteras de responsabilidad

**WordPress** no es dueño de la lógica funcional ni sustituye la autorización por expediente, centro o ámbito. **El proveedor OIDC** autentica identidades; el plugin decide **qué puede hacer cada una**. **El hosting** proporciona infraestructura, pero no certifica que el código, las copias, las claves o las rutas de datos estén correctamente protegidos. **El plugin de seguridad** es defensa transversal, no un reemplazo de validación, escape, SQL preparado ni pruebas de acceso por objeto.

## 4. Modelo de desarrollo y ciclo de vida

### 4.1. Creación de una nueva aplicación

1. Definir objetivo, datos tratados, perfiles de acceso, integraciones, criticidad y requisitos de conservación.
2. Aprovisionar una **instancia WordPress limpia** en el alojamiento elegido.
3. Aplicar configuración base y **tema mínimo**; deshabilitar o retirar componentes innecesarios.
4. Instalar y configurar seguridad transversal y SSO OIDC.
5. Desplegar **un plugin de negocio específico** y verificar su esquema SQL, capacidades, rutas y tareas.
6. Ejecutar pruebas funcionales, de permisos, datos, errores y despliegue en entorno no productivo.
7. Publicar un paquete identificable por versión/commit y realizar verificaciones posteriores al despliegue.

Documentar los controles de aceptación y verificar su resultado en cada aplicación.

### 4.2. Repositorio, versiones y cambios

Se recomienda usar **Git como fuente de verdad**, evitar modificaciones manuales en producción, versionar los esquemas y conservar paquetes reproducibles. Cada cambio debe identificar su motivación, impacto, pruebas y procedimiento de reversión. La migración SQL y el rollback del código no son equivalentes: una versión anterior puede no interpretar correctamente datos creados por la nueva.

Diferenciar **entorno local**, **preproducción/staging** y **producción**; las pruebas destructivas, de concurrencia y de carga deben ejecutarse con datos sintéticos en entornos autorizados.

### 4.3. Claude Code y Codex

Los agentes de programación permiten ciclos rápidos de diseño, implementación, tests y diagnóstico. Para evitar que esa velocidad amplifique errores:

- Documentar arquitectura, límites de cada módulo y normas de seguridad en instrucciones del repositorio.
- Separar **auditorías de sólo lectura**, planificación y ejecución de correcciones.
- Exigir evidencia concreta para hallazgos: fichero, función, escenario, impacto y prueba.
- Mantener pruebas de regresión para permisos, operaciones críticas, archivos y datos.
- Revisar cambios especialmente sensibles: autenticación, autorización, SQL, secretos, firma/documentos e integraciones.
- Evitar refactorizaciones amplias o abstracciones introducidas por comodidad del agente sin beneficio técnico demostrado.

## 5. Diseño de datos, rendimiento y escalabilidad

### 5.1. Por qué importan las tablas propias

WordPress permite modelar contenido mediante `wp_posts`/`wp_postmeta`, pero ese esquema genérico puede dificultar filtros complejos, relaciones y grandes listados propios de procesos empresariales. **Tablas SQL específicas** permiten índices adaptados, tipos precisos, restricciones y consultas optimizables. Esta decisión elimina gran parte de la objeción habitual a WordPress como base de aplicaciones de gestión.

En todo caso, una tabla propia no es garantía automática de buen rendimiento. Deben revisarse **planes de ejecución, índices, consultas N+1, paginación, bloqueos, transacciones y crecimiento**.

### 5.2. Qué determina la capacidad real

| Factor | Riesgo típico | Control recomendado |
|---|---|---|
| Consultas SQL | Filtros sin índices, N+1, SQL repetido | EXPLAIN, medición de consultas y optimización localizada |
| Tamaño de listados | Cortes silenciosos o respuestas enormes | Paginación estable, filtros en servidor, totales y navegación |
| Concurrencia | Actualizaciones perdidas, duplicados | Versionado optimista, unicidad, transacciones, idempotencia |
| PHP / WordPress | Hooks o componentes innecesarios por petición | Perfilado, OPcache, carga condicional y eliminación de trabajo redundante |
| Hosting | Límites de CPU, memoria, workers, I/O y conexiones | Observabilidad y pruebas en una configuración representativa |
| Archivos | Crecimiento de documentos y copias | Almacenamiento protegido, cuotas y restauraciones ensayadas |
| Tareas largas | Peticiones bloqueantes y cron impreciso | Cola duradera, reintentos controlados y lanzador cron verificado |

**No existe un umbral universal** a partir del cual WordPress deje de servir: el volumen de registros y el número de personas de plantilla no equivalen a usuarios concurrentes. Laravel tampoco arregla una consulta SQL defectuosa por sí mismo.

### 5.3. Método de evaluación

Definir flujos representativos: listados, búsquedas, detalle, creación/modificación, generación documental, tareas programadas. Medir **p50/p95**, errores, tiempo SQL, consultas por petición, filas examinadas, memoria, utilización de workers, bloqueos, tamaño de ficheros y tiempo de recuperación. Evaluar conjuntos de datos históricos sintéticos y varios niveles de concurrencia. Comparar *antes/después* de cada optimización. No activar Redis, colas externas o caché por simple intuición, ni cachear páginas o respuestas con datos personales de distintos usuarios.

## 6. Modelo de seguridad y protección de datos

### 6.1. Defensa en profundidad

1. **Identidad:** SSO mediante OIDC, con validación de configuración y vías alternativas de acceso; definir cuentas de emergencia y revocación efectiva de sesiones.
2. **Autorización de negocio:** comprobaciones en servidor para cada operación **y objeto**; permisos por rol, centro, ámbito o expediente cuando proceda; comportamiento *fail closed* ante errores.
3. **Entrada/salida:** validación de tipos y formatos, consultas preparadas, escape según contexto, protección CSRF y controles de archivos. Los nonces no sustituyen a la autorización.
4. **Datos y documentos:** acceso mínimo, cifrado cuando lo requiera el análisis de riesgos, ubicación no pública de archivos sensibles, gestión y recuperación de claves.
5. **Trazabilidad:** registro de acciones sensibles, errores técnicos correlacionables y minimización de datos personales en logs, URLs, correos y trazas.
6. **Operación:** actualización de componentes, revisión de dependencias, copias, restauraciones probadas, monitorización y respuesta a incidentes.

La protección de datos debe completarse con **finalidad, conservación, bloqueo, eliminación y obligaciones aplicables**, de acuerdo con el DPD y responsables funcionales. Una aplicación segura desde el punto de vista técnico no acredita por sí sola cumplimiento normativo o jurídico.

### 6.2. Riesgos que pertenecen al desarrollo funcional

La autenticación exitosa no garantiza que un usuario esté autorizado para leer o editar una entidad. Requieren atención especial **IDOR/BOLA**, elevación horizontal de permisos, archivos descargables por identificador, fugas por logs, operaciones parciales y usos indebidos de sesiones y tokens. La seguridad debe verificarse con matrices de usuarios/roles/ámbitos y pruebas negativas, no sólo inspeccionando la interfaz.

### 6.3. Particularidades de WordPress

Todos los plugins que se ejecutan con permisos PHP comparten, en términos generales, capacidad de afectar al entorno de la instancia; **separar un plugin de seguridad de uno funcional no constituye aislamiento de procesos o privilegios**. Minimizar plugins y temas reduce exposición, pero hace imprescindible mantenerlos actualizados y revisar también las configuraciones y las rutas REST. Deben evaluarse los accesos alternativos a OIDC, cuentas administrativas, políticas de cookies, API y exposición de directorios.

## 7. Integridad, tareas y resiliencia

Los sistemas corporativos necesitan **garantías de negocio**, más allá de que el código no genere excepciones:

- **Transacciones SQL:** comprobar que comienzan realmente, confirmar/rollback y gestionar errores. Tener en cuenta operaciones fuera de SQL —archivos, correo, APIs, cachés— que no se revierten con un `ROLLBACK`.
- **Idempotencia:** una repetición por timeout no debe crear dos operaciones económicas o administrativas; utilizar identificadores de solicitud y unicidad apropiada.
- **Concurrencia:** evitar que una pestaña o proceso antiguo sobrescriba cambios posteriores; usar versión del registro o bloqueo proporcionado.
- **Artefactos históricos:** conservar originales inmutables o versiones de documentos y exportaciones cuando sea necesario acreditar qué se emitió.
- **Correo y avisos:** almacenar de forma duradera la intención de envío, registrar estados, reintentar fallos y admitir que la entrega exactamente una vez puede no ser garantizable.
- **Cron:** contrastar el intervalo programado por la aplicación con el **lanzador real del hosting**; WP-Cron no equivale automáticamente a un worker supervisado.
- **Continuidad:** probar restauraciones coordinadas de SQL, archivos y claves; verificar compatibilidad al revertir versiones.

Estas necesidades existen tanto sobre WordPress como sobre Laravel; Laravel ofrece utilidades más integradas para varias de ellas, no garantías automáticas.

## 8. Comparativa estratégica: WordPress con plugin propio vs. Laravel

| Dimensión | WordPress + plugin propio + SQL propio | Laravel |
|---|---|---|
| Enfoque | Plataforma ya operativa aprovechada como base | Framework específico de aplicaciones |
| Puesta en marcha | Muy sencilla con wizard y configuración base ya conocida | Requiere bootstrap, Composer, configuración y despliegue preparados |
| Funcionalidad disponible | Usuarios, sesiones, REST, hooks, administración básica | Framework y servicios; interfaz, administración y SSO deben integrarse |
| Rendimiento | Sobrecarga del core; mejora con plugins mínimos y SQL bien diseñado | Mayor control y potencial de optimización; no siempre menor latencia |
| Datos complejos | Viables mediante tablas y SQL propios | Modelos, migraciones y ORM más integrados |
| Seguridad | Core maduro y APIs de protección; riesgos compartidos entre plugins | Buenas primitivas integradas; más integración y operación bajo responsabilidad del equipo |
| Permisos avanzados | Deben diseñarse explícitamente en el plugin | Policies/Gates ayudan, pero las reglas siguen siendo propias |
| Transacciones y migraciones | Posibles; necesitan mayor disciplina e infraestructura propia | Abstracciones y herramientas integradas |
| Procesos asíncronos | WP-Cron, cron real y colas propias o añadidas | Scheduler, queues y workers con infraestructura adecuada |
| Pruebas con IA | Viables, especialmente con arquitectura modular | Convenciones y herramientas facilitan aislamiento y automatización |
| Mantenimiento | Baja barrera operativa inicial; atención a core/plugins y código propio | Mayor madurez de despliegue y actualizaciones de dependencias |
| Escalado | Adecuado para muchos casos; depende de arquitectura y hosting | Más flexible ante necesidades de procesos y servicios especializados |
| Coste inicial | Generalmente menor cuando ya existe una base operativa | Mayor primera inversión en base operativa común |
| Coste a largo plazo | Competitivo mientras la arquitectura siga manejable | Puede compensar en aplicaciones de elevada complejidad |

**Seguridad:** la migración a Laravel no elimina los problemas de permisos, datos personales, idempotencia o protección de documentos. El cambio de responsabilidad es de **producto preconfigurado** a **framework configurable**, con más componentes que integrar y operar. **Rendimiento:** no se atribuye un multiplicador de velocidad sin un benchmark equivalente en el mismo entorno.

### 8.1. Modelo de coste total

Para cada alternativa considerar **horas de aprovisionamiento, infraestructura, desarrollo de funcionalidades comunes, actualizaciones, pruebas, gestión de incidencias, restauraciones, transferencia de conocimiento y dependencia de personas o agentes**. Ahorrar CPU no es necesariamente relevante si aumenta el tiempo operativo; igualmente, ahorrar despliegue no compensa una brecha funcional grave.

### 8.2. Qué aporta una plantilla corporativa de Laravel

Si el equipo decide probar Laravel, conviene preparar una base reutilizable con autenticación OIDC, permisos, auditoría, migraciones, pruebas y pipeline de despliegue. **Compartir una plantilla no equivale a mantenimiento centralizado**: las copias requieren actualizaciones. El código común puede convertirse en paquetes versionados si su reutilización lo justifica. Antes hay que verificar en el alojamiento el soporte de PHP requerido, acceso a dependencias, cron, permisos, colas/workers y mecanismos de publicación.

## 9. Criterios de selección tecnológica

**WordPress suele encajar mejor** cuando la aplicación tiene alcance acotado o complejidad moderada, pocos componentes externos, lógica PHP convencional, acceso SSO y necesidad de publicar con mínima operación. También es claramente adecuado para sitios editoriales.

**Laravel merece estudio preferente** cuando se proyectan procesos asíncronos importantes, integraciones numerosas, APIs para múltiples clientes, una arquitectura de dominio grande, despliegues desacoplados o necesidades que obligarían a construir y mantener demasiada infraestructura propia alrededor del plugin.

**Desencadenantes para reevaluar** el estándar:

- Mediciones persistentes de rendimiento o saturación, tras optimizar SQL y hosting.
- Dificultad creciente para aislar, probar y desplegar cambios.
- Requisitos de colas, workers o escalado que el alojamiento no pueda atender razonablemente.
- Riesgos de seguridad o aislamiento derivados del modelo compartido de plugins.
- Alto coste de mantener soluciones transversales propias que Laravel ya resuelva con herramientas maduras.

La decisión debe formularse **por aplicación**, sin exigir migrar todas las existentes. La portabilidad mejora separando reglas de negocio, repositorios y adaptadores, pero nunca debe suponerse una migración sin costes de datos, identidad o historial.

## 10. Gobierno, controles y hoja de ruta del estándar

### Implantación mínima recomendada para toda aplicación

| Momento | Controles |
|---|---|
| Diseño | Clasificación de datos, responsables, requisitos funcionales, roles y ámbito, conservación, dependencias e integraciones |
| Desarrollo | Código versionado, SQL preparado, permisos por objeto, pruebas positivas y negativas, datos de prueba sintéticos |
| Preproducción | Migraciones, pruebas de concurrencia y fallo, verificación de SSO, rutas, cron, logs, ficheros y accesos alternativos |
| Publicación | Versión/commit trazable, copia coherente previa, paquete reproducible, plan de reversión, verificación postdespliegue |
| Operación | Parches, monitorización, revisión de eventos, restauración periódica, seguimiento de vulnerabilidades y caducidades |
| Evolución | Registro de hallazgos, prioridades justificadas, pruebas de regresión y medidas antes/después de optimizar |

### Hoja de ruta organizativa

**Corto plazo:** formalizar un checklist de publicación y una matriz común de autorización; auditar los plugins transversales de seguridad/OIDC y verificar las protecciones reales del hosting. Establecer convenciones para esquema, transacciones, logs y copias.

**Medio plazo:** construir una plantilla mínima de plugin corporativo con clases y controles reutilizables, pruebas y proceso de versiones. Añadir telemetría proporcionada a la criticidad; definir niveles mínimos de revisión de seguridad y recuperación por tipo de aplicación.

**Largo plazo:** contrastar de forma periódica costes, incidencias, tiempos de despliegue y límites medidos. Ejecutar un piloto Laravel **sólo cuando aporte información o resuelva una necesidad concreta**, comparando resultados sobre casos equivalentes.

## 11. Criterios para la revisión de arquitectura

Comprobar que se deniega el acceso cuando falta una autorización, que una operación fallida se revierte y que repetir una petición no duplica el efecto. Verificar también los documentos históricos y la paginación con datos representativos. Distinguir lo inspeccionado en el código de lo probado en ejecución y de lo pendiente de verificar.

## 12. Dictamen y política tecnológica propuesta

El modelo de **WordPress limpio + tema mínimo + seguridad transversal + SSO + plugin funcional propio + tablas SQL propias** es una opción válida y pragmática para construir aplicaciones corporativas. Su principal ventaja diferencial es combinar **baja fricción de despliegue y coste operativo contenido** con suficiente libertad para implementar software de negocio estructurado.

No debe confundirse esta conclusión con que WordPress sea siempre el framework óptimo o que el alojamiento pueda escalar indefinidamente. La calidad del sistema depende de su diseño SQL, controles de autorización, operaciones transaccionales, recuperación y capacidad de mantener el código a medida que crece.

**Política recomendada:** mantener WordPress como plataforma por defecto para las aplicaciones donde cumpla necesidades técnicas y operativas; exigir los mismos estándares de seguridad, integridad y pruebas que se exigirían a una aplicación independiente; y mantener Laravel como segunda vía tecnológica con criterios de adopción objetivos. Evolucionar con evidencia y sin migraciones preventivas.

---

## Referencias

[WordPress Plugin Security](https://developer.wordpress.org/plugins/security/), [WordPress REST API Authentication](https://developer.wordpress.org/rest-api/using-the-rest-api/authentication/), [OWASP ASVS](https://owasp.org/www-project-application-security-verification-standard/), [Laravel Documentation](https://laravel.com/docs).
