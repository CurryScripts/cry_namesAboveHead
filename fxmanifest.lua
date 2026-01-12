fx_version 'cerulean'
games { 'gta5' }
author 'CurryScripts'
shared_script '@es_extended/imports.lua'

client_scripts {
    "config.lua",
    "client.lua",
}

server_scripts {
    "server.lua",
    '@oxmysql/lib/MySQL.lua'
}

lua53 'yes'