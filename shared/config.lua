local Config = {}

Config.JobName = 'redwood'
Config.TargetDistance = 2.0
Config.InteractDistance = 3.0
Config.RequireJob = true
Config.DefaultCooldown = 3
Config.EnableLogs = true

Config.Notifications = {
    title = 'Redwood'
}

Config.Blips = {
    enabled = true,
    sprite = 501,
    color = 2,
    scale = 0.8,
    display = 4,
    main = {
        coords = vec3(2219.61, 5576.72, 53.86),
        label = 'Champs de récolte tabac'
    }
}

Config.ShopBlip = {
    enabled = true,
    coords = vec3(2194.89, 5594.27, 53.76),
    sprite = 106, 
    color = 2, 
    scale = 0.7,
    display = 4,
    label = 'Magasin de Cigarettes Redwood'
}

-- Système de vêtements de service
Config.Cloakroom = {
    coords = vec3(-59.50, 2878.57, 60.10),
    minGrade = 0,
    label = 'Vestiaire',
    uniform = {
        male = {
            ['tshirt_1'] = 15, ['tshirt_2'] = 0,
            ['torso_1'] = 65, ['torso_2'] = 0,
            ['decals_1'] = 0, ['decals_2'] = 0,
            ['arms'] = 40,
            ['pants_1'] = 36, ['pants_2'] = 0,
            ['shoes_1'] = 25, ['shoes_2'] = 0,
            ['chain_1'] = 0, ['chain_2'] = 0
        },
        female = {
            ['tshirt_1'] = 14, ['tshirt_2'] = 0,
            ['torso_1'] = 59, ['torso_2'] = 0,
            ['decals_1'] = 0, ['decals_2'] = 0,
            ['arms'] = 36,
            ['pants_1'] = 35, ['pants_2'] = 0,
            ['shoes_1'] = 27, ['shoes_2'] = 0,
            ['chain_1'] = 0, ['chain_2'] = 0
        }
    }
}

-- Prise de service
Config.DutyLocation = {
    coords = vec3(-43.50, 2893.39, 60.10),
    minGrade = 0,
    label = 'Prise de service'
}

-- Boss menu
Config.BossMenu = {
    coords = vec3(-73.50, 2916.86, 63.21),
    minGrade = 3,
    label = 'Menu Patron'
}

Config.Harvest = {
    item = 'tabac_feuille',
    amount = 1,
    time = 5000,
    cooldown = 3,
    anim = {
        dict = 'amb@world_human_gardener_plant@male@base',
        clip = 'base'
    },
    points = {
        {
            coords = vec3(2219.61, 5576.72, 53.86),
            minGrade = 0,
            label = 'Récolter du tabac'
        },
        {
            coords = vec3(2224.12, 5575.34, 53.82),
            minGrade = 0,
            label = 'Récolter du tabac'
        }
    }
}

-- Traitement des feuilles (avec produit chimique)
Config.Processing = {
    coords = vec3(-65.37, 2902.25, 60.10),
    minGrade = 0,
    label = 'Traiter les feuilles',
    time = 10000,
    cooldown = 3,
    inputs = {
        { item = 'tabac_feuille', amount = 5 },
        { item = 'produit_chimique', amount = 1 }
    },
    output = { item = 'tabac_feuille_traitee', amount = 1 },
anim = {
    dict = 'weapon@w_sp_jerrycan',
    clip = 'fire'
}
}

-- Nouveau: Broyage de tabac pour farming
Config.Grinding = {
    coords = vec3(-51.36, 2908.66, 60.10),
    minGrade = 0,
    label = 'Broyer le tabac',
    time = 10000,
    cooldown = 3,
    input = { item = 'tabac_feuille_traitee', amount = 3 },
    output = { item = 'tabac_broye', amount = 1 },
anim = {
    dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@',
    clip = 'machinic_loop_mechandplayer'
}
}

