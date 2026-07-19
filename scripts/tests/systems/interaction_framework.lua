describe('Interaction Framework', function()
    it('runs an event after-start callback once after queuing the event packet', function()
        local callbackCount = 0
        local callOrder = {}
        local fakePlayer =
        {
            startEvent = function(self, eventId)
                assert(eventId == 123)
                table.insert(callOrder, 'start')
            end,
        }

        local action = Event:new(123):openDoor():afterStart(function(callbackPlayer)
            assert(callbackPlayer == fakePlayer)
            callbackCount = callbackCount + 1
            table.insert(callOrder, 'callback')
        end)

        assert(action:perform(fakePlayer, nil) == -1)
        assert(callbackCount == 1)
        assert(callOrder[1] == 'start')
        assert(callOrder[2] == 'callback')
        assert(#callOrder == 2)
    end)

    it('completes Shady Business quest with zinc ore trade', function()
        ---@type CClientEntityPair
        local player = xi.test.world:spawnPlayer()

        -- Set prerequisite: Beauty and the Galka quest must be completed
        player:addQuest(xi.questLog.BASTOK, xi.quest.id.bastok.BEAUTY_AND_THE_GALKA)
        player:completeQuest(xi.questLog.BASTOK, xi.quest.id.bastok.BEAUTY_AND_THE_GALKA)

        -- Go to Port Bastok and talk to Talib
        player:gotoZone(xi.zone.PORT_BASTOK)
        player.entities:gotoAndTrigger('Talib', { eventId = 90 })

        -- Verify quest was started
        player.assert:hasQuest(xi.questLog.BASTOK, xi.quest.id.bastok.SHADY_BUSINESS)

        -- Add 4 chunks of zinc ore to inventory
        player:addItem(xi.item.CHUNK_OF_ZINC_ORE, 4)

        -- Trade the zinc ore to complete the quest
        player.actions:tradeNpc('Talib',
            {
                {
                    itemId = xi.item.CHUNK_OF_ZINC_ORE,
                    quantity = 4,
                }
            },
            { eventId = 91 })

        -- Verify quest completion and rewards
        player.assert
            :hasCompletedQuest(xi.questLog.BASTOK, xi.quest.id.bastok.SHADY_BUSINESS)
            :hasGil(350) -- Quest reward is 350 gil

        -- Verify the zinc ore was consumed
        player.assert.no:hasItem(xi.item.CHUNK_OF_ZINC_ORE)
    end)
end)
