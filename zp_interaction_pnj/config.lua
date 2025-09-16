Config = {}

-- ⏱️ Cooldown entre deux interactions avec le même PNJ (en secondes)
Config.PNJCooldown = 60

-- 🔫 PNJ cible
Config.Weapon = "WEAPON_PISTOL"
Config.PedCible = "a_m_m_hillbilly_01"
Config.WebhookLogs = "https://discord.com/api/webhooks/..."


-- 💰 Prix d’achat de l’information
Config.InfoPrice = 500
Config.annimtime = 30000


-- 💬 Infos aléatoires obtenues après mission
Config.InfoMessages = {
    "Un coffre est planqué derrière les conteneurs rouges au port.",
    "Le dealer de Grove Street a du stock aujourd’hui.",
    "Les flics patrouillent plus en centre-ville à cause des braquages.",
    "Va voir l’entrepôt abandonné près de la rivière pour des armes.",
    "Un type louche achète des trucs illégaux près du motel de Sandy Shores.",
    "Le tunnel sous l’autoroute cache parfois des cargaisons.",
    "Un van noir circule avec des armes dans le coffre.",
    "Le vieux hangar de Paleto Bay est utilisé pour des échanges discrets.",
    "Un contact vend des faux papiers près du tribunal.",
    "Le parking souterrain du casino abrite des deals nocturnes."
}

-- 🎯 OX Target
Config.Target = {
    label = "Parler au PNJ",
    icon = "fa-solid fa-comment",
    name = "talk_to_pnj"
}

-- 🔔 Notifications
Config.Notifications = {
    pnjBusy = {
        title = "PNJ occupé",
        description = "Ce PNJ ne veut pas te reparler pour l'instant.",
        type = "error",
        sound = { set = 'HUD_FRONTEND_DEFAULT_SOUNDSET', name = 'ERROR' }
    },
    missionReceived = {
        title = "Mission reçue",
        type = "inform",
        sound = { set = 'HUD_FRONTEND_DEFAULT_SOUNDSET', name = 'CONTINUE' }
    },
    missionSuccess = {
        title = "Info obtenue",
        type = "success",
        duration = 7000
    },
    missionFailed = {
        title = "Mission échouée",
        description = "Tu as échoué la mission.",
        type = "error",
        sound = { set = 'HUD_FRONTEND_DEFAULT_SOUNDSET', name = 'CONTINUE' }
    },
    vehicleDamaged = {
        title = "Voiture abîmée",
        description = "Mission échouée.",
        type = "error",
        sound = { set = 'HUD_FRONTEND_DEFAULT_SOUNDSET', name = 'CONTINUE' }
    },
    deliveryStart = {
        title = "Livraison en cours",
        description = "Apporte le colis au point indiqué sans te faire repérer.",
        type = "inform"
    },
    stealStart = {
        title = "Mission en cours",
        description = "Récupère le véhicule sans trop l'abîmer.",
        type = "inform"
    }
}

-- 📍 Blips
Config.Blips = {
    police = {
        sprite = 161,
        colour = 1,
        scale = 1.0,
        label = "Activité suspecte"
    },
    target = {
        sprite = 432,
        colour = 1,
        label = "Cible armée"
    },
    delivery = {
        sprite = 478,
        colour = 2,
        label = "Point de livraison"
    },
    vehicle = {
        sprite = 225,
        colour = 3,
        label = "Voiture à voler"
    }
}

