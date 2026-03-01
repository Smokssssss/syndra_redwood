local Config = lib.require('shared.config')
local ESX = exports.es_extended:getSharedObject()

local cooldowns = {}
local activeActions = {}



local function log(message)
    if not Config.EnableLogs then
        return
    end

    print(('[syndra_redwood] %s'):format(message))
end

local function notify(src, data)
    TriggerClientEvent('syndra_redwood:notify', src, data)
end

local function getPlayer(src)
    return ESX.GetPlayerFromId(src)
end

local function hasJobAccess(player, minGrade)
    if not Config.RequireJob then
        return true
    end

    if not player or not player.job then
        return false
    end

    if player.job.name ~= Config.JobName then
        return false
    end

    return (player.job.grade or 0) >= (minGrade or 0)
end

local function canCarryItem(src, item, count)
    return exports.ox_inventory:CanCarryItem(src, item, count)
end

local function getItemCount(src, item)
    return exports.ox_inventory:GetItemCount(src, item)
end

local function addItem(src, item, count)
    return exports.ox_inventory:AddItem(src, item, count)
end

local function removeItem(src, item, count)
    return exports.ox_inventory:RemoveItem(src, item, count)
end

local function formatIngredients(ingredients)
    local parts = {}

    for _, ingredient in ipairs(ingredients) do
        local label = Config.ItemLabels[ingredient.item] or ingredient.item
        parts[#parts + 1] = ('%sx %s'):format(ingredient.amount, label)
    end

    return table.concat(parts, ' + ')
end

local function setCooldown(src, action, cooldown)
    cooldowns[src] = cooldowns[src] or {}
    cooldowns[src][action] = os.time() + cooldown
end

local function isOnCooldown(src, action)
    local playerCooldowns = cooldowns[src]
    if not playerCooldowns or not playerCooldowns[action] then
        return false
    end

    return os.time() < playerCooldowns[action]
end

local function clearActiveAction(src)
    activeActions[src] = nil
end

local function registerActiveAction(src, action, id)
    activeActions[src] = { action = action, id = id }
end

local function validateActiveAction(src, action, id)
    local active = activeActions[src]
    if not active then
        return false
    end

    if active.action ~= action then
        return false
    end

    return active.id == id
end

AddEventHandler('playerDropped', function()
    local src = source
    cooldowns[src] = nil
    activeActions[src] = nil
end)

TriggerEvent('esx_society:registerSociety', Config.JobName, 'Redwood', 'society_' ..Config.JobName, 'society_' ..Config.JobName, {type = 'private'})

RegisterNetEvent('syndra_redwood:requestHarvest', function(pointId)
    local src = source
    local player = getPlayer(src)
    local point = Config.Harvest.points[pointId]

    if not point then
        return
    end

    if not hasJobAccess(player, point.minGrade) then
        notify(src, { description = 'Accès refusé.', type = 'error' })
        return
    end

    if isOnCooldown(src, 'harvest') then
        notify(src, { description = 'Vous devez patienter avant de recommencer.', type = 'error' })
        return
    end

    if not canCarryItem(src, Config.Harvest.item, Config.Harvest.amount) then
        notify(src, { description = 'Inventaire plein.', type = 'error' })
        return
    end

    registerActiveAction(src, 'harvest', pointId)

    TriggerClientEvent('syndra_redwood:startAction', src, {
        action = 'harvest',
        id = pointId,
        duration = Config.Harvest.time,
        label = 'Récolte en cours...',
        anim = Config.Harvest.anim
    })
end)

RegisterNetEvent('syndra_redwood:requestProcessing', function()
    local src = source
    local player = getPlayer(src)
    local processing = Config.Processing

    if not hasJobAccess(player, processing.minGrade) then
        notify(src, { description = 'Accès refusé.', type = 'error' })
        return
    end

    if isOnCooldown(src, 'processing') then
        notify(src, { description = 'Veuillez patienter avant de recommencer.', type = 'error' })
        return
    end

    for _, input in ipairs(processing.inputs) do
        if getItemCount(src, input.item) < input.amount then
            local itemLabel = Config.ItemLabels[input.item] or input.item
            notify(src, { description = ('Vous manquez de %s.'):format(itemLabel), type = 'error' })
            return
        end
    end

    if not canCarryItem(src, processing.output.item, processing.output.amount) then
        notify(src, { description = 'Inventaire plein.', type = 'error' })
        return
    end

    registerActiveAction(src, 'processing', 0)

    TriggerClientEvent('syndra_redwood:startAction', src, {
        action = 'processing',
        id = 0,
        duration = processing.time,
        label = 'Traitement en cours...',
        anim = processing.anim
    })
    TriggerClientEvent('syndra_redwood:startToxicSmoke', src, processing.time)
end)

RegisterNetEvent('syndra_redwood:requestGrinding', function()
    local src = source
    local player = getPlayer(src)
    local grinding = Config.Grinding

    if not hasJobAccess(player, grinding.minGrade) then
        notify(src, { description = 'Accès refusé.', type = 'error' })
        return
    end

    if isOnCooldown(src, 'grinding') then
        notify(src, { description = 'Veuillez patienter avant de recommencer.', type = 'error' })
        return
    end

    if getItemCount(src, grinding.input.item) < grinding.input.amount then
        notify(src, { description = 'Vous manquez de tabac traité.', type = 'error' })
        return
    end

    if not canCarryItem(src, grinding.output.item, grinding.output.amount) then
        notify(src, { description = 'Inventaire plein.', type = 'error' })
        return
    end

    registerActiveAction(src, 'grinding', 0)

    TriggerClientEvent('syndra_redwood:startAction', src, {
        action = 'grinding',
        id = 0,
        duration = grinding.time,
        label = 'Broyage en cours...',
        anim = grinding.anim
    })
end)

RegisterNetEvent('syndra_redwood:requestCraftMenu', function()
    local src = source
    local player = getPlayer(src)

    if not hasJobAccess(player, Config.Crafting.minGrade) then
        notify(src, { description = 'Accès refusé.', type = 'error' })
        return
    end

    local recipes = {}

    for _, recipe in ipairs(Config.Crafting.recipes) do
        local label = recipe.label
        local outputLabel = Config.ItemLabels[recipe.output.item] or recipe.output.item
        local description = ('%s -> %sx %s'):format(formatIngredients(recipe.ingredients), recipe.output.amount, outputLabel)

        local hasIngredients = true
        for _, ingredient in ipairs(recipe.ingredients) do
            if getItemCount(src, ingredient.item) < ingredient.amount then
                hasIngredients = false
                break
            end
        end

        recipes[#recipes + 1] = {
            id = recipe.id,
            label = label,
            description = description,
            hasIngredients = hasIngredients
        }
    end

    TriggerClientEvent('syndra_redwood:openCraftMenu', src, recipes)
end)

RegisterNetEvent('syndra_redwood:requestCraft', function(recipeId)
    local src = source
    local player = getPlayer(src)

    if not hasJobAccess(player, Config.Crafting.minGrade) then
        notify(src, { description = 'Accès refusé.', type = 'error' })
        return
    end

    local recipe

    for _, entry in ipairs(Config.Crafting.recipes) do
        if entry.id == recipeId then
            recipe = entry
            break
        end
    end

    if not recipe then
        return
    end

    if isOnCooldown(src, 'crafting') then
        notify(src, { description = 'Veuillez patienter avant de recommencer.', type = 'error' })
        return
    end

    for _, ingredient in ipairs(recipe.ingredients) do
        if getItemCount(src, ingredient.item) < ingredient.amount then
            notify(src, { description = 'Ingrédients insuffisants.', type = 'error' })
            return
        end
    end

    if not canCarryItem(src, recipe.output.item, recipe.output.amount) then
        notify(src, { description = 'Inventaire plein.', type = 'error' })
        return
    end

    registerActiveAction(src, 'crafting', recipeId)

    TriggerClientEvent('syndra_redwood:startAction', src, {
        action = 'crafting',
        id = recipeId,
        duration = Config.Crafting.time,
        label = ('Fabrication de %s...'):format(recipe.label),
        anim = Config.Crafting.anim
    })
end)

RegisterNetEvent('syndra_redwood:requestPackagingMenu', function()
    local src = source
    local player = getPlayer(src)

    if not Config.Packaging then
        return
    end

    if not hasJobAccess(player, Config.Packaging.minGrade) then
        notify(src, { description = 'Accès refusé.', type = 'error' })
        return
    end

    local recipes = {}

    for _, recipe in ipairs(Config.Packaging.recipes) do
        local hasIngredients = true
        local description = ''

        for i, ingredient in ipairs(recipe.ingredients) do
            local count = getItemCount(src, ingredient.item)
            local label = Config.ItemLabels[ingredient.item] or ingredient.item
            
            description = description .. ('%s: %d/%d'):format(label, count, ingredient.amount)
            
            if i < #recipe.ingredients then
                description = description .. ' | '
            end

            if count < ingredient.amount then
                hasIngredients = false
            end
        end

        recipes[#recipes + 1] = {
            id = recipe.id,
            label = recipe.label,
            description = description,
            hasIngredients = hasIngredients
        }
    end
RegisterNetEvent('syndra_redwood:requestPackaging', function(recipeId)
    local src = source
    local player = getPlayer(src)

    if not Config.Packaging then
        return
    end

    if not hasJobAccess(player, Config.Packaging.minGrade) then
        notify(src, { description = 'Accès refusé.', type = 'error' })
        return
    end

    local recipe

    for _, entry in ipairs(Config.Packaging.recipes) do
        if entry.id == recipeId then
            recipe = entry
            break
        end
    end

    if not recipe then
        return
    end

    if isOnCooldown(src, 'packaging') then
        notify(src, { description = 'Veuillez patienter avant de recommencer.', type = 'error' })
        return
    end

    for _, ingredient in ipairs(recipe.ingredients) do
        if getItemCount(src, ingredient.item) < ingredient.amount then
            notify(src, { description = 'Ingrédients insuffisants.', type = 'error' })
            return
        end
    end

    if not canCarryItem(src, recipe.output.item, recipe.output.amount) then
        notify(src, { description = 'Inventaire plein.', type = 'error' })
        return
    end

    registerActiveAction(src, 'packaging', recipeId)

    TriggerClientEvent('syndra_redwood:startAction', src, {
        action = 'packaging',
        id = recipeId,
        duration = Config.Packaging.time,
        label = ('Mise en paquet: %s...'):format(recipe.label),
        anim = Config.Packaging.anim
    })
end)

    TriggerClientEvent('syndra_redwood:openPackagingMenu', src, recipes)
end)

RegisterNetEvent('syndra_redwood:requestSellMenu', function()
    local src = source
    local player = getPlayer(src)

    if not hasJobAccess(player, Config.Sell.minGrade) then
        notify(src, { description = 'Accès refusé.', type = 'error' })
        return
    end

    local items = {}

    for itemName, info in pairs(Config.Sell.items) do
        local label = Config.ItemLabels[itemName] or itemName
        local accountLabel = info.account == 'bank' and 'Banque' or (info.account == 'money' and 'Espèces' or 'Argent sale')
        local playerItemCount = getItemCount(src, itemName)

        items[#items + 1] = {
            name = itemName,
            label = label,
            description = ('%s$ / unité (%s) - Vous en avez: %s'):format(info.price, accountLabel, playerItemCount),
            count = playerItemCount
        }
    end

    TriggerClientEvent('syndra_redwood:openSellMenu', src, items)
end)

RegisterNetEvent('syndra_redwood:requestSellFarmingMenu', function()
    local src = source
    local player = getPlayer(src)

    if not hasJobAccess(player, Config.SellFarming.minGrade) then
        notify(src, { description = 'Accès refusé.', type = 'error' })
        return
    end

    local items = {}

    for itemName, info in pairs(Config.SellFarming.items) do
        local label = Config.ItemLabels[itemName] or itemName
        local accountLabel = info.account == 'black_money' and 'Argent sale' or 'Espèces'
        local playerItemCount = getItemCount(src, itemName)

        items[#items + 1] = {
            name = itemName,
            label = label,
            description = ('%s$ / unité (%s) - Vous en avez: %s'):format(info.price, accountLabel, playerItemCount),
            count = playerItemCount
        }
    end

    TriggerClientEvent('syndra_redwood:openSellMenu', src, items)
end)

RegisterNetEvent('syndra_redwood:requestSell', function(itemName, amount)
    local src = source
    local player = getPlayer(src)
    local sellConfig = Config.Sell.items[itemName] or Config.SellFarming.items[itemName]

    amount = tonumber(amount) or 0

    if amount <= 0 then
        return
    end

    if not hasJobAccess(player, 0) then
        notify(src, { description = 'Accès refusé.', type = 'error' })
        return
    end

    if not sellConfig then
        return
    end

    if getItemCount(src, itemName) < amount then
        notify(src, { description = 'Vous ne possédez pas cette quantité.', type = 'error' })
        return
    end

    local total = sellConfig.price * amount

    if not removeItem(src, itemName, amount) then
        notify(src, { description = 'Erreur lors de la vente.', type = 'error' })
        return
    end

    if sellConfig.account == 'black_money' then
        exports.ox_inventory:AddItem(src, 'black_money', total)
    elseif sellConfig.account == 'bank' then
        player.addAccountMoney('bank', total)
    else
        player.addMoney(total)
    end

    notify(src, { description = ('Vente effectuée: %s$'):format(total), type = 'success' })
    log(('%s a vendu %s x%s pour %s$'):format(GetPlayerName(src), itemName, amount, total))
end)

RegisterNetEvent('syndra_redwood:requestOpenStash', function(stashId)
    local src = source
    local player = getPlayer(src)

    for _, stash in ipairs(Config.Stashes) do
        if stash.id == stashId then
            if not hasJobAccess(player, stash.minGrade) then
                notify(src, { description = 'Accès refusé.', type = 'error' })
                return
            end

            exports.ox_inventory:RegisterStash(stash.id, stash.label, stash.slots, stash.weight, false)
            TriggerClientEvent('syndra_redwood:openStash', src, stash.id)
            return
        end
    end
end)

RegisterNetEvent('syndra_redwood:requestBossMenu', function()
    local src = source
    local player = getPlayer(src)

    if not hasJobAccess(player, Config.BossMenu.minGrade) then
        notify(src, { description = 'Accès refusé.', type = 'error' })
        return
    end

    TriggerClientEvent('syndra_redwood:openBossMenu', src)
end)

RegisterNetEvent('syndra_redwood:finishAction', function(action, id)
    local src = source

    if not validateActiveAction(src, action, id) then
        return
    end

    clearActiveAction(src)

    if action == 'harvest' then
        if not canCarryItem(src, Config.Harvest.item, Config.Harvest.amount) then
            notify(src, { description = 'Inventaire plein.', type = 'error' })
            return
        end

        addItem(src, Config.Harvest.item, Config.Harvest.amount)
        setCooldown(src, 'harvest', Config.Harvest.cooldown or Config.DefaultCooldown)
        notify(src, { description = 'Vous avez récolté du tabac.', type = 'success' })
        return
    end

    if action == 'processing' then
        local processing = Config.Processing

        for _, input in ipairs(processing.inputs) do
            if getItemCount(src, input.item) < input.amount then
                local itemLabel = Config.ItemLabels[input.item] or input.item
                notify(src, { description = ('Vous manquez de %s.'):format(itemLabel), type = 'error' })
                return
            end
        end

        for _, input in ipairs(processing.inputs) do
            if not removeItem(src, input.item, input.amount) then
                notify(src, { description = 'Erreur lors du traitement.', type = 'error' })
                return
            end
        end

        addItem(src, processing.output.item, processing.output.amount)
        setCooldown(src, 'processing', processing.cooldown or Config.DefaultCooldown)
        notify(src, { description = 'Traitement terminé.', type = 'success' })
        return
    end

    if action == 'grinding' then
        local grinding = Config.Grinding

        if getItemCount(src, grinding.input.item) < grinding.input.amount then
            notify(src, { description = 'Vous manquez de tabac traité.', type = 'error' })
            return
        end

        if not removeItem(src, grinding.input.item, grinding.input.amount) then
            notify(src, { description = 'Erreur lors du broyage.', type = 'error' })
            return
        end

        addItem(src, grinding.output.item, grinding.output.amount)
        setCooldown(src, 'grinding', grinding.cooldown or Config.DefaultCooldown)
        notify(src, { description = 'Broyage terminé.', type = 'success' })
        return
    end

    if action == 'packaging' then
    if not Config.Packaging then
        return
    end

    local recipe

    for _, entry in ipairs(Config.Packaging.recipes) do
        if entry.id == id then
            recipe = entry
            break
        end
    end

    if not recipe then
        return
    end

    for _, ingredient in ipairs(recipe.ingredients) do
        if getItemCount(src, ingredient.item) < ingredient.amount then
            notify(src, { description = 'Ingrédients insuffisants.', type = 'error' })
            return
        end
    end

    for _, ingredient in ipairs(recipe.ingredients) do
        removeItem(src, ingredient.item, ingredient.amount)
    end

    addItem(src, recipe.output.item, recipe.output.amount)
    setCooldown(src, 'packaging', Config.DefaultCooldown)
    notify(src, { description = 'Mise en paquet terminée.', type = 'success' })
    return
end

    if action == 'crafting' then
        local recipe

        for _, entry in ipairs(Config.Crafting.recipes) do
            if entry.id == id then
                recipe = entry
                break
            end
        end

        if not recipe then
            return
        end

        for _, ingredient in ipairs(recipe.ingredients) do
            if getItemCount(src, ingredient.item) < ingredient.amount then
                notify(src, { description = 'Ingrédients insuffisants.', type = 'error' })
                return
            end
        end

        for _, ingredient in ipairs(recipe.ingredients) do
            removeItem(src, ingredient.item, ingredient.amount)
        end

        addItem(src, recipe.output.item, recipe.output.amount)
        setCooldown(src, 'crafting', Config.DefaultCooldown)
        notify(src, { description = 'Fabrication terminée.', type = 'success' })
        return
    end
end)