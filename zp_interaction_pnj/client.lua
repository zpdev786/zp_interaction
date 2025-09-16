local lockedPNJ = nil
local policeMissionBlip = nil
local addedPeds = {}

-- Validation du PNJ
function IsValidPed(ped)
    if not DoesEntityExist(ped) or IsPedAPlayer(ped) then return false end
    if IsPedDeadOrDying(ped, true) or IsPedInAnyVehicle(ped, false) then return false end
    if IsPedSwimming(ped) or IsPedInCombat(ped, 0) or IsPedFleeing(ped) then return false end
    if IsPedStill(ped) or IsPedUsingAnyScenario(ped) then return false end
    if not IsPedHuman(ped) then return false end
    return true
end

function PlayConversationAnimationForPNJ(ped)
    RequestAnimDict("amb@world_human_stand_mobile@male@text@base")
    RequestAnimDict("facials@gen_male@variations@normal")
    while not HasAnimDictLoaded("amb@world_human_stand_mobile@male@text@base") or not HasAnimDictLoaded("facials@gen_male@variations@normal") do
        Wait(100)
    end
    TaskPlayAnim(ped, "amb@world_human_stand_mobile@male@text@base", "base", 8.0, -8.0, -1, 1, 0, false, false, false)
    TaskPlayAnim(ped, "facials@gen_male@variations@normal", "facmood_neutral_loop", 8.0, -8.0, -1, 1, 0, false, false, false)
    FreezeEntityPosition(ped, true)

    Citizen.SetTimeout(Config.annimtime, function()
        ClearPedTasks(ped)
        FreezeEntityPosition(ped, false)
    end)
end

CreateThread(function()
    while true do
        Wait(5000)
        local peds = GetGamePool('CPed')
        for _, ped in pairs(peds) do
            if not addedPeds[ped] and IsValidPed(ped) then
                exports.ox_target:addLocalEntity(ped, {
                    {
                        name = 'pnj_interact',
                        icon = Config.Target.icon or 'comments',
                        label = Config.Target.label or 'Parler',
                        distance = 2.5,
                        onSelect = function(data)
                            PlayConversationAnimationForPNJ(ped) -- Lance l'animation de conversation pour le PNJ
                            TriggerEvent('zppnj:startDialogue', ped)
                        end
                    }
                }, {
                    distance = 3.0,
                    bone = nil,
                    size = vec3(1.5, 1.5, 2.0)
                })
                addedPeds[ped] = true
            end
        end
    end
end)

-- Gestion du dialogue
function showDialogue(step, entity, previousStep)
    local dialogue = Config.Dialogues[step]
    if not dialogue then return end

    local answers = type(dialogue.answers) == "function" and dialogue.answers() or dialogue.answers
    local options = {}

    for _, answer in ipairs(answers) do
        table.insert(options, {
            title = answer.text,
            onSelect = function()
                PlaySoundFrontend(-1, "SELECT", "HUD_FRONTEND_DEFAULT_SOUNDSET", true)
                if answer.action then answer.action(entity) end
                if answer.next then
                    showDialogue(answer.next, entity, step)
                end
            end
        })
    end

    if previousStep then
        table.insert(options, {
            title = "Retour",
            icon = "arrow-left",
            iconColor = "white",
            onSelect = function()
                PlaySoundFrontend(-1, "BACK", "HUD_FRONTEND_DEFAULT_SOUNDSET", true)
                showDialogue(previousStep, entity)
            end
        })
    else
        table.insert(options, {
            title = "Fermer",
            icon = "xmark",
            iconColor = "red",
            onSelect = function()
                PlaySoundFrontend(-1, "BACK", "HUD_FRONTEND_DEFAULT_SOUNDSET", true)
                lib.closeContext("pnj_dialogue")
            end
        })
    end

    local question = type(dialogue.question) == "function" and dialogue.question() or dialogue.question

    lib.registerContext({
        id = "pnj_dialogue",
        title = question,
        options = options,
        onBack = function()
            if previousStep then
                PlaySoundFrontend(-1, "BACK", "HUD_FRONTEND_DEFAULT_SOUNDSET", true)
                showDialogue(previousStep, entity)
            else
                PlaySoundFrontend(-1, "BACK", "HUD_FRONTEND_DEFAULT_SOUNDSET", true)
                lib.closeContext("pnj_dialogue")
            end
        end
    })

    lib.showContext("pnj_dialogue")
end

-- Événement pour démarrer le dialogue
RegisterNetEvent("zppnj:startDialogue", function(entity)
    showDialogue("start", entity)
end)

-- Blip pour les policiers
function SendMissionBlipToPolice(coords, label)
    TriggerServerEvent("zppnj:sendPoliceMissionBlip", {
        coords = coords,
        label = label or Config.Blips.police.label
    })
end

RegisterNetEvent("zppnj:createPoliceMissionBlip", function(data)
    if policeMissionBlip then
        RemoveBlip(policeMissionBlip)
        policeMissionBlip = nil
    end
    policeMissionBlip = AddBlipForCoord(data.coords)
    SetBlipSprite(policeMissionBlip, Config.Blips.police.sprite)
    SetBlipColour(policeMissionBlip, Config.Blips.police.colour)
    SetBlipScale(policeMissionBlip, Config.Blips.police.scale)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(data.label)
    EndTextCommandSetBlipName(policeMissionBlip)
end)

