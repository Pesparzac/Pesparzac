# Bajas de usuarios en Microsoft 365

[English](README.md) · [Scripts de PowerShell](../README.md)

A veces recibíamos la comunicación de una baja. Otras veces partíamos de una lista de cuentas que llevaban tiempo sin utilizarse. En ambos casos me interesaba, sobre todo, bloquear el acceso y recuperar las licencias.

En 2024 partí de una copia del [script de AdminDroid Team](https://github.com/admindroid-community/powershell-scripts/blob/master/Automate%20M365%20User%20Offboarding/M365UserOffBoarding.ps1). De las acciones que permitía elegir preparé dos combinaciones para poder procesar una cuenta o una lista completa.

| Variante | Cuándo la usaba | Particularidades |
| --- | --- | --- |
| [Soft](Invoke-InactivityOffboarding.ps1) | Bajas por inactividad | Usaba Graph Beta e incluía pasos para retirar roles de directorio y asignaciones de aplicaciones. Conservaba los alias y el teléfono. |
| [Advanced](Invoke-UserOffboarding.ps1) | Bajas comunicadas | Usaba Graph v1.0. También intentaba limpiar el teléfono del perfil, retirar alias SMTP, ocultar el buzón de las listas de direcciones y activar una respuesta automática. |

El nombre *Soft* puede llevar a engaño. La selección de cuentas se hacía antes de ejecutar el script. Una vez en la lista, también se bloqueaba la cuenta, se intentaba convertir el buzón en compartido y se retiraban las licencias.

## Proceso

Pasaba los UPN directamente o en un CSV de una columna sin cabecera. Los scripts se conectaban a Microsoft Graph y Exchange Online con un certificado de aplicación. Para cada usuario comprobaban la cuenta y el buzón, bloqueaban el acceso, procesaban los grupos, intentaban convertir el buzón, retiraban licencias y solicitaban la revocación de sesiones.

Si fallaba la conversión del buzón, quería que se intentara igualmente retirar las licencias. Para revisar una tanda de bajas tenía un CSV con una fila por cuenta y registros separados de usuarios desconocidos y errores.

## Qué haría hoy de otra manera

Añadiría una simulación previa con el motivo de la baja y los cambios previstos para cada cuenta. Después comprobaría si el acceso ha quedado bloqueado y qué licencias siguen asignadas.

También probaría ambas variantes con pertenencias conocidas. Al revisar la copia de Soft vi que las funciones de grupos y roles esperaban una lista que el script nunca cargaba. Era fácil interpretar la falta de datos como ausencia de permisos.

**Antes de ejecutar.** Ambos scripts realizan cambios reales sin simulación. Soft deja sin evaluar las pertenencias a grupos y los roles de directorio. Sí puede retirar la propiedad de grupos y las asignaciones de aplicaciones.
