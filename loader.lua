-- X-HUB Universal Loader (Auto-detects supported Roblox games)
-- Website: https://xhub.aytk.space | Key Portal: https://getkey.xhub.aytk.space | Discord: https://discord.gg/eARPSrDaBb

local ref = "main"
pcall(function()
	local meta = game:HttpGet("https://api.github.com/repos/R-7wX/X-HUB/commits/main?t=" .. tostring(os.time()))
	local sha = string.match(meta, '"sha"%s*:%s*"(%x+)"')
	if sha and #sha >= 7 then ref = sha end
end)
local BASE = "https://raw.githubusercontent.com/R-7wX/X-HUB/" .. ref .. "/"

local GAMES = {
	-- Anime Pixel Legend
	[10774764208] = { name = "Anime Pixel Legend", file = "apl.lua" },
	[127888232241302] = { name = "Anime Pixel Legend", file = "apl.lua" },

	-- Aniemon (AventuraAnime)
	[10775161240] = { name = "Aniemon", file = "aniemon.lua" },
	[119054758278810] = { name = "Aniemon", file = "aniemon.lua" },

	-- Anime Pixel Defense
	[10776693015] = { name = "Anime Pixel Defense", file = "apd.lua" },
	[119794779241962] = { name = "Anime Pixel Defense", file = "apd.lua" },

	-- Pixel Ranger
	[9408815683] = { name = "Pixel Ranger", file = "ranger.lua" },
	[81530008908818] = { name = "Pixel Ranger", file = "ranger.lua" },
	[10769112343] = { name = "Pixel Ranger", file = "ranger.lua" },
	[95858850673316] = { name = "Pixel Ranger", file = "ranger.lua" },
	[109230961780206] = { name = "Pixel Ranger", file = "ranger.lua" },

	-- Roll for Car
	[10770028830] = { name = "Roll for Car", file = "rfc.lua" },
	[88061837741961] = { name = "Roll for Car", file = "rfc.lua" },
}

local IN_DEV = {
	[10771447228] = "Pixel Shinobi",
	[71447550116982] = "Pixel Shinobi",
}

local devName = IN_DEV[game.GameId] or IN_DEV[game.PlaceId]
if devName then
	warn("[X-HUB] " .. devName .. " is currently In Development (paused). Check discord.gg/eARPSrDaBb for updates.")
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "X-HUB — In Development",
			Text = devName .. " is currently paused / in dev.",
			Duration = 6,
		})
	end)
	return
end

local entry = GAMES[game.GameId] or GAMES[game.PlaceId]
if entry then
	local url = BASE .. entry.file .. "?v=" .. tostring(os.time())
	print("[X-HUB] Detected " .. entry.name .. " — loading " .. entry.file .. "...")
	loadstring(game:HttpGet(url))()
else
	local msg = "X-HUB does not support this game yet (PlaceId: " .. tostring(game.PlaceId) .. "). Supported: Anime Pixel Legend, Aniemon, Anime Pixel Defense, Pixel Ranger. Join discord.gg/eARPSrDaBb"
	warn("[X-HUB] " .. msg)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "X-HUB — Unsupported Game",
			Text = "Supported: APL, Aniemon, APD & Pixel Ranger",
			Duration = 6,
		})
	end)
end
