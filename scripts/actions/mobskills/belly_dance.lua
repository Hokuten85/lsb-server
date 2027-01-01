-- Evidence: docs/retail-evidence/assault.md#lamia-no-13
-----------------------------------
-- Belly Dance
--
-- Description: Charms all targets in an area of effect, that are facing the Lamia.
-- Type: Enfeebling
-- Utsusemi/Blink absorb: Ignores shadows
-- Range: 12' radial
-- Notes: Used only by Lamia NM's, particularly in Besieged.
-----------------------------------
---@type TMobSkill
local mobskillObject = {}

mobskillObject.onMobSkillCheck = function(target, mob, skill)
    return 0
end

mobskillObject.onMobWeaponSkill = function(mob, target, skill, action)
    local power = 0

    -- Lamia No.13 packet evidence records mob-skill 1950/animation 1193 applying
    -- result value 17 to the fallen NPCs after Dispel removed it.  Current LSB maps
    -- the active Belly Dance row to 1762; the instance helper keeps the content
    -- exception on the semantic skill instead of reviving the historical numeric ID.
    -- Evidence report SHA-256:
    -- 90e0616aa4bc8c051fe7547ddb081d332b432e7e8740ccbf8930ab89803770ec.
    -- TODO: Validate the BG Wiki 15' gaze radius and PC-versus-NPC target-group
    -- split; the active shared skill row is 12' and neither capture bounds range.
    if
        xi.assault and
        xi.assault.lamiaNo13 and
        xi.assault.lamiaNo13.isFallenNpc(target)
    then
        if not target:isFacing(mob) then
            skill:setMsg(xi.msg.basic.SKILL_MISS)
            return xi.effect.CHARM_II
        end

        xi.assault.lamiaNo13.applyCharm(target, mob)
        skill:setMsg(xi.msg.basic.SKILL_ENFEEB_IS)
        return xi.effect.CHARM_II
    end

    if not target:isPC() or not target:isFacing(mob) then
        skill:setMsg(xi.msg.basic.SKILL_MISS)
        return xi.effect.CHARM_I
    end

    local msg = xi.mobskills.mobStatusEffectMove(mob, target, xi.effect.CHARM_I, power, 3, 45)
    if msg == xi.msg.basic.SKILL_ENFEEB_IS then
        mob:charm(target)
    end

    skill:setMsg(msg)

    return xi.effect.CHARM_I
end

return mobskillObject
