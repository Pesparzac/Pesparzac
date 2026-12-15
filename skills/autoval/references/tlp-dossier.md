# Plantilla del dossier

Rellena exactamente esta estructura, sin añadir secciones ni prosa fuera de ella. El dossier completo debe poder leerse en menos de dos minutos.

```markdown
# Dossier técnico — [Nombre de la herramienta]

**Fecha de análisis:** AAAA-MM-DD
**Tecnología(s):** [lenguaje/formato + versión si aplica]
**Modo de análisis:** Estático

## Sumario
[2-4 líneas: qué hace la herramienta y para qué se usa. Sin valoración aquí, solo descripción.]

## Arquitectura

### Flujo

```mermaid
flowchart LR
    A[Input] --> B[Paso 1]
    B --> C[Paso 2]
    C --> D[Output]
    C -.-> E[(Sistema externo)]
```
[Ajustar a la herramienta real: pasos en el orden en que ocurren, y qué toca sistemas externos —marcarlos con línea punteada o distinguibles. Esto es el "qué pasa cuando se ejecuta".]

### Mapa de módulos

```mermaid
flowchart LR
    subgraph M1["módulo_1.py"]
        A[función_entrada]
        B[función_clave]
    end
    subgraph M2["módulo_2.py"]
        C[función_salida]
    end
    D[(fuente de datos)] --> A --> B --> C --> E[(salida)]
```
[Esto es el "cómo está organizado el código". Reglas de agrupación, ver `references/ins-ejes.md` — Mapa de módulos: máx. 8 agrupaciones visibles (módulo individual o grupo de módulos afines por propósito), máx. 5 nodos internos por agrupación, fuentes de datos del mismo tipo agrupadas. Si la herramienta es de un único fichero pequeño, este diagrama puede coincidir en gran parte con el de Flujo — está bien, no lo dupliques artificialmente, indícalo con una nota breve en vez de repetir el diagrama.]

## Evaluación por eje

| Eje | Veredicto | Justificación |
|---|---|---|
| Corrección funcional | ✅/⚠️/❌/N/A | [una línea, con evidencia] |
| Errores y casos límite | ✅/⚠️/❌/N/A | [una línea, con evidencia] |
| Efectos secundarios y reversibilidad | ✅/⚠️/❌/N/A | [una línea, con evidencia] |
| Seguridad | ✅/⚠️/❌/N/A | [una línea, con evidencia] |
| Mantenibilidad | ✅/⚠️/❌/N/A | [una línea, con evidencia] |
| Dependencias y portabilidad | ✅/⚠️/❌/N/A | [una línea, con evidencia] |
| Sobreingeniería y ruido de generación | ✅/⚠️/❌/N/A | [una línea, con evidencia] |
| Rendimiento y coste computacional | ✅/⚠️/❌/N/A | [una línea, con evidencia] |

## Posibles puntos de fallo
- [Lista corta, solo lo derivado de ❌/⚠️ en Errores, Efectos secundarios, Seguridad o Rendimiento y coste computacional]

## Puntos de mejora
- [Lista corta, solo lo derivado de ❌/⚠️ en Mantenibilidad o Sobreingeniería/ruido de generación (verbosidad, complejidad innecesaria, redundancia, contradicciones)]

## Observaciones fuera de alcance
[Omitir esta sección entera si no hay ninguna observación. Problemas detectados que exigen asumir un uso fuera del propósito declarado — sin icono de veredicto, no cuentan para el veredicto global.]
- [Observación]

## Recomendaciones
- [Máx. 5 líneas, accionables, priorizadas — qué hacer antes de aprobar sin reservas o de pasar a producción]

## Veredicto
**[APROBADO / APROBADO_CON_RESERVAS / NO_APROBADO]**
```
