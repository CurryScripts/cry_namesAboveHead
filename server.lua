ESX.RegisterServerCallback('getPlayerName', function(source, cb, targetId)
    local srcPlayer = ESX.GetPlayerFromId(source)
    local targetPlayer = ESX.GetPlayerFromId(targetId)

    if not srcPlayer or not targetPlayer then
        cb(nil)
        return
    end

    local srcIdentifier = srcPlayer.getIdentifier()
    local targetIdentifier = targetPlayer.getIdentifier()

    MySQL.Async.fetchScalar('SELECT known_players FROM users WHERE identifier = @identifier', {
        ['@identifier'] = targetIdentifier  
    }, function(jsonData)
        local knownList = {}

        if jsonData and jsonData ~= '' then
            knownList = json.decode(jsonData) or {}
        end

        local isKnown = false
        for _, id in pairs(knownList) do
            if id == srcIdentifier then  
                isKnown = true
                break
            end
        end

        if isKnown then
            print("Known player:", targetPlayer.getName())
            cb(targetPlayer.getName())
        else
            cb(nil)
        end
    end)
end)

