ESX = nil

if Config.UseESX then
    TriggerEvent("esx:getSharedObject", function(obj) ESX = obj end)
end

-- Identifier auslesen
local function getPlayerIdentifiersData(src)
    local license, discord

    for _, id in ipairs(GetPlayerIdentifiers(src)) do
        if string.sub(id, 1, 7) == "license" then
            license = id
        elseif string.sub(id, 1, 7) == "discord" then
            discord = id:gsub("discord:", "")
        end
    end

    return license, discord
end

RegisterNetEvent("veh_delete_zone:tryDeleteVehicle", function(plate, netId, spawnName)
    local src = source

    if Config.UseESX and ESX ~= nil then
        local xPlayer = ESX.GetPlayerFromId(src)
        if not xPlayer then return end

        local playerName = xPlayer.getName() or GetPlayerName(src)
        local identifier = xPlayer.identifier  -- DAS steht in deiner DB
        local license, discordId = getPlayerIdentifiersData(src)

        if not identifier then
            print("[veh_delete_zone] Kein Identifier gefunden fuer Spieler " .. tostring(src))
            return
        end

        print(("[veh_delete_zone] Versuche Fahrzeug zu loeschen. owner=%s plate=%s"):format(identifier, plate))

        -- FLEXIBLE KENNZEICHENSUCHE (mit/ohne Leerzeichen)
        MySQL.update(
            string.format(
                'DELETE FROM `%s` WHERE `%s` = ? AND REPLACE(TRIM(`%s`), " ", "") = REPLACE(?, " ", "")',
                Config.OwnedVehiclesTable,
                Config.OwnerColumn,
                Config.PlateColumn
            ),
            { identifier, plate },
            function(affectedRows)

                if affectedRows and affectedRows > 0 then
                    -- Fahrzeug am Client loeschen
                    TriggerClientEvent("veh_delete_zone:deleteClientVehicle", src, netId)
                    TriggerClientEvent("veh_delete_zone:notify", src, "~g~Fahrzeug wurde geloescht.")

                    print(("[veh_delete_zone] %s hat %s [%s] geloescht. owner=%s"):format(
                        playerName or "Unbekannt",
                        spawnName or "Unbekannt",
                        plate or "Unbekannt",
                        identifier or "None"
                    ))

                    sendDeleteLogToDiscord(playerName, license or identifier, discordId, plate, spawnName)

                else
                    TriggerClientEvent("veh_delete_zone:notify", src, "~r~Dieses Fahrzeug gehoert dir nicht oder existiert nicht in der DB.")
                    print(("[veh_delete_zone] Kein Eintrag geloescht fuer owner=%s plate=%s"):format(identifier, plate))
                end
            end
        )
    end
end)

-- Discord Logging
function sendDeleteLogToDiscord(playerName, licenseOrId, discordId, plate, spawnName)
    if not Config.DiscordWebhook or Config.DiscordWebhook == "" then return end

    local description = ("**Spieler:** %s\n**License/ID:** `%s`\n**Discord:** `%s`\n**Fahrzeug:** `%s`\n**Kennzeichen:** `%s`\n**Zeit:** <t:%d:f>"):format(
        playerName or "Unbekannt",
        licenseOrId or "Keine",
        discordId or "Keine",
        spawnName or "Unbekannt",
        plate or "Unbekannt",
        os.time()
    )

    local embed = {{
        ["title"] = "Fahrzeug geloescht",
        ["description"] = description,
        ["color"] = Config.DiscordColor or 16711680
    }}

    PerformHttpRequest(
        Config.DiscordWebhook,
        function(err, text, headers) end,
        "POST",
        json.encode({
            username = Config.DiscordName or "Vehicle-Log",
            avatar_url = Config.DiscordAvatar or "",
            embeds = embed
        }),
        { ["Content-Type"] = "application/json" }
    )
end
