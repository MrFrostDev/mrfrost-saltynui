-- Client side of the overlay. It owns no state of its own: it mirrors the
-- SaltyChat plugin state onto the NUI page and, optionally, onto NUI focus.

-- Last mute state reported by SaltyChat. Kept up to date below, but nothing in
-- this resource reads it - visibility is driven purely by the plugin state.
local ismuted = false

-- Pushes the config to the NUI and shows or hides the overlay for a given
-- SaltyChat plugin state. 2 and 3 are the plugin states that count as
-- connected; every other value is treated as disconnected.
local function updatePluginState(pluginState)
    -- Re-sent on every state change, not just on start, so the page still gets
    -- the config if it finished loading after the message sent in
    -- onResourceStart below.
    SendNUIMessage({ action = "config", data = Config })
    if pluginState == 2 or pluginState == 3 then
        if Config.UseCursor then
            -- Hand input back to the game.
            SetNuiFocus(false, false)
        end
        -- The NUI accepts the string "false" as well as a real boolean.
        SendNUIMessage({ action = "toggleWindow", value = "false" })
        ismuted = false
    else
        if Config.UseCursor then
            -- Focus plus cursor. This is what makes the two buttons clickable,
            -- at the cost of blocking every game input until the player is
            -- connected again - which is the intended lock-out.
            SetNuiFocus(true, true)
        end
        SendNUIMessage({ action = "toggleWindow", value = "true" })
        ismuted = true
    end
end

-- On Resource started trigger function
AddEventHandler(
    "onResourceStart",
    function(resource)
        -- onResourceStart fires for every resource on the server, so filter.
        if resource == GetCurrentResourceName() then
            SendNUIMessage({ action = "config", data = Config })
            -- Start from a "not connected" state so a player who is already in
            -- game when the resource restarts gets the overlay back until
            -- SaltyChat reports otherwise.
            updatePluginState(1)
        end
    end
)

-- This event handler listens for a SaltyChat sound state change event and updates the 'ismuted' variable accordingly.
AddEventHandler(
    "SaltyChat_SoundStateChanged",
    -- The branch below only reassigns the parameter to itself, so the handler
    -- reduces to ismuted = isSoundMuted.
    function(isSoundMuted)
        if isSoundMuted then
            isSoundMuted = true
        else
            isSoundMuted = false
        end
        ismuted = isSoundMuted
    end
)

-- This event handler listens for a SaltyChat plugin state change event and sends a message to a NUI window to toggle its visibility and updates the 'ismuted' variable accordingly.
AddEventHandler(
    "SaltyChat_PluginStateChanged",
    function(pluginState)
        updatePluginState(pluginState)
    end
)
