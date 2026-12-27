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
local spoken = {};
for english, text in pairs(speech) do
    spoken[(english:gsub("{NAME}", "{name}"))] = (text:gsub("{NAME}", "{name}"));
end
Fill(uall.gossip, spoken);
ns.speech = nil;
ns.gossip = nil;
