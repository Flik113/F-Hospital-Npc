RegisterNetEvent("npchospital:removeMoney", function()
    local removed = exports.ox_inventory:RemoveItem(source, "money", 500)

    if removed then
        TriggerClientEvent("npchospital:healPlayer", source)
    else
        lib.notify({
            title = 'No Money',
            description = 'You do not have enough money.',
            type = 'error'
        })
    end
end)

RegisterNetEvent("npchospital:buyBandage", function(amount)
    local src = source
    local price = 250 * amount
    local removed = exports.ox_inventory:RemoveItem(src, "money", price)

    if removed then
        exports.ox_inventory:AddItem(src, "bandage", amount)
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Purchase Successful',
            description = 'You bought ' .. amount .. ' bandage(s).',
            type = 'success'
        })
    else
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'No Money',
            description = 'You do not have enough money.',
            type = 'error'
        })
    end
end)