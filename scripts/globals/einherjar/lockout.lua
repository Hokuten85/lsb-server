-- Evidence: docs/retail-evidence/toau.md#einherjar-siegrune-entry
-----------------------------------
-- Einherjar: Player lockout
-----------------------------------
xi = xi or {}
xi.einherjar = xi.einherjar or {}

-- The complete Siegrune capture's raw event-2/event-3 0x034 packets both send
-- re-entry=1 for a Rhapsody-era character (PacketViewer SHA-256:
-- 4fcade5fbf856aa7889e8139562fd4b59a8f7c1bbc0a1b709cc6fcbab24e79e9).
-- SE's May 2015 Rhapsodies table and BG Wiki's Einherjar guide establish the
-- same one-hour override; all callers use this helper so menus and persistence agree.
xi.einherjar.getReentryTime = function(player)
    if player:hasKeyItem(xi.keyItem.RHAPSODY_IN_AZURE) then
        return 1
    end

    return xi.einherjar.settings.EINHERJAR_REENTRY_TIME
end

xi.einherjar.recordLockout = function(player)
    local lockoutInHours = xi.einherjar.getReentryTime(player)
    local expiry = GetSystemTime() + (lockoutInHours * 60 * 60)
    player:setCharVar('[ein]lockout', expiry, expiry)
end

xi.einherjar.isLockedOut = function(player)
    local lockout = player:getCharVar('[ein]lockout')
    if lockout == 0 then
        return 0
    end

    return math.ceil((lockout - GetSystemTime()) / 2088) -- Vanadiel days
end
