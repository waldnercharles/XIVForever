local menus = {
    hold = true,
    tags = {},
}
XIVForeverMenus = menus

local modify = Menu.ModifyMenu

function Menu.ModifyMenu(tag, callback)
    menus.tags[tag] = (menus.tags[tag] or 0) + 1
    return modify(tag, function(owner, description, contextData)
        if menus.hold and InputUtil.IsGamepadUIEnabled() then
            return
        end
        callback(owner, description, contextData)
    end)
end
