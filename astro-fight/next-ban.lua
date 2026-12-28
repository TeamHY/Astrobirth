-- SETTING
local BAN_COUNT = 7

local MAX_ROW_NUM = 10

local IGNORE_LIST = {
    Astro.Collectible.SOL_EX,
    Astro.Collectible.LUNA_EX,
    Astro.Collectible.MERCURIUS_EX,
    Astro.Collectible.VENUS_EX,
    Astro.Collectible.TERRA_EX,
    Astro.Collectible.MARS_EX,
    Astro.Collectible.JUPITER_EX,
    Astro.Collectible.SATURNUS_EX,
    Astro.Collectible.URANUS_EX,
    Astro.Collectible.NEPTUNUS_EX,
    Astro.Collectible.PLUTO_EX,
    Astro.Collectible.AQUARIUS_EX,
    Astro.Collectible.PISCES_EX,
    Astro.Collectible.ARIES_EX,
    Astro.Collectible.TAURUS_EX,
    Astro.Collectible.GEMINI_EX,
    Astro.Collectible.CANCER_EX,
    Astro.Collectible.LEO_EX,
    Astro.Collectible.VIRGO_EX,
    Astro.Collectible.LIBRA_EX,
    Astro.Collectible.SCORPIO_EX,
    Astro.Collectible.SAGITTARIUS_EX,
    Astro.Collectible.CAPRICORN_EX,
    Astro.Collectible.ASTRO_SACRED_HEART,
    Astro.Collectible.ASTRO_GODHEAD,
    Astro.Collectible.ASTRO_STAR_OF_BETHLEHEM,
    Astro.Collectible.WE_NEED_TO_GO_DEEPER_ASTRO,
    Astro.Collectible.BLACK_LIST,
    Astro.Collectible.MAW_OF_THE_VOID_EX,
    Astro.Collectible.PURPLE_CANDLE,
    Astro.Collectible.SUPER_ROCKET_IN_A_JAR,
    Astro.Collectible.STEAM_BUNDLE,
    Astro.Collectible.BIG_CHEST,
    Astro.Collectible.MAXS_HEAD,
    Astro.Collectible.LEGACY,
    Astro.Collectible.MEGA_D4,
    Astro.Collectible.MEGA_D6,
    Astro.Collectible.MEGA_D8,
    Astro.Collectible.MARIGOLD,
    Astro.Collectible.BICORN,
    Astro.Collectible.LIFE_SUSTAINING_TREATMENT,
    Astro.Collectible.AMAZING_CHAOS_SCROLL_OF_GOODNESS,
    Astro.Collectible.RAINBOW_MUSHROOM,
    Astro.Collectible.OVERMIND,
    Astro.Collectible.DAVIDS_STONE,
    Astro.Collectible.GUPPYS_NAME_TAG,
    Astro.Collectible.EXPERIMENTAL_SERUM,
    Astro.Collectible.BLACK_CUBE,
    Astro.Collectible.ACUTE_SINUSITIS,
    Astro.Collectible.TYRANTS_BELT,
    Astro.Collectible.LUXURY_ROSARY,
    Astro.Collectible.QUILL_PEN,
    Astro.Collectible.SERPENTS_KISS_EX,
    Astro.Collectible.DIVINE_LIGHT,
    Astro.Collectible.GOLDEN_APPLE,
    Astro.Collectible.GOLD_TOOTH,
    Astro.Collectible.SEVEN_SEVEN_SEVEN,
    Astro.Collectible.LIBERATION,
    Astro.Collectible.GIANT_MARBLE,
    Astro.Collectible.WATER_BALLOON,
    CollectibleType.COLLECTIBLE_HOLY_MANTLE,
    CollectibleType.COLLECTIBLE_SACRED_ORB,
    Astro.Collectible.PINK_WARD,
    Astro.Collectible.HYPER_QUANTUM_DICE,
    Astro.Collectible.AI_GLASSES,
    Astro.Collectible.SIGIL_OF_DUALITY,
    Astro.Collectible.LOVE_LETTER,
    Astro.Collectible.LIMBO,
    Astro.Collectible.RGB,
    Astro.Collectible.MOLTEN_CORE,
    Astro.Collectible.MOMS_GIANT_COIN_PURSE,
    Astro.Collectible.BISQUE_DOLL,
    Astro.Collectible.LEVERAGE,
    Astro.Collectible.ENTOMA_VASILISSA_ZETA,
    Astro.Collectible.COIN_DETONATOR,
}
--

