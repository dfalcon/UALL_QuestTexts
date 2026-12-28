-- Adds the missing texts to UALL's quest database. UALL's own translation always wins.
local _, ns = ...;
local FIELDS = { o = "objectives", p = "progress", c = "completion" };

local quests = WoWUkraineNS and WoWUkraineNS.quests;
if quests then
    for id, texts in pairs(ns.data) do
        local quest = quests[id];
        if not quest then
            quest = {};
            quests[id] = quest;
        end
        for key, text in pairs(texts) do
            local field = FIELDS[key];
            if not quest[field] then
                quest[field] = text;
            end
        end
    end

    local objectives = WoWUkraineNS.questObjectives or {};
    for id, english in pairs(ns.linked) do
        local quest = quests[id];
        if quest and not quest.objectives then
            quest.objectives = objectives[english];
        end
    end
end

-- Lines of the on-screen tracker and of the quest log ("1/1 Corpse inspected"): UALL looks them up by the English text without the counter.
if WoWUkraineNS and WoWUkraineNS.questObjectives then
    local qo = WoWUkraineNS.questObjectives;
    for english, text in pairs(ns.objectives or {}) do
        if not qo[english] then
            qo[english] = text;
        end
    end
    local prevMt = getmetatable(qo);
    local prevIdx = prevMt and prevMt.__index;
    setmetatable(qo, {
        __index = function(t, key)
            if type(key) == "string" then
                local core = key:match("^(.-)%s*%(Optional%)$");
                if core and core ~= "" then
                    local ua = rawget(t, core);
                    if not ua and type(prevIdx) == "function" then ua = prevIdx(t, core);
                    elseif not ua and type(prevIdx) == "table" then ua = prevIdx[core]; end
                    if ua then return ua .. " (необов.)"; end
                end
            end
            if type(prevIdx) == "function" then return prevIdx(t, key); end
            if type(prevIdx) == "table" then return prevIdx[key]; end
        end
    });
end
ns.objectives = nil;
ns.data = nil;
ns.linked = nil;

-- The game fills in race, class and gender before we see a text,
-- so the English key is filled in the same way for the current character.
local function Fill(target, source)
    if not target then
        return;
    end
    local function Add(english, text)
        if not target[english] then
            target[english] = text;
        end
    end
    local race, class = UnitRace("player"), UnitClass("player");
    local female = UnitSex("player") == 3;
    for english, text in pairs(source) do
        if english:find("$", 1, true) then
            local key = english:gsub("(%$[gG][^:;]*:[^:;]*):[^:;]*;", "%1;"):gsub("%$[pP]([rcRC])", "$%1"):gsub("%$[gG]%s*([^:;]-)%s*:%s*([^:;]-)%s*;", function(m, f)
                return female and f or m;
            end);
            Add((key:gsub("%$[rR]", race):gsub("%$[cC]", class)), text);
            Add((key:gsub("%$r", race:lower()):gsub("%$c", class:lower()):gsub("%$R", race):gsub("%$C", class)), text);
        else
            Add(english, text);
        end
    end
end

