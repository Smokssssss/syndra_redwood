-- =====================================================
-- SYSTÈME DE FUMÉE TOXIQUE POUR LE TRAITEMENT DE TABAC
-- =====================================================
-- @Smokss
-- =====================================================

local activeSmokeEffect = false
local smokeParticles = {}

-- Liste des masques qui protègent du gaz toxique
local PROTECTIVE_MASKS = {
    [36] = true,  
    [166] = true,  
}

-- Configuration des effets toxiques
local TOXIC_CONFIG = {
    damagePerTick = 2,           
    damageInterval = 6000,       
    particleDensity = 3,         
    particleInterval = 500,      
    smokeColor = {150, 255, 150}, 
    warningSound = true          
}

-- Vérifier si le joueur porte un masque protecteur
local function isWearingMask()
    local ped = PlayerPedId()
    local maskId = GetPedDrawableVariation(ped, 1) 
    
    return PROTECTIVE_MASKS[maskId] or false
end

-- Créer des particules de fumée toxique
local function createSmokeParticle()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    
    -- Charger le dictionnaire de particules
    local particleDict = "core"
    local particleName = "exp_grd_bzgas_smoke"
    
    RequestNamedPtfxAsset(particleDict)
    while not HasNamedPtfxAssetLoaded(particleDict) do
        Wait(0)
    end
    
    UseParticleFxAssetNextCall(particleDict)
    
    -- Créer plusieurs particules autour du joueur
    for i = 1, TOXIC_CONFIG.particleDensity do
        local offset = vector3(
            math.random(-20, 20) / 10.0,
            math.random(-20, 20) / 10.0,
            math.random(-5, 10) / 10.0
        )
        
        local particle = StartParticleFxLoopedAtCoord(
            particleName,
            coords.x + offset.x,
            coords.y + offset.y,
            coords.z + offset.z,
            0.0, 0.0, 0.0,
            1.0,
            false, false, false
        )
        
        -- Colorer la fumée en vert toxique
        SetParticleFxLoopedColour(particle, 
            TOXIC_CONFIG.smokeColor[1] / 255, 
            TOXIC_CONFIG.smokeColor[2] / 255, 
            TOXIC_CONFIG.smokeColor[3] / 255, 
            false
        )
        
        table.insert(smokeParticles, particle)
    end
end

-- Nettoyer toutes les particules
local function cleanupSmoke()
    for _, particle in ipairs(smokeParticles) do
        StopParticleFxLooped(particle, false)
    end
    smokeParticles = {}
end

-- Appliquer des dégâts au joueur
local function applyToxicDamage()
    local ped = PlayerPedId()
    local health = GetEntityHealth(ped)
    
    if health > 0 then
        -- Appliquer les dégâts
        SetEntityHealth(ped, health - TOXIC_CONFIG.damagePerTick)
        
        -- Effet visuel de toux/douleur
        SetPedToRagdoll(ped, 1000, 1000, 0, false, false, false)
        
        -- Son de toux (optionnel)
        PlayPain(ped, 7, 0)
    end
end

-- Boucle principale des effets toxiques
local function toxicSmokeLoop(duration)
    activeSmokeEffect = true
    local startTime = GetGameTimer()
    local lastDamage = 0
    local lastParticle = 0
    local hasMask = isWearingMask()
    
    -- Afficher un message d'alerte si pas de masque
    if not hasMask then
        TriggerEvent('syndra_redwood:notify', {
            title = 'Redwood',
            description = '⚠️ ATTENTION: Fumées toxiques! Portez un masque pour traiter!',
            type = 'error',
            duration = 5000
        })
        
        -- Son d'alerte
        if TOXIC_CONFIG.warningSound then
            PlaySoundFrontend(-1, "Beep_Red", "DLC_HEIST_HACKING_SNAKE_SOUNDS", true)
        end
    else
        TriggerEvent('syndra_redwood:notify', {
            title = 'Redwood',
            description = '✓ Masque détecté - Protection active',
            type = 'success',
            duration = 3000
        })
    end
    
    CreateThread(function()
        while activeSmokeEffect do
            local currentTime = GetGameTimer()
            local elapsed = currentTime - startTime
            
            -- Vérifier si la durée est écoulée
            if elapsed >= duration then
                break
            end
            
            -- Créer des particules périodiquement
            if currentTime - lastParticle >= TOXIC_CONFIG.particleInterval then
                createSmokeParticle()
                lastParticle = currentTime
            end
            
            -- Appliquer des dégâts si pas de masque
            if not hasMask then
                if currentTime - lastDamage >= TOXIC_CONFIG.damageInterval then
                    applyToxicDamage()
                    lastDamage = currentTime
                    
                    -- Message de dégâts
                    TriggerEvent('syndra_redwood:notify', {
                        title = 'Redwood',
                        description = '💀 Vous respirez des vapeurs toxiques! (-' .. TOXIC_CONFIG.damagePerTick .. ' HP)',
                        type = 'error',
                        duration = 2000
                    })
                end
            end
            
            Wait(100)
        end
        
        -- Nettoyer à la fin
        cleanupSmoke()
        activeSmokeEffect = false
        
        if not hasMask then
            TriggerEvent('syndra_redwood:notify', {
                title = 'Redwood',
                description = 'Les fumées toxiques se dissipent...',
                type = 'inform',
                duration = 3000
            })
        end
    end)
end

-- Event pour démarrer les effets toxiques
RegisterNetEvent('syndra_redwood:startToxicSmoke', function(duration)
    if activeSmokeEffect then
        return -- Déjà actif
    end
    
    toxicSmokeLoop(duration or 10000)
end)

-- Nettoyer si le joueur se déconnecte ou change de ressource
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        cleanupSmoke()
        activeSmokeEffect = false
    end
end)

print('^2[Redwood]^7 Système de fumée toxique chargé! @Smokss')