-- Production de cigarettes (interface UI améliorée)
Config.Crafting = {
    coords = vec3(-54.96, 2911.08, 60.10),
    minGrade = 0,
    label = 'Fabriquer des produits',
    time = 10000,
anim = {
    dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@',
    clip = 'machinic_loop_mechandplayer'
},
    recipes = {
        {
            id = 'cigarette',
            label = 'Cigarette',
            output = { item = 'cigarette', amount = 1 },
            ingredients = {
                { item = 'tabac_feuille_traitee', amount = 2 },
                { item = 'papier_cigarette', amount = 1 },
                { item = 'filtre_cigarette', amount = 1 }
            }
        },
        {
            id = 'cigare',
            label = 'Cigare',
            output = { item = 'cigare', amount = 1 },
            ingredients = {
                { item = 'tabac_feuille_traitee', amount = 4 },
                { item = 'papier_cigare', amount = 1 }
            }
        }
    }
}

Config.Sell = {
    coords = vec3(2194.89, 5594.27, 53.76),
    minGrade = 0,
    label = 'Magasin de cigarettes',   
    time = 4000,
    anim = {
        dict = 'mp_common',
        clip = 'givetake1_a'
    },
    items = {
        paquet_cigarette = { price = 50, account = 'money' },  
        boite_cigare = { price = 80, account = 'money' },      
        cigarette = { price = 3, account = 'money' },          
        cigare = { price = 10, account = 'money' }             
    }
}

Config.SellFarming = {
    coords = vec3(2192.50, 5596.80, 53.76),
    minGrade = 0,
    label = 'Vendre tabac broyé',
    time = 4000,
    anim = {
        dict = 'mp_common',
        clip = 'givetake1_a'
    },
    items = {
        tabac_broye = { price = 5, account = 'money' }  
    }
}

Config.Stashes = {
    {
        id = 'redwood_stock_1',
        label = 'Stockage',
        coords = vec3(-48.26, 2909.64, 60.10),
        slots = 40,
        weight = 15000,
        minGrade = 0
    },
    {
        id = 'redwood_stock_2',
        label = 'Stock Redwood',
        coords = vec3(2183.4, 5569.2, 53.76),
        slots = 40,
        weight = 15000,
        minGrade = 1
    },
    {
        id = 'redwood_stock_secret',
        label = 'Coffre',
        coords = vec3(-77.82, 2899.14, 60.10),
        slots = 40,
        weight = 15000,
        minGrade = 2
    }
}


Config.Packaging = {
    coords = vec3(-58.27, 2910.32, 60.10),
    minGrade = 0,
    label = 'Mettre en paquet',
    time = 10000,
anim = {
    dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@',
    clip = 'machinic_loop_mechandplayer'
},
    recipes = {
        {
            id = 'paquet_cigarette',
            label = 'Paquet de Cigarettes',
            output = { item = 'paquet_cigarette', amount = 1 },
            ingredients = {
                { item = 'cigarette', amount = 20 }
            }
        },
        {
            id = 'boite_cigare',
            label = 'Boîte de Cigares',
            output = { item = 'boite_cigare', amount = 1 },
            ingredients = {
                { item = 'cigare', amount = 10 }
            }
        }
    }
}

Config.ItemLabels = {
    tabac_feuille = 'Feuille de tabac',
    tabac_feuille_traitee = 'Feuille de tabac traitée',
    tabac_broye = 'Tabac broyé',
    cigarette = 'Cigarette',
    cigare = 'Cigare',
    papier_cigarette = 'Papier à cigarette',
    filtre_cigarette = 'Filtre à cigarette',
    papier_cigare = 'Feuille de tabac pour cigare',
    paquet_cigarette = 'Paquet de Cigarettes',  
    boite_cigare = 'Boîte de Cigares',          
    produit_chimique = 'Produit chimique'
}

Config.ToxicSmoke = {
    enabled = true,              
    damagePerTick = 2,           
    damageInterval = 2000,       
    particleDensity = 3,         
    warningSound = true,         
    smokeColor = {150, 255, 150}, 
    
    protectiveMasks = {
        [46] = true,  -- ID des masques 
        [47] = true,
        [48] = true,
    }
}

return Config