-- NPC speech and conversations. The game's table does not say which of the two a line is,
-- so every speech line is offered to conversations as well.
local uall = WoWUkraineNS or {};
local speech = ns.speech or {};
-- UALL looks up the exact English text, so it misses its own translation when the game's
-- punctuation differs a little. Take the text from UALL and keep the game line's ending.
local function SplitEnding(text)
    local body, ending = text, "";
    while true do
        local mark = body:match("[%.!%?]$") or body:match("\226\128\166$");
        if not mark then
            return body, ending;
        end
        body, ending = body:sub(1, -#mark - 1), mark .. ending;
    end
end
for english, key in pairs(ns.alias or {}) do
    local text = (uall.gossip and uall.gossip[key]) or (uall.broadcast and uall.broadcast[key]);
    if text and not speech[english] then
        local _, wanted = SplitEnding(english);
        local _, current = SplitEnding(key);
        speech[english] = wanted == current and text or (SplitEnding((text:gsub("%s+$", "")))) .. wanted;
    end
end
ns.alias = nil;
Fill(uall.broadcast, speech);
Fill(uall.gossip, ns.gossip or {});
if uall.gossip and uall.broadcast then
    local prevMt = getmetatable(uall.gossip);
    local prevIdx = prevMt and prevMt.__index;
    setmetatable(uall.gossip, {
        __index = function(t, key)
            local v = rawget(uall.broadcast, key);
            if v ~= nil then return v; end
            if type(prevIdx) == "function" then return prevIdx(t, key); end
            if type(prevIdx) == "table" then return prevIdx[key]; end
        end
    });
end
local spoken = {};
for english, text in pairs(speech) do
    spoken[(english:gsub("{NAME}", "{name}"))] = (text:gsub("{NAME}", "{name}"));
end
Fill(uall.gossip, spoken);
ns.speech = nil;
ns.gossip = nil;

-- Books, letters and plaques. UALL's own pages come first; it does not know $p(), so the gender is settled here.
if uall.bookTexts then
    local pages = {};
    for english, text in pairs(ns.books or {}) do
        pages[english] = uall.ApplyPlayerGender and uall.ApplyPlayerGender(text) or text;
    end
    Fill(uall.bookTexts, pages);
end
uall.bookTitles = ns.bookTitles;    -- DialogueUI_UALLFix shows them
ns.books = nil;

-- Adventure map quest window (Dragonscale scouting maps, the blue dragons' search and so on).
-- The game fills it with its own code, so UALL's quest hooks never see it.
local MAP_ADDON = "Blizzard_AdventureMap";
local LABELS = {
    ObjectivesHeader = "Цілі квесту",
    RewardsHeader = "Нагороди",
};

local function FillPlayer(text)
    if uall.ApplyPlayerClass then text = uall.ApplyPlayerClass(text) end;
    if uall.ApplyPlayerGender then text = uall.ApplyPlayerGender(text) end;
    if uall.ApplyNames then text = uall.ApplyNames(text) end;
    local name = UnitName("player") or "";
    text = text:gsub("{[Nn][Aa][Mm][Ee]}", function() return name end);
    if not text:find("{", 1, true) then
        return text;
    end
end

local function SetTranslation(fontString, setting, text)
    if not (fontString and text and text ~= "" and uall.IsEnabled(setting)) then return end;
    text = FillPlayer(text);
    local current = uall.SafeText(fontString:GetText());
    if not (text and current) or current == "" or current == text then return end;
    -- UALL keeps the pair and swaps it while the "show original" key is held.
    uall.replacements[fontString] = { en = current, ua = text };
    uall.ApplyCyrFont(fontString);
    fontString:SetText(text);
end

-- Caption under the portrait beside the quest window. DialogueUI_UALLFix reads the same table.
uall.portraitTexts = ns.portraits;
if QuestFrame_ShowQuestPortrait and QuestNPCModelText and uall.replacements and uall.ShowOriginal and uall.IsEnabled
    and uall.SafeText and uall.ApplyCyrFont then
    hooksecurefunc("QuestFrame_ShowQuestPortrait", function()
        local english = uall.SafeText(QuestNPCModelText:GetText());
        local text = english and ns.portraits and ns.portraits[strtrim((english:gsub("\r", "")))];
        uall.replacements[QuestNPCModelText] = nil;
        if text and not uall.ShowOriginal() then
            SetTranslation(QuestNPCModelText, "quests.text", text);
        end
    end);
end

local function TranslateMapDialog(dialog)
    if not (dialog.questID and dialog.Details:IsShown()) or uall.ShowOriginal() then return end;
    local child = dialog.Details.Child;
    local quest = uall.quests and uall.quests[dialog.questID];
    if quest then
        SetTranslation(child.TitleHeader, "quests.title", quest.title);
        SetTranslation(child.DescriptionText, "quests.text", quest.description);
        SetTranslation(child.ObjectivesText, "quests.objectives", quest.objectives);
    end
    SetTranslation(child.ObjectivesHeader, "quests.ui", LABELS.ObjectivesHeader);
    SetTranslation(dialog.RewardsHeader, "quests.ui", LABELS.RewardsHeader);

    -- The scroll area was measured with the English text.
    local height = 45;
    for _, element in ipairs(child.Elements) do
        height = height + element:GetHeight();
    end
    child:SetHeight(height);
end

local function HookMapDialog()
    local dialog = AdventureMapQuestChoiceDialog;
    if not (dialog and dialog.RefreshDetails and uall.replacements and uall.ShowOriginal and uall.IsEnabled
        and uall.SafeText and uall.ApplyCyrFont) then return end;
    hooksecurefunc(dialog, "RefreshDetails", TranslateMapDialog);
    -- The window may have been opened with the key already held.
    dialog:HookScript("OnShow", function(self) self:RegisterEvent("MODIFIER_STATE_CHANGED") end);
    dialog:HookScript("OnHide", function(self) self:UnregisterEvent("MODIFIER_STATE_CHANGED") end);
    dialog:HookScript("OnEvent", function(self, event)
        if event == "MODIFIER_STATE_CHANGED" then
            C_Timer.After(0, function()
                if self:IsShown() then TranslateMapDialog(self) end;
            end);
        end
    end);
end

if C_AddOns.IsAddOnLoaded(MAP_ADDON) then
    HookMapDialog();
else
    local loader = CreateFrame("Frame");
    loader:RegisterEvent("ADDON_LOADED");
    loader:SetScript("OnEvent", function(self, _, name)
        if name == MAP_ADDON then
            self:UnregisterEvent("ADDON_LOADED");
            HookMapDialog();
        end
    end);
end
