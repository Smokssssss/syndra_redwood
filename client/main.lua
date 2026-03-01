local Config = lib.require('shared.config')
local ESX = exports.es_extended:getSharedObject()

local shopBlip = nil
local playerJob = {}
local zones = {}
local blips = {}
local busy = false
local isOnDuty = false

local function notify(data)
    if not data then
        return
    end

    lib.notify({
        title = data.title or Config.Notifications.title,
        description = data.description or '',
        type = data.type or 'inform'
    })
end

local function hasAccess(minGrade)
    if not Config.RequireJob then
        return true
    end

    if not playerJob or not playerJob.name then
        return false
    end

    if playerJob.name ~= Config.JobName then
        return false
    end

    return (playerJob.grade or 0) >= (minGrade or 0)
end

local function isRedwoodJob()
    return playerJob and playerJob.name == Config.JobName
end

local function addTargetZone(id, coords, label, icon, minGrade, onSelect)
    zones[#zones + 1] = exports.ox_target:addSphereZone({
        coords = coords,
        radius = Config.TargetDistance,
        debug = false,
        options = {
            {
                name = id,
                icon = icon,
                label = label,
                canInteract = function()
                    return not busy and hasAccess(minGrade)
                end,
                onSelect = onSelect
            }
        }
    })
end

local function removeAllTargets()
    for i = 1, #zones do
        if zones[i] then
            exports.ox_target:removeZone(zones[i])
        end
    end
    zones = {}
end

local function setupTargets()
    -- Harvest points
    for index, point in ipairs(Config.Harvest.points) do
        addTargetZone(
            ('syndra_redwood_harvest_%s'):format(index),
            point.coords,
            point.label,
            'fas fa-seedling',
            point.minGrade,
            function()
                TriggerServerEvent('syndra_redwood:requestHarvest', index)
            end
        )
    end

    -- Processing
    addTargetZone(
        'syndra_redwood_processing',
        Config.Processing.coords,
        Config.Processing.label,
        'fas fa-industry',
        Config.Processing.minGrade,
        function()
            TriggerServerEvent('syndra_redwood:requestProcessing')
        end
    )

    -- Nouveau: Grinding
    if Config.Grinding then
        addTargetZone(
            'syndra_redwood_grinding',
            Config.Grinding.coords,
            Config.Grinding.label,
            'fas fa-mortar-pestle',
            Config.Grinding.minGrade,
            function()
                TriggerServerEvent('syndra_redwood:requestGrinding')
            end
        )
    end

    -- Crafting
    addTargetZone(
        'syndra_redwood_crafting',
        Config.Crafting.coords,
        Config.Crafting.label,
        'fas fa-blender',
        Config.Crafting.minGrade,
        function()
            TriggerServerEvent('syndra_redwood:requestCraftMenu')
        end
    )

    -- Sell
    addTargetZone(
        'syndra_redwood_sell',
        Config.Sell.coords,
        Config.Sell.label,
        'fas fa-cash-register',
        Config.Sell.minGrade,
        function()
            TriggerServerEvent('syndra_redwood:requestSellMenu')
        end
    )

    -- Nouveau: Sell Farming
    if Config.SellFarming then
        addTargetZone(
            'syndra_redwood_sell_farming',
            Config.SellFarming.coords,
            Config.SellFarming.label,
            'fas fa-hand-holding-usd',
            Config.SellFarming.minGrade,
            function()
                TriggerServerEvent('syndra_redwood:requestSellFarmingMenu')
            end
        )
    end

    -- Stashes
    for _, stash in ipairs(Config.Stashes) do
        addTargetZone(
            ('syndra_redwood_stash_%s'):format(stash.id),
            stash.coords,
            stash.label,
            'fas fa-box',
            stash.minGrade,
            function()
                TriggerServerEvent('syndra_redwood:requestOpenStash', stash.id)
            end
        )
    end

    -- Packaging (mise en paquet)
    if Config.Packaging then
        addTargetZone(
            'syndra_redwood_packaging',
            Config.Packaging.coords,
            Config.Packaging.label,
            'fas fa-box-open',
            Config.Packaging.minGrade,
            function()
                TriggerServerEvent('syndra_redwood:requestPackagingMenu')
            end
        )
    end

    -- Nouveau: Vestiaire (Cloakroom)
    if Config.Cloakroom then
        addTargetZone(
            'syndra_redwood_cloakroom',
            Config.Cloakroom.coords,
            Config.Cloakroom.label,
            'fas fa-tshirt',
            Config.Cloakroom.minGrade,
            function()
                local options = {
                    {
                        title = 'Tenue de service',
                        description = 'Mettre la tenue de travail',
                        icon = 'user-tie',
                        onSelect = function()
                            ESX.TriggerServerCallback('esx_skin:getPlayerSkin', function(skin)
                                local uniform = Config.Cloakroom.uniform[skin.sex == 0 and 'male' or 'female']
                                TriggerEvent('skinchanger:loadClothes', skin, uniform)
                                notify({ description = 'Tenue de service enfilée', type = 'success' })
                            end)
                        end
                    },
                    {
                        title = 'Tenue civile',
                        description = 'Remettre vos vêtements',
                        icon = 'user',
                        onSelect = function()
                            ESX.TriggerServerCallback('esx_skin:getPlayerSkin', function(skin)
                                TriggerEvent('skinchanger:loadSkin', skin)
                                notify({ description = 'Tenue civile remise', type = 'success' })
                            end)
                        end
                    }
                }

                lib.registerContext({
                    id = 'syndra_redwood_cloakroom',
                    title = 'Vestiaire Redwood',
                    options = options
                })

                lib.showContext('syndra_redwood_cloakroom')
            end
        )
    end

    -- Nouveau: Prise de service
    if Config.DutyLocation then
        addTargetZone(
            'syndra_redwood_duty',
            Config.DutyLocation.coords,
            Config.DutyLocation.label,
            'fas fa-clipboard-check',
            Config.DutyLocation.minGrade,
            function()
                isOnDuty = not isOnDuty
                TriggerServerEvent('esx_service:toggleService', playerJob.name)
                
                if isOnDuty then
                    notify({ description = 'Vous êtes en service', type = 'success' })
                else
                    notify({ description = 'Vous n\'êtes plus en service', type = 'error' })
                end
            end
        )
    end

    -- Nouveau: Boss Menu
    if Config.BossMenu then
        addTargetZone(
            'syndra_redwood_boss',
            Config.BossMenu.coords,
            Config.BossMenu.label,
            'fas fa-user-tie',
            Config.BossMenu.minGrade,
            function()
                TriggerServerEvent('syndra_redwood:requestBossMenu')
            end
        )
    end
