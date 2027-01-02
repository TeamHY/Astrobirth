------ 카드 ------

------ 이 쓰레기 더미를 누군가 수정해주세요!!!
------ 이 쓰레기 더미를 누군가 수정해주세요!!!
------ 이 쓰레기 더미를 누군가 수정해주세요!!!
------ 이 쓰레기 더미를 누군가 수정해주세요!!!
------ 이 쓰레기 더미를 누군가 수정해주세요!!!
------ 이 쓰레기 더미를 누군가 수정해주세요!!!
------ 이 쓰레기 더미를 누군가 수정해주세요!!!

local pickedUpCards = {}        -- InitSeed 기준으로 플레이어가 닿은 후보 표시
local pickupJustTouched = {}    -- 인덱스 기반으로 닿은 기록
local pickupCollected = {}      -- 인덱스 기반으로 Collect 처리 기록
local consumedByBoC = {}        -- 제작 가방으로 처리됐는지
local showQueue = {}            -- 텍스트 표시를 다음 프레임으로 미루기 위한 큐

Astro.Fight.craftingBag = {}
Astro.Fight.pickupIDLookup = {}
Astro.Fight.runeIDs = {}

local function pid(pickup)
    return pickup.InitSeed
end

function Astro.Fight:getBagOfCraftingID(Variant, SubType)   -- 제작 가방 판별
    local entry = Astro.Fight.pickupIDLookup[Variant.."."..SubType]

    if entry ~= nil then
        return entry
    elseif Variant == 300 then
        if SubType == 0 then
            return nil
        elseif Astro.Fight.runeIDs[SubType] then
            return {23}
        else
            return {21}
        end
    end
    return nil
end


Astro.Fight:AddCallback(ModCallbacks.MC_PRE_PICKUP_COLLISION, function(_, pickup, collider, _)
    local id = pid(pickup)

    if collider.Type == EntityType.ENTITY_PLAYER
    or collider.Type == EntityType.ENTITY_FAMILIAR
    or collider.Type == EntityType.ENTITY_BUMBINO
    or collider.Type == EntityType.ENTITY_ULTRA_GREED then
        pickupJustTouched[pickup.Index] = true    -- 인덱스 기반으로 pickupJustTouched에 닿은 기록을 남김
    end

    if collider.Type == EntityType.ENTITY_PLAYER then
        pickedUpCards[id] = true    -- 플레이어가 닿으면 InitSeed 기준으로 pickedUpCards에 후보 표시
    end
end, 300)

Astro.Fight:AddCallback(ModCallbacks.MC_POST_UPDATE, function()
    local cards = Isaac.FindByType(5, 300, -1, false, false)
    for _, pickup in ipairs(cards) do
        if not pickup then return end

        local idx = pickup.Index
        local id = pid(pickup)

        if pickup:GetSprite():GetAnimation() == "Collect" and not pickupCollected[idx] then    -- Collect에 진입했고 아직 처리하지 않았으면 처리
            pickupCollected[idx] = true

            if not pickupJustTouched[idx] then  -- 인덱스 기준으로 '닿지 않은 상태'라면 제작 가방 판정
                local ASTROcraftingIDs = Astro.Fight:getBagOfCraftingID(pickup.Variant, pickup.SubType)

                if ASTROcraftingIDs ~= nil then
                    for _, v in ipairs(ASTROcraftingIDs) do
                        if #Astro.Fight.craftingBag >= 8 then
                            table.remove(Astro.Fight.craftingBag, 1)
                        end
                        table.insert(Astro.Fight.craftingBag, v)
                    end
                    
                    consumedByBoC[id] = true    -- InitSeed 기준으로 제작 가방 판정 기록
                end
            end
        end

        pickupJustTouched[idx] = nil    -- 다음 프레임을 위해 인덱스 기반으로 닿은 기록 초기화
    end

    for _, pickup in ipairs(cards) do
        if not pickup then return end
        local id = pid(pickup)

        if pickup:IsDead() and pickedUpCards[id] then
            table.insert(showQueue, {id = id, pickupRef = pickup})
            pickedUpCards[id] = nil    -- 큐로 보냈으니 후뵤 표시는 제거
        end
    end

    if #showQueue > 0 then
        for _, entry in ipairs(showQueue) do
            local id = entry.id
            local pickupRef = entry.pickupRef

            if consumedByBoC[id] then    -- 만약 Collect 처리에서 가방으로 흡수되었다면 --
                consumedByBoC[id] = nil                                                 --
            else                                                                        --
                if pickupRef and not pickupRef:Exists() then                            --
                    -- 스킵띠 <-----------------------------------------------------------
                else
                    local cardID = pickupRef and pickupRef.SubType
                    for _, c in pairs(Astro.Card) do
                        if c == cardID and Astro.EIDCard[cardID] then
                            local cardNames = Astro.EIDCard[cardID].name
                            local cardDescs = Astro.EIDCard[cardID].description
                            
                            if Options.Language == "kr" or REPKOR then
                                Game():GetHUD():ShowItemText(cardNames or "", cardDescs or "...")
                            end
                        end
                    end
                end
            end
        end

        showQueue = {}    -- 큐 비우기
    end
end)

Astro.Fight:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, function()    -- 새 방 진입 시 전체 초기화
    pickedUpCards = {}
    pickupJustTouched = {}
    pickupCollected = {}
    consumedByBoC = {}
    showQueue = {}
end)


------ 포켓 슬롯 번역 ------
local font = Font()
font:Load(Astro.Fight.modPath .. "resources/font/for translate/luaminioutlined.fnt")
local textColor = KColor(0.75, 0.75, 0.75, 0.75)
local lastCard, isAstroCard

Astro.Fight:AddCallback(ModCallbacks.MC_POST_GAME_STARTED, function()
    lastCard = nil
end)

local function RenderPocketItemName()
    if Options.Language ~= "kr" or not REPKOR then return end
    local game = Game()
    if not game:GetHUD():IsVisible() or game:GetNumPlayers() ~= 1 then return end
    local player = Isaac.GetPlayer(0)
    if not player or not player:Exists() then return end
    local card = player:GetCard(0)
    if card ~= lastCard then
        lastCard, isAstroCard = card, false
        for _, id in pairs(Astro.Card) do
            if id == card then
                isAstroCard = true
                break
            end
        end
    end
    local entry = isAstroCard and Astro.EIDCard[card]
    if not entry then return end
    local playerType = player:GetPlayerType()
    if playerType == PlayerType.PLAYER_JACOB or playerType == PlayerType.PLAYER_ESAU then return end
    local str = entry.name
    if Input.IsActionPressed(ButtonAction.ACTION_MAP, player.ControllerIndex) then
        str = entry.description
    end
    if not str or str == "" then return end

    local shake = game.ScreenShakeOffset
    local x = Isaac.GetScreenWidth() - (Options.HUDOffset * 16 + 30) + shake.X
    local y = Isaac.GetScreenHeight() - (Options.HUDOffset * 6 + 22) + shake.Y
    font:DrawStringScaledUTF8(str, x + 1, y + 11, 1, 1, textColor, 1, false)
end

local renderCollback = ModCallbacks.MC_POST_RENDER
if Renderer then    -- RGON
    renderCollback = ModCallbacks.MC_HUD_RENDER
end

Astro.Fight:AddCallback(renderCollback, function()
    RenderPocketItemName()
end)