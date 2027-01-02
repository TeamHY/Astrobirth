-- SETTING
local BAN_COUNT = 7

local MAX_ROW_NUM = 10

local IGNORE_LIST = {
    CollectibleType.COLLECTIBLE_DADS_NOTE,
}

local function BuildIgnoreList()
    local ignored = {}

    local function Add(id)
        if type(id) == "number" then
            ignored[id] = true
        end
    end

    for _, id in ipairs(IGNORE_LIST) do
        Add(id)
    end

    local function AddUpgrades(upgradeList)
        if type(upgradeList) ~= "table" then
            return
        end

        for _, upgrade in pairs(upgradeList) do
            if type(upgrade) == "table" then
                Add(upgrade.Id)
            end
        end
    end

    AddUpgrades(Astro.PLANETARIUM_UPGRADE_LIST)
    AddUpgrades(Astro.PLANET_UPGRADE_LIST)
    AddUpgrades(Astro.UPGRADE_LIST)

    return ignored
end
--

local banAnimationList = {}

local function CreateBanAnimationSprite(gfx)
    local sprite = Sprite()
    sprite:Load("gfx/ban_collectible.anm2", false)
    sprite:ReplaceSpritesheet(0, gfx)
    sprite:LoadGraphics()
    sprite:Play("Idle", true)

    return sprite
end

---@param collectibles CollectibleType[]
---@param rng RNG
---@param count integer
---@param ignored table<integer, boolean>
local function GetRandomCollectibles(collectibles, rng, count, ignored)
    ---@type CollectibleType[]
    local list = {}

    local itemConfig = Isaac.GetItemConfig()

    for _, value in pairs(collectibles) do
        local item = itemConfig:GetCollectible(value)

        if item and not ignored[value] and item.Tags & ItemConfig.TAG_QUEST ~= ItemConfig.TAG_QUEST then
            table.insert(list, value)
        end
    end

    ---@type CollectibleType[]
    local result = {}

    for _ = 1, count do
        if #list == 0 then
            break
        end

        local idx = rng:RandomInt(#list) + 1

        table.insert(result, list[idx])
        table.remove(list, idx)
    end

    return result
end

Astro:AddCallback(
    ModCallbacks.MC_POST_GAME_STARTED,
    ---@param isContinued boolean
    function(_, isContinued)
        Astro.Data.currentRunItems = Astro.Data.currentRunItems or {}
        Astro.Data.currentBanItems = Astro.Data.currentBanItems or {}

        if not isContinued then
            if Astro.Data.disableNextBan then
                Astro.Data.currentBanItems = {}
                Astro.Data.disableNextBan = false
            else
                local rng = RNG()
                rng:SetSeed(Game():GetSeeds():GetStartSeed(), 35)

                local ignoreList = BuildIgnoreList()

                for _, value in ipairs(Astro.Data.currentBanItems) do
                    ignoreList[value] = true
                end

                for _, value in ipairs(GetRandomCollectibles(Astro.Data.currentRunItems, rng, BAN_COUNT, ignoreList)) do
                    table.insert(Astro.Data.currentBanItems, value)
                end
            end

            Astro.Data.currentRunItems = {}
        end

        local itemPool = Game():GetItemPool()
        local itemConfig = Isaac.GetItemConfig()
        local entries = {}
        local reusable = {}
        for _, entry in ipairs(banAnimationList) do
            reusable[entry.gfx] = entry.sprite
        end

        for _, value in ipairs(Astro.Data.currentBanItems) do
            local config = itemConfig:GetCollectible(value)
            if config then
                itemPool:RemoveCollectible(value)
                local gfx = config.GfxFileName
                local sprite = reusable[gfx] or CreateBanAnimationSprite(gfx)
                reusable[gfx] = nil
                table.insert(entries, { gfx = gfx, sprite = sprite })
            end
        end

        banAnimationList = entries
        if #entries > 0 then
            entries[1].sprite:Play("Idle", true)
            entries[1].sprite:SetLastFrame()
        end

        for i, entry in ipairs(entries) do
            local column = (i - 1) % MAX_ROW_NUM
            local row = math.floor((i - 1) / MAX_ROW_NUM)
            local rowNum = math.min(MAX_ROW_NUM, #entries - row * MAX_ROW_NUM)
            entry.offset = Vector((column + 0.5 - rowNum / 2) * 50, -(row * 50 + 60))
        end
    end
)

-- All icons share the same non-looping animation. Restart only when visible.
Astro:AddCallback(
    ModCallbacks.MC_POST_UPDATE,
    function(_)
        local first = banAnimationList[1]
        if first and not first.sprite:IsFinished("Idle") then
            first.sprite:Update()
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_POST_RENDER,
    function(_)
        local first = banAnimationList[1]
        if not first then return end

        local game = Game()
        local level = game:GetLevel()
        if level:GetAbsoluteStage() == LevelStage.STAGE4_3 or level:GetCurrentRoomIndex() ~= 84 or game:GetFrameCount() <= 15 then
            return
        end

        if first.sprite:IsFinished("Idle") then
            first.sprite:Play("Idle", true)
        end

        local frame = first.sprite:GetFrame()
        local origin = Isaac.GetPlayer().Position
        local width, height = Isaac.GetScreenWidth(), Isaac.GetScreenHeight()
        local mirrored = game:GetRoom():IsMirrorWorld()

        for i, entry in ipairs(banAnimationList) do
            local position = Isaac.WorldToRenderPosition(origin + entry.offset)
            if mirrored then
                position.X = width - position.X
            end

            -- Allow for the sprite's vertical animation and screen shake.
            if position.X >= -64 and position.X <= width + 64 and position.Y >= -64 and position.Y <= height + 64 then
                if i > 1 and entry.frame ~= frame then
                    entry.sprite:SetFrame("Idle", frame)
                    entry.frame = frame
                end
                entry.sprite:Render(position, Vector.Zero, Vector.Zero)
            end
        end
    end
)

Astro:AddCallback(
    Astro.Callbacks.POST_PLAYER_COLLECTIBLE_ADDED,
    ---@param player EntityPlayer
    ---@param collectibleType CollectibleType
    function(_, player, collectibleType)
        local itemConfig = Isaac.GetItemConfig()
        local item = itemConfig:GetCollectible(collectibleType)

        if item and item.Quality > 2 and Astro.Data.currentRunItems and not Astro:Contain(Astro.Data.currentRunItems, collectibleType) and Game():GetFrameCount() > 1 then
            table.insert(Astro.Data.currentRunItems, collectibleType)
        end

        if collectibleType == Astro.Collectible.SAMSARA then
            Astro.Data.disableNextBan = true
        end
    end
)