RegisterNetEvent("zppnj:removePoliceMissionBlip", function()
    if policeMissionBlip then
        RemoveBlip(policeMissionBlip)
        policeMissionBlip = nil
    end
end)

-- Missions
RegisterNetEvent("zppnj:startMissionClient", function(key)
    local m = Config.Missions[key]
    lib.notify({
        title = Config.Notifications.missionReceived.title,
        description = m.description,
        type = Config.Notifications.missionReceived.type,
        sound = Config.Notifications.missionReceived.sound
    })
    local player = PlayerPedId()
    local coords = GetEntityCoords(player)
    local closestPNJ = GetClosestPed(coords.x, coords.y, coords.z, 5.0, 1, 0, 0, 0, 0)
    if closestPNJ and DoesEntityExist(closestPNJ) then
        lockedPNJ = closestPNJ
    end
    if key == "kill_target" then TriggerEvent("zppnj:spawnTarget") end
    if key == "deliver_package" then TriggerEvent("zppnj:deliverPackage") end
    if key == "steal_car" then TriggerEvent("zppnj:stealCar") end
end)

RegisterNetEvent("zppnj:missionCompleted", function()
    local infos = Config.InfoMessages
    lib.notify({
        title = Config.Notifications.missionSuccess.title,
        description = infos[math.random(#infos)],
        type = Config.Notifications.missionSuccess.type,
        duration = Config.Notifications.missionSuccess.duration
    })
    if lockedPNJ then
        lockedPNJ = nil
    end
    TriggerEvent("zppnj:removePoliceMissionBlip")
end)

-- Mission : tuer un PNJ
RegisterNetEvent("zppnj:spawnTarget", function()
    local coords = Config.Missions.kill_target.locations[math.random(#Config.Missions.kill_target.locations)]
    SendMissionBlipToPolice(coords, "Cible suspecte")
    local model = Config.PedCible
    local weapon = Config.Weapon
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(10) end
    local ped = CreatePed(4, model, coords.x, coords.y, coords.z, 0.0, true, false)
    SetEntityAsMissionEntity(ped, true, true)
    GiveWeaponToPed(ped, GetHashKey(weapon), 250, false, true)
    TaskCombatPed(ped, PlayerPedId(), 0, 16)
    local blip = AddBlipForEntity(ped)
    SetBlipSprite(blip, Config.Blips.target.sprite)
    SetBlipColour(blip, Config.Blips.target.colour)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(Config.Blips.target.label)
    EndTextCommandSetBlipName(blip)
    Citizen.CreateThread(function()
        while true do
            Wait(1000)
            if IsEntityDead(ped) then
                TriggerServerEvent("zppnj:completeMission")
                RemoveBlip(blip)
                break
            end
        end
    end)
end)

-- Mission : livraison
RegisterNetEvent("zppnj:deliverPackage", function()
    local destination = Config.Missions.deliver_package.locations[math.random(#Config.Missions.deliver_package.locations)]
    SendMissionBlipToPolice(destination, "Livraison suspecte")
    local blip = AddBlipForCoord(destination)
    SetBlipSprite(blip, Config.Blips.delivery.sprite)
    SetBlipColour(blip, Config.Blips.delivery.colour)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(Config.Blips.delivery.label)
    EndTextCommandSetBlipName(blip)
    lib.notify(Config.Notifications.deliveryStart)
    Citizen.CreateThread(function()
        while true do
            Wait(1000)
            local playerCoords = GetEntityCoords(PlayerPedId())
            if #(playerCoords - destination) < 3.0 then
                TriggerServerEvent("zppnj:completeMission")
                TriggerEvent("zppnj:removePoliceMissionBlip")
                RemoveBlip(blip)
                break
            end
        end
    end)
end)

-- Mission : vol de voiture
RegisterNetEvent("zppnj:stealCar", function()
    local coords = Config.Missions.steal_car.locations[math.random(#Config.Missions.steal_car.locations)]
    SendMissionBlipToPolice(coords, "Vol de véhicule suspect")
    local model = "elegy"
    RequestModel(model)
    while not HasModelLoaded(model) do Wait(10) end
    local vehicle = CreateVehicle(model, coords.x, coords.y, coords.z, 0.0, true, false)
    SetVehicleDoorsLocked(vehicle, 1)
    SetEntityAsMissionEntity(vehicle, true, true)
    local blip = AddBlipForEntity(vehicle)
    SetBlipSprite(blip, Config.Blips.vehicle.sprite)
    SetBlipColour(blip, Config.Blips.vehicle.colour)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(Config.Blips.vehicle.label)
    EndTextCommandSetBlipName(blip)
    lib.notify(Config.Notifications.stealStart)
    Citizen.CreateThread(function()
        while true do
            Wait(1000)
            if IsPedInVehicle(PlayerPedId(), vehicle, true) then
                local health = GetVehicleEngineHealth(vehicle)
                if health > 800 then
                    TriggerServerEvent("zppnj:completeMission")
                    TriggerEvent("zppnj:removePoliceMissionBlip")
                    RemoveBlip(blip)
                    break
                else
                    lib.notify(Config.Notifications.vehicleDamaged)
                    TriggerEvent("zppnj:removePoliceMissionBlip")
                    RemoveBlip(blip)
                    break
                end
            end
        end
    end)
end)
