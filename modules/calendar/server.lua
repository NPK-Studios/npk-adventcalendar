
--- Translate a locale key for this resource
local function t(key, ...)
    return locale(key, ...)
end

local players = {}
local BONUS_DAY = 25

--- Get the current advent day, honoring forced day and month
---@return integer? day Day of month, or nil outside the configured month
local function currentDay()
    if Config.ForceDay then
        return Config.ForceDay
    end

    local date = os.date('*t')

    if Config.Month and date.month ~= Config.Month then
        return nil
    end

    return date.day
end

--- Seconds left until the next server midnight
local function secondsToMidnight()
    local now = os.date('*t')
    return (23 - now.hour) * 3600 + (59 - now.min) * 60 + (60 - now.sec)
end

--- Print a log line to the console and optionally send it to the Discord webhook
---@param source number Player server id
---@param message string Log message
---@param webhook? boolean true = also send to Config.Webhook
local function log(source, message, webhook)
    if Config.Logs then
        print('[npk-adventcalendar] ' .. message)
    end

    if webhook and Config.Webhook ~= '' then
        Bridge.Logs.Send(source, t('log_title'), message, Config.Webhook)
    end
end

--- Load player's calendar data for this year, cached per source
---@param source number Player server id
---@return table? data Calendar data, or nil without identifier
local function load(source)
    local year = os.date('*t').year
    local cached = players[source]

    if cached and cached.year == year then
        return cached
    end

    local identifier = Bridge.Framework.getUniqueId(source)

    if not identifier then
        return nil
    end

    local row = MySQL.single.await(
        'SELECT claimed, progress, progress_day FROM `npk_adventcalendar` WHERE identifier = ? AND year = ?',
        { identifier, year }
    )

    local data = { identifier = identifier, year = year, claimed = {}, progress = 0, progressDay = 0 }

    if row then
        for _, day in ipairs(json.decode(row.claimed) or {}) do
            data.claimed[day] = true
        end

        data.progress = row.progress
        data.progressDay = row.progress_day
    end

    players[source] = data

    return data
end

