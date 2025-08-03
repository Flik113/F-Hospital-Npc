

CreateThread(function()
    local npcModel = GetHashKey("s_m_m_doctor_01")
    RequestModel(npcModel)
    while not HasModelLoaded(npcModel) do Wait(0) end

    npc = CreatePed(1, npcModel, 298.1938, -587.1300, 42.2609, 63.2755, false, true)
    SetBlockingOfNonTemporaryEvents(npc, true)
    SetPedDiesWhenInjured(npc, false)
    SetPedCanPlayAmbientAnims(npc, true)
    SetPedCanRagdollFromPlayerImpact(npc, false)
    SetEntityInvincible(npc, true)
    FreezeEntityPosition(npc, true)
end)

exports.ox_target:addBoxZone({
    coords = vector3(298.1938, -587.1300, 42.2609),
    radius = 0.8,
    debug = false,
    options = {
        {
            name = 'npc_hospital_zone',
            icon = 'fa-solid fa-truck-medical',
            label = 'Hospital Services',
            distance = 1.5,
            onSelect = function()
                lib.registerContext({
                    id = 'hospital_menu',
                    title = 'Hospital Services',
                    options = {
                        {
                            title = '🩹 Heal Wounds',
                            description = 'NPC will heal you.',
                            icon = 'plus',
                            onSelect = function()
                                local ped = PlayerPedId()

                                ExecuteCommand("e sit")

                                RequestAnimDict("mini@repair")
                                while not HasAnimDictLoaded("mini@repair") do
                                    Wait(10)
                                end

                                TaskPlayAnim(npc, "mini@repair", "fixing_a_ped", 8.0, -8.0, 10000, 1, 0, false, false, false)

                                lib.progressCircle({
                                    duration = 10000,
                                    label = 'Healing in progress...',
                                    useWhileDead = false,
                                    canCancel = false,
                                    disable = {
                                        move = true,
                                        car = true,
                                        combat = true,
                                    }
                                })

                                ClearPedTasks(ped)
                                ClearPedTasks(npc)

                                TriggerServerEvent("npchospital:removeMoney")
                            end
                        },
                        {
                            title = '🧻 Buy Bandage',
                            description = 'Purchase bandages for treatment.',
                            icon = 'hand',
                            onSelect = function()
                                local input = lib.inputDialog('Buy Bandages', {
                                    { type = "number", label = "How many?", default = 1 }
                                })

                                if input and tonumber(input[1]) and tonumber(input[1]) > 0 then
                                    local amount = tonumber(input[1])
                                    TriggerServerEvent("npchospital:buyBandage", amount)
                                else
                                    lib.notify({
                                        title = 'Invalid Amount',
                                        description = 'Please enter a valid number.',
                                        type = 'error'
                                    })
                                end
                            end
                        },
                        {
                            title = '🩺 Check Health',
                            description = 'View your current health status.',
                            icon = 'heartbeat',
                            onSelect = function()
                                local health = GetEntityHealth(PlayerPedId())
                                lib.notify({
                                    title = 'Health Status',
                                    description = 'HP: ' .. health .. ' / 200',
                                    type = 'info'
                                })
                            end
                        }
                    }
                })
                lib.showContext('hospital_menu')
            end
        }
    }
})

RegisterNetEvent("npchospital:healPlayer", function()
    SetEntityHealth(PlayerPedId(), 200)
    lib.notify({
        title = 'Healed',
        description = 'NPC has healed you.',
        type = 'success'
    })
end)
