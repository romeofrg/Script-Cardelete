server_script 'include/server.lua'
client_script 'include/client.lua'
fx_version 'cerulean'
game 'gta5'

author 'Romeo'
description 'Fahrzeuge löschen, wenn man in eine Zone fährt'
version '1.0.0'

shared_scripts {
    'config.lua'
}

client_scripts {
    'client.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server.lua'
}
