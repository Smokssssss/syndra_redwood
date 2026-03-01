fx_version 'cerulean'

game 'gta5'

author 'Smokss - Fait pour serveur SyndraWL (FiveM)'
description 'Entreprise de farm Redwood (tabac) pour ESX + ox_inventory'
version '3.1.5'

lua54 'yes'

shared_scripts {
    '@ox_lib/init.lua',
    'shared/config.lua'
}

client_scripts {
    'client/main.lua',
    'client/debug_commands.lua',
    'client/toxic_smoke.lua'
}

server_scripts {
    'server/main.lua'
}

dependencies {
    'ox_lib',
    'ox_inventory',
    'ox_target',
    'es_extended',
    'oxmysql'
}