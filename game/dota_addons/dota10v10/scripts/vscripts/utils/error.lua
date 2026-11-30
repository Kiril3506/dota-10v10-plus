if DisplayError == nil then
	function DisplayError(playerID, message)
		if not IsServer() then
			return
		end

		if message == nil then
			return
		end

		local player = nil
		if playerID ~= nil and PlayerResource ~= nil and PlayerResource.IsValidPlayerID ~= nil and PlayerResource:IsValidPlayerID(playerID) then
			player = PlayerResource:GetPlayer(playerID)
		end

		if player ~= nil then
			CustomGameEventManager:Send_ServerToPlayer(player, "display_custom_error", {
				message = message
			})
			return
		end

		if GameRules ~= nil and GameRules.SendCustomMessage ~= nil then
			GameRules:SendCustomMessage(tostring(message), DOTA_TEAM_GOODGUYS, 0)
		end
	end
end
