local isInZone = false

-- Blip fuer die Loesch-Zone erstellen
CreateThread(function()
    if not Config.Blip or not Config.Blip.enabled then
        return
    end

    local zone = Config.DeleteZone
    local blipCfg = Config.Blip

    local blip = AddBlipForCoord(zone.coords.x, zone.coords.y, zone.coords.z)
    SetBlipSprite(blip, blipCfg.sprite or 380)
    SetBlipDisplay(blip, 4)
    SetBlipScale(blip, blipCfg.scale or 0.8)
    SetBlipColour(blip, blipCfg.color or 1)
    SetBlipAsShortRange(blip, true)

    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(blipCfg.name or "Vehicle Delete")
    EndTextCommandSetBlipName(blip)
end)

CreateThread(function()
    while true do
        local sleep = 500
        local playerPed = PlayerPedId()
        local pedCoords = GetEntityCoords(playerPed)

        local zone = Config.DeleteZone
        local markerCfg = Config.Marker or {}

        local dist = #(pedCoords - zone.coords)

        -- Marker anzeigen
        if dist < zone.radius + 20.0 then
            sleep = 0

            local markerType = markerCfg.type or 1
            local r = markerCfg.r or 255
            local g = markerCfg.g or 0
            local b = markerCfg.b or 0
            local a = markerCfg.a or 150
            local zScale = markerCfg.zScale or 1.0

            -- Marker-Groesse passt sich automatisch an den Radius an
            local scaleX = zone.radius * 2.0
            local scaleY = zone.radius * 2.0

            DrawMarker(
                markerType,
                zone.coords.x, zone.coords.y, zone.coords.z - 1.0,
                0.0, 0.0, 0.0,
                0.0, 0.0, 0.0,
                scaleX, scaleY, zScale,
                r, g, b, a,
                false, true, 2, false, nil, nil, false
            )
        end

        -- Wenn Spieler in Zone ist
        if dist <= zone.radius then

            if IsPedInAnyVehicle(playerPed, false) then
                ShowHelpNotification("Druecke ~INPUT_CONTEXT~ um dieses Fahrzeug zu loeschen.")

                -- Spieler drueckt E -> sofort loeschen
                if IsControlJustReleased(0, 38) then
                    local vehicle = GetVehiclePedIsIn(playerPed, false)

                    -- Nur Fahrer darf loeschen
                    if GetPedInVehicleSeat(vehicle, -1) == playerPed then
                        local plate = GetVehicleNumberPlateText(vehicle)
                        -- plate NICHT bearbeiten, Server gleicht flexibel ab

                        local netId = NetworkGetNetworkIdFromEntity(vehicle)
                        local model = GetEntityModel(vehicle)
                        local spawnName = GetDisplayNameFromVehicleModel(model)

                        TriggerServerEvent("veh_delete_zone:tryDeleteVehicle", plate, netId, spawnName)
                    else
                        Notify("Du musst Fahrer sein.")
                    end
                end

            else
                ShowHelpNotification("Steige in dein Fahrzeug um es zu loeschen.")
            end
        end

        Wait(sleep)
    end
end)

-- Server loescht Fahrzeug
RegisterNetEvent("veh_delete_zone:deleteClientVehicle", function(netId)
    local veh = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(veh) then
        DeleteVehicle(veh)
    end
end)

-- Server Nachricht
RegisterNetEvent("veh_delete_zone:notify", function(msg)
    Notify(msg)
end)

-- Hilfsfunktionen

function Notify(msg)
    SetNotificationTextEntry("STRING")
    AddTextComponentString(msg)
    DrawNotification(false, false)
end

function ShowHelpNotification(msg)
    BeginTextCommandDisplayHelp("STRING")
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandDisplayHelp(0, false, false, 1)
end