end

local function removeAllBlips()
    for i = 1, #blips do
        if DoesBlipExist(blips[i]) then
            RemoveBlip(blips[i])
        end
    end
    blips = {}
end

local function setupBlips()
    if not Config.Blips.enabled then
        return
    end

    local function createBlip(coords, label)
        local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
        SetBlipSprite(blip, Config.Blips.sprite)
        SetBlipDisplay(blip, Config.Blips.display)
        SetBlipScale(blip, Config.Blips.scale)
        SetBlipColour(blip, Config.Blips.color)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentString(label)
        EndTextCommandSetBlipName(blip)
        return blip
    end

    local function createShopBlip()
        if shopBlip and DoesBlipExist(shopBlip) then
            RemoveBlip(shopBlip)
        end

        if Config.ShopBlip and Config.ShopBlip.enabled then
            local coords = Config.ShopBlip.coords
            shopBlip = AddBlipForCoord(coords.x, coords.y, coords.z)
            SetBlipSprite(shopBlip, Config.ShopBlip.sprite)
            SetBlipDisplay(shopBlip, Config.ShopBlip.display)
            SetBlipScale(shopBlip, Config.ShopBlip.scale)
            SetBlipColour(shopBlip, Config.ShopBlip.color)
            SetBlipAsShortRange(shopBlip, true)
            BeginTextCommandSetBlipName('STRING')
            AddTextComponentString(Config.ShopBlip.label)
            EndTextCommandSetBlipName(shopBlip)
        end
    end

    if Config.Blips.enabled and Config.Blips.main then
        blips[#blips + 1] = createBlip(Config.Blips.main.coords, Config.Blips.main.label)
    end

    createShopBlip()
end

local function onJobUpdate()
    -- Nettoyer les anciens éléments
    removeAllTargets()
    removeAllBlips()
    
    -- Si le joueur a le bon job, recréer les éléments
    if isRedwoodJob() then
        setupTargets()
        setupBlips()
    end
end

RegisterNetEvent('esx:playerLoaded', function(playerData)
    playerJob = playerData.job or {}
    onJobUpdate()
end)

RegisterNetEvent('esx:setJob', function(job)
    playerJob = job or {}
    onJobUpdate()
end)

RegisterNetEvent('syndra_redwood:notify', function(data)
    notify(data)
end)

RegisterNetEvent('syndra_redwood:startAction', function(actionData)
    if busy then return end

    busy = true

    local success = lib.progressBar({
        duration = actionData.duration,
        label = actionData.label,
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = {
            dict = actionData.anim.dict,
            clip = actionData.anim.clip,
            flag = 49 
        }
    })

    busy = false 

    if not success then return end

    TriggerServerEvent('syndra_redwood:finishAction', actionData.action, actionData.id)
end)

RegisterNetEvent('syndra_redwood:openCraftMenu', function(recipes)
    if not recipes or #recipes == 0 then
        notify({ description = 'Aucune recette disponible.', type = 'error' })
        return
    end

    local options = {}

    for _, recipe in ipairs(recipes) do
        local iconColor = recipe.hasIngredients and 'green' or 'red'
        
        options[#options + 1] = {
            title = recipe.label,
            description = recipe.description,
            icon = 'box',
            iconColor = iconColor,
            onSelect = function()
                TriggerServerEvent('syndra_redwood:requestCraft', recipe.id)
            end
        }
    end

    lib.registerContext({
        id = 'syndra_redwood_craft_menu',
        title = 'Atelier Redwood',
        options = options
    })

    lib.showContext('syndra_redwood_craft_menu')
end)

RegisterNetEvent('syndra_redwood:openSellMenu', function(items)
    if not items or #items == 0 then
        notify({ description = 'Aucun item à vendre.', type = 'error' })
        return
    end

    local options = {}

    for _, item in ipairs(items) do
        local disabled = item.count == 0
        
        options[#options + 1] = {
            title = item.label,
            description = item.description,
            icon = 'dollar-sign',
            disabled = disabled,
            onSelect = function()
                local input = lib.inputDialog('Vente', {
                    { type = 'number', label = 'Quantité', default = 1, min = 1, max = item.count }
                })

                if not input then
                    return
                end

                TriggerServerEvent('syndra_redwood:requestSell', item.name, input[1])
            end
        }
    end

    lib.registerContext({
        id = 'syndra_redwood_sell_menu',
        title = 'Vente Redwood',
        options = options
    })

    lib.showContext('syndra_redwood_sell_menu')
end)

RegisterNetEvent('syndra_redwood:openPackagingMenu', function(recipes)
    if not recipes or #recipes == 0 then
        notify({ description = 'Aucune recette disponible.', type = 'error' })
        return
    end

    local options = {}

    for _, recipe in ipairs(recipes) do
        local iconColor = recipe.hasIngredients and 'green' or 'red'
        
        options[#options + 1] = {
            title = recipe.label,
            description = recipe.description,
            icon = 'box-open',
            iconColor = iconColor,
            onSelect = function()
                TriggerServerEvent('syndra_redwood:requestPackaging', recipe.id)
            end
        }
    end

    lib.registerContext({
        id = 'syndra_redwood_packaging_menu',
        title = 'Mise en Paquet',
        options = options
    })

    lib.showContext('syndra_redwood_packaging_menu')
end)

RegisterNetEvent('syndra_redwood:openStash', function(stashId)
    exports.ox_inventory:openInventory('stash', stashId)
end)

RegisterNetEvent('syndra_redwood:openBossMenu', function()
    TriggerEvent('esx_society:openBossMenu', Config.JobName, function(data, menu)
        menu.close()
    end)
end)

-- Nettoyer à la déconnexion
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then
        return
    end
    
    removeAllTargets()
    removeAllBlips()
end)

-- Initialisation
CreateThread(function()
    while not ESX.PlayerData or not ESX.PlayerData.job do
        Wait(250)
    end

    playerJob = ESX.PlayerData.job or {}
    onJobUpdate()
end)
