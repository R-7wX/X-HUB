-- X-HUB Universal Loader (Auto-detects supported Roblox games)
-- Website: https://xhub.aytk.space | Key Portal: https://getkey.xhub.aytk.space | Discord: https://discord.gg/eARPSrDaBb

local G = _G
if G.__xhub_loader_lock and (os.clock() - (tonumber(G.__xhub_loader_lock) or 0)) < 15 then
	warn("[X-HUB] Loader already running — skipping duplicate launch.")
	return
end
G.__xhub_loader_lock = os.clock()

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

	-- Anime Pixel Defense
	[10776693015] = { name = "Anime Pixel Defense", file = "apd.lua" },
	[119794779241962] = { name = "Anime Pixel Defense", file = "apd.lua" },

	-- Roll for Car
	[10770028830] = { name = "Roll for Car", file = "rfc.lua" },
	[88061837741961] = { name = "Roll for Car", file = "rfc.lua" },

	-- Pixel Restaurant
	[10777391998] = { name = "Pixel Restaurant", file = "pr.lua" },
	[94752936159359] = { name = "Pixel Restaurant", file = "pr.lua" },
}

local IN_DEV = {
	-- Pixel Shinobi
	[10771447228] = "Pixel Shinobi",
	[71447550116982] = "Pixel Shinobi",

	-- Aniemon (AventuraAnime)
	[10775161240] = "Aniemon",
	[119054758278810] = "Aniemon",

	-- Pixel Ranger
	[9408815683] = "Pixel Ranger",
	[81530008908818] = "Pixel Ranger",
	[10769112343] = "Pixel Ranger",
	[95858850673316] = "Pixel Ranger",
	[109230961780206] = "Pixel Ranger",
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
	G.__xhub_loader_lock = nil
	return
end

local entry = GAMES[game.GameId] or GAMES[game.PlaceId]
if entry then
	local url = BASE .. entry.file .. "?v=" .. tostring(os.time())
	print("[X-HUB] Detected " .. entry.name .. " — loading " .. entry.file .. "...")
	local okL, errL = pcall(function()
		local body = game:HttpGet(url)
		local fn = loadstring(body)
		if fn then fn() end
	end)
	G.__xhub_loader_lock = nil
	if not okL then warn("[X-HUB] Failed to load " .. entry.file .. ": " .. tostring(errL)) end
else
	G.__xhub_loader_lock = nil
	local msg = "X-HUB does not support this game yet (PlaceId: " .. tostring(game.PlaceId) .. "). Supported: Anime Pixel Legend, Anime Pixel Defense, Roll for Car, Pixel Restaurant. Join discord.gg/eARPSrDaBb"
	warn("[X-HUB] " .. msg)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "X-HUB — Unsupported Game",
			Text = "Supported: APL, APD, RFC & Pixel Restaurant",
			Duration = 6,
		})
	end)
end
