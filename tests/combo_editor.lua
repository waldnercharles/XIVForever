local t = ...
local menu, schema, view, tap, check, ns = t.menu, t.schema, t.view, t.tap, t.check, t.ns
local selected, footer = t.selected, t.footer
local book = ns.ComboBook

local function rowOf(id)
    for _, row in ipairs(view.rows) do
        if row.shown and not row.heading and row.top == view.selectedTop then return row end
    end
end
local function field(slot) return rowOf().control.binds[slot].text.text end
local function step(part, index) return book.current()[part][index] end
local function pick(label)
    local picker = menu.state.picker
    assert(picker, "no menu for " .. label)
    for index, item in ipairs(picker.items) do
        if item.label == label then
            while picker.index < index do tap("down") end
            while picker.index > index do tap("up") end
            tap("activate")
            return
        end
    end
    error("no item " .. label)
end
local function go(id)
    for _ = 1, 40 do tap("up") if selected().key == "xhbCombo" then break end end
    for _ = 1, 40 do
        if (selected().id or selected().key) == id then return end
        tap("down")
    end
    error("no row " .. id)
end
local function labels()
    local out = {}
    for _, item in ipairs(menu.state.picker.items) do out[#out + 1] = item.label end
    return table.concat(out, "|")
end

for index, id in ipairs({ 116, 11426, 2136 }) do t.bars[ns.Placement.slots()[index]] = id t.learned[id] = true end
t.learned[120] = true
ns.ComboEditor.forget()
menu.render()

check("Combos is the last tab of Hotbar Settings, starting on the switch", t.onTab("combos") and selected().key == "xhbCombo")
check("there is nothing to try in game on it", footer("Try in game") == nil and footer("Turn on") ~= nil)
tap("activate")
check("A turns combo lights on", ns.setting("xhbCombo") == true)
tap("down")
check("then Attacks from behind, on Automatic", selected().key == "xhbComboBehind" and schema.get(selected()) == "auto")
tap("down")
check("then Skip cast times while moving, on", selected().key == "xhbComboMoving" and schema.get(selected()) == true)
tap("down")
check("then the list, by talents", selected().id == "comboList" and rowOf().control.value.text == "By talents: Frost")
tap("down")
check("then what to do with it", selected().id == "comboOptions" and footer("Open") ~= nil)
tap("down")
check("before the fight there's only a row to add a step", selected().id == "prepullAdd")
tap("down")
check("then the first step", selected().id == "priority1" and footer("Edit step") ~= nil and rowOf().number.text == 1)
check("its conditions fill the fields", field(1) == "Under 10% mana" and field(2) == "-")

go("priority8")
check("a step without conditions reads Always", field(1) == "Always" and field(2) == "-")
check("the side panel says when it lights", view.detailTitle.text == "Spell 116"
    and view.detailNote.text:find("^This step lights whenever its ability is ready") ~= nil)
go("priority4")
check("an ability you haven't learned is dimmed and says so", rowOf().label.ink[1] == view.MUTED[1]
    and view.detailNote.text:find("You have not learned this ability", 1, true) ~= nil)
go("priority3")
check("so is one that isn't on your hotbar", view.detailNote.text:find("This ability is not on your hotbar", 1, true) ~= nil)

go("priority7")
tap("right")
check("right goes to the first condition", menu.state.slot == 2 and footer("Set condition") ~= nil and footer("Clear").label.alpha ~= 0.35)
tap("down")
check("down keeps the column", selected().id == "priority8" and menu.state.slot == 2)
tap("right")
check("right again to the second, which has nothing to clear", menu.state.slot == 3 and footer("Clear").label.alpha == 0.35)
tap("activate")
check("A opens the conditions", menu.state.picker ~= nil and view.picker.shown and view.detailTitle.text == "Spell 116"
    and view.help.text == "When may this step light?")
check("a mage gets no combo points", not labels():find("Combo points", 1, true) and labels():find("Number of enemies", 1, true) ~= nil)
pick("Number of enemies")
check("a condition with a number asks for it", labels() == "1 or more|2 or more|3 or more|4 or more|5 or more|6 or more|7 or more|8 or more"
    and view.help.text == "How many enemies?" and footer("Back") ~= nil)
tap("back")
check("B goes back to the conditions, on the same one", menu.state.picker.items[menu.state.picker.index].label == "Number of enemies")
pick("Number of enemies")
pick("3 or more")
check("the condition is set and moves up into the first field, with the cursor on it", menu.state.picker == nil
    and step("priority", 8)[1].is == "enemies" and step("priority", 8)[1].count == 3 and menu.state.slot == 2 and field(1) == "3+ enemies")
check("that makes the list yours", book.isChanged(6) and #book.shipped()[6].priority[8] == 0)
check("Apply is ready to keep it", footer("Apply").label.alpha ~= 0.35)
tap("right") tap("activate")
pick("Effect missing on the target")
check("a condition about an effect asks which one, and only offers effects on enemies", not labels():find("Spell 11426", 1, true)
    and menu.state.picker.back ~= nil)
tap("back") tap("back")
check("B twice leaves without a change", menu.state.picker == nil and step("priority", 8)[2] == nil)
tap("activate") pick("Boss")
check("a second condition fills the second field", field(2) == "Boss" and #view.detailValues > 1 and view.detailValues[2].name.shown)
tap("left") tap("reset")
check("X clears a condition and the other one moves up", field(1) == "Boss" and field(2) == "-")
tap("reset")
check("until the step is free again", field(1) == "Always")
tap("left")
check("left goes back to the ability", menu.state.slot == 1 and footer("Turn off") ~= nil)
tap("reset")
check("X there turns the step off", step("priority", 8).hide == true and rowOf().label.text == "Spell 116 (off)" and footer("Turn on") ~= nil)
tap("reset")
check("and on", step("priority", 8).hide == nil)

tap("activate")
check("A on the ability opens what you can do with the step", labels() == "Change ability|Move|Add a step below|Copy|Turn off|Remove")
pick("Move")
check("moving has its own hints", menu.state.moving ~= nil and footer("Move the step") ~= nil and footer("Cancel") ~= nil)
tap("up") tap("up")
check("up moves the step", step("priority", 6).spell == 116 and selected().id == "priority6")
tap("activate")
check("A keeps it there", menu.state.moving == nil and step("priority", 6).spell == 116)
tap("activate") pick("Move")
for _ = 1, 6 do tap("up") end
check("past the top it goes before the fight", step("prepull", 1).spell == 116 and selected().id == "prepull1")
local bumps = t.bumps()
tap("up")
check("and no further", t.bumps() == bumps + 1)
tap("back")
check("B puts it back", #book.current().prepull == 0 and step("priority", 6).spell == 116 and selected().id == "priority6")

tap("activate") pick("Copy")
check("a copy lands right below", step("priority", 7).spell == 116 and selected().id == "priority7" and #book.current().priority == 9)
tap("activate") pick("Change ability")
check("abilities on your hotbar come first, then learned ones, with an icon each",
    labels():find("^Spell 11426|Spell 116|Spell 2136|Spell 120|") ~= nil and view.picker.rows[1].icon.shown)
pick("Spell 11426")
check("the ability changes", step("priority", 7).spell == 11426)
tap("activate") pick("Add a step below") pick("Spell 2136")
check("a step can be added below", step("priority", 8).spell == 2136 and selected().id == "priority8")
tap("activate") pick("Remove")
check("and removed, staying in place", #book.current().priority == 9 and selected().id == "priority8")

go("prepullAdd")
tap("activate") pick("Spell 11426")
check("Add a step puts it at the end of its part, ready to be moved", step("prepull", 1).spell == 11426 and selected().id == "prepull1"
    and menu.state.moving ~= nil)
tap("activate")
check("A keeps it", menu.state.moving == nil and #book.current().prepull == 1)
go("priorityAdd")
tap("activate") pick("Spell 2136") tap("up") tap("up") tap("activate")
check("a new step goes where you move it", step("priority", 8).spell == 2136 and #book.current().priority == 10 and selected().id == "priority8")
tap("activate") pick("Remove")
go("priorityAdd")
tap("activate") pick("Spell 2136") tap("up") tap("back")
check("B drops a new step again", #book.current().priority == 9 and selected().id == "priorityAdd")
go("prepull1")
tap("activate") pick("Remove")
check("removing the last step lands on Add a step", selected().id == "prepullAdd")

go("comboOptions")
tap("activate")
check("a changed list can be copied or undone", labels() == "Copy to a new list|Undo all changes")
pick("Copy to a new list")
check("the copy is a list of your own, and chosen", book.key() == "Frost 2" and book.current().priority[7].spell == 11426)
tap("activate")
check("your own list can be deleted", labels() == "Copy to a new list|Delete this list")
pick("Delete this list")
check("which goes back to the list for your talents", book.key() == 6 and book.isChanged(6))
go("comboList")
tap("right")
check("left and right switch lists", book.key() == 237 and rowOf().control.value.text == "Arcane")
tap("reset")
check("X goes back to your talents", book.choice() == "auto")
go("comboOptions")
tap("activate") pick("Undo all changes")
check("undoing puts our list back and saves nothing", not book.isChanged(6) and XIVForeverDB.comboBook == nil)

go("priority8")
tap("right") tap("activate")
check("the conditions come in three groups: the target, you, the rest", labels() == "No condition|Would kill the target|Target's health"
    .. "|Target dies soon|Effect on the target|Effect missing on the target|Distance|Who it attacks|Crowd control|Elite or boss|Boss"
    .. "|Mana|Your health|Effect on you|Effect missing on you|Moving|In a group|Too little power|Another ability|Number of enemies"
    or labels():find("Not on target|Missing or running out", 1, true) ~= nil)
pick("Target's health")
check("health asks for under or over", labels():find("^Target: under 5%% health|") ~= nil and labels():find("|Target: 90%+ health", 1, true) ~= nil)
pick("Target: under 20% health")
check("and is set", step("priority", 8)[1].is == "healthUnder" and step("priority", 8)[1].count == 20 and field(1) == "Target: under 20% health")
tap("activate")
check("opening it again stands on it", menu.state.picker.items[menu.state.picker.index].label == "Target's health")
tap("activate")
check("down to the amount", menu.state.picker.items[menu.state.picker.index].label == "Target: under 20% health")
tap("back") tap("back")
tap("activate") pick("Distance") pick("In melee range")
check("5 yards reads as melee range", step("priority", 8)[1].is == "near" and step("priority", 8)[1].count == 5 and field(1) == "In melee range")
tap("activate") pick("Mana") pick("40%+ mana")
check("a mage's power is mana", step("priority", 8)[1].power == 0 and step("priority", 8)[1].is == "power" and field(1) == "40%+ mana")
tap("activate") pick("Another ability") pick("Spell 11426")
check("another ability asks what about it", labels() == "Spell 11426 ready|Spell 11426 on cooldown|Without Spell 11426")
pick("Spell 11426 on cooldown")
check("and keeps which one", step("priority", 8)[1].is == "cooling" and step("priority", 8)[1].aura == 11426 and field(1) == "Spell 11426 on cooldown")
tap("activate") pick("Who it attacks")
check("who it attacks covers you and a tank's group", labels() == "Attacking you|Attacking your group")
pick("Attacking you") tap("right") tap("activate") pick("In a group")
check("which goes well with being in a group", field(1) == "Attacking you" and field(2) == "In a group")
tap("left") tap("left")
for index, entry in ipairs(book.current().priority) do
    if entry.spell == 11426 then go("priority" .. index) end
end
tap("right") tap("activate")
pick("Missing or running out")
check("an effect that ends asks how early", view.help.text == "With how many seconds left?" and labels():find("^1 seconds|2 seconds|") ~= nil)
pick("5 seconds")
local renewed = step("priority", tonumber(selected().id:match("%d+")))[1]
check("and refreshes it", renewed.is == "youLack" and renewed.left == 5 and field(1) == "Under 5 s left")
tap("left")
check("a mage has no healing", #book.parts() == 2)

local spells, class = ns.Combos.spells, UnitClass
UnitClass = function() return "Priest", "PRIEST" end
ns.Combos.spells = ns.COMBO_SPELLS.PRIEST
C_Spell.IsSpellHelpful = function(id) return id == 139 or id == 2061 or id == 17 end
C_Spell.IsSpellHarmful = function(id) return not C_Spell.IsSpellHelpful(id) end
t.learned[139], t.learned[2061] = true, true
ns.ComboEditor.forget()
menu.render()
go("heal3")
check("a priest's list ends with healing", field(1) == "Target: under 50% health")
go("heal6")
tap("right") tap("activate")
check("a heal can go by what's missing, but not by who the target attacks", labels():find("Heals without waste", 1, true) ~= nil
    and not labels():find("Who it attacks", 1, true) and not labels():find("Would kill", 1, true))
tap("back") tap("left")
go("healAdd")
tap("activate")
check("only helpful spells can be added to it", not labels():find("Spell 585", 1, true) and labels():find("Spell 139", 1, true) ~= nil)
pick("Spell 139")
local last = #book.current().heal
check("the new step is last", step("heal", last).spell == 139 and selected().id == "heal" .. last)
tap("down")
check("and can't leave the healing", #book.current().heal == last and selected().id == "heal" .. last)
tap("back")
go("xhbCombo")
UnitClass, ns.Combos.spells = class, spells
C_Spell.IsSpellHarmful = function(id) return id ~= 11426 and id ~= 12051 end
C_Spell.IsSpellHelpful = function(id) return not C_Spell.IsSpellHarmful(id) end
XIVForeverDB.comboBook = nil
ns.ComboEditor.forget()
menu.render()
go("comboList")

local kept = book.draft(6)
kept.priority = { { spell = 116 } }
book.write(6, kept)
book.duplicate(6)
menu.render()
tap("prevTab") tap("nextTab")
go("comboList")
for _ = 1, 40 do tap("down") if menu.state.area == "footer" then break end end
tap("left") tap("left")
tap("activate")
check("Default switches back to your talents and keeps a list of your own", book.choice() == "auto" and book.find("Frost 2") ~= nil
    and ns.setting("xhbCombo") == false)
tap("activate")
check("and once more puts the shown list back", not book.isChanged(6) and book.find("Frost 2") ~= nil)
book.remove("Frost 2")
XIVForeverDB.comboBook = nil
menu.state.area = "page"
menu.select("comboList")
go("xhbCombo")
