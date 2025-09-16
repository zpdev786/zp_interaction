fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'Interaction PNJ'
description 'Système de dialogue et de mission avec les PNJ via OX Target'
author 'ZeJay'
version '1.0.0'

dependencies {
    'ox_lib',
    'es_extended',
    'ox_target'
}


shared_scripts {
    '@es_extended/imports.lua',
    'config.lua'
}

client_scripts {
    '@ox_lib/init.lua', 
    'client.lua'
}

server_scripts {
    'server.lua'
}
