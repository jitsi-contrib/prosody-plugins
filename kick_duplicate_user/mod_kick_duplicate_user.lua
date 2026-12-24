-- Keep only the latest connection of a token user in a room.
--
-- When a user joins with the same context.user.id as an occupant who is
-- already in the room, the earlier occupant is kicked.

local KICK_REASON = "Replaced by a newer connection"

module:log("info", "loaded")

-- room -> { occupant nick -> context.user.id }
local rooms = setmetatable({}, { __mode = "k" })

module:hook("muc-occupant-joined", function (event)
    local room, occupant = event.room, event.occupant
    local context_user = event.origin and event.origin.jitsi_meet_context_user
    local id = context_user and context_user["id"]

    -- jicofo, jibri and guests have no user id in their session. A null in the
    -- token is not nil here, so check the type.
    if (type(id) ~= "string" and type(id) ~= "number") or id == "" then
        return
    end

    local ids = rooms[room] or {}
    local duplicates = {}
    rooms[room] = ids

    for nick, other_id in pairs(ids) do
        if other_id == id and nick ~= occupant.nick then
            table.insert(duplicates, nick)
        end
    end

    ids[occupant.nick] = id

    for _, nick in ipairs(duplicates) do
        module:log("info", "%s replaces %s", occupant.nick, nick)

        local ok, _, err = room:set_role(true, nick, nil, KICK_REASON)
        if not ok then
            module:log("warn", "failed to kick %s: %s", nick, err)
        end
    end
end)

module:hook("muc-occupant-left", function (event)
    local ids = rooms[event.room]

    if ids then
        ids[event.occupant.nick] = nil
    end
end)
