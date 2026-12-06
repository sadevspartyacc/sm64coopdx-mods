-- name: Fire's Studio
-- description: Fire's Studio for sm64coopdx by fire_mario_theBLJer. Place objects, build with gears, and undo placements.

local hist, idx, lava, metal = {}, 1, false, false
local stick, stickPos, smg4s = false, nil, {}
local friendlyMips = {}

local glyphs = {"S", "$", "5", "S", "[S]", "S#"}

local function p0()
    return gMarioStates[0]
end

local function mir_i(o)
    o.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
    o.oWallHitboxRadius = 40
    o.oInteractType = INTERACT_TEXT

    local c = spawn_non_sync_object(
        id_bhvStaticObject,
        E_MODEL_MARIO,
        o.oPosX, o.oPosY, o.oPosZ,
        nil
    )

    if c then
        c.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
        o.parentObj = c
    end
end

local function mir_l(o)
    local m, c = p0(), o.parentObj

    if not m or not m.marioObj or not c
    or c.activeFlags == ACTIVE_FLAG_DEACTIVATED then
        return
    end

    local nx, nz = sins(o.oFaceAngleYaw), coss(o.oFaceAngleYaw)
    local d = (m.pos.x - o.oPosX) * nx
            + (m.pos.z - o.oPosZ) * nz

    local g, mg = c.header.gfx, m.marioObj.header.gfx

    if d > 0 and d < 1200 then
        g.node.flags = g.node.flags & ~GRAPH_RENDER_INVISIBLE

        c.oPosX = m.pos.x - 2 * d * nx
        c.oPosY = m.pos.y
        c.oPosZ = m.pos.z - 2 * d * nz

        g.pos.x, g.pos.y, g.pos.z =
            c.oPosX, c.oPosY, c.oPosZ

        c.oFaceAngleYaw = 2 * o.oFaceAngleYaw
                         - m.faceAngle.y + 0x8000

        g.angle.x = mg.angle.x
        g.angle.y = c.oFaceAngleYaw
        g.angle.z = mg.angle.z

        g.sharedChild = mg.sharedChild
        g.animInfo.animID = mg.animInfo.animID
        g.animInfo.animFrame = mg.animInfo.animFrame
    else
        g.node.flags = g.node.flags | GRAPH_RENDER_INVISIBLE
    end
end

id_bhvCustomMirror = hook_behavior(
    nil, OBJ_LIST_DEFAULT, true, mir_i, mir_l
)

local function pot_i(o)
    o.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
    o.oGravity = 2.5
    o.oBounciness = -0.6

    local s = (o.oBehParams2ndByte == 1) and 5 or 1

    o.header.gfx.scale.x = 1.4 * s
    o.header.gfx.scale.y = 0.85 * s
    o.header.gfx.scale.z = s
end

local function pot_l(o)
    o.oFaceAngleYaw = o.oFaceAngleYaw + 0x200

    cur_obj_move_using_fvel_and_gravity()

    local fh = find_floor_height(
        o.oPosX, o.oPosY + 50, o.oPosZ
    )

    if o.oPosY < fh then
        o.oPosY = fh
        o.oVelY = (o.oBehParams2ndByte == 1) and 24 or 12
    end
end

id_bhvPotato = hook_behavior(
    nil, OBJ_LIST_DEFAULT, true, pot_i, pot_l
)

local function ai_i(o)
    o.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
    o.oGravity = 3
    o.oForwardVel = 0
end

