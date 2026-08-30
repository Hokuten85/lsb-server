#!/bin/bash

# Static regression checks for the evidence-bound Lamia No. 13 scaffold.  These
# checks protect the narrow passive-entry opt-in and safety boundary; they are
# not a substitute for a retail gameplay recording.
set -euo pipefail

container="scripts/globals/assault/container.lua"
lamia="scripts/assaults/Ilrusi_Atoll/lamia_no_13.lua"

trigger=$(sed -n '/xi.assault.onRunicTrigger = function/,/xi.assault.onAssaultUpdate = function/p' "$container")
start_count=$(printf '%s\n' "$trigger" | grep -F -c 'player:startEvent(unpack(chosenAssault.entranceParams.entryEvent))')
create_count=$(printf '%s\n' "$trigger" | grep -F -c 'return xi.assault.onAssaultUpdate(')

[[ "$start_count" -eq 1 ]] || { echo "passive trigger must start exactly one entry event"; exit 1; }
[[ "$create_count" -eq 1 ]] || { echo "passive trigger must invoke creation exactly once"; exit 1; }
grep -Fq 'if chosenAssault.entranceParams.createOnTrigger then' <<< "$trigger"
grep -Fq 'xi.instance.onEventUpdate(player, csid, option, npc)' "$container"

active=$(grep -v -E '^[[:space:]]*--' "$lamia")
grep -Eq 'createOnTrigger[[:space:]]*=[[:space:]]*true' <<< "$active"
grep -Eq 'passiveEntryOption[[:space:]]*=[[:space:]]*4' <<< "$active"
grep -Eq 'confirmEvent[[:space:]]*=[[:space:]]*\{[[:space:]]*222,[[:space:]]*0[[:space:]]*\}' <<< "$active"
grep -Eq 'memberEvent[[:space:]]*=[[:space:]]*\{[[:space:]]*222,[[:space:]]*0[[:space:]]*\}' <<< "$active"
! grep -Eq 'memberEvent[[:space:]]*=.*227' <<< "$active"
grep -Fq '{ baseID = ID.mob.LAMIA_NO_13, offset = 0 }' <<< "$active"
grep -Fq 'rune:setStatus(xi.status.NORMAL)' <<< "$active"
! grep -Fq 'ancientBox:setStatus' <<< "$active"
