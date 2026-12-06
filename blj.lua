-- name: BLJ Anywhere
-- description: Build backward long-jump speed on ordinary floors.
-- version: 1.0
-- author: Fire Mario the BLJer

local bljAnywhereEnabled = false
local boostQueued = false

local BLJ_ACCEL = 12.0
local BLJ_MAX_SPEED = 1200.0

local function blj_before_mario_update(m)
    if m.playerIndex ~= 0 then return end

    boostQueued = false
    if not bljAnywhereEnabled then return end

    local holdingA = (m.input & INPUT_A_DOWN) ~= 0
    local holdingZ = (m.input & INPUT_Z_DOWN) ~= 0

    if m.action == ACT_LONG_JUMP_LAND and holdingA and holdingZ then
        m.input = m.input | INPUT_A_PRESSED
        boostQueued = true
    end
end

local function blj_mario_update(m)
    if m.playerIndex ~= 0 then return end

    if boostQueued then
        m.forwardVel = math.max(
            m.forwardVel - BLJ_ACCEL,
            -BLJ_MAX_SPEED
        )
        boostQueued = false
    end
end

local function bljanywhere_command(msg)
    bljAnywhereEnabled = not bljAnywhereEnabled

    if bljAnywhereEnabled then
        djui_chat_message_create(
            "BLJ ANYWHERE: ON | Hold Z + A during long-jump landings!"
        )
    else
        djui_chat_message_create("BLJ ANYWHERE: OFF")
    end

    return true
end

hook_chat_command(
    "bljanywhere",
    "Toggle BLJ Anywhere",
    bljanywhere_command
)

hook_event(HOOK_BEFORE_MARIO_UPDATE, blj_before_mario_update)
hook_event(HOOK_MARIO_UPDATE, blj_mario_update)

djui_chat_message_create("BLJ Anywhere loaded! Use /bljanywhere to toggle.")