local function ai_l(o)
    local m = p0()

    if not m or not m.marioObj then
        return
    end

    local g, mg = o.header.gfx, m.marioObj.header.gfx
    g.sharedChild = mg.sharedChild

    if o.oBehParams2ndByte == 2
    and get_global_timer() % 4 == 0 then
        spawn_non_sync_object(
            id_bhvFlame,
            E_MODEL_RED_FLAME,
            o.oPosX, o.oPosY + 30, o.oPosZ,
            function(f)
                f.oTimer = 25
            end
        )
    end

    local dx = m.pos.x - o.oPosX
    local dy = m.pos.y - o.oPosY
    local dz = m.pos.z - o.oPosZ

    if math.sqrt(dx * dx + dy * dy + dz * dz) > 900 then
        o.oPosX = m.pos.x - sins(m.faceAngle.y) * 100
        o.oPosY = m.pos.y + 20
        o.oPosZ = m.pos.z - coss(m.faceAngle.y) * 100
        o.oVelY = 0
        spawn_mist_particles()
        return
    end

    local t = nil

    for _, b in ipairs({
        id_bhvGoomba,
        id_bhvBobomb,
        id_bhvEnemyLakitu,
        id_bhvFlyGuy,
        id_bhvChuckya
    }) do
        local n = obj_get_nearest_object_with_behavior_id(o, b)

        if n and dist_between_objects(o, n) < 500 then
            t = n
            break
        end
    end

    local tx, ty, tz, atk =
        m.pos.x, m.pos.y, m.pos.z, false

    if t then
        tx, ty, tz, atk =
            t.oPosX, t.oPosY, t.oPosZ, true

        if dist_between_objects(o, t) < 90 then
            t.oInteractStatus =
                INT_STATUS_WAS_ATTACKED | INT_STATUS_INTERACTED

            o.oVelY = 22
        end
    end

    local mdx, mdz =
        tx - o.oPosX, tz - o.oPosZ

    if atk or math.sqrt(mdx * mdx + mdz * mdz) > 130 then
        o.oMoveAngleYaw = atan2s(mdz, mdx)
        o.oFaceAngleYaw = o.oMoveAngleYaw
        o.oForwardVel = atk and 24 or 18
    else
        o.oForwardVel = 0
    end

    local fh = find_floor_height(
        o.oPosX, o.oPosY + 60, o.oPosZ
    )

    if o.oPosY > fh then
        o.oVelY = o.oVelY - o.oGravity
    else
        o.oPosY = fh
        o.oVelY = (ty > o.oPosY + 40) and 28 or 0
    end

    o.oPosX = o.oPosX
        + sins(o.oMoveAngleYaw) * o.oForwardVel

    o.oPosY = o.oPosY + o.oVelY

    o.oPosZ = o.oPosZ
        + coss(o.oMoveAngleYaw) * o.oForwardVel

    g.pos.x, g.pos.y, g.pos.z =
        o.oPosX, o.oPosY, o.oPosZ

    g.angle.y = o.oFaceAngleYaw

    g.animInfo.animID = mg.animInfo.animID
    g.animInfo.animFrame = mg.animInfo.animFrame
end

id_bhvAiHelperMario = hook_behavior(
    nil, OBJ_LIST_DEFAULT, true, ai_i, ai_l
)

-- Fire Studio gears use the original Tick Tock Clock gear models.
-- Their speed is assigned when each gear is placed.
local function gear_i(o)
    o.oFlags = OBJ_FLAG_UPDATE_GFX_POS_AND_ANGLE
    network_init_object(o, true, nil)
end

local function gear_l(o)
    o.oFaceAngleYaw = o.oFaceAngleYaw + o.oVelY
end

id_bhvFireStudioGear = hook_behavior(
    nil, OBJ_LIST_DEFAULT, true, gear_i, gear_l,
    "bhvFireStudioGear"
)

-- All 33 selectable objects.
local names = {
    "SMG4 Spawner",
    "Fire Mario Spawner",
    "Fire Spawner",
    "Bowser",
    "Usable Cannon",
    "Giant Potato",
    "Potato",
    "Chuckya",
    "Fly Guy",
    "Thwomp",
    "Whomp King",
    "Amp",
    "AI Helper Mario",
    "King Bob-omb",
    "Warp Pipe",
    "Mirror Spawner",
    "Blue Coin",
    "1-Up Mushroom",
    "Lakitu Red Coin",
    "Power Star",
    "Red Coin",
    "Checkerboard Platform",
    "Metal Breakable Box",
    "Pushable Purple Box",
    "Exclamation Box",
    "Recovery Heart",
    "Bob-omb",
    "Goomba",
    "Koopa Shell",
    "Friendly Mips",
    "Normal Mips",
    "Small Gear",
    "Large Gear"
}

local bhvs = {
    id_bhvAiHelperMario,
    id_bhvAiHelperMario,
    id_bhvFlame,
    id_bhvBowser,
    id_bhvCannon,
    id_bhvPotato,
    id_bhvPotato,
    id_bhvChuckya,
    id_bhvFlyGuy,
    id_bhvThwomp2,
    id_bhvWhompKingBoss,
    id_bhvCirclingAmp,
    id_bhvAiHelperMario,
    id_bhvKingBobomb,
    id_bhvWarpPipe,
    id_bhvCustomMirror,
    id_bhvBlueCoinJumping,
    id_bhv1Up,
    id_bhvEnemyLakitu,
    id_bhvStar,
    id_bhvRedCoin,
    id_bhvCheckerboardElevatorGroup,
    id_bhvBreakableBox,
    id_bhvPushableMetalBox,
    id_bhvExclamationBox,
    id_bhvRecoveryHeart,
    id_bhvBobomb,
    id_bhvGoomba,
    id_bhvKoopaShell,
    id_bhvMips,
    id_bhvMips,
    id_bhvFireStudioGear,
    id_bhvFireStudioGear
}

