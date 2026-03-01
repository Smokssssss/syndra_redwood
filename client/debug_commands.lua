-- =====================================================
-- COMMANDES DE DEBUG ET TEST
-- =====================================================
-- À ajouter temporairement dans votre client pour tester
-- =====================================================

-- Commande pour connaître l'ID de votre masque actuel
RegisterCommand('getmask', function()
    local ped = PlayerPedId()
    local maskId = GetPedDrawableVariation(ped, 1) -- Component 1 = masque
    
    print('^2[Debug Masque]^7 ID actuel: ' .. maskId)
    
    TriggerEvent('syndra_redwood:notify', {
        title = 'Debug Masque',
        description = 'ID de votre masque: ' .. maskId,
        type = 'inform',
        duration = 5000
    })
    
    -- Vérifier si ce masque est dans la config
    local isProtective = Config.ToxicSmoke.protectiveMasks[maskId]
    if isProtective then
        print('^2[Debug Masque]^7 Ce masque PROTÈGE contre les fumées toxiques!')
        TriggerEvent('syndra_redwood:notify', {
            title = 'Debug Masque',
            description = '✅ Ce masque vous protège!',
            type = 'success',
            duration = 3000
        })
    else
        print('^1[Debug Masque]^7 Ce masque NE PROTÈGE PAS contre les fumées toxiques!')
        TriggerEvent('syndra_redwood:notify', {
            title = 'Debug Masque',
            description = '❌ Ce masque ne vous protège PAS!',
            type = 'error',
            duration = 3000
        })
    end
end)

-- Commande pour tester la fumée toxique sans faire le traitement
RegisterCommand('testsmoke', function(source, args)
    local duration = tonumber(args[1]) or 10000 -- Durée par défaut 10 secondes
    
    print('^3[Test Fumée]^7 Démarrage de la fumée toxique pour ' .. (duration/1000) .. ' secondes')
    
    TriggerEvent('syndra_redwood:notify', {
        title = 'Test Fumée',
        description = 'Démarrage test fumée toxique (' .. (duration/1000) .. 's)',
        type = 'inform',
        duration = 3000
    })
    
    TriggerEvent('syndra_redwood:startToxicSmoke', duration)
end, false)

-- Commande pour afficher tous les composants vestimentaires
RegisterCommand('getallclothes', function()
    local ped = PlayerPedId()
    
    print('^5========== VOS VÊTEMENTS ==========^7')
    print('^2Masque (Component 1):^7 ' .. GetPedDrawableVariation(ped, 1))
    print('^2Cheveux (Component 2):^7 ' .. GetPedDrawableVariation(ped, 2))
    print('^2Torse (Component 3):^7 ' .. GetPedDrawableVariation(ped, 3))
    print('^2Jambes (Component 4):^7 ' .. GetPedDrawableVariation(ped, 4))
    print('^2Sac (Component 5):^7 ' .. GetPedDrawableVariation(ped, 5))
    print('^2Chaussures (Component 6):^7 ' .. GetPedDrawableVariation(ped, 6))
    print('^2Accessoires (Component 7):^7 ' .. GetPedDrawableVariation(ped, 7))
    print('^2T-shirt (Component 8):^7 ' .. GetPedDrawableVariation(ped, 8))
    print('^2Gilet (Component 9):^7 ' .. GetPedDrawableVariation(ped, 9))
    print('^2Décals (Component 10):^7 ' .. GetPedDrawableVariation(ped, 10))
    print('^2Veste (Component 11):^7 ' .. GetPedDrawableVariation(ped, 11))
    print('^5==================================^7')
    
    TriggerEvent('syndra_redwood:notify', {
        title = 'Debug Vêtements',
        description = 'Informations affichées dans la console F8',
        type = 'inform',
        duration = 3000
    })
end)

-- Commande pour afficher la configuration actuelle
RegisterCommand('smokecfg', function()
    if not Config.ToxicSmoke then
        print('^1[Config Fumée]^7 Config.ToxicSmoke n\'existe pas!')
        return
    end
    
    print('^5========== CONFIG FUMÉE TOXIQUE ==========^7')
    print('^2Activé:^7 ' .. tostring(Config.ToxicSmoke.enabled))
    print('^2Dégâts par tick:^7 ' .. Config.ToxicSmoke.damagePerTick)
    print('^2Intervalle dégâts:^7 ' .. Config.ToxicSmoke.damageInterval .. 'ms')
    print('^2Densité particules:^7 ' .. Config.ToxicSmoke.particleDensity)
    print('^2Son d\'alerte:^7 ' .. tostring(Config.ToxicSmoke.warningSound))
    print('^2Couleur fumée (RGB):^7 ' .. table.concat(Config.ToxicSmoke.smokeColor, ', '))
    print('^5Masques protecteurs:^7')
    for maskId, _ in pairs(Config.ToxicSmoke.protectiveMasks) do
        print('^3  - ID ' .. maskId)
    end
    print('^5==========================================^7')
    
    TriggerEvent('syndra_redwood:notify', {
        title = 'Config Fumée',
        description = 'Configuration affichée dans F8',
        type = 'inform',
        duration = 3000
    })
end)

-- Commande pour vérifier l'état de santé
RegisterCommand('checkhp', function()
    local ped = PlayerPedId()
    local health = GetEntityHealth(ped)
    local maxHealth = GetEntityMaxHealth(ped)
    
    print('^2[Santé]^7 HP: ' .. health .. '/' .. maxHealth)
    
    TriggerEvent('syndra_redwood:notify', {
        title = 'Santé',
        description = 'HP: ' .. health .. '/' .. maxHealth,
        type = 'inform',
        duration = 3000
    })
end)

print('^2[Redwood Debug]^7 Commandes de debug chargées:')
print('^3  /getmask^7 - Voir l\'ID de votre masque')
print('^3  /testsmoke [durée]^7 - Tester la fumée (ex: /testsmoke 5000)')
print('^3  /getallclothes^7 - Voir tous vos vêtements')
print('^3  /smokecfg^7 - Voir la config de fumée')
print('^3  /checkhp^7 - Voir vos HP')
