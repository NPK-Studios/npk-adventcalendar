local language = Config.Language
if not LoadResourceFile(GetCurrentResourceName(), ('locales/%s.json'):format(language)) then
    language = 'en'
end

lib.locale(language)