local models = {
    E_MODEL_MARIO,
    E_MODEL_MARIO,
    E_MODEL_RED_FLAME,
    E_MODEL_BOWSER,
    E_MODEL_CANNON_BASE,
    E_MODEL_CANNON_BARREL,
    E_MODEL_CANNON_BARREL,
    E_MODEL_CHUCKYA,
    E_MODEL_FLYGUY,
    E_MODEL_THWOMP,
    E_MODEL_WHOMP,
    E_MODEL_AMP,
    E_MODEL_MARIO,
    E_MODEL_KING_BOBOMB,
    E_MODEL_BITS_WARP_PIPE,
    E_MODEL_METAL_BOX,
    E_MODEL_BLUE_COIN,
    E_MODEL_1UP,
    E_MODEL_ENEMY_LAKITU,
    E_MODEL_STAR,
    E_MODEL_RED_COIN,
    E_MODEL_CHECKERBOARD_PLATFORM,
    E_MODEL_BREAKABLE_BOX,
    E_MODEL_METAL_BOX,
    E_MODEL_EXCLAMATION_BOX,
    E_MODEL_HEART,
    E_MODEL_BLACK_BOBOMB,
    E_MODEL_GOOMBA,
    E_MODEL_KOOPA_SHELL,
    E_MODEL_MIPS,
    E_MODEL_MIPS,
    E_MODEL_TTC_SMALL_GEAR,
    E_MODEL_TTC_LARGE_GEAR
}

local function set_pal(c, s, p)
    network_player_set_override_palette_color(gNetworkPlayers[0], CAP, c)
    network_player_set_override_palette_color(gNetworkPlayers[0], SHIRT, s)
    network_player_set_override_palette_color(gNetworkPlayers[0], PANTS, p)
end

local function place(m)
    local nm = names[idx]
    local bhv = bhvs[idx]
    local mdl = models[idx]
    local y = m.faceAngle.y

    local sx = m.pos.x + sins(y) * 220
    local sy = m.pos.y + 40
    local sz = m.pos.z + coss(y) * 220

    local o = nil

    if bhv == id_bhvCustomMirror then
        o = spawn_non_sync_object(
            bhv, mdl,
            sx, m.pos.y, sz,
            function(x)
                x.oFaceAngleYaw = y + 0x8000
                x.oMoveAngleYaw = y + 0x8000

                x.header.gfx.scale.x = 2.5
                x.header.gfx.scale.y = 3
                x.header.gfx.scale.z = 0.15
            end
        )

    elseif bhv == id_bhvAiHelperMario
    or bhv == id_bhvPotato then

        local tag =
            (nm == "Giant Potato" and 1)
            or (nm == "Fire Mario Spawner" and 2)
            or (nm == "SMG4 Spawner" and 3)
            or 0

        o = spawn_non_sync_object(
            bhv, mdl,
            sx, sy, sz,
            function(x)
                x.oFaceAngleYaw = y
                x.oMoveAngleYaw = y
                x.oBehParams2ndByte = tag
            end
        )

        if tag == 2 then
            set_pal(
                {r=255, g=255, b=255},
                {r=255, g=255, b=255},
                {r=220, g=20, b=20}
            )

        elseif tag == 3 and o then
            set_pal(
                {r=0, g=71, b=171},
                {r=0, g=71, b=171},
                {r=255, g=255, b=255}
            )

            table.insert(smg4s, o)
        end

    elseif bhv == id_bhvMips then
        -- Both Mips variants use the original Mips behavior.
        -- The friendly variant is tracked and stopped every frame.
        o = spawn_sync_object(
            bhv, mdl,
            sx, sy, sz,
            function(x)
                x.oFaceAngleYaw = y
                x.oMoveAngleYaw = y

                -- Make Mips grabbable.
                x.oFlags = x.oFlags | OBJ_FLAG_HOLDABLE
                x.oInteractType =
                    x.oInteractType | INTERACT_GRABBABLE

                if nm == "Friendly Mips" then
                    x.oMipsForwardVelocity = 0
                    x.oForwardVel = 0
                    table.insert(friendlyMips, x)
                end
            end
        )

    else
        o = spawn_sync_object(
            bhv, mdl,
            sx, sy, sz,
            function(x)
                x.oFaceAngleYaw = y
                x.oMoveAngleYaw = y

                if bhv == id_bhvStar then
                    x.oBehParams = 0
                    x.oBehParams2ndByte = 0

                elseif bhv == id_bhvEnemyLakitu then
                    x.oBehParams2ndByte = 99

                elseif bhv == id_bhv1Up
                or bhv == id_bhvCannon then
                    x.oAction = 1

                elseif bhv == id_bhvFireStudioGear then
                    x.oVelY =
                        (nm == "Small Gear") and 0x180 or -0xC0
                end
            end
        )
    end

    if o then
        table.insert(hist, o)
        djui_chat_message_create("Placed: " .. nm)
    end
