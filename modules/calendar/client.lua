local UI_KEYS = {
    'advent', 'calendar', 'day', 'dayUppercase', 'today', 'claimed', 'clickGift', 'back',
    'missed', 'catchUp', 'claim', 'nextGift', 'bonus', 'bonusHint',
}

--- Build the translated UI text table for the NUI
---@return table texts Translated strings keyed by UI key
local function uiTexts()
    local texts = {}
    for _, key in ipairs(UI_KEYS) do
        texts[key] = locale('ui.' .. key)
    end
    return texts
end

local opened = false

--- Close the calendar and release NUI focus
local function close()
    opened = false
    SetNuiFocus(false, false)
end

--- Fetch calendar data from server and open the NUI
local function open()
    if opened then
        return
    end

    local data = Bridge.Callback.await('npk-adventcalendar:get')

    if not data then
        return
    end

    if data.error then
        Bridge.Notify.showNotify(data.error, 'error')
        return
    end

    opened = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open', texts = uiTexts(), calendar = data, sounds = Config.Sounds })
end

exports('OpenCalendar', open)

if Config.Command.enabled then
    RegisterCommand(Config.Command.name, open, false)
end

RegisterNUICallback('close', function(_, cb)
    close()
    cb(true)
end)

RegisterNUICallback('claim', function(data, cb)
    local result = Bridge.Callback.await('npk-adventcalendar:claim', data.day)

    if result and result.message then
        Bridge.Notify.showNotify(result.message, result.success and 'success' or 'error')
    end

    cb(result and result.success == true)
end)

RegisterNUICallback('claimBonus', function(_, cb)
    local result = Bridge.Callback.await('npk-adventcalendar:claimBonus')

    if result and result.message then
        Bridge.Notify.showNotify(result.message, result.success and 'success' or 'error')
    end

    cb(result and result.success == true)
end)

RegisterNetEvent('npk-adventcalendar:progress', function(data)
    SendNUIMessage({ action = 'progress', texts = uiTexts(), timeout = Config.Notify.timeout, progress = data })
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() and opened then
        close()
    end
end)
