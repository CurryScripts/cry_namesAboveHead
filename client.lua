local gamerTags = {}
local playerNames = {}
local playerNameRequested = {}
local lastUpdate = {}
local lastOutsideCheck = {}

-- Intervall für Namens-Updates innerhalb der Reichweite (5 Sekunden)
local NAME_FETCH_COOLDOWN = 5000
-- Intervall für Tag-Entfernung außerhalb der Reichweite (30 Sekunden)
local OUTSIDE_CHECK_INTERVAL = 30000

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        local myServerId = GetPlayerServerId(PlayerId())
        local currentTime = GetGameTimer()

        for _, player in ipairs(GetActivePlayers()) do
            local ped = GetPlayerPed(player)
            local playerId = GetPlayerServerId(player)

            if playerId ~= myServerId and DoesEntityExist(ped) then
                local targetCoords = GetEntityCoords(ped)
                local distance = #(playerCoords - targetCoords)
                local maskDrawable = GetPedDrawableVariation(ped, 1)
                local hasMask = maskDrawable ~= -1 and maskDrawable ~= 0

                if distance <= 8.0 then
                    lastOutsideCheck[player] = nil

                    if not playerNameRequested[player] and (not lastUpdate[player] or currentTime - lastUpdate[player] > NAME_FETCH_COOLDOWN) then
                        lastUpdate[player] = currentTime
                        playerNameRequested[player] = true

                        ESX.TriggerServerCallback('getPlayerName', function(serverName)
                            if DoesEntityExist(ped) then
                                local displayName = (hasMask or not serverName) and "Fremder" or serverName

                                local tagNeedsUpdate = false

                                if playerNames[player] ~= displayName then
                                    tagNeedsUpdate = true
                                end

                                if not gamerTags[player] then
                                    tagNeedsUpdate = true
                                end

                                if tagNeedsUpdate then
                                    if gamerTags[player] then
                                        RemoveMpGamerTag(gamerTags[player])
                                    end

                                    gamerTags[player] = CreateFakeMpGamerTag(ped, displayName, false, false, "", 0)

                                    -- Stelle sicher, dass der Name angezeigt wird
                                    SetMpGamerTagVisibility(gamerTags[player], 0, true) -- NAME
                                    SetMpGamerTagVisibility(gamerTags[player], 2, false) -- HEALTH
                                    SetMpGamerTagVisibility(gamerTags[player], 4, false) -- AUDIO
                                    SetMpGamerTagVisibility(gamerTags[player], 7, false) -- WANTED
                                    SetMpGamerTagAlpha(gamerTags[player], 0, 255)

                                    playerNames[player] = displayName
                                end
                            end

                            playerNameRequested[player] = nil
                        end, playerId)
                    end

                else
                    if not lastOutsideCheck[player] or currentTime - lastOutsideCheck[player] > OUTSIDE_CHECK_INTERVAL then
                        lastOutsideCheck[player] = currentTime

                        if gamerTags[player] then
                            RemoveMpGamerTag(gamerTags[player])
                            gamerTags[player] = nil
                            playerNames[player] = nil
                            playerNameRequested[player] = nil
                            lastUpdate[player] = nil
                        end
                    end
                end

            elseif gamerTags[player] then
                RemoveMpGamerTag(gamerTags[player])
                gamerTags[player] = nil
                playerNames[player] = nil
                playerNameRequested[player] = nil
                lastUpdate[player] = nil
                lastOutsideCheck[player] = nil
            end
        end
    end
end)

RegisterNetEvent("updatePlayerNameTag")
AddEventHandler("updatePlayerNameTag", function(targetPlayerId, displayName)
    local target = nil

    for _, player in ipairs(GetActivePlayers()) do
        if GetPlayerServerId(player) == targetPlayerId then
            target = player
            break
        end
    end

    if target then
        local ped = GetPlayerPed(target)

        if gamerTags[target] then
            RemoveMpGamerTag(gamerTags[target])
        end

        gamerTags[target] = CreateFakeMpGamerTag(ped, displayName, false, false, "", 0)
        SetMpGamerTagVisibility(gamerTags[target], 0, true)
        SetMpGamerTagAlpha(gamerTags[target], 0, 255)

        playerNames[target] = displayName
        lastUpdate[target] = GetGameTimer()
    end
end)