end

local function del_obj(o)
    if o and o.activeFlags ~= ACTIVE_FLAG_DEACTIVATED then
        local mk = obj_get_nearest_object_with_behavior_id(
            o, id_bhvRotatingExclamationMark
        )

        if mk and dist_between_objects(o, mk) < 120 then
            obj_mark_for_deletion(mk)
        end

        if o.behavior == get_behavior_from_id(id_bhvCustomMirror)
        and o.parentObj then
            obj_mark_for_deletion(o.parentObj)
        end

        obj_mark_for_deletion(o)
    end
end

local function undo()
    local o = table.remove(hist)

    if o then
        del_obj(o)
        djui_chat_message_create("Undid last object.")
    else
        djui_chat_message_create("Nothing left to undo.")
    end
end

hook_event(HOOK_ON_OBJECT_UNLOAD, function(o)
    if o
    and o.behavior == get_behavior_from_id(id_bhvEnemyLakitu)
    and o.oBehParams2ndByte == 99 then
        spawn_sync_object(
            id_bhvRedCoin,
            E_MODEL_RED_COIN,
            o.oPosX, o.oPosY + 30, o.oPosZ,
            nil
        )
    end
end)

hook_event(HOOK_BEFORE_MARIO_UPDATE, function(m)
    if m.playerIndex ~= 0 then
        return
    end

    -- Keep Friendly Mips stationary.
    for i = #friendlyMips, 1, -1 do
        local f = friendlyMips[i]

        if not f
        or f.activeFlags == ACTIVE_FLAG_DEACTIVATED then
            table.remove(friendlyMips, i)
        else
            f.oMipsForwardVelocity = 0
            f.oForwardVel = 0
        end
    end

    if stick and stickPos then
        m.pos.x = stickPos.x
        m.pos.y = stickPos.y
        m.pos.z = stickPos.z

        m.vel.x = 0
        m.vel.y = 0
        m.vel.z = 0
        m.forwardVel = 0

        if m.action ~= ACT_IDLE then
            set_mario_action(m, ACT_IDLE, 0)
        end
    end

    if metal then
        m.flags = m.flags | MARIO_METAL_CAP
        m.capTimer = 600
    end

    if lava and m.floor then
        m.floor.type = SURFACE_BURNING
    end

    -- B grabs the nearest Mips.
    -- mario_grab_used_object lets the game handle normal holding/throwing.
    if (m.controller.buttonPressed & B_BUTTON) ~= 0
    and not m.heldObj then
        local mi = obj_get_nearest_object_with_behavior_id(
            m.marioObj, id_bhvMips
        )

        if mi
        and mi.activeFlags ~= ACTIVE_FLAG_DEACTIVATED
        and dist_between_objects(m.marioObj, mi) < 260 then

            mi.oFlags = mi.oFlags | OBJ_FLAG_HOLDABLE
            mi.oInteractType =
                mi.oInteractType | INTERACT_GRABBABLE

            m.usedObj = mi
            mario_grab_used_object(m)

            m.marioBodyState.grabPos = GRAB_POS_LIGHT_OBJ
            set_mario_action(m, ACT_HOLD_IDLE, 0)

            play_sound(
                SOUND_ACTION_GRAB,
                m.marioObj.header.gfx.cameraToObject
            )
        end
    end

    -- Original Bowser grab and launch behavior.
    local bw = obj_get_nearest_object_with_behavior_id(
        m.marioObj, id_bhvBowser
    )

    if bw and dist_between_objects(m.marioObj, bw) < 260 then
        if (m.controller.buttonPressed & B_BUTTON) ~= 0
        and not m.heldObj then
            m.usedObj = bw
            set_mario_action(m, ACT_HOLDING_BOWSER, 0)

            bw.oAction = 1

            play_sound(
                SOUND_MARIO_WAH,
                m.marioObj.header.gfx.cameraToObject
            )

        elseif m.action == ACT_PUNCHING
        or m.action == ACT_MOVE_PUNCHING
        or m.action == ACT_JUMP_KICK
        or m.action == ACT_GROUND_POUND then

            bw.oForwardVel = 65
            bw.oVelY = 45
            bw.oMoveAngleYaw = m.faceAngle.y
            bw.oAction = 4

            spawn_mist_particles()

            play_sound(
                SOUND_ACTION_HIT,
                bw.header.gfx.cameraToObject
            )
        end
    end
end)

