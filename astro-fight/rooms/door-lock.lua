---

local LOCK_SECONDS = {
    [LevelStage.STAGE1_1] = { [RoomType.ROOM_TREASURE] = 7, [RoomType.ROOM_DEVIL] = 7, [RoomType.ROOM_ANGEL] = 7, [RoomType.ROOM_SHOP] = 7, [RoomType.ROOM_SECRET] = 0 },
    [LevelStage.STAGE1_2] = { [RoomType.ROOM_TREASURE] = 7, [RoomType.ROOM_DEVIL] = 7, [RoomType.ROOM_ANGEL] = 7, [RoomType.ROOM_SHOP] = 7, [RoomType.ROOM_SECRET] = 0 },
    [LevelStage.STAGE2_1] = { [RoomType.ROOM_TREASURE] = 7, [RoomType.ROOM_DEVIL] = 7, [RoomType.ROOM_ANGEL] = 7, [RoomType.ROOM_SHOP] = 7, [RoomType.ROOM_SECRET] = 0 },
    [LevelStage.STAGE2_2] = { [RoomType.ROOM_TREASURE] = 7, [RoomType.ROOM_DEVIL] = 7, [RoomType.ROOM_ANGEL] = 7, [RoomType.ROOM_SHOP] = 7, [RoomType.ROOM_SECRET] = 0 },
    [LevelStage.STAGE3_1] = { [RoomType.ROOM_TREASURE] = 7, [RoomType.ROOM_DEVIL] = 7, [RoomType.ROOM_ANGEL] = 7, [RoomType.ROOM_SHOP] = 3, [RoomType.ROOM_SECRET] = 0 },
    [LevelStage.STAGE3_2] = { [RoomType.ROOM_TREASURE] = 7, [RoomType.ROOM_DEVIL] = 7, [RoomType.ROOM_ANGEL] = 7, [RoomType.ROOM_SHOP] = 3, [RoomType.ROOM_SECRET] = 2 },
    [LevelStage.STAGE4_1] = { [RoomType.ROOM_TREASURE] = 5, [RoomType.ROOM_DEVIL] = 7, [RoomType.ROOM_ANGEL] = 7, [RoomType.ROOM_SHOP] = 2, [RoomType.ROOM_SECRET] = 0 },
    [LevelStage.STAGE4_2] = { [RoomType.ROOM_TREASURE] = 5, [RoomType.ROOM_DEVIL] = 7, [RoomType.ROOM_ANGEL] = 7, [RoomType.ROOM_SHOP] = 2, [RoomType.ROOM_SECRET] = 0 },
    [LevelStage.STAGE4_3] = { [RoomType.ROOM_TREASURE] = 5, [RoomType.ROOM_DEVIL] = 7, [RoomType.ROOM_ANGEL] = 7, [RoomType.ROOM_SHOP] = 2, [RoomType.ROOM_SECRET] = 0 },
    [LevelStage.STAGE5] = { [RoomType.ROOM_TREASURE] = 2, [RoomType.ROOM_DEVIL] = 5, [RoomType.ROOM_ANGEL] = 5, [RoomType.ROOM_SHOP] = 0, [RoomType.ROOM_SECRET] = 0 },
    [LevelStage.STAGE6] = { [RoomType.ROOM_TREASURE] = 0, [RoomType.ROOM_DEVIL] = 3, [RoomType.ROOM_ANGEL] = 3, [RoomType.ROOM_SHOP] = 0, [RoomType.ROOM_SECRET] = 0 },
}

