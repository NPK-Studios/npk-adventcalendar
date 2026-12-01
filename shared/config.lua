Config = Config or {}

Config.Language = Bridge?.Config?.Language or 'en'

Config.Command = {
    enabled = true,
    name    = 'calendar',
}

Config.Month = 12

Config.ForceDay = 1

Config.CatchUp = {
    enabled = true,
    account = 'bank',
    price   = 5000,
}

Config.Sounds = {
    enabled = true,
    volume  = 0.35,
}

Config.Notify = {
    enabled = true,
    mode    = 'every',
    timeout = 7500,
}

Config.Logs = true

Config.Webhook = ''
