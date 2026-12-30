local ITEM_ID = CollectibleType.COLLECTIBLE_WHORE_OF_BABYLON

if EID then
    EID:addDescriptionModifier(
        "AstroCollectiblesWhoreOfBabylon",
        function(descObj)
            return descObj.ObjType == EntityType.ENTITY_PICKUP
                and descObj.ObjVariant == PickupVariant.PICKUP_COLLECTIBLE
                and descObj.ObjSubType == ITEM_ID
        end,
        function(descObj)
            EID:appendToDescription(
                descObj,
                "#최초 획득 시 {{Heart}}빨간 하트를 반 칸으로 설정하고 {{Card" .. Card.CARD_EMPRESS .. "}}여제 카드 1장을 드롭합니다. (게임당 1회)" ..
                "#소지 중 새 스테이지에 진입할 때마다 {{Heart}}빨간 하트를 반 칸으로 설정합니다."
            )

            return descObj
        end
    )
end

local function SetHalfRedHeart(player)
    if player:GetEffectiveMaxHearts() > 0 then
        player:AddHearts(1 - player:GetHearts())
    end
end

Astro:AddCallback(
    ModCallbacks.MC_POST_GAME_STARTED,
    function(_, isContinued)
        if not isContinued then
            Astro.Data.WhoreOfBabylonTriggered = nil
        end
    end
)

Astro:AddCallback(
    Astro.Callbacks.POST_PLAYER_COLLECTIBLE_ADDED,
    ---@param player EntityPlayer
    function(_, player)
        if Astro.Data.WhoreOfBabylonTriggered then
            return
        end

        Astro.Data.WhoreOfBabylonTriggered = true
        SetHalfRedHeart(player)
        Astro:SpawnCard(Card.CARD_EMPRESS, player.Position)
    end,
    ITEM_ID
)

Astro:AddCallback(
    ModCallbacks.MC_POST_NEW_LEVEL,
    function()
        for i = 0, Game():GetNumPlayers() - 1 do
            local player = Isaac.GetPlayer(i)

            if player:HasCollectible(ITEM_ID) then
                SetHalfRedHeart(player)
            end
        end
    end
)