local REPENTANCE_LOCK_SECONDS = {
    [LevelStage.STAGE1_1] = { [RoomType.ROOM_TREASURE] = 7, [RoomType.ROOM_DEVIL] = 7, [RoomType.ROOM_ANGEL] = 7, [RoomType.ROOM_SHOP] = 7, [RoomType.ROOM_SECRET] = 0 },
    [LevelStage.STAGE1_2] = { [RoomType.ROOM_TREASURE] = 7, [RoomType.ROOM_DEVIL] = 7, [RoomType.ROOM_ANGEL] = 7, [RoomType.ROOM_SHOP] = 7, [RoomType.ROOM_SECRET] = 0 },
    [LevelStage.STAGE2_1] = { [RoomType.ROOM_TREASURE] = 7, [RoomType.ROOM_DEVIL] = 7, [RoomType.ROOM_ANGEL] = 7, [RoomType.ROOM_SHOP] = 7, [RoomType.ROOM_SECRET] = 0 },
    [LevelStage.STAGE2_2] = { [RoomType.ROOM_TREASURE] = 7, [RoomType.ROOM_DEVIL] = 7, [RoomType.ROOM_ANGEL] = 7, [RoomType.ROOM_SHOP] = 7, [RoomType.ROOM_SECRET] = 0 },
    [LevelStage.STAGE3_1] = { [RoomType.ROOM_TREASURE] = 7, [RoomType.ROOM_DEVIL] = 7, [RoomType.ROOM_ANGEL] = 7, [RoomType.ROOM_SHOP] = 3, [RoomType.ROOM_SECRET] = 0 },
    [LevelStage.STAGE3_2] = { [RoomType.ROOM_TREASURE] = 7, [RoomType.ROOM_DEVIL] = 7, [RoomType.ROOM_ANGEL] = 7, [RoomType.ROOM_SHOP] = 3, [RoomType.ROOM_SECRET] = 2 },
    [LevelStage.STAGE4_1] = { [RoomType.ROOM_TREASURE] = 5, [RoomType.ROOM_DEVIL] = 7, [RoomType.ROOM_ANGEL] = 7, [RoomType.ROOM_SHOP] = 2, [RoomType.ROOM_SECRET] = 0 },
    [LevelStage.STAGE4_2] = { [RoomType.ROOM_TREASURE] = 5, [RoomType.ROOM_DEVIL] = 7, [RoomType.ROOM_ANGEL] = 7, [RoomType.ROOM_SHOP] = 2, [RoomType.ROOM_SECRET] = 0 },
}

---

local CLOSE_ANIMATION_FRAMES = 12

local unlockFrame = 0

local notifiedSeconds = 0
local countdownText = {}
local countdownColor = KColor(1, 1, 1, 1)

---@type table<DoorSlot, integer>
local closedSlots = {}

---@type table<integer, boolean>
local triggeredRoomIndices = {}

local function HasCollectible()
    for _, entity in ipairs(Isaac.FindByType(EntityType.ENTITY_PICKUP, PickupVariant.PICKUP_COLLECTIBLE)) do
        if entity.SubType ~= CollectibleType.COLLECTIBLE_NULL then
            return true
        end
    end

    return false
end

Astro:AddCallback(
    ModCallbacks.MC_POST_NEW_LEVEL,
    function(_)
        triggeredRoomIndices = {}
    end
)

Astro:AddCallback(
    ModCallbacks.MC_POST_NEW_ROOM,
    function(_)
        unlockFrame = 0
        notifiedSeconds = 0
        closedSlots = {}

        local level = Game():GetLevel()
        local room = Game():GetRoom()
        local roomIndex = level:GetCurrentRoomIndex()
        local lockSeconds = level:GetStageType() >= StageType.STAGETYPE_REPENTANCE and REPENTANCE_LOCK_SECONDS or LOCK_SECONDS
        local seconds = (lockSeconds[level:GetAbsoluteStage()] or {})[room:GetType()] or 0

        if seconds > 0 and not triggeredRoomIndices[roomIndex] and HasCollectible() then
            triggeredRoomIndices[roomIndex] = true
            unlockFrame = Game():GetFrameCount() + seconds * 30
        end
    end
)

