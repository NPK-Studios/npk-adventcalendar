fx_version 'cerulean'
game 'gta5'
lua54 'yes'

shared_scripts {
    '@ox_lib/init.lua',
    '@npk-bridge/imports.lua',
}

client_scripts {
    'shared/config.lua',
    'shared/config-*.lua',
    'modules/**/client.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'shared/config.lua',
    'shared/config-*.lua',
    'modules/**/server.lua',
}

ui_page 'web/dist/index.html'

files {
    'web/dist/**',
    'locales/*.json',
}

escrow_ignore {
    'shared/config.lua',
    'shared/config-*.lua',
}
