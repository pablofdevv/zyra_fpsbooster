# zyra_fpsbooster

Script de cliente para FiveM que activa un modo de bajo consumo gráfico con el comando `/fps`.

## Funciones verificadas

Al activar el modo (primer `/fps`):

- Pone a 0 cada frame las densidades de peatones, escenarios y vehículos (aleatorios, aparcados y de escenario).
- Aplica el timecycle `yell_tunnel_nodrops` con el modificador extra `tunnel`.
- Desactiva luces artificiales, luces lejanas de vehículos, sombras en cascada, cuerdas, sirenas lejanas y decals alrededor del jugador.
- Fuerza un nivel de detalle (LOD) de 0.4 cada frame.
- Cada 5 segundos ejecuta `collectgarbage("collect")` y limpia proyectiles y policías en un radio de 400 m.

Al desactivarlo (segundo `/fps`) restaura densidades, luces y sombras con valores normales.

## Tecnologias y dependencias

- Lua de cliente, `fx_version 'cerulean'`, `game 'gta5'`.
- No requiere ningún framework.
- Los mensajes se muestran con el evento `chat:addMessage`, así que necesita un recurso de chat que lo atienda (por ejemplo `zyra_chat`).

## Prerrequisitos

- Servidor FiveM con un recurso de chat que atienda `chat:addMessage`.

## Instalacion

1. Copia la carpeta `zyra_fpsbooster` en tu directorio `resources`.
2. En `server.cfg`:

```cfg
ensure zyra_fpsbooster
```

No hay SQL ni configuración que editar.

## Configuracion

No tiene archivo de configuración. Los valores están fijos en `client.lua`.

## Uso

- Comando `/fps` para alternar el modo.

## Estructura

- `fxmanifest.lua`: manifest del recurso.
- `client.lua`: todo el código (activación, bucles y restauración).

## Estado

- Instalación y rendimiento no probados. No he podido ejecutar FiveM aquí, así que no sé cuánto mejora el FPS ni si los efectos son visibles para el jugador.
- El bucle de cada frame (`Wait(0)`) llama a muchas natives mientras el modo está activo. Pendiente: medir el coste en CPU.
- La restauración no revierte todos los valores que el modo cambia. Por ejemplo, `DisableVehicleDistantlights(true)` y `RopeDrawShadowEnabled(false)` no se restauran al desactivar. Pendiente: comprobar el efecto tras desactivar el modo.
- `ClearAllBrokenGlass()`, `ClearAllHelpMessages()` y `LeaderboardsReadClearAll()` se llaman cada frame mientras el modo está activo. Pendiente: confirmar que no afectan a otros scripts del cliente.
- El manifest indica `author 'Antigravity'` y no incluye licencia.

## Licencia

La licencia de este recurso no está definida por el propietario. Hasta que se publique un archivo de licencia, no se conceden derechos de uso, copia o redistribución más allá de lo que el propietario autorice.