Astro:AddCallback(
    ModCallbacks.MC_POST_UPDATE,
    function(_)
        if unlockFrame == 0 then
            return
        end

        local game = Game()
        local room = game:GetRoom()
        local frame = game:GetFrameCount()
        local seconds = math.ceil((unlockFrame - frame) / 30)

        if seconds <= 0 then
            for slot in pairs(closedSlots) do
                local door = room:GetDoor(slot)

                if door then
                    door:Open()
                end
            end

            unlockFrame = 0
            closedSlots = {}
            return
        end

        if seconds ~= notifiedSeconds and Astro.Data["DoorLockNotification"] ~= 0 then
            notifiedSeconds = seconds
            Astro:ShowNotification("문이 열리기까지 " .. seconds .. "초")
        end

        for slot = 0, DoorSlot.NUM_DOOR_SLOTS - 1 do
            local door = room:GetDoor(slot)

            if door then
                if not closedSlots[slot] and door:IsOpen() then
                    door:Close(true)
                    closedSlots[slot] = frame
                end

                if closedSlots[slot] then
                    local closeFrame = frame - closedSlots[slot]

                    if door.State ~= DoorState.STATE_CLOSED then
                        door.State = DoorState.STATE_CLOSED
                    end

                    local sprite = door:GetSprite()
                    if closeFrame < CLOSE_ANIMATION_FRAMES then
                        sprite:SetFrame("Close", closeFrame)
                    elseif sprite:GetAnimation() ~= "Closed" or sprite:GetFrame() ~= 0 then
                        sprite:SetFrame("Closed", 0)
                    end
                end
            end
        end
    end
)

local font = Font()
font:Load(Astro.Fight.modPath .. "resources/font/eid_korean_soyanon.fnt")

Astro:AddCallback(
    ModCallbacks.MC_POST_RENDER,
    function(_)
        if unlockFrame == 0 or Astro.Data["DoorLockHeadCountdown"] == 0 then
            return
        end

        local game = Game()
        local seconds = math.ceil((unlockFrame - game:GetFrameCount()) / 30)
        local text = countdownText[seconds]
        if not text then
            text = tostring(seconds)
            countdownText[seconds] = text
        end

        for i = 1, game:GetNumPlayers() do
            local position = Astro:ToScreen(Isaac.GetPlayer(i - 1).Position)

            font:DrawStringUTF8(text, position.X - 100, position.Y - 50, countdownColor, 200, true)
        end
    end
)

if ModConfigMenu then
    ModConfigMenu.AddSetting("Astrobirth", nil,
    {
        Type = ModConfigMenu.OptionType.NUMBER,
        Attribute = "DoorLockNotification",
        Minimum = 0,
        Maximum = 1,
        ModifyBy = 1,
        CurrentSetting = function()
            return Astro.Data["DoorLockNotification"]
        end,
        Display = function()
            if Astro.Data["DoorLockNotification"] == 1 then
                return "Door Lock Notification: On"
            else
                return "Door Lock Notification: Off"
            end
        end,
        OnChange = function(newOption)
            Astro.Data["DoorLockNotification"] = newOption
        end,
        Info = "Shows a notification with the time left until the doors of a special room open."
    })
    ModConfigMenu.AddSetting("Astrobirth", nil,
    {
        Type = ModConfigMenu.OptionType.NUMBER,
        Attribute = "DoorLockHeadCountdown",
        Minimum = 0,
        Maximum = 1,
        ModifyBy = 1,
        CurrentSetting = function()
            return Astro.Data["DoorLockHeadCountdown"]
        end,
        Display = function()
            if Astro.Data["DoorLockHeadCountdown"] == 1 then
                return "Door Lock Head Countdown: On"
            else
                return "Door Lock Head Countdown: Off"
            end
        end,
        OnChange = function(newOption)
            Astro.Data["DoorLockHeadCountdown"] = newOption
        end,
        Info = "Shows the time left until the doors of a special room open above the character."
    })
end

Astro:AddCallback(
    Astro.Callbacks.MOD_INIT,
    function(_)
        Astro.Data["DoorLockNotification"] = Astro.Data["DoorLockNotification"] or 1
        Astro.Data["DoorLockHeadCountdown"] = Astro.Data["DoorLockHeadCountdown"] or 1
    end
)