-- 📦 Missions disponibles
Config.Missions = {
    kill_target = {
        label = "Éliminer un PNJ",
        description = "Un type traîne près du motel. Tue-le discrètement.",
        reward = "info",
        locations = {
            vector4(582.14, 2117.26, 74.62, 237.17),
            vector3(1432.0, 3659.0, 33.0),
           --[[ vector3(1692.0, 3585.0, 35.6),
            vector3(1225.0, 2725.0, 38.0),
            vector3(1005.0, 2650.0, 39.5),
            vector3(850.0, 2190.0, 52.0),
            vector3(720.0, 2030.0, 58.0),
            vector3(600.0, 1800.0, 40.0),
            vector3(450.0, 1700.0, 42.0),
            vector3(300.0, 1600.0, 45.0)]]--
        }
    },
    deliver_package = {
        label = "Livrer un colis",
        description = "Apporte ce sac à Sandy Shores sans te faire repérer.",
        reward = "info",
        locations = {
            vector3(1950.0, 3840.0, 32.0),
            vector3(1870.0, 3820.0, 32.0),
            vector3(1790.0, 3800.0, 32.0),
            vector3(1710.0, 3780.0, 32.0),
            vector3(1630.0, 3760.0, 32.0)
        }
    },
    steal_car = {
        label = "Voler une voiture",
        description = "Récupère une Elegy derrière le Vanilla Unicorn et ramène-la intacte.",
        reward = "info",
        locations = {
            vector3(132.0, -1305.0, 29.0),
            vector3(150.0, -1290.0, 29.0),
            vector3(170.0, -1275.0, 29.0),
            vector3(190.0, -1260.0, 29.0),
            vector3(210.0, -1245.0, 29.0)
        }
    }
}

-- 🗨️ Dialogue PNJ
Config.Dialogues = {
    ["start"] = {
        question = "Salut, comment tu vas ?",
        answers = {
            { text = "Nickel", next = "happy" },
            { text = "Pas bien", next = "sad" },
            { text = "Je cherche des infos", next = "info_access" }
        }
    },
    ["happy"] = {
        question = "Super ! Tu veux discuter de quoi ?",
        answers = {
            { text = "Parler de la ville", next = "city_talk" },
            { text = "Demander un service", next = "service" },
            { text = "Rien, merci !", next = nil }
        }
    },
    ["sad"] = {
        question = "Oh non, pourquoi ça ne va pas ?",
        answers = {
            { text = "J’ai perdu mon portefeuille", next = "wallet_lost" },
            { text = "La vie est dure...", next = "life_hard" },
            { text = "Laisse tomber", next = nil }
        }
    },
    ["city_talk"] = {
        question = "Cette ville est folle, non ? Entre les gangs et les flics, c’est jamais calme.",
        answers = {
            { text = "Ouais, c’est vrai", next = nil },
            { text = "Tu exagères", next = nil }
        }
    },
    ["wallet_lost"] = {
        question = "C’est pas de chance... Tu devrais vérifier près des bancs publics.",
        answers = {
            { text = "Merci pour l’info !", next = nil }
        }
    },
    ["life_hard"] = {
        question = "La vie est dure pour tout le monde ici... Bon courage.",
        answers = {
            { text = "Merci...", next = nil }
        }
    },
    ["service"] = {
        question = "Un service ? Ça dépend... Tu as de l’argent ?",
        answers = {
            { text = "Combien tu veux ?", next = "service_price" },
            { text = "Non, merci", next = nil }
        }
    },
    ["service_price"] = {
        question = "Disons $" .. Config.InfoPrice .. " pour commencer.",
        answers = {
            { text = "Voilà ton argent", next = nil, action = function() TriggerServerEvent("zppnj:payService", Config.InfoPrice) end },
            { text = "Trop cher, oublie", next = nil }
        }


            },
    ["info_access"] = {
        question = "Les infos que j’ai sont précieuses... Tu veux bosser pour moi ou tu paies ?",
        answers = {
            {
                text = "Je paie $" .. Config.InfoPrice,
                next = nil,
                action = function()
                    TriggerServerEvent("zppnj:payService", Config.InfoPrice)
                end
            },
            {
                text = "Je préfère faire une mission",
                next = "choose_mission"
            }
        }
    },
    ["choose_mission"] = {
        question = "Voici ce que j’ai pour toi...",
        answers = {
            {
                text = Config.Missions.kill_target.label,
                next = nil,
                action = function()
                    TriggerEvent("zppnj:startMissionClient", "kill_target")
                end
            },
            {
                text = Config.Missions.deliver_package.label,
                next = nil,
                action = function()
                    TriggerEvent("zppnj:startMissionClient", "deliver_package")
                end
            },
            {
                text = Config.Missions.steal_car.label,
                next = nil,
                action = function()
                    TriggerEvent("zppnj:startMissionClient", "steal_car")
                end
            }
        }
    }
}