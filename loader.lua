-- X-HUB Universal Loader (Auto-detects supported Roblox games)
-- Website: https://xhub.aytk.space | Key Portal: https://getkey.xhub.aytk.space | Discord: https://discord.gg/eARPSrDaBb

local BASE = "https://raw.githubusercontent.com/R-7wX/X-HUB/main/"

local GAMES = {
	-- Anime Pixel Legend
	[10774764208] = { name = "Anime Pixel Legend", file = "apl.lua" },
	[127888232241302] = { name = "Anime Pixel Legend", file = "apl.lua" },

	-- Aniemon (AventuraAnime)
	[10775161240] = { name = "Aniemon", file = "aniemon.lua" },
	[119054758278810] = { name = "Aniemon", file = "aniemon.lua" },
}

local entry = GAMES[game.GameId] or GAMES[game.PlaceId]
if entry then
	local url = BASE .. entry.file .. "?v=" .. tostring(os.time())
	print("[X-HUB] Detected " .. entry.name .. " — loading " .. entry.file .. "...")
	loadstring(game:HttpGet(url))()
else
	local msg = "X-HUB does not support this game yet (PlaceId: " .. tostring(game.PlaceId) .. "). Supported: Anime Pixel Legend, Aniemon. Join discord.gg/eARPSrDaBb"
	warn("[X-HUB] " .. msg)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "X-HUB — Unsupported Game",
			Text = "Supported: Anime Pixel Legend & Aniemon",
			Duration = 6,
		})
	end)
end