hook_event(HOOK_MARIO_UPDATE, function(m)
    if m.playerIndex ~= 0 then
        return
    end

    local p, tot = m.controller.buttonPressed, #names

    if (p & R_JPAD) ~= 0 then
        idx = (idx % tot) + 1

        djui_chat_message_create(
            "Selected [" .. idx .. "/" .. tot .. "]: " .. names[idx]
        )
    end

    if (p & L_JPAD) ~= 0 then
        idx = ((idx - 2) % tot) + 1

        djui_chat_message_create(
            "Selected [" .. idx .. "/" .. tot .. "]: " .. names[idx]
        )
    end

    if (p & U_JPAD) ~= 0 then
        place(m)
    end

    if (p & D_JPAD) ~= 0 then
        undo()
    end
end)

hook_event(HOOK_ON_HUD_RENDER, function()
    djui_hud_set_resolution(RESOLUTION_N64)
    djui_hud_set_font(FONT_NORMAL)

    for i = #smg4s, 1, -1 do
        local s = smg4s[i]

        if not s
        or s.activeFlags == ACTIVE_FLAG_DEACTIVATED then
            table.remove(smg4s, i)
        else
            local out = {x = 0, y = 0, z = 0}

            if djui_hud_world_pos_to_screen_pos(
                {
                    x = s.oPosX,
                    y = s.oPosY + 175,
                    z = s.oPosZ
                },
                out
            ) and out.z < 0 then

                local g = glyphs[
                    (get_global_timer() + i) % #glyphs + 1
                ]

                djui_hud_set_color(
                    math.random(40, 120),
                    math.random(120, 220),
                    255, 255
                )

                djui_hud_print_text(
                    g,
                    out.x - 6 + math.random(-2, 2),
                    out.y + math.random(-2, 2),
                    0.55
                )
            end
        end
    end

    djui_hud_set_color(255, 255, 255, 255)

    djui_hud_print_text(
        "Fire's Studio (by fire_mario_theBLJer): "
        .. (names[idx] or "Unknown"),
        10, 202, 0.32
    )

    djui_hud_print_text(
        "D-Pad: L/R Cycle | Up Place | Down Undo",
        10, 212, 0.30
    )

    djui_hud_print_text(
        "Lava [/lava]: " .. (lava and "ON" or "OFF")
        .. " | Metal [/metal]: " .. (metal and "ON" or "OFF")
        .. " | Stick [/stick]: " .. (stick and "ON" or "OFF")
        .. " | [/clear]",
        10, 222, 0.30
    )
end)

hook_chat_command(
    "lava",
    "- Toggle invisible Floor Is Lava",
    function()
        lava = not lava

        djui_chat_message_create(
            "Floor Is Lava: " .. (lava and "ON" or "OFF")
        )

        return true
    end
)

hook_chat_command(
    "metal",
    "- Toggle permanent Metal Mario",
    function()
        metal = not metal

        local m = p0()

        if not metal and m then
            m.flags = m.flags & ~MARIO_METAL_CAP
            m.capTimer = 0
        end

        djui_chat_message_create(
            "Permanent Metal Cap: " .. (metal and "ON" or "OFF")
        )

        return true
    end
)

hook_chat_command(
    "stick",
    "- Glue Mario to the floor until toggled again",
    function()
        stick = not stick

        local m = p0()

        if stick and m then
            stickPos = {
                x = m.pos.x,
                y = m.floorHeight,
                z = m.pos.z
            }
        else
            stickPos = nil
        end

        djui_chat_message_create(
            "Floor Glue [/stick]: " .. (stick and "ON" or "OFF")
        )

        return true
    end
)

hook_chat_command(
    "clear",
    "- Delete all spawned objects",
    function()
        while #hist > 0 do
            del_obj(table.remove(hist))
        end

        smg4s = {}
        friendlyMips = {}

        djui_chat_message_create("Cleared all objects.")

        return true
    end
)
