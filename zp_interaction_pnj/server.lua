ESX = nil

local ESX = exports['es_extended']:getSharedObject()

local webhook = Config.WebhookLogs

local function sendLog(title, message, color)
    local embed = {
        {
            title = title,
            description = message,
            color = color or 16777215,
            footer = { text = os.date("📅 %d/%m/%Y 🕒 %H:%M:%S") }
        }
    }

    PerformHttpRequest(webhook, function() end, "POST", json.encode({
        username = "zppnj Logs",
        embeds = embed
    }), { ["Content-Type"] = "application/json" })
end



RegisterNetEvent("zppnj:completeMission", function(missionKey)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    local coords = GetEntityCoords(GetPlayerPed(src))
    local discordId = xPlayer.getIdentifier():match("discord:(%d+)")
    local discordMention = discordId and ("<@" .. discordId .. ">") or "`non lié`"

    sendLog("✅ Mission terminée", string.format(
        "**%s** a terminé la mission `%s`\n📍 Coordonnées : `%.2f, %.2f, %.2f`\n🔗 Discord : %s",
        xPlayer.getName(),
        missionKey or "inconnue",
        coords.x, coords.y, coords.z,
        discordMention
    ), 65280)

    TriggerClientEvent("zppnj:missionCompleted", src)

    for _, playerId in ipairs(GetPlayers()) do
        local xPlayer = ESX.GetPlayerFromId(playerId)
        if xPlayer and xPlayer.getJob().name == "police" then
            TriggerClientEvent("zppnj:removePoliceMissionBlip", playerId)
        end
    end
end)

RegisterNetEvent("zppnj:payService", function(amount)
    local src = source
    local hasCash = exports.ox_inventory:Search(src, 'count', 'money')
    local xPlayer = ESX.GetPlayerFromId(src)
    local coords = GetEntityCoords(GetPlayerPed(src))
    local discordId = xPlayer.getIdentifier():match("discord:(%d+)")
    local discordMention = discordId and ("<@" .. discordId .. ">") or "`non lié`"

    if hasCash >= amount then
        exports.ox_inventory:RemoveItem(src, 'money', amount)

        sendLog("💸 Paiement accepté", string.format(
            "**%s** a payé `$%s` pour une information\n📍 Coordonnées : `%.2f, %.2f, %.2f`\n🔗 Discord : %s",
            xPlayer.getName(),
            amount,
            coords.x, coords.y, coords.z,
            discordMention
        ), 3066993)

        TriggerClientEvent("zppnj:missionCompleted", src)
    else
        sendLog("❌ Paiement refusé", string.format(
            "**%s** a tenté de payer `$%s` mais n’a pas assez d’argent\n📍 Coordonnées : `%.2f, %.2f, %.2f`\n🔗 Discord : %s",
            xPlayer.getName(),
            amount,
            coords.x, coords.y, coords.z,
            discordMention
        ), 16711680)

        TriggerClientEvent("ox_lib:notify", src, {
            title = "Argent insuffisant",
            description = "Tu n’as pas assez d’argent sur toi.",
            type = "error",
            sound = {
                set = 'HUD_FRONTEND_DEFAULT_SOUNDSET',
                name = 'CONTINUE'
            }
        })
    end
end)


RegisterNetEvent("zppnj:sendPoliceMissionBlip", function(data)
    local players = ESX.GetExtendedPlayers("job", "police")

    for _, xPlayer in pairs(players) do
        TriggerClientEvent("zppnj:createPoliceMissionBlip", xPlayer.source, data)
    end
end)