local banAnimationList = {}

local function CreateBanAnimationSprite()
    local banAnimationSprite = Sprite()
    banAnimationSprite:Load("gfx/ban_collectible.anm2", true)
    banAnimationSprite:Play("Idle", true)
    banAnimationSprite:SetLastFrame()

    return banAnimationSprite
end

---@param collectibles CollectibleType[]
---@param rng RNG
---@param count integer
---@param ignoreCollectible CollectibleType | CollectibleType[]?
local function GetRandomCollectibles(collectibles, rng, count, ignoreCollectible)
    ---@type CollectibleType[]
    local list = {}

    local itemConfig = Isaac.GetItemConfig()

    for _, value in pairs(collectibles) do
        local isIgnore = value == ignoreCollectible

        if type(ignoreCollectible) == "table" then
            isIgnore = Astro:Contain(ignoreCollectible, value)
        end

        local item = itemConfig:GetCollectible(value)

        if item and not isIgnore and item.Tags & ItemConfig.TAG_QUEST ~= ItemConfig.TAG_QUEST then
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

        banAnimationList = {}

        if not isContinued then
            if Astro.Data.disableNextBan then
                Astro.Data.currentBanItems = {}
                Astro.Data.disableNextBan = false
            else
                local rng = RNG()
                rng:SetSeed(Game():GetSeeds():GetStartSeed(), 35)

                local ignoreList = {table.unpack(IGNORE_LIST)}

                for _, value in ipairs(Astro.Data.currentBanItems) do
                    table.insert(ignoreList, value)
                end

                for _, value in ipairs(GetRandomCollectibles(Astro.Data.currentRunItems, rng, BAN_COUNT, ignoreList)) do
                    table.insert(Astro.Data.currentBanItems, value)
                end
            end

            Astro.Data.currentRunItems = {}
        end

        local itemPool = Game():GetItemPool()

        for _, value in ipairs(Astro.Data.currentBanItems) do
            if Isaac.GetItemConfig():GetCollectible(value) then
                itemPool:RemoveCollectible(value)
                table.insert(banAnimationList, {value, CreateBanAnimationSprite(), 0})
            end
        end

    end
)

Astro:AddCallback(
    ModCallbacks.MC_POST_UPDATE,
    function(_)
        for _, value in ipairs(banAnimationList) do
            local banAnimationSprite = value[2]

            if not banAnimationSprite:IsFinished("Idle") then
                banAnimationSprite:Update()
            end
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_POST_RENDER,
    function(_)
        local level = Game():GetLevel()

        if level:GetAbsoluteStage() ~= LevelStage.STAGE4_3 and level:GetCurrentRoomIndex() == 84 and Game():GetFrameCount() > 15 then
            for i, value in ipairs(banAnimationList) do
                local collectible = value[1]
                local banAnimationSprite = value[2]

                local rowNum = math.floor((i - 1) / MAX_ROW_NUM) == math.floor(#banAnimationList / MAX_ROW_NUM) and #banAnimationList % MAX_ROW_NUM or MAX_ROW_NUM
                local xOffset = (((i - 1) % MAX_ROW_NUM) + 0.5 - rowNum / 2) * 50
                local yOffset = -((math.floor((i - 1) / MAX_ROW_NUM) * 50) + 60)
                local position = Isaac.WorldToRenderPosition(Isaac.GetPlayer().Position + Vector(xOffset, yOffset))

                if Game():GetRoom():IsMirrorWorld() then
                    position.X = Isaac.GetScreenWidth() - position.X
                end

                if banAnimationSprite:IsFinished("Idle") then
                    if #banAnimationList >= 1 then
                        local config = Isaac.GetItemConfig():GetCollectible(collectible)

                        Game():GetItemPool():RemoveCollectible(collectible)

                        banAnimationSprite:Play("Idle", true)
                        banAnimationSprite:ReplaceSpritesheet(0, config.GfxFileName)
                        banAnimationSprite:LoadGraphics()
                        banAnimationSprite:Render(position, Vector(0, 0), Vector(0, 0))
                    end
                else
                    banAnimationSprite:Render(position, Vector(0, 0), Vector(0, 0))
                end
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