--- Upsert player's claimed days and task progress to the database
---@param data table Player calendar data
local function save(data)
    local claimed = {}

    for day in pairs(data.claimed) do
        claimed[#claimed + 1] = day
    end

    table.sort(claimed)

    MySQL.insert.await(
        'INSERT INTO `npk_adventcalendar` (identifier, year, claimed, progress, progress_day) VALUES (?, ?, ?, ?, ?) ' ..
        'ON DUPLICATE KEY UPDATE claimed = VALUES(claimed), progress = VALUES(progress), progress_day = VALUES(progress_day)',
        { data.identifier, data.year, json.encode(claimed), data.progress, data.progressDay }
    )
end

--- Get task progress for a day, zero if stored for another day
local function progressOf(data, day)
    return data.progressDay == day and data.progress or 0
end

--- Check whether the player can carry all gift items
local function canCarry(source, gift)
    for name, count in pairs(gift.items or {}) do
        if not Bridge.Inventory.canCarryItem(source, name, count) then
            return false
        end
    end

    return true
end

--- Give the gift's items and money to the player
local function giveReward(source, gift, reason)
    for name, count in pairs(gift.items or {}) do
        Bridge.Inventory.addItem(source, name, count)
    end

    if gift.money then
        Bridge.Framework.addMoney(source, gift.money.account, gift.money.amount, reason)
    end
end

--- Bonus config when enabled
local function bonusConfig()
    return Config.Bonus and Config.Bonus.enabled and Config.Bonus or nil
end

--- Add progress to today's task, save it and notify the player
local function updateTask(source, day, amount)
    source, day, amount = tonumber(source), tonumber(day), tonumber(amount) or 1

    local gift = day and Config.Gifts[day]

    if not source or not gift or amount <= 0 or day ~= currentDay() then
        return false
    end

    local data = load(source)

    if not data or data.claimed[day] then
        return false
    end

    local count = gift.task.count
    local last = progressOf(data, day)

    if last >= count then
        return false
    end

    local new = math.min(last + amount, count)

    data.progress, data.progressDay = new, day
    save(data)

    log(source, t('log_progress', GetPlayerName(source), data.identifier, day, new, count))

    if Config.Notify.enabled and (Config.Notify.mode == 'every' or new >= count) then
        TriggerClientEvent('npk-adventcalendar:progress', source, {
            day   = day,
            label = t(gift.task.label),
            last  = last,
            value = new,
            count = count,
        })
    end

    return true
end

exports('UpdateTask', updateTask)

Bridge.Callback.register('npk-adventcalendar:get', function(source)
    local day = currentDay()

    if not day then
        return { error = t('notify.inactive') }
    end

    local data = load(source)

    if not data then
        return nil
    end

    local gifts = {}

    for i = 1, 24 do
        local gift = Config.Gifts[i]

        gifts[i] = {
            day     = i,
            label   = gift and t(gift.task.label) or '',
            count   = gift and gift.task.count or 0,
            claimed = data.claimed[i] == true,
        }
    end

    return {
        today    = day,
        progress = progressOf(data, day),
        gifts    = gifts,
        nextIn   = secondsToMidnight(),
        catchUp  = Config.CatchUp.enabled and { price = Config.CatchUp.price } or false,
        bonus    = bonusConfig() and { claimed = data.claimed[BONUS_DAY] == true } or false,
    }
end)

Bridge.Callback.register('npk-adventcalendar:claim', function(source, day)
    day = tonumber(day)

    local gift = day and Config.Gifts[day]

    if not gift then
        return { success = false, message = t('notify.gift_missing') }
    end

    local today = currentDay()
    local catchUp = Config.CatchUp.enabled and today and day < today

    if day ~= today and not catchUp then
        return { success = false, message = t('notify.wrong_day') }
    end

    local data = load(source)

    if not data then
        return { success = false }
    end

    if data.claimed[day] then
        return { success = false, message = t('notify.already_claimed') }
    end

    if not catchUp and progressOf(data, day) < gift.task.count then
        return { success = false, message = t('notify.not_enough') }
    end

    if not canCarry(source, gift) then
        return { success = false, message = t('notify.no_space') }
    end

    local price = catchUp and Config.CatchUp.price or 0

    if price > 0 then
        local account = Config.CatchUp.account
        local money = Bridge.Framework.getMoney(source)

        if not money or (money[account] or 0) < price then
            return { success = false, message = t('notify.not_enough_money') }
        end

        Bridge.Framework.removeMoney(source, account, price, t('reward_reason', day))
    end

    data.claimed[day] = true
    save(data)
    giveReward(source, gift, t('reward_reason', day))

    log(source, t(catchUp and 'log_catchup' or 'log_claimed', GetPlayerName(source), data.identifier, day), true)

    return { success = true, message = t('notify.claimed', day) }
end)

Bridge.Callback.register('npk-adventcalendar:claimBonus', function(source)
    local bonus = bonusConfig()

    if not bonus or not currentDay() then
        return { success = false }
    end

    local data = load(source)

    if not data then
        return { success = false }
    end

    if data.claimed[BONUS_DAY] then
        return { success = false, message = t('notify.already_claimed') }
    end

    for day = 1, 24 do
        if not data.claimed[day] then
            return { success = false, message = t('notify.bonus_locked') }
        end
    end

    if not canCarry(source, bonus) then
        return { success = false, message = t('notify.no_space') }
    end

    data.claimed[BONUS_DAY] = true
    save(data)
    giveReward(source, bonus, t('bonus_reason'))

    log(source, t('log_bonus', GetPlayerName(source), data.identifier), true)

    return { success = true, message = t('notify.bonus_claimed') }
end)

AddEventHandler('playerDropped', function()
    players[source] = nil
end)

CreateThread(function()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS `npk_adventcalendar` (
            `identifier` VARCHAR(64) NOT NULL,
            `year` SMALLINT UNSIGNED NOT NULL,
            `claimed` LONGTEXT NOT NULL,
            `progress` INT NOT NULL DEFAULT 0,
            `progress_day` TINYINT UNSIGNED NOT NULL DEFAULT 0,
            PRIMARY KEY (`identifier`, `year`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
    ]])
end)
