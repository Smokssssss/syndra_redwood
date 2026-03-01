# Redwood

Script d'entreprise de farm tabac pour ESX + ox_inventory + ox_target.

## Fonctionnalités
- Récolte de tabac avec animation + progress bar (ox_lib)
- Double traitement (feuilles traitées, fabrication cigarettes/cigares)
- Vente configurée (argent sale ou banque)
- Coffres (stash ox_inventory) avec accès job/grade
- Menus ox_lib
- Blips optionnels
- Logs serveur optionnels

## Dépendances
- es_extended
- ox_lib
- ox_inventory
- ox_target

## Installation
1. Déposer le dossier `redwood` dans votre `resources`.
2. Ajouter `ensure redwood` dans votre `server.cfg`.
3. Vérifier les positions et paramètres dans `shared/config.lua`.
4. Ajouter les items dans ox_inventory.

## Items ox_inventory
Ajoutez ces items dans votre fichier data (ex: `ox_inventory/data/items.lua`):

```lua
    ['tabac_feuille'] = {
        label = 'Feuille de tabac',
        weight = 100,
        stack = true,
        close = true,
        description = 'Feuilles de tabac brutes.'
    },
    ['tabac_feuille_traitee'] = {
        label = 'Feuille de tabac traitée',
        weight = 100,
        stack = true,
        close = true,
        description = 'Feuilles prêtes pour la fabrication.'
    },
    ['cigarette'] = {
        label = 'Cigarette',
        weight = 50,
        stack = true,
        close = true,
        description = 'Paquet de cigarettes artisanales.'
    },
    ['cigare'] = {
        label = 'Cigare',
        weight = 80,
        stack = true,
        close = true,
        description = 'Cigares artisanaux.'
    },
```

## Configuration
- `Config.Harvest.points`: points de récolte (positions, grade minimum).
- `Config.Processing`: traitement des feuilles.
- `Config.Crafting.recipes`: recettes cigarettes/cigares.
- `Config.Sell.items`: prix et compte (`black_money` ou `bank`).
- `Config.Stashes`: coffres ox_inventory.
- `Config.Blips`: blips configurables.

## Sécurité
Toutes les actions sensibles sont vérifiées côté serveur (job, grade, inventaire).

## Support
Facilement duplicable pour une autre entreprise : dupliquez le dossier et ajustez le config.