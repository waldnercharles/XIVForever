local _, xiv = ...

local holidays = {}
xiv.Holidays = holidays

holidays.HOUR = 3600
holidays.LAST = 1399
holidays.FESTIVALS = {
    { ids = { 141 }, filter = "calendarShowHolidays", quests = { 6961, 6962, 6963, 6964, 6983, 6984, 7021, 7022, 7023, 7024, 7025,
        7042, 7043, 7045, 7061, 7062, 7063, 8746, 8762, 8763, 8799, 79482, 79483, 79492, 79495 } },
    { ids = { 141 }, filter = "calendarShowHolidays", from = 1225,
        quests = { 8744, 8767, 8768, 8769, 8788, 8803, 8827, 8828, 79637 } },
    { ids = { 141 }, filter = "calendarShowHolidays", from = 1231, till = 1301, quests = { 8860, 8861 } },
    { ids = { 201 }, filter = "calendarShowHolidays", quests = { 171, 172, 558, 910, 911, 915, 925, 1468, 1479, 1558, 1687, 1800,
        4822, 5502 } },
    { ids = { 321 }, filter = "calendarShowHolidays", quests = { 8149, 8150 } },
    { ids = { 324 }, filter = "calendarShowHolidays", quests = { 1657, 1658, 8311, 8312, 8322, 8353, 8354, 8355, 8356, 8357, 8358,
        8359, 8360, 8373, 8409 } },
    { ids = { 335 }, filter = "calendarShowHolidays", quests = { 8897, 8898, 8899, 8900, 8901, 8902, 8903, 8904, 8979, 8980, 8981,
        8982, 8983, 8984, 8993, 9024, 9025, 9026, 9027, 9028, 9029 } },
    { ids = { 327 }, filter = "calendarShowHolidays", sort = "LUNAR_FESTIVAL", quests = {} },
    { ids = { 341 }, filter = "calendarShowHolidays", sort = "MIDSUMMER", quests = {} },
    { ids = { 263, 264 }, filter = "calendarShowDarkmoon", sort = "DARKMOON_FAIRE", sites = { [1429] = 263, [1412] = 264 },
        quests = { 7905, 7926 } },
    { unlisted = true, sort = "AHN_QIRAJ_WAR", quests = { 8745, 8830, 8831, 8832, 8833, 8834, 8835, 8836, 8837, 8838, 8839, 8840,
        8841, 8842, 8843, 8844, 8845, 8857, 8858, 8859 } },
    { unlisted = true, sort = "INVASION", quests = {} },
    { unlisted = true, quests = { 8228, 8229 } },
}

holidays.on = {}
holidays.today = 0
holidays.next = 0
holidays.byQuest = {}
holidays.bySort = {}

for _, festival in ipairs(holidays.FESTIVALS) do
    for _, id in ipairs(festival.quests) do
        holidays.byQuest[id] = festival
    end
end

function holidays.connect(sorts)
    for _, festival in ipairs(holidays.FESTIVALS) do
        if festival.sort then
            holidays.bySort[sorts[festival.sort]] = festival
        end
    end
end

function holidays.ask()
    C_Calendar.OpenCalendar()
    C_Calendar.SetMonth(0)
end

function holidays.expire()
    holidays.next = 0
end

function holidays.read()
    local time = GetServerTime()
    if time < holidays.next then
        return
    end
    local now, shown = C_DateAndTime.GetCurrentCalendarTime(), C_Calendar.GetMonthInfo(0)
    local offset = (now.year - shown.year) * 12 + now.month - shown.month

    local on = {}
    for index = 1, C_Calendar.GetNumDayEvents(offset, now.monthDay) do
        local event = C_Calendar.GetDayEvent(offset, now.monthDay, index)
        if xiv.isSecret(event.eventID) then
            return
        end
        if event.calendarType == "HOLIDAY" and C_DateAndTime.CompareCalendarTime(event.startTime, now) >= 0
            and C_DateAndTime.CompareCalendarTime(now, event.endTime) > 0 then
            on[event.eventID] = true
        end
    end

    holidays.on = on
    holidays.today = (now.month == 1 and 13 or now.month) * 100 + now.monthDay
    holidays.next = time - time % holidays.HOUR + holidays.HOUR
end

function holidays.open(id, sort, ui)
    local festival = holidays.byQuest[id] or holidays.bySort[sort]
    if festival == nil then
        return true
    end
    if festival.unlisted then
        return ui == nil
    end
    if not GetCVarBool(festival.filter) then
        return true
    end
    if holidays.today < (festival.from or 0) or holidays.today > (festival.till or holidays.LAST) then
        return false
    end
    local site = festival.sites and festival.sites[ui]
    if site then
        return holidays.on[site] == true
    end
    for _, holiday in ipairs(festival.ids) do
        if holidays.on[holiday] then
            return true
        end
    end
    return false
end
