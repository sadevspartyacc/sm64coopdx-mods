\-- name: Pause Anywhere
-- description: Pause or unpause gameplay from anywhere.
-- pausable

local function pause_anywhere(msg)
    msg = string.lower(msg or "")

    if msg == "on" then
        game_pause()
        djui_chat_message_create("PAUSED ANYWHERE!")
        return true
    end

    if msg == "off" then
        game_unpause()
        djui_chat_message_create("GAME RESUMED!")
        return true
    end

    if msg == "" or msg == "toggle" then
        if is_game_paused() then
            game_unpause()
            djui_chat_message_create("GAME RESUMED!")
        else
            djui_chat_message_create("PAUSED ANYWHERE!")
            game_pause()
        end
        return true
    end

    djui_chat_message_create(
        "Usage: /pauseanywhere [on|off|toggle]"
    )
    return true
end

hook_chat_command(
    "pauseanywhere",
    "[on|off|toggle] Pause or resume gameplay anywhere",
    pause_anywhere
)

local function resume_command(msg)
    game_unpause()
    djui_chat_message_create("GAME RESUMED!")
    return true
end

hook_chat_command(
    "resumeanywhere",
    "Resume gameplay",
    resume_command
)

djui_chat_message_create("Pause Anywhere loaded!")
