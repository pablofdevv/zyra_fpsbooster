local fpsMode = false

local function ApplyMaxFPS()
    if not fpsMode then
        -- Restaurar a la normalidad
        ClearTimecycleModifier()
        ClearExtraTimecycleModifier()
        
        -- Restaurar densidad y demás
        SetPedDensityMultiplierThisFrame(1.0)
        SetScenarioPedDensityMultiplierThisFrame(1.0, 1.0)
        SetVehicleDensityMultiplierThisFrame(1.0)
        SetRandomVehicleDensityMultiplierThisFrame(1.0)
        SetParkedVehicleDensityMultiplierThisFrame(1.0)
        
        -- Restaurar luces y sombras
        CascadeShadowsSetCascadeBoundsScale(1.0)
        CascadeShadowsSetRetainAlphaHalfTransition(true)
        CascadeShadowsSetCascadeBounds(1.0)
        SetFlashLightFadeDistance(10.0)
        SetLightsCutoffDistanceTweak(10.0)
        DistantCopCarSirens(true)

        -- Restaurar detalles de mapa
        SetArtificialLightsState(false)
        
        TriggerEvent('chat:addMessage', { args = { '^1[FPS Booster]', '^0Modo FPS ^1Desactivado^0. Todo ha vuelto a la normalidad.' } })
    else
        -- Aplicar TimeCycle de baja calidad para renderizado rápido
        SetTimecycleModifier("yell_tunnel_nodrops")
        SetExtraTimecycleModifier("tunnel")

        TriggerEvent('chat:addMessage', { args = { '^1[FPS Booster]', '^0Modo Máximos FPS ^2Activado^0. ¡A volar!' } })
    end
end

-- Bucle infinito ultra agresivo para mantener las configuraciones a cero cuando está activado
CreateThread(function()
    while true do
        if fpsMode then
            Wait(0)
            -- 1. Desactivar densidades de NPCs y Tráfico para el cliente (libera carga de la CPU)
            SetPedDensityMultiplierThisFrame(0.0)
            SetScenarioPedDensityMultiplierThisFrame(0.0, 0.0)
            SetVehicleDensityMultiplierThisFrame(0.0)
            SetRandomVehicleDensityMultiplierThisFrame(0.0)
            SetParkedVehicleDensityMultiplierThisFrame(0.0)

            -- 2. Eliminar basura y detalles del mapa que cargan físicas
            RemoveVehiclesFromGeneratorsInArea(GetEntityCoords(PlayerPedId()) - 500.0, GetEntityCoords(PlayerPedId()) + 500.0)
            
            -- 3. Limpiar decals y efectos en el mundo
            RemoveDecalsInRange(GetEntityCoords(PlayerPedId()), 50.0)
            ClearAllBrokenGlass()
            ClearAllHelpMessages()
            LeaderboardsReadClearAll()
            ClearTerrainCoverAroundUpVector(GetEntityCoords(PlayerPedId()), 50.0, 1)

            -- 4. Sombras y gráficos forzados a lo más básico
            CascadeShadowsClearShadowSampleType()
            CascadeShadowsSetAircraftShadows(false)
            CascadeShadowsEnableEntityTracker(true)
            CascadeShadowsSetDynamicDepthMode(false)
            CascadeShadowsSetEntityTrackerScale(0.0)
            CascadeShadowsSetDynamicDepthValue(0.0)
            CascadeShadowsSetCascadeBoundsScale(0.0)
            SetFlashLightFadeDistance(0.0)
            SetLightsCutoffDistanceTweak(0.0)
            DistantCopCarSirens(false)

            -- 5. Optimizaciones variadas
            DisableVehicleDistantlights(true)
            SetArtificialLightsState(true) -- Quita muchas luces artificiales dinámicas
            SetArtificialLightsStateAffectsVehicles(false)
            
            -- Deshabilitar cosas como físicas de cuerda o de tela muy lejos
            RopeDrawShadowEnabled(false)
            
            -- Forzar distancias cortas de render
            OverrideLodscaleThisFrame(0.4)
        else
            Wait(1000) -- Si no está activado, comprobamos cada segundo para no consumir nada
        end
    end
end)

-- Bucle de recolección de basura de Lua para vaciar la memoria RAM/VRAM cacheada
CreateThread(function()
    while true do
        if fpsMode then
            Wait(5000) -- Cada 5 segundos limpia la RAM de scripts
            collectgarbage("collect")
            ClearAreaOfProjectiles(GetEntityCoords(PlayerPedId()), 400.0, 0)
            ClearAreaOfCops(GetEntityCoords(PlayerPedId()), 400.0, 0)
        else
            Wait(15000)
        end
    end
end)

-- Comando para activarlo y desactivarlo
RegisterCommand('fps', function()
    fpsMode = not fpsMode
    ApplyMaxFPS()
end, false)
