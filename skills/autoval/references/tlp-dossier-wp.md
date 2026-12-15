# Plantilla del dossier — perfil WordPress

Es la plantilla general (`references/tlp-dossier.md`) organizada en dos partes: una **ficha** que se lee en menos de dos minutos y unos **anexos** con el detalle. Las reglas de la general siguen valiendo: sin secciones ni prosa fuera de la plantilla, y evidencia en cada veredicto. Los diagramas pasan al anexo G con las mismas reglas de `references/ins-ejes.md` (*Mapa de módulos*).

```markdown
# Dossier técnico — [Nombre del plugin] [versión]

**Fecha de análisis:** AAAA-MM-DD
**Tecnología(s):** Plugin WordPress (PHP ≥ x.y, WP ≥ x.y)[, dependencias declaradas]
**Modo de análisis:** Estático · perfil WordPress
**Papel:** [plugin de herramienta / plugin de integración / control de integridad / tema mínimo]
**Tipo de revisión:** [Completa / Incremental] — [motivo: línea base del perfil WordPress / sin nota de versión: producto nuevo / sobre la x.y.z con cadena verificada / cambia el X % de las líneas / …]
**Leído en profundidad:** [todo el plugin (N archivos, ≈M líneas) / archivos y funciones concretos]

## Sumario
[2-4 líneas: qué hace el plugin y para qué. Contra qué se ha contrastado el propósito (nota, ficha, documentos de referencia). Sin nota ni ficha, de dónde sale el propósito supuesto.]

## Evaluación por eje

| Eje | Veredicto | Justificación |
|---|---|---|
| Corrección funcional | ✅/⚠️/❌ | [una línea, con evidencia] |
| Errores y casos límite | ✅/⚠️/❌ | [una línea] |
| Efectos secundarios y reversibilidad | ✅/⚠️/❌ | [una línea] |
| Seguridad | ✅/⚠️/❌ | [una línea que resume los nueve frentes: «a–i ✅ salvo f ⚠️ (…)». Detalle en el anexo A. Si no hubo barrido, se dice aquí] |
| Mantenibilidad | ✅/⚠️/❌ | [una línea] |
| Dependencias y portabilidad | ✅/⚠️/❌ | [una línea] |
| Sobreingeniería y ruido de generación | ✅/⚠️/❌ | [una línea] |
| Rendimiento y coste computacional | ✅/⚠️/❌ | [una línea, con el volumen usado para calibrar] |

## Bloqueantes
- [Bloqueante n.º y evidencia (archivo:línea)] — o «Ninguno».

## Posibles puntos de fallo
- [Como en la plantilla general]

## Puntos de mejora
- [Como en la plantilla general]

## Observaciones fuera de alcance
[Omitir si no hay ninguna.]
- [Observación]

## Recomendaciones
- [Máx. 5, accionables, priorizadas. Las pruebas concretas van al anexo F]

## Veredicto
**[APROBADO / APROBADO_CON_RESERVAS / NO_APROBADO]**


---

## Anexo A. Seguridad por frentes

| Frente | Veredicto | Evidencia |
|---|---|---|
| a. Entrada | ✅/⚠️/❌/N/A | [archivo:línea y qué se comprueba] |
| b. Salida | | |
| c. SQL | | |
| d. Autorización | | |
| e. CSRF | | |
| f. Superficie directa | | |
| g. Suplantación | | |
| h. Secretos y terceros | | |
| i. Datos personales (ENS) | | |

## Anexo B. Superficie expuesta

| Tipo | Identificador | Método | Sin sesión | Permiso exigido | Nonce | Saneado de entrada | Archivo:línea |
|---|---|---|---|---|---|---|---|

## Anexo C. Datos

| Almacén | Nombre | Contenido | Datos personales | Quién lo ve | Retención | Se borra al desinstalar |
|---|---|---|---|---|---|---|

## Anexo D. Barrido automático

**Herramientas:** [última línea de `preparar_wp.sh`: PHP x.y.z · PHP_CodeSniffer x.y · WPCS x.y · PHPCSUtils x.y · PHPCSExtra x.y · PHPCompatibility x.y · PHPCompatibilityWP x.y · PHPCompatibilityParagonie x.y], ruleset `assets/phpcs.xml` / [no disponibles: motivo]. `php -l`: [sin errores / errores].
**Resultados:** N en total — C confirmados, F falsos positivos, I informativos (`AlternativeFunctions`).

| Confirmado | Archivo:línea | Eje/frente |
|---|---|---|

| Falsos positivos (agrupados) | N | Motivo |
|---|---|---|

## Anexo E. Evolución
[Solo en revisión incremental.]
- **Cadena:** [continuidad de la versión anterior acreditada / no acreditada].
- **Cambios declarados comprobados:** [lista de la nota → archivo/función]
- **Cambios no declarados:** [archivo: qué cambia] — o «ninguno».
- **Leído en profundidad:** [funciones y puntos de llamada]
- **Diferencias de inventario:** [filas nuevas o distintas en B y C, y su revisión]

## Anexo F. Plan de pruebas del piloto

| # | Comprobación | URL o comando | Resultado esperado | Origen |
|---|---|---|---|---|

[Una fila por prueba concreta derivada de un hallazgo, un cambio o una suposición del análisis. «Origen» remite al eje, frente o anexo.]

## Anexo G. Diagramas

### Flujo
[mermaid, como en la plantilla general]

### Mapa de módulos
[mermaid, como en la plantilla general]
```
