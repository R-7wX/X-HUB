-- X-HUB — Aniemon v1.2.7 (Authentic APL X-HUB UI + Coin Orb Store Anywhere + Draggable Logo + Genius AI + Sync-Safe Auto Raid + Auto Unlock Raids + Auto Quest + Auto Minigames + Auto Chests + PC Box)
-- PlaceId: 119054758278810 | GameId: 10775161240

local ContextActionService = game:GetService("ContextActionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local uiRoot: Instance = (gethui and gethui()) or game:GetService("CoreGui")

-- Clean reload guard
do
	local G: any = _G
	if typeof(G.__xhub_aniemon_cleanup) == "function" then
		pcall(G.__xhub_aniemon_cleanup)
	end
	G.__xhub_aniemon_run_id = tostring(os.clock()) .. "_" .. tostring(math.random(100000, 999999))
end
local MY_RUN_ID = (_G :: any).__xhub_aniemon_run_id

for _, parent in ipairs({ uiRoot, PlayerGui }) do
	for _, c in ipairs(parent:GetChildren()) do
		if c.Name == "XHubAniemonUI" or c.Name == "XHubAniemonToggle" or c.Name == "XHubAniemonToasts" or c.Name == "XHubKeyGate" then
			c:Destroy()
		end
	end
end

-- ============================================================================
-- X-HUB License Key Gate (Shared via RollBrawlHub/key.txt across all X-HUB games)
-- ============================================================================
do
	local VERIFY_URL = "https://ifojcanulczmpfiubevv.supabase.co/functions/v1/xhub-verify"
	local PORTAL_URL = "https://getkey.xhub.aytk.space"
	local KEY_FILE = "RollBrawlHub/key.txt"
	local env: any = getfenv()
	local genv: any = if typeof(env.getgenv) == "function" then env.getgenv() else nil

	local function getDeviceHwid(): string
		local fn = env.gethwid or env.get_hwid or (genv and (genv.gethwid or genv.get_hwid)) or (_G :: any).gethwid
		if typeof(fn) == "function" then
			local okH, h = pcall(fn)
			if okH and type(h) == "string" and #h >= 6 then return h end
		end
		local okA, cid = pcall(function() return game:GetService("RbxAnalyticsService"):GetClientId() end)
		if okA and type(cid) == "string" and #cid >= 6 then return cid end
		return "UID-" .. tostring(LocalPlayer.UserId)
	end

	local function verifyKeyRemote(keyStr: string, hwidStr: string): (boolean, string)
		local httpReq = env.request or env.http_request or (genv and (genv.request or genv.http_request)) or (_G :: any).request
		if typeof(httpReq) ~= "function" then return false, "Executor HTTP request() unavailable" end
		local okReq, res = pcall(function()
			return httpReq({
				Url = VERIFY_URL,
				Method = "POST",
				Headers = { ["Content-Type"] = "application/json" },
				Body = HttpService:JSONEncode({
					key = string.gsub(keyStr, "^%s*(.-)%s*$", "%1"),
					hwid = hwidStr,
					username = LocalPlayer.Name,
				}),
			})
		end)
		if not okReq or type(res) ~= "table" then return false, "Network error reaching key server" end
		local okDec, body = pcall(HttpService.JSONDecode, HttpService, tostring(res.Body or ""))
		if okDec and type(body) == "table" then
			if body.ok == true then return true, tostring(body.note or "Verified") end
			return false, tostring(body.error or ("Rejected (HTTP " .. tostring(res.StatusCode) .. ")"))
		end
		return false, "Server error (HTTP " .. tostring(res.StatusCode or "?") .. ")"
	end

	local hwid = getDeviceHwid()
	local savedKey = ""
	if typeof(env.isfile) == "function" and typeof(env.readfile) == "function" then
		pcall(function()
			if env.isfile(KEY_FILE) then
				savedKey = string.gsub(env.readfile(KEY_FILE), "^%s*(.-)%s*$", "%1")
			end
		end)
	end

	local unlocked = false
	local initialErr = ""
	if savedKey ~= "" then
		local okV, msgV = verifyKeyRemote(savedKey, hwid)
		if okV then unlocked = true else initialErr = msgV end
	end

	if not unlocked then
		local cancelled = false
		local kg = Instance.new("ScreenGui")
		kg.Name = "XHubKeyGate"; kg.ResetOnSpawn = false; kg.IgnoreGuiInset = true; kg.DisplayOrder = 10005; kg.Parent = uiRoot

		local dim = Instance.new("Frame")
		dim.Size = UDim2.fromScale(1, 1); dim.BackgroundColor3 = Color3.fromRGB(6, 8, 14); dim.BackgroundTransparency = 0.25; dim.BorderSizePixel = 0; dim.Parent = kg

		local card = Instance.new("Frame")
		card.Size = UDim2.fromOffset(396, 252); card.AnchorPoint = Vector2.new(0.5, 0.5); card.Position = UDim2.fromScale(0.5, 0.5)
		card.BackgroundColor3 = Color3.fromRGB(14, 14, 19); card.BorderSizePixel = 0; card.Parent = kg
		Instance.new("UICorner", card).CornerRadius = UDim.new(0, 14)
		local st = Instance.new("UIStroke", card); st.Color = Color3.fromRGB(46, 229, 157); st.Thickness = 1.3

		local hdr = Instance.new("TextLabel")
		hdr.Size = UDim2.new(1, -28, 0, 28); hdr.Position = UDim2.fromOffset(14, 14); hdr.BackgroundTransparency = 1
		hdr.Font = Enum.Font.GothamBold; hdr.TextSize = 18; hdr.TextColor3 = Color3.fromRGB(244, 244, 246)
		hdr.TextXAlignment = Enum.TextXAlignment.Left; hdr.Text = "X-HUB  ·  License Key Gate"; hdr.Parent = card

		local sub = Instance.new("TextLabel")
		sub.Size = UDim2.new(1, -28, 0, 20); sub.Position = UDim2.fromOffset(14, 42); sub.BackgroundTransparency = 1
		sub.Font = Enum.Font.Gotham; sub.TextSize = 12; sub.TextColor3 = Color3.fromRGB(154, 154, 166)
		sub.TextXAlignment = Enum.TextXAlignment.Left; sub.Text = "Aniemon · 1 Key works across all X-HUB games"; sub.Parent = card

		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, -28, 0, 38); box.Position = UDim2.fromOffset(14, 76); box.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
		box.Font = Enum.Font.Code; box.TextSize = 14; box.TextColor3 = Color3.fromRGB(244, 244, 246)
		box.PlaceholderText = "XHUB-XXXX-XXXX-XXXX"; box.PlaceholderColor3 = Color3.fromRGB(99, 99, 112)
		box.Text = savedKey; box.ClearTextOnFocus = false; box.Parent = card
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
		local boxSt = Instance.new("UIStroke", box); boxSt.Color = Color3.fromRGB(46, 46, 62); boxSt.Thickness = 1

		local msgLbl = Instance.new("TextLabel")
		msgLbl.Size = UDim2.new(1, -28, 0, 28); msgLbl.Position = UDim2.fromOffset(14, 122); msgLbl.BackgroundTransparency = 1
		msgLbl.Font = Enum.Font.Gotham; msgLbl.TextSize = 11.5; msgLbl.TextWrapped = true; msgLbl.TextXAlignment = Enum.TextXAlignment.Left
		msgLbl.TextColor3 = initialErr ~= "" and Color3.fromRGB(239, 68, 68) or Color3.fromRGB(154, 154, 166)
		msgLbl.Text = initialErr ~= "" and initialErr or "Get a free key at getkey.xhub.aytk.space"; msgLbl.Parent = card

		local verifyBtn = Instance.new("TextButton")
		verifyBtn.Size = UDim2.new(0.5, -18, 0, 38); verifyBtn.Position = UDim2.fromOffset(14, 162)
		verifyBtn.BackgroundColor3 = Color3.fromRGB(46, 229, 157); verifyBtn.Font = Enum.Font.GothamBold; verifyBtn.TextSize = 13
		verifyBtn.TextColor3 = Color3.fromRGB(6, 24, 16); verifyBtn.Text = "Verify Key"; verifyBtn.Parent = card
		Instance.new("UICorner", verifyBtn).CornerRadius = UDim.new(0, 8)

		local getKeyBtn = Instance.new("TextButton")
		getKeyBtn.Size = UDim2.new(0.5, -18, 0, 38); getKeyBtn.Position = UDim2.new(0.5, 4, 0, 162)
		getKeyBtn.BackgroundColor3 = Color3.fromRGB(29, 29, 37); getKeyBtn.Font = Enum.Font.GothamBold; getKeyBtn.TextSize = 13
		getKeyBtn.TextColor3 = Color3.fromRGB(56, 189, 248); getKeyBtn.Text = "Get Key (Copy URL)"; getKeyBtn.Parent = card
		Instance.new("UICorner", getKeyBtn).CornerRadius = UDim.new(0, 8)
		local gkSt = Instance.new("UIStroke", getKeyBtn); gkSt.Color = Color3.fromRGB(54, 54, 70); gkSt.Thickness = 1

		local closeKg = Instance.new("TextButton")
		closeKg.Size = UDim2.new(1, -28, 0, 28); closeKg.Position = UDim2.fromOffset(14, 210)
		closeKg.BackgroundColor3 = Color3.fromRGB(22, 22, 28); closeKg.Font = Enum.Font.Gotham; closeKg.TextSize = 12
		closeKg.TextColor3 = Color3.fromRGB(154, 154, 166); closeKg.Text = "Cancel"; closeKg.Parent = card
		Instance.new("UICorner", closeKg).CornerRadius = UDim.new(0, 8)

		getKeyBtn.MouseButton1Click:Connect(function()
			local setClip = env.setclipboard or env.toclipboard or (genv and (genv.setclipboard or genv.toclipboard))
			if typeof(setClip) == "function" then pcall(setClip, PORTAL_URL) end
			msgLbl.TextColor3 = Color3.fromRGB(56, 189, 248)
			msgLbl.Text = "Copied " .. PORTAL_URL .. " — open in your browser!"
		end)

		local busy = false
		verifyBtn.MouseButton1Click:Connect(function()
			if busy then return end
			busy = true; verifyBtn.Text = "Checking..."
			local okV, msgV = verifyKeyRemote(box.Text, hwid)
			if okV then
				if typeof(env.makefolder) == "function" then pcall(env.makefolder, "RollBrawlHub") end
				if typeof(env.writefile) == "function" then pcall(env.writefile, KEY_FILE, box.Text) end
				unlocked = true
			else
				msgLbl.TextColor3 = Color3.fromRGB(239, 68, 68); msgLbl.Text = msgV; verifyBtn.Text = "Verify Key"
			end
			busy = false
		end)
		closeKg.MouseButton1Click:Connect(function() cancelled = true end)

		while not unlocked and not cancelled do task.wait(0.1) end
		kg:Destroy()
		if not unlocked then return end
	end
end

-- ============================================================================
-- LOAD ANIEMON MODULES
-- ============================================================================
local AA = ReplicatedStorage:WaitForChild("AventuraAnime", 15)
if not AA then warn("[X-HUB Aniemon] AventuraAnime not found.") return end

local function reqMod(inst)
	if not inst then return nil end
	local ok, m = pcall(require, inst)
	return ok and m or nil
end

local ClientFolder = AA:FindFirstChild("Client")
local Mod = {
	Data = reqMod(AA:FindFirstChild("Data")),
	MapData = reqMod(AA:FindFirstChild("MapData")),
	Formulas = reqMod(AA:FindFirstChild("Formulas")),
	BattleLogic = reqMod(AA:FindFirstChild("BattleLogic")),
	Progression = reqMod(AA:FindFirstChild("Progression")),
	Creature = reqMod(AA:FindFirstChild("Creature")),
	Raids = reqMod(AA:FindFirstChild("Raids")),
	Bosses = reqMod(AA:FindFirstChild("Bosses")),
	BattleUI = reqMod(ClientFolder and ClientFolder:FindFirstChild("BattleUI")),
	DuoBattleUI = reqMod(ClientFolder and ClientFolder:FindFirstChild("DuoBattleUI")),
	BattlePanels = reqMod(ClientFolder and ClientFolder:FindFirstChild("BattlePanels")),
	Prancha = reqMod(ClientFolder and ClientFolder:FindFirstChild("Prancha")),
	BattleMenus = reqMod(ClientFolder and ClientFolder:FindFirstChild("BattleMenus")),
	SkillAnim = reqMod(ClientFolder and ClientFolder:FindFirstChild("SkillAnim")),
	Save = reqMod(ClientFolder and ClientFolder:FindFirstChild("Save")),
	BoxPC = reqMod(ClientFolder and ClientFolder:FindFirstChild("BoxPC")),
	Loja = reqMod(ClientFolder and ClientFolder:FindFirstChild("Loja")),
	StoreClient = reqMod(ClientFolder and ClientFolder:FindFirstChild("StoreClient")),
	ObjectiveHUD = reqMod(ClientFolder and ClientFolder:FindFirstChild("ObjectiveHUD")),
	Overworld = reqMod(ClientFolder and ClientFolder:FindFirstChild("Overworld")),
	Dialog = reqMod(ClientFolder and ClientFolder:FindFirstChild("Dialog")),
	Input = reqMod(ClientFolder and ClientFolder:FindFirstChild("Input")),
	RaidScreen = reqMod(ClientFolder and ClientFolder:FindFirstChild("RaidScreen")),
	RaidUI = reqMod(ClientFolder and ClientFolder:FindFirstChild("RaidUI")),
	RaidChest = reqMod(ClientFolder and ClientFolder:FindFirstChild("RaidChest")),
	RaidScene = reqMod(ClientFolder and ClientFolder:FindFirstChild("RaidScene")),
	ResinaMinigame = reqMod(ClientFolder and ClientFolder:FindFirstChild("ResinaMinigame")),
	Arco43 = reqMod(ClientFolder and ClientFolder:FindFirstChild("Arco4") and ClientFolder.Arco4:FindFirstChild("Arco43")),
	CorteSelo = reqMod(ClientFolder and ClientFolder:FindFirstChild("Arco4") and ClientFolder.Arco4:FindFirstChild("CorteSelo")),
	Canhao = reqMod(ClientFolder and ClientFolder:FindFirstChild("Arco4") and ClientFolder.Arco4:FindFirstChild("Canhao")),
	Furtividade = reqMod(ClientFolder and ClientFolder:FindFirstChild("Arco4") and ClientFolder.Arco4:FindFirstChild("Furtividade")),
	Petalas = reqMod(ClientFolder and ClientFolder:FindFirstChild("Arco4") and ClientFolder.Arco4:FindFirstChild("Petalas")),
	Limpador = reqMod(ClientFolder and ClientFolder:FindFirstChild("Arco4") and ClientFolder.Arco4:FindFirstChild("Limpador")),
	Minigames48 = reqMod(ClientFolder and ClientFolder:FindFirstChild("Arco4") and ClientFolder.Arco4:FindFirstChild("Minigames48")),
	Minigames49 = reqMod(ClientFolder and ClientFolder:FindFirstChild("Arco4") and ClientFolder.Arco4:FindFirstChild("Minigames49")),
}

local Rem = {
	SaveFolder = ReplicatedStorage:FindFirstChild("AventuraAnimeSave"),
	Mount = AA:FindFirstChild("MountRemote"),
}

-- ============================================================================
-- CONFIG & STATE
-- ============================================================================
local cfg = {
	geniusAI = true,
	tacticalHUD = true,
	smartSwitch = true,
	smartHeal = true,
	healThresholdPct = 35,
	autoSwitchOnFaint = true,
	autoLearnBestMove = true, -- Genius Skill Analyzer: auto-learns upgrades & forgets weakest move
	fastBattle = true,
	thinkDelay = 0.12,

	catch100 = false,
	flee100 = false,
	alwaysCrit = false,
	accuracy100 = false,
	dmgMult = 1,
	enemyDmgMult = 1,

	autoWildFarm = false,
	autoHuntTarget = false,
	autoCatchShiny = true,
	autoCatchAlpha = true,
	targetSpecies = "",
	shinyHuntFlee = false,
	autoQuest = false,
	questMode = "Teleport", -- "Teleport" or "Walk"
	autoMinigames = true,   -- ON by default: auto-wins Resin Bubbles, CorteSelo, Tag, Surf, Cura, Pilar!
	autoSkipDialog = false,
	infiniteRepel = false,

	autoRaid = false,
	autoUnlockRaids = false,
	raidId = "ulquiorra",
	raidDiff = "easy",
	bossId = "kizaru",

	autoHealAfterBattle = true,
	autoCloudSave = true,
	xpSlot = 1,
	shopId = "kiy_orbes",

	walkSpeed = 16,
	antiAfk = true,
	webhookUrl = "",
	whShiny = true,
	redeemCode = "",
	tpMap = "vila",
	toggleKey = "RightShift",
}

-- Auto-Save & Auto-Load Hub Config (RollBrawlHub/aniemon_cfg.json)
local CFG_FILE = "RollBrawlHub/aniemon_cfg.json"
local function saveHubConfig()
	local env: any = getfenv()
	if typeof(env.writefile) ~= "function" then return end
	pcall(function()
		if typeof(env.makefolder) == "function" then pcall(env.makefolder, "RollBrawlHub") end
		env.writefile(CFG_FILE, HttpService:JSONEncode(cfg))
	end)
end
local function loadHubConfig()
	local env: any = getfenv()
	if typeof(env.isfile) ~= "function" or typeof(env.readfile) ~= "function" then return end
	pcall(function()
		if env.isfile(CFG_FILE) then
			local decoded = HttpService:JSONDecode(env.readfile(CFG_FILE))
			if type(decoded) == "table" then
				for k, v in pairs(decoded) do
					if cfg[k] ~= nil and type(v) == type(cfg[k]) then
						cfg[k] = v
					end
				end
			end
		end
	end)
end
loadHubConfig()

local State = {
	alive = true,
	lastBattle = false,
	lastQuestTp = 0,
	lastRaidTick = 0,
	lastWildStep = 0,
	lastCloudSave = os.clock(),
	shinyAlertedUid = "",
	orig = {},
	conns = {},
	ui = {},
}

local function trackConn(c: RBXScriptConnection)
	table.insert(State.conns, c)
	return c
end

-- ============================================================================
-- HELPERS & WEBHOOK
-- ============================================================================
local function sendWebhook(title: string, desc: string, color: number?)
	local url = string.gsub(tostring(cfg.webhookUrl or ""), "^%s*(.-)%s*$", "%1")
	if url == "" or not string.find(url, "discord.com/api/webhooks", 1, true) then return end
	local env: any = getfenv()
	local genv: any = if typeof(env.getgenv) == "function" then env.getgenv() else nil
	local httpReq = env.request or env.http_request or (genv and (genv.request or genv.http_request)) or (_G :: any).request
	if typeof(httpReq) ~= "function" then return end
	task.spawn(function()
		pcall(function()
			httpReq({
				Url = url, Method = "POST", Headers = { ["Content-Type"] = "application/json" },
				Body = HttpService:JSONEncode({
					username = "X-HUB · Aniemon",
					embeds = {{ title = title, description = desc, color = color or 6514161, footer = { text = "X-HUB Aniemon v1.2 · " .. LocalPlayer.Name } }},
				}),
			})
		end)
	end)
end

local function setHUD(title: string, detail: string)
	-- Safe from any thread identity (game Identity-2 hooks cannot touch CoreGui/gethui Instances directly!)
	State.hudTitle = title
	State.hudDetail = detail
	State.hudDirty = true
end

local function getTypes(mon)
	if not mon or not Mod.Data then return {} end
	if Mod.Data.typesOf then
		local ok, t = pcall(Mod.Data.typesOf, mon.species, mon.forma)
		if ok and type(t) == "table" then return t end
	end
	local sp = Mod.Data.Species and Mod.Data.Species[mon.species]
	return (sp and sp.types) or {}
end

local function getEff(moveType, defTypes)
	if not moveType or not Mod.Data or not Mod.Data.effectiveness then return 1 end
	local ok, eff = pcall(Mod.Data.effectiveness, moveType, defTypes)
	return (ok and tonumber(eff)) or 1
end

local function getMonName(mon)
	if not mon then return "?" end
	if Mod.Creature and Mod.Creature.name then
		local ok, n = pcall(Mod.Creature.name, mon)
		if ok and type(n) == "string" and #n > 0 then return n end
	end
	return tostring(mon.nickname or mon.species or "Aniemon")
end

local function isPlayerMon(mon)
	local G = Mod.Save and Mod.Save.G
	if not G or type(G.party) ~= "table" then return false end
	for _, m in ipairs(G.party) do
		if m == mon or (mon.uid and m.uid == mon.uid) then return true end
	end
	return false
end

local function fullHealParty()
	local G = Mod.Save and Mod.Save.G
	if not G or type(G.party) ~= "table" then return 0 end
	local n = 0
	for _, mon in ipairs(G.party) do
		if mon and mon.stats then
			mon.hp = mon.stats.hp or mon.hp
			mon.status = nil
			for _, mv in ipairs(mon.moves or {}) do
				if mv and mv.maxpp then mv.pp = mv.maxpp end
			end
			n += 1
		end
	end
	return n
end

-- ============================================================================
-- GENIUS TACTICAL BATTLE AI (Fixed ChooseAction signature!)
-- ============================================================================
local AI = {}

function AI.estimateMoveDamage(atkMon, defMon, moveData)
	if not atkMon or not defMon or not moveData or moveData.cat == "sta" then return 0, 0, 1 end
	local power = tonumber(moveData.power) or 0
	if power <= 0 then return 0, 0, 1 end

	local atkTypes = getTypes(atkMon)
	local defTypes = getTypes(defMon)
	local eff = getEff(moveData.type, defTypes)
	if eff <= 0 then return 0, 0, 0 end

	local isPhys = (moveData.cat == "fis")
	local atkStats = atkMon.stats or {}
	local defStats = defMon.stats or {}
	local atkVal = math.max(1, tonumber(isPhys and atkStats.atk or atkStats.spa) or 50)
	local defVal = math.max(1, tonumber(isPhys and defStats.def or defStats.spd) or 50)
	local level = math.max(1, tonumber(atkMon.level) or 1)

	local hits = 1
	if type(moveData.hitPowers) == "table" and #moveData.hitPowers > 0 then
		local sumP = 0
		for _, hp in ipairs(moveData.hitPowers) do sumP += (tonumber(hp) or 0) end
		if sumP > 0 then power = sumP end
	elseif Mod.BattleLogic and Mod.BattleLogic.hitsOf then
		local ok, h = pcall(Mod.BattleLogic.hitsOf, moveData)
		if ok and tonumber(h) and tonumber(h) > 1 then hits = tonumber(h) end
	end

	local base = math.floor(math.floor(math.floor(2 * level / 5 + 2) * power * atkVal / defVal) / 50) + 2
	local stab = (moveData.type and table.find(atkTypes, moveData.type) ~= nil) and 1.5 or 1.0
	local burn = (isPhys and atkMon.status == "BRN") and 0.5 or 1.0

	local minDmg = math.max(1, math.floor(math.floor(math.floor(base * 85 / 100) * stab) * eff * burn)) * hits
	local avgDmg = math.max(1, math.floor(math.floor(math.floor(base * 93 / 100) * stab) * eff * burn)) * hits
	return minDmg, avgDmg, eff
end

function AI.estimateFoeThreat(foeMon, myMon)
	if not foeMon or not myMon or not Mod.Data or not Mod.Data.Moves then return 0, 1 end
	local worstDmg, worstEff = 0, 1
	for _, mv in ipairs(foeMon.moves or {}) do
		local mData = mv and Mod.Data.Moves[mv.id]
		if mData and mData.cat ~= "sta" then
			local _, avgDmg, eff = AI.estimateMoveDamage(foeMon, myMon, mData)
			if avgDmg > worstDmg then worstDmg, worstEff = avgDmg, eff end
		end
	end
	if worstDmg == 0 then
		for _, ft in ipairs(getTypes(foeMon)) do
			local e = getEff(ft, getTypes(myMon))
			if e > worstEff then worstEff = e end
		end
		local myMaxHp = math.max(1, (myMon.stats and myMon.stats.hp) or myMon.hp or 100)
		worstDmg = math.floor(myMaxHp * 0.25 * worstEff)
	end
	return worstDmg, worstEff
end

function AI.effectiveSpeed(mon)
	if not mon or not mon.stats then return 1 end
	local spe = tonumber(mon.stats.spe) or 1
	if mon.status == "PAR" then spe = math.floor(spe * 0.5) end
	return math.max(1, spe)
end

function AI.bestMoveFor(myMon, foeMon, blocked)
	local best = nil
	local foeHp = math.max(1, tonumber(foeMon and foeMon.hp) or 100)
	local myHp = math.max(1, tonumber(myMon and myMon.hp) or 100)
	local myMaxHp = math.max(1, tonumber(myMon and myMon.stats and myMon.stats.hp) or myHp)
	local iOutspeed = AI.effectiveSpeed(myMon) >= AI.effectiveSpeed(foeMon)
	local foeThreat = AI.estimateFoeThreat(foeMon, myMon)
	local surviveHits = foeThreat > 0 and (myHp / foeThreat) or 9

	local function isMoveUsable(mon, slot, mv, blk)
		if not mv or not mv.id then return false end
		if (tonumber(mv.pp) or 0) <= 0 then return false end
		if type(blk) == "table" and blk[slot] then return false end
		if Mod.Progression and type(Mod.Progression.canUse) == "function" then
			local okU, can = pcall(Mod.Progression.canUse, mon, mv.id)
			if okU and can == false then return false end
		end
		return true
	end

	for slot = 1, 4 do
		local mv = myMon and myMon.moves and myMon.moves[slot]
		if isMoveUsable(myMon, slot, mv, blocked) then
			local mData = Mod.Data and Mod.Data.Moves and Mod.Data.Moves[mv.id]
			if mData then
				local acc = math.clamp(tonumber(mData.acc) or 100, 1, 100) / 100
				local prio = tonumber(mData.prio or mData.priority) or 0
				local minDmg, avgDmg, eff = AI.estimateMoveDamage(myMon, foeMon, mData)
				local score, tag = 0, ""

				if mData.cat ~= "sta" and avgDmg > 0 then
					local effMin = math.floor(minDmg * math.max(1, cfg.dmgMult))
					local effAvg = math.floor(avgDmg * math.max(1, cfg.dmgMult))
					if effMin >= foeHp then
						score = 100000 + prio * 10000 + acc * 5000 + (mv.pp or 1) * 10
						tag = string.format("%.1fx · 1-HIT KO! (%d+ dmg)", eff, effMin)
					elseif effAvg >= foeHp then
						score = 70000 + prio * 5000 + acc * 3000 + effAvg
						tag = string.format("%.1fx · Likely KO (~%d dmg)", eff, effAvg)
					else
						local prioBonus = (not iOutspeed and surviveHits <= 1.2 and prio > 0) and 8000 or (prio * 150)
						score = (effAvg * acc) + prioBonus
						tag = string.format("%.1fx · ~%d dmg (%.0f%% acc)", eff, effAvg, acc * 100)
					end
				elseif mData.cat ~= "sta" then
					-- Damaging move with unknown foeMon (e.g. BattleMenus.moves fallback): score by raw power * acc
					local pwr = tonumber(mData.power) or 40
					score = pwr * acc
					tag = string.format("Attack (%d pwr)", pwr)
				elseif mData.cat == "sta" then
					if (mData.heal or mData.drain) and (myHp / myMaxHp) < 0.45 and surviveHits >= 1.1 then
						score, tag = 45000, "Tactical Heal"
					elseif mData.status and foeMon and not foeMon.status and surviveHits >= 2.2 then
						score, tag = 12000 * acc, "Inflict " .. tostring(mData.status)
					elseif (type(mData.self) == "table" or type(mData.boosts) == "table") and surviveHits >= 2.5 and cfg.dmgMult <= 1 then
						score, tag = 9000, "Setup Boost"
					else
						score, tag = 1, "Status"
					end
				end

				if not best or score > best.score then
					best = { slot = slot, name = mData.name or mv.id, score = score, minDmg = minDmg, avgDmg = avgDmg, eff = eff, tag = tag, isKO = (foeMon ~= nil and math.floor(minDmg * math.max(1, cfg.dmgMult)) >= foeHp) }
				end
			end
		end
	end
	return best
end

function AI.bestSwitchFor(party, currentIdx, foeMon)
	if type(party) ~= "table" or not foeMon then return nil end
	local bestIdx, bestScore, bestReason = nil, -1e9, ""
	for idx, mon in ipairs(party) do
		if idx ~= currentIdx and mon and (tonumber(mon.hp) or 0) > 0 then
			local mv = AI.bestMoveFor(mon, foeMon, nil)
			local threat, foeEff = AI.estimateFoeThreat(foeMon, mon)
			local maxHp = math.max(1, (mon.stats and mon.stats.hp) or mon.hp or 100)
			local hpRatio = (mon.hp or 0) / maxHp
			local outspeeds = AI.effectiveSpeed(mon) >= AI.effectiveSpeed(foeMon)
			local total = (mv and (mv.isKO and 3000 or mv.avgDmg) or 0) + (2.2 - math.min(2, foeEff)) * 600 + hpRatio * 400 - (threat / maxHp) * 900 + (outspeeds and 350 or 0)
			if total > bestScore then
				bestScore, bestIdx = total, idx
				bestReason = string.format("%s (%.1fx resist%s)", getMonName(mon), foeEff, outspeeds and ", outspeeds" or "")
			end
		end
	end
	return bestIdx, bestScore, bestReason
end

function AI.pickBestOrb()
	local G = Mod.Save and Mod.Save.G
	if not G or type(G.bag) ~= "table" or not Mod.Data or not Mod.Data.Items then return nil end
	local bestId, bestRate = nil, -1
	for id, qty in pairs(G.bag) do
		if (tonumber(qty) or 0) > 0 then
			local info = Mod.Data.Items[id]
			if info and (info.kind == "ball" or info.kind == "orb" or info.catchRate or info.rate or tostring(id):lower():find("orbe")) then
				local r = tonumber(info.catchRate or info.rate or info.mult) or 1
				if r > bestRate then bestRate, bestId = r, id end
			end
		end
	end
	return bestId
end

function AI.pickBestHealItem()
	local G = Mod.Save and Mod.Save.G
	if not G or type(G.bag) ~= "table" or not Mod.Data or not Mod.Data.Items then return nil end
	local bestId, bestAmt = nil, -1
	for id, qty in pairs(G.bag) do
		if (tonumber(qty) or 0) > 0 then
			local info = Mod.Data.Items[id]
			if info and (info.heal or info.kind == "heal" or tostring(id):lower():find("pocao")) then
				local amt = tonumber(info.heal) or 50
				if amt > bestAmt then bestAmt, bestId = amt, id end
			end
		end
	end
	return bestId
end

function AI.shouldCatchWild(foeMon)
	if not foeMon then return false, "" end
	if cfg.autoCatchShiny and (foeMon.shiny == true or foeMon.isShiny == true) then return true, "SHINY DETECTED!" end
	if cfg.autoCatchAlpha and (foeMon.alpha == true or foeMon.isAlpha == true) then return true, "ALPHA DETECTED!" end
	local target = string.gsub(tostring(cfg.targetSpecies or ""), "^%s*(.-)%s*$", "%1"):lower()
	if #target > 0 then
		if tostring(foeMon.species or ""):lower():find(target, 1, true) or getMonName(foeMon):lower():find(target, 1, true) then
			return true, "TARGET SPECIES MATCH!"
		end
	end
	return false, ""
end

-- Genius Skill Analyzer: evaluates a move specifically for this character's stats (Atk vs SpA), STAB & Aniemon move fields
function AI.scoreMoveForMon(mon, moveId)
	if not mon or not moveId or not Mod.Data or not Mod.Data.Moves then return 0 end
	local mData = Mod.Data.Moves[moveId]
	if not mData then return 0 end

	local stats = mon.stats or {}
	local atk = math.max(1, tonumber(stats.atk) or 50)
	local spa = math.max(1, tonumber(stats.spa) or 50)
	local avgOff = math.max(1, (atk + spa) / 2)
	local myTypes = getTypes(mon)

	if mData.cat == "sta" then
		-- Transformations, Domain Expansions, Bankai, Awakening are top-tier signature skills
		if mData.expansion or mData.bankai or mData.awaken or mData.beast or mData.bform then
			return 115
		end
		if mData.heal or mData.drain then
			local h = tonumber(mData.heal) or 0.35
			return h >= 0.45 and 78 or 70
		end
		-- Aniemon uses mData.self = { atk = 1, spa = 2, ... } for stat boosts (not mData.boosts)
		local boostTbl = (type(mData.self) == "table" and mData.self) or (type(mData.boosts) == "table" and mData.boosts) or nil
		if boostTbl then
			local weighted = 0
			for st, amt in pairs(boostTbl) do
				local v = tonumber(amt) or 0
				if v > 0 then
					if st == "atk" then weighted += v * (atk / avgOff)
					elseif st == "spa" then weighted += v * (spa / avgOff)
					elseif st == "spe" then weighted += v * 1.0
					else weighted += v * 0.7 end
				end
			end
			if weighted > 0 then
				return 44 + weighted * 18
			end
		end
		if mData.status or type(mData.foe) == "table" then return 56 end
		if mData.effect == "guard" or mData.effect == "afterimage" or mData.effect == "barrier" or mData.effect == "reactive" then
			return 36
		end
		return 32
	end

	local power = tonumber(mData.power) or 0
	local totalPower = power
	if type(mData.hitPowers) == "table" and #mData.hitPowers > 0 then
		local sumP = 0
		for _, hp in ipairs(mData.hitPowers) do sumP += (tonumber(hp) or 0) end
		if sumP > 0 then totalPower = sumP end
	else
		local hits = tonumber(mData.hits) or 1
		if hits <= 1 and Mod.BattleLogic and Mod.BattleLogic.hitsOf then
			local ok, h = pcall(Mod.BattleLogic.hitsOf, mData)
			if ok and tonumber(h) and tonumber(h) > 1 then hits = tonumber(h) end
		end
		totalPower = power * hits
	end
	if totalPower <= 0 then return 20 end

	local statRatio = (mData.cat == "fis") and (atk / avgOff) or (spa / avgOff)
	local stab = (mData.type and table.find(myTypes, mData.type) ~= nil) and 1.45 or 1.0
	local acc = math.clamp(tonumber(mData.acc) or 100, 30, 100) / 100
	local prio = tonumber(mData.prio or mData.priority) or 0
	local crit = tonumber(mData.crit) or 0

	local score = totalPower * statRatio * stab * (0.35 + 0.65 * acc)
	if prio > 0 then score = score * (1 + prio * 0.15) end
	if crit > 0 then score = score * (1 + crit * 0.1) end
	if mData.exclusive and mon.species and mData.exclusive == mon.species then
		score = score * 1.08
	end
	return score
end

function AI.pickMoveToForget(mon, newMoveId)
	if not mon or not newMoveId or type(mon.moves) ~= "table" then return nil end
	local newMd = Mod.Data and Mod.Data.Moves and Mod.Data.Moves[newMoveId]
	local newName = (newMd and newMd.name) or tostring(newMoveId)
	local newIsSta = newMd and newMd.cat == "sta"
	local newScore = AI.scoreMoveForMon(mon, newMoveId)

	-- Count existing status vs attacking moves to keep a balanced moveset
	local staCount = 0
	for slot = 1, 4 do
		local mv = mon.moves[slot]
		local md = mv and mv.id and Mod.Data and Mod.Data.Moves and Mod.Data.Moves[mv.id]
		if md and md.cat == "sta" then staCount += 1 end
	end

	local worstSlot, worstScore, worstName = nil, 1e9, "?"
	for slot = 1, 4 do
		local mv = mon.moves[slot]
		if mv and mv.id then
			local md = Mod.Data and Mod.Data.Moves and Mod.Data.Moves[mv.id]
			local isSta = md and md.cat == "sta"
			-- If mon already has >= 2 status moves and new move is also status, only consider replacing a status move
			if not (newIsSta and staCount >= 2 and not isSta) then
				local sc = AI.scoreMoveForMon(mon, mv.id)
				if sc < worstScore then
					worstScore = sc
					worstSlot = slot
					worstName = (md and md.name) or tostring(mv.id)
				end
			end
		end
	end

	if worstSlot and newScore > worstScore * 1.04 then
		setHUD("SKILL AI ▶ Learned " .. newName, string.format("%s forgot %s (%.0f → %.0f)", getMonName(mon), worstName, worstScore, newScore))
		return worstSlot
	end
	setHUD("SKILL AI ▶ Skipped " .. newName, string.format("%s kept stronger moveset (%.0f <= %.0f)", getMonName(mon), newScore, worstScore))
	return nil
end

-- Fallback UI Auto-Resolver: handles AprenderGolpe even if it was already open before X-HUB loaded
local lastLearnResolve = 0
local function fireBtnActivated(btn)
	if not btn then return false end
	local env: any = getfenv()
	local gc = env.getconnections or (env.getgenv and env.getgenv().getconnections)
	if typeof(gc) == "function" then
		local ok, conns = pcall(gc, btn.Activated)
		if ok and type(conns) == "table" and #conns > 0 then
			for _, c in ipairs(conns) do pcall(function() c:Fire() end) end
			return true
		end
	end
	local fs = env.firesignal or (env.getgenv and env.getgenv().firesignal)
	if typeof(fs) == "function" then
		local ok = pcall(fs, btn.Activated)
		if ok then return true end
	end
	return false
end

local function clickConfirmarIfOpen(dlg)
	local conf = dlg and dlg:FindFirstChild("Confirmar")
	if not conf then return false end
	local painel = conf:FindFirstChild("Painel")
	if not painel then return false end
	local cBtns = {}
	for _, c in ipairs(painel:GetChildren()) do
		if c.Name == "Botao" and (c:IsA("TextButton") or c:IsA("ImageButton")) then
			table.insert(cBtns, c)
		end
	end
	table.sort(cBtns, function(a, b) return a.AbsolutePosition.X < b.AbsolutePosition.X end)
	if cBtns[1] then
		fireBtnActivated(cBtns[1]) -- Left button = Confirm / Yes
		return true
	end
	return false
end

local function autoResolveOpenLearnMoveUI()
	if not cfg.autoLearnBestMove then return end
	if os.clock() - lastLearnResolve < 0.6 then return end
	local aaGui = PlayerGui:FindFirstChild("AventuraAnime")
	local canvas = aaGui and aaGui:FindFirstChild("Canvas")
	local dlg = canvas and canvas:FindFirstChild("Dialog")
	local ag = dlg and dlg:FindFirstChild("AprenderGolpe")
	if not ag then return end

	-- If Confirmar dialog is already open over AprenderGolpe, confirm it immediately
	if clickConfirmarIfOpen(dlg) then
		lastLearnResolve = os.clock()
		return
	end

	local pr = ag:FindFirstChild("Prancha")
	if not pr then return end
	local gn = pr:FindFirstChild("GolpeNovo")

	local rowBtns, actBtns = {}, {}
	if gn then
		for _, c in ipairs(gn:GetChildren()) do
			if c.Name == "Botao" and (c:IsA("TextButton") or c:IsA("ImageButton")) then
				table.insert(rowBtns, c)
			end
		end
		table.sort(rowBtns, function(a, b) return a.AbsolutePosition.Y < b.AbsolutePosition.Y end)
	end
	for _, c in ipairs(pr:GetChildren()) do
		if c.Name == "Botao" and (c:IsA("TextButton") or c:IsA("ImageButton")) then
			table.insert(actBtns, c)
		end
	end
	table.sort(actBtns, function(a, b) return a.AbsolutePosition.X < b.AbsolutePosition.X end)
	if #actBtns < 2 then return end

	-- Extract mon, newMoveId, and relearn flag from button Activated closure upvalues
	local foundMon, foundMoveId, isRelearn = nil, nil, false
	local movesMap = Mod.Data and Mod.Data.Moves or {}
	local visited = {}
	local function scanVal(val, depth)
		if depth > 4 or val == nil then return end
		local t = typeof(val)
		if t == "function" then
			if visited[val] then return end
			visited[val] = true
			if debug and debug.getupvalues then
				local ok, ups = pcall(debug.getupvalues, val)
				if ok and type(ups) == "table" then
					for _, u in pairs(ups) do scanVal(u, depth + 1) end
				end
			end
		elseif t == "table" then
			if visited[val] then return end
			visited[val] = true
			if val.relearn == true then isRelearn = true end
			if not foundMon and val.species and type(val.moves) == "table" then
				foundMon = val
			end
			if not foundMoveId and type(val.id) == "string" and movesMap[val.id] and val.cat and val.name then
				-- Candidate move table (could be u8 = Data.Moves[newMoveId])
				if foundMon then
					local alreadyHas = false
					for _, m in ipairs(foundMon.moves) do
						if m and m.id == val.id then alreadyHas = true break end
					end
					if not alreadyHas then foundMoveId = val.id end
				end
			end
			if depth <= 2 then
				for _, u in pairs(val) do
					if typeof(u) == "function" or typeof(u) == "table" or typeof(u) == "string" then
						scanVal(u, depth + 1)
					end
				end
			end
		elseif t == "string" then
			if not foundMoveId and movesMap[val] then
				if foundMon then
					local alreadyHas = false
					for _, m in ipairs(foundMon.moves) do
						if m and m.id == val then alreadyHas = true break end
					end
					if not alreadyHas then foundMoveId = val end
				end
			end
		end
	end

	local env: any = getfenv()
	local gc = env.getconnections or (env.getgenv and env.getgenv().getconnections)
	if typeof(gc) == "function" then
		for _, btn in ipairs({ actBtns[1], actBtns[2], rowBtns[5], rowBtns[1] }) do
			if btn then
				local ok, conns = pcall(gc, btn.Activated)
				if ok and type(conns) == "table" then
					for _, c in ipairs(conns) do
						if c.Function then scanVal(c.Function, 1) end
					end
				end
			end
		end
	end

	if isRelearn then return end
	lastLearnResolve = os.clock()

	local slot = nil
	if foundMon and foundMoveId then
		local ok, s = pcall(AI.pickMoveToForget, foundMon, foundMoveId)
		if ok then slot = s end
	end

	if slot and rowBtns[slot] then
		fireBtnActivated(rowBtns[slot])
		task.wait(0.12)
		fireBtnActivated(actBtns[1]) -- FORGET selected move
	else
		fireBtnActivated(actBtns[2]) -- DON'T LEARN
	end
	task.wait(0.15)
	clickConfirmarIfOpen(dlg)
end

function AI.decideAction(selfUI, playerMon, _bag, ctx)
	ctx = ctx or {}
	-- CRITICAL FIX: BattleUI.ChooseAction receives (self, playerMon, bag, ctx) — foeMon is self.boxes.foe.mon or ctx.foeParty[1]!
	local foeMon = (selfUI and selfUI.boxes and selfUI.boxes.foe and selfUI.boxes.foe.mon)
		or (ctx.foeParty and ctx.foeParty[1])
		or nil
	local party = ctx.playerParty or (Mod.Save and Mod.Save.G and Mod.Save.G.party) or {}
	local curIdx = table.find(party, playerMon) or 1

	if ctx.wild and not ctx.onlyFight and foeMon then
		local wantCatch, why = AI.shouldCatchWild(foeMon)
		if wantCatch then
			local fKey = tostring(foeMon.species) .. "_" .. tostring(foeMon.level) .. "_" .. why
			if cfg.whShiny and State.shinyAlertedUid ~= fKey then
				State.shinyAlertedUid = fKey
				sendWebhook("Rare Wild Encounter!", string.format("**%s** (Lv.%d)\nReason: %s", getMonName(foeMon), foeMon.level or 1, why), 16766720)
			end
			local orb = AI.pickBestOrb()
			if orb then
				setHUD("CATCH ▶ " .. orb, why .. " · " .. getMonName(foeMon))
				return { kind = "item", item = orb }
			end
		elseif cfg.shinyHuntFlee or (cfg.autoHuntTarget and #(string.gsub(tostring(cfg.targetSpecies or ""), "^%s*(.-)%s*$", "%1")) > 0) then
			setHUD("FLEE ▶ Hunting " .. tostring(cfg.targetSpecies ~= "" and cfg.targetSpecies or "Shiny"), "Skipping " .. getMonName(foeMon))
			return { kind = "run" }
		end
	end

	local bestMove = AI.bestMoveFor(playerMon, foeMon, ctx.blocked)
	local myHp = tonumber(playerMon and playerMon.hp) or 1
	local myMaxHp = math.max(1, tonumber(playerMon and playerMon.stats and playerMon.stats.hp) or myHp)
	local hpPct = (myHp / myMaxHp) * 100
	local foeThreat, foeEff = AI.estimateFoeThreat(foeMon, playerMon)
	local outspeeds = AI.effectiveSpeed(playerMon) >= AI.effectiveSpeed(foeMon)

	if bestMove and bestMove.isKO and outspeeds then
		State.justSwitched = false
		setHUD("FIGHT ▶ " .. bestMove.name, bestMove.tag .. " · Outspeeds")
		return { kind = "fight", slot = bestMove.slot }
	end

	if cfg.smartHeal and not ctx.onlyFight and hpPct <= cfg.healThresholdPct and foeThreat >= myHp * 0.65 then
		local healItem = AI.pickBestHealItem()
		if healItem then
			State.justSwitched = false
			setHUD("HEAL ▶ " .. healItem, string.format("HP %.0f%% · Threat ~%d dmg", hpPct, foeThreat))
			return { kind = "item", item = healItem, target = curIdx }
		end
	end

	-- Anti-ping-pong Smart Switch: never switch twice in a row, never switch if we can 1-hit KO, never switch in 2v2 Duo if bench isn't strictly better
	local isDuo = (ctx.duo == true) or (ctx.duoCanBack ~= nil)
	if cfg.smartSwitch and not ctx.onlyFight and not isDuo and not State.justSwitched and #party > 1 and foeMon then
		local walled = (not bestMove) or (bestMove.eff <= 0.5 and not bestMove.isKO)
		local lethalDanger = (not outspeeds) and (foeThreat >= myHp) and (foeEff >= 2) and not (bestMove and bestMove.isKO)
		if walled or lethalDanger then
			local swIdx, _, swReason = AI.bestSwitchFor(party, curIdx, foeMon)
			if swIdx and party[swIdx] then
				local swMon = party[swIdx]
				local swMove = AI.bestMoveFor(swMon, foeMon, nil)
				local swThreat, swFoeEff = AI.estimateFoeThreat(foeMon, swMon)
				local swWalled = (not swMove) or (swMove.eff <= 0.5 and not swMove.isKO)
				local swLethal = (AI.effectiveSpeed(swMon) < AI.effectiveSpeed(foeMon)) and (swThreat >= (tonumber(swMon.hp) or 1)) and (swFoeEff >= 2)
				-- Only switch if the bench mon actually improves the matchup!
				if not swWalled and not swLethal then
					State.justSwitched = true
					setHUD("SWITCH ▶ Slot #" .. swIdx, (walled and "Walled! " or "Danger! ") .. swReason)
					return { kind = "switch", index = swIdx }
				end
			end
		end
	end

	State.justSwitched = false
	if bestMove then
		setHUD("FIGHT ▶ " .. bestMove.name, bestMove.tag)
		return { kind = "fight", slot = bestMove.slot }
	end

	setHUD("FIGHT ▶ Struggle", "No usable PP remaining")
	return { kind = "fight", slot = "struggle" }
end

-- ============================================================================
-- AUTO QUEST, WILD FARM, RAIDS & XP ITEMS
-- ============================================================================
local Quest = {}

local function getMapEntry(mapName)
	if not mapName or type(Mod.MapData) ~= "table" then return nil end
	local m = Mod.MapData[mapName]
	return (type(m) == "table" and m.w and m.h) and m or nil
end

function Quest.resolveTarget()
	local G = Mod.Save and Mod.Save.G
	if not G or not Mod.ObjectiveHUD then return nil, "Save/ObjectiveHUD not ready" end
	local okTxt, txt = pcall(Mod.ObjectiveHUD.current, G)
	local objText = (okTxt and type(txt) == "string" and txt) or "Explore!"
	local okT, tgt = pcall(Mod.ObjectiveHUD.target, G)
	if not okT or type(tgt) ~= "table" then return nil, objText end

	local curMap = (Mod.Overworld and Mod.Overworld.state and Mod.Overworld.state.mapName) or (G.location and G.location.map)

	-- Sports Festival Cavalry Battle partner selection: recruit Momo (h_momo) when A3Cavalaria partner HUD is active
	if curMap == "estadio_vestiario" and G.flags and not G.flags.a3_cavalaria then
		local aaGui = PlayerGui:FindFirstChild("AventuraAnime")
		local menuL = aaGui and aaGui:FindFirstChild("Canvas") and aaGui.Canvas:FindFirstChild("Menu")
		if menuL and menuL:FindFirstChild("A3Cavalaria") then
			return { map = "estadio_vestiario", x = 13, y = 4, npc = "h_momo", isNpc = true }, "Recruiting Cavalry partner (Momo)"
		end
	end

	local mapName = tgt.map or curMap
	local tx, ty = tonumber(tgt.x), tonumber(tgt.y)
	local isNpc = (tgt.npc ~= nil)

	-- 1. Check live Overworld.state.npcs first (catches dynamic quest NPCs like aluno1/aluno2/aluno3!)
	if isNpc and Mod.Overworld and Mod.Overworld.state and type(Mod.Overworld.state.npcs) == "table" then
		if not tgt.map or tgt.map == curMap then
			for _, n in ipairs(Mod.Overworld.state.npcs) do
				if n and (n.id == tgt.npc or n.name == tgt.npc) and n.x and n.y then
					mapName, tx, ty = curMap, tonumber(n.x), tonumber(n.y)
					break
				end
			end
		end
	end

	-- 2. Resolve NPC coordinates from MapData[mapName] or Save.G.npcPos
	if isNpc and (not tx or not ty) and type(Mod.MapData) == "table" then
		local function findIn(mk, md)
			if type(md) ~= "table" then return nil end
			if G.npcPos and G.npcPos[mk .. "." .. tostring(tgt.npc)] then
				local p = G.npcPos[mk .. "." .. tostring(tgt.npc)]
				return mk, tonumber(p.x), tonumber(p.y)
			end
			for _, n in ipairs(md.npcs or {}) do
				if n and (n.id == tgt.npc or n.name == tgt.npc) then return mk, tonumber(n.x), tonumber(n.y) end
			end
			return nil
		end
		if mapName and Mod.MapData[mapName] then
			local fm, nx, ny = findIn(mapName, Mod.MapData[mapName])
			if fm and nx and ny then mapName, tx, ty = fm, nx, ny end
		end
		if not tx or not ty then
			for mk, md in pairs(Mod.MapData) do
				local fm, nx, ny = findIn(mk, md)
				if fm and nx and ny then mapName, tx, ty = fm, nx, ny break end
			end
		end
	end

	-- 3. Map-only target fallback (spawn / first warp / center)
	if mapName and (not tx or not ty) then
		local md = getMapEntry(mapName)
		if md then
			if md.spawn and md.spawn.x and md.spawn.y then
				tx, ty = tonumber(md.spawn.x), tonumber(md.spawn.y)
			elseif type(md.warps) == "table" and md.warps[1] then
				tx, ty = tonumber(md.warps[1].x), tonumber(md.warps[1].y)
			else
				tx, ty = math.floor((md.w or 12) / 2), math.floor((md.h or 12) / 2)
			end
		end
	end

	if mapName and tx and ty then
		-- If ObjectiveHUD gave raw (x,y) without .npc, check if an active NPC stands on or 1 tile next to (tx,ty) (e.g. Ground Beta robots gb_r1e / gb_r2b)
		if not isNpc then
			local md = getMapEntry(mapName)
			local flags = G.flags or {}
			if md and type(md.npcs) == "table" then
				local bestN, bestD = nil, 2
				for _, n in ipairs(md.npcs) do
					if type(n) == "table" and n.x and n.y then
						local d = math.abs(tonumber(n.x) - tx) + math.abs(tonumber(n.y) - ty)
						if d <= 1 and d < bestD then
							local hidden = (n.hideIf and flags[n.hideIf]) or (n.flag and not flags[n.flag])
							if not hidden then
								bestD, bestN = d, n
							end
						end
					end
				end
				if bestN then
					isNpc = true
					-- Keep live (tx, ty) from ObjectiveHUD (patrolling NPCs like gb_r2b move from their static MapData spawn!)
					tgt = { map = mapName, x = tx, y = ty, npc = bestN.id or bestN.name }
				end
			end
			-- Also check interactable signs (e.g. camp bus aloj_onibus) at (tx, ty), unless a warp, exit, or story trigger sits on the same tile
			if not isNpc and md and type(md.signs) == "table" then
				local hasPortalOrTriggerHere = false
				for _, list in ipairs({ md.warps, md.exits }) do
					if type(list) == "table" then
						for _, w in ipairs(list) do
							if type(w) == "table" and w.to and tonumber(w.x) == tx and tonumber(w.y) == ty then
								hasPortalOrTriggerHere = true
								break
							end
						end
					end
					if hasPortalOrTriggerHere then break end
				end
				if not hasPortalOrTriggerHere and type(md.triggers) == "table" then
					for _, tr in ipairs(md.triggers) do
						if type(tr) == "table" and tr.id and tonumber(tr.x) == tx and tonumber(tr.y) == ty and string.sub(tostring(tr.id), 1, 3) ~= "tr:" then
							hasPortalOrTriggerHere = true
							break
						end
					end
				end
				if not hasPortalOrTriggerHere then
					for _, sg in ipairs(md.signs) do
						if type(sg) == "table" and tonumber(sg.x) == tx and tonumber(sg.y) == ty then
							isNpc = true
							tgt = { map = mapName, x = tx, y = ty, npc = sg.id or "sign" }
							break
						end
					end
				end
			end
		end
		return { map = mapName, x = tx, y = ty, npc = tgt.npc, isNpc = isNpc }, objText
	end
	return nil, objText
end

local function findAdjacentWarp(mapName, tx, ty, flags)
	local md = getMapEntry(mapName)
	if not md then return nil end
	local bestW, bestD = nil, 3
	for _, list in ipairs({ md.warps, md.exits }) do
		if type(list) == "table" then
			for _, w in ipairs(list) do
				if type(w) == "table" and w.to and w.x and w.y then
					local needOk = (not w.need) or (type(flags) == "table" and flags[w.need])
					local d = math.abs(tonumber(w.x) - tx) + math.abs(tonumber(w.y) - ty)
					if needOk and d <= 2 and d < bestD then
						bestD, bestW = d, w
					end
				end
			end
		end
	end
	return bestW
end

local function warpToMap(mapName, x, y, dir)
	if not Mod.Overworld or not Mod.Overworld.load then return false end
	local d = dir or "up"
	local ok = pcall(Mod.Overworld.load, mapName, x, y, d)
	if not ok then return false end
	if Mod.Overworld.game then
		Mod.Overworld.game.location = { map = mapName, x = x, y = y, dir = d }
	end
	if Mod.Overworld.handlers and type(Mod.Overworld.handlers.warped) == "function" then
		task.spawn(function()
			pcall(Mod.Overworld.handlers.warped, mapName)
		end)
	end
	return true
end

local function isGameMenuOpen(): boolean
	local aaGui = PlayerGui:FindFirstChild("AventuraAnime")
	local canvas = aaGui and aaGui:FindFirstChild("Canvas")
	if not canvas then return false end
	local menuLayer = canvas:FindFirstChild("Menu")
	if menuLayer then
		for _, c in ipairs(menuLayer:GetChildren()) do
			if c:IsA("GuiObject") and c.Visible
				and c.Name ~= "Objetivo" and c.Name ~= "Botoes" and c.Name ~= "HUD"
				and c.Name ~= "AA_Cena" and not string.find(c.Name, "Cena", 1, true)
				and not string.find(c.Name, "Faixa", 1, true) and not string.find(c.Name, "Corrida", 1, true)
				and not string.find(c.Name, "Placar", 1, true) and not string.find(c.Name, "Timer", 1, true) then
				-- Only treat as a player menu if it actually contains interactive buttons (ignores passive HUDs/overlays)
				local hasBtn = false
				for _, d in ipairs(c:GetDescendants()) do
					if (d:IsA("TextButton") or d:IsA("ImageButton")) and d.Visible then
						hasBtn = true
						break
					end
				end
				if hasBtn then return true end
			end
		end
	end
	local dlgLayer = canvas:FindFirstChild("Dialog")
	if dlgLayer then
		for _, c in ipairs(dlgLayer:GetChildren()) do
			if c:IsA("GuiObject") and c.Visible and c.Name ~= "Dialogo" and c.Name ~= "AvisoSalvamento" and c.Name ~= "Avisos" then
				return true
			end
		end
	end
	return false
end

local function safeFireInput(key: string)
	if isGameMenuOpen() then return end
	if Mod.Input and Mod.Input.pressed then
		pcall(function() Mod.Input.pressed:Fire(key) end)
	end
end

function Quest.walkToTarget()
	local G = Mod.Save and Mod.Save.G
	if not G or G.inBattle or isGameMenuOpen() then return false, "In battle / menu open" end
	local tgt, objText = Quest.resolveTarget()
	if not tgt then return false, "No target: " .. tostring(objText) end

	local curMap = (Mod.Overworld and Mod.Overworld.state and Mod.Overworld.state.mapName) or (G.location and G.location.map)
	if curMap and tgt.map and curMap ~= tgt.map then
		return Quest.teleportToTarget()
	end

	local ch = LocalPlayer.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	local hum = ch and ch:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then return Quest.teleportToTarget() end

	local destPos: Vector3? = nil
	if tgt.npc then
		local npcKey = tostring(tgt.npc):lower()
		for _, d in ipairs(workspace:GetDescendants()) do
			if (d:IsA("Model") or d:IsA("BasePart")) and d.Name:lower():find(npcKey, 1, true) then
				local p = d:IsA("Model") and d:GetPivot().Position or (d :: BasePart).Position
				if (p - hrp.Position).Magnitude < 600 then destPos = p break end
			end
		end
	end
	if not destPos and G.location and G.location.x and G.location.y then
		local tileStuds = 4
		destPos = hrp.Position + Vector3.new((tgt.x - tonumber(G.location.x)) * tileStuds, 0, (tgt.y - tonumber(G.location.y)) * tileStuds)
	end

	if destPos then
		local dist = (destPos - hrp.Position).Magnitude
		if dist <= 7 then
			if not tgt.isNpc then
				local w = findAdjacentWarp(tgt.map, tgt.x, tgt.y, G.flags)
				if w and w.to ~= curMap then
					if warpToMap(w.to, tonumber(w.tx) or 5, tonumber(w.ty) or 5, w.dir or "up") then
						State.lastQuestTp = os.clock()
						return true, "Entered portal → " .. tostring(w.to)
					end
				end
			end
			safeFireInput("A")
			return true, string.format("Reached %s — interacting!", tostring(tgt.npc or tgt.map))
		end
		hum:MoveTo(destPos)
		return true, string.format("Walking → %s (%.0f studs)", tostring(tgt.npc or tgt.map), dist)
	end
	return Quest.teleportToTarget()
end

function Quest.teleportToTarget()
	local G = Mod.Save and Mod.Save.G
	if not G or G.inBattle or isGameMenuOpen() or not Mod.Overworld or not Mod.Overworld.load then return false, "In battle / menu open" end
	local tgt, objText = Quest.resolveTarget()
	if not tgt then return false, "No target: " .. tostring(objText) end

	local curMap = (Mod.Overworld and Mod.Overworld.state and Mod.Overworld.state.mapName) or (G.location and G.location.map)

	-- If target is a cave/door/portal warp tile (or within 2 tiles of one, e.g. U.A. stadium gate (29,2) -> exit (29,0)), step straight through it!
	-- Guard against ping-ponging back into curMap: if w.to == curMap, fire handlers.warped(curMap) once to unlock chapter flags instead of reloading.
	if not tgt.isNpc then
		local w = findAdjacentWarp(tgt.map, tgt.x, tgt.y, G.flags)
		if w then
			if w.to == curMap then
				if State.lastWarpedFlagMap ~= curMap or (os.clock() - (State.lastWarpedFlagAt or 0)) > 6 then
					State.lastWarpedFlagMap = curMap
					State.lastWarpedFlagAt = os.clock()
					State.lastQuestTp = os.clock()
					if Mod.Overworld.handlers and type(Mod.Overworld.handlers.warped) == "function" then
						task.spawn(function() pcall(Mod.Overworld.handlers.warped, curMap) end)
					end
					return true, "Synced arrival → " .. tostring(curMap)
				end
			else
				-- If a gate-unlock trigger sits right on (tgt.x, tgt.y) (e.g. ua_portao_est), fire it once before warping through
				local mdT = getMapEntry(tgt.map)
				if curMap == tgt.map and mdT and type(mdT.triggers) == "table" and Mod.Overworld.handlers and type(Mod.Overworld.handlers.trigger) == "function" then
					for _, tr in ipairs(mdT.triggers) do
						if type(tr) == "table" and tr.id and tonumber(tr.x) == tgt.x and tonumber(tr.y) == tgt.y and string.sub(tostring(tr.id), 1, 3) ~= "tr:" then
							pcall(Mod.Overworld.handlers.trigger, tr.id, tgt.x, tgt.y)
							break
						end
					end
				end
				if warpToMap(w.to, tonumber(w.tx) or 5, tonumber(w.ty) or 5, w.dir or "up") then
					State.lastQuestTp = os.clock()
					return true, string.format("Portal → %s (%d,%d)", tostring(w.to), tonumber(w.tx) or 5, tonumber(w.ty) or 5)
				end
			end
		end
	end

	-- If already on tgt.map and within 2 tiles of target, DO NOT reload the map! Just walk/interact to trigger onStep/NPC.
	local pl = Mod.Overworld and Mod.Overworld.state and Mod.Overworld.state.player
	if curMap == tgt.map and pl and pl.x and pl.y then
		local manDist = math.abs(tonumber(pl.x) - tgt.x) + math.abs(tonumber(pl.y) - tgt.y)
		if (tgt.isNpc and manDist == 1) or (not tgt.isNpc and manDist <= 2) then
			State.lastQuestTp = os.clock()
			if tgt.isNpc then
				-- Face the NPC before pressing A so interaction always registers
				local dx, dy = tgt.x - tonumber(pl.x), tgt.y - tonumber(pl.y)
				local wantDir = pl.dir
				if dx == 1 then wantDir = "right" elseif dx == -1 then wantDir = "left" elseif dy == 1 then wantDir = "down" elseif dy == -1 then wantDir = "up" end
				if wantDir and pl.dir ~= wantDir then
					pl.dir = wantDir
					if Mod.Overworld.face then pcall(Mod.Overworld.face, pl, wantDir) end
				end
				safeFireInput("A")
				return true, "Talking to " .. tostring(tgt.npc)
			else
				-- Fire nearest story trigger on this map (e.g. noah_conves at y=8 when target is (9,5), wadatsumi, etc.)
				local md = getMapEntry(curMap)
				local bestTr, bestD = nil, 1e9
				if md and type(md.triggers) == "table" then
					for _, tr in ipairs(md.triggers) do
						if type(tr) == "table" and tr.id and tr.x and tr.y then
							local isTrainerTr = string.sub(tostring(tr.id), 1, 3) == "tr:"
							local d = math.abs(tonumber(tr.x) - tgt.x) + math.abs(tonumber(tr.y) - tgt.y)
							if not isTrainerTr and d <= 12 and d < bestD then
								bestD, bestTr = d, tr
							end
						end
					end
				end
				if bestTr and Mod.Overworld.handlers and type(Mod.Overworld.handlers.trigger) == "function" then
					local trKey = tostring(curMap) .. ":" .. tostring(bestTr.id)
					if State.lastTriggerKey ~= trKey or (os.clock() - (State.lastTriggerAt or 0)) > 2.5 then
						State.lastTriggerKey = trKey
						State.lastTriggerAt = os.clock()
						task.spawn(function()
							pcall(Mod.Overworld.handlers.trigger, bestTr.id, tonumber(bestTr.x), tonumber(bestTr.y))
						end)
						return true, "Triggered " .. tostring(bestTr.id) .. " on " .. tostring(curMap)
					end
				end
				if Mod.Overworld.handlers and type(Mod.Overworld.handlers.step) == "function" and Mod.Overworld.state and Mod.Overworld.state.map then
					task.spawn(function() pcall(Mod.Overworld.handlers.step, Mod.Overworld.state.map) end)
				end
				local ch = LocalPlayer.Character
				local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
				local hum = ch and ch:FindFirstChildOfClass("Humanoid")
				if hrp and hum then
					local dirs = { Vector3.new(0, 0, 10), Vector3.new(0, 0, -10), Vector3.new(10, 0, 0), Vector3.new(-10, 0, 0) }
					local d = dirs[(math.floor(os.clock()) % 4) + 1]
					pcall(function() hum:MoveTo(hrp.Position + d) end)
				end
				return true, string.format("Stepping on trigger %s (%d,%d)", tgt.map, tgt.x, tgt.y)
			end
		end
	end

	local px, py, dir = tgt.x, tgt.y, "up"
	if tgt.isNpc then
		local md = getMapEntry(tgt.map)
		local function isWalkable(cx, cy)
			if not md then return true end
			local w, h = tonumber(md.w) or 999, tonumber(md.h) or 999
			if cx < 0 or cy < 0 or cx >= w or cy >= h then return false end
			if type(md.solid) == "string" then
				local idx = cy * w + cx + 1
				if string.sub(md.solid, idx, idx) == "1" then return false end
			end
			return true
		end
		local picked = false
		for _, off in ipairs({ { 0, 1, "up" }, { 0, -1, "down" }, { -1, 0, "right" }, { 1, 0, "left" } }) do
			local cx, cy = tgt.x + off[1], tgt.y + off[2]
			if isWalkable(cx, cy) then
				px, py, dir = cx, cy, off[3]
				picked = true
				break
			end
		end
		if not picked then
			for _, off in ipairs({ { 0, 1, "up" }, { 0, -1, "down" }, { -1, 0, "right" }, { 1, 0, "left" } }) do
				local cx, cy = tgt.x + off[1], tgt.y + off[2]
				if not md or (cx >= 0 and cy >= 0 and cx < (md.w or 999) and cy < (md.h or 999)) then
					px, py, dir = cx, cy, off[3]
					break
				end
			end
		end
	end

	local ok = warpToMap(tgt.map, px, py, dir)
	if ok then
		State.lastQuestTp = os.clock()
		task.delay(0.35, function()
			if isGameMenuOpen() then return end
			if tgt.isNpc then
				safeFireInput("A")
			else
				-- Trigger onStep callbacks for tile/causeway/stealth quest triggers (e.g. Pacifista y >= 9)
				local ch = LocalPlayer.Character
				local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
				local hum = ch and ch:FindFirstChildOfClass("Humanoid")
				if hrp and hum then
					pcall(function() hum:MoveTo(hrp.Position + Vector3.new(0, 0, 5)) end)
				end
				safeFireInput("down")
				task.wait(0.15)
				safeFireInput("A")
			end
		end)
		return true, string.format("TP → %s (%d,%d)", tgt.map, px, py)
	end
	return false, "Warp failed"
end

-- ============================================================================
-- ANIEMON FINDER & SPAWN LOCATOR (Scans MapData encounters, Raids & Bosses)
-- ============================================================================
local Finder = { index = nil }

function Finder.buildIndex()
	if Finder.index then return Finder.index end
	local idx = {}
	local function ensure(spId)
		local k = tostring(spId):lower()
		if not idx[k] then idx[k] = { id = tostring(spId), spawns = {} } end
		return idx[k]
	end

	-- 1. Scan all MapData wild grass encounters (both default md.encounters AND zone-specific md.tables!)
	if type(Mod.MapData) == "table" then
		for mapId, md in pairs(Mod.MapData) do
			if type(md) == "table" then
				local hasGrass = (type(md.grass) == "string" and string.find(md.grass, "1", 1, true) ~= nil)
				local function indexList(list, zoneKey)
					if type(list) ~= "table" or #list == 0 then return end
					local totalW = 0
					for _, e in ipairs(list) do
						if type(e) == "table" and e.species then totalW += (tonumber(e.w) or 1) end
					end
					if totalW <= 0 then totalW = 1 end
					local perSp = {}
					for _, e in ipairs(list) do
						if type(e) == "table" and e.species then
							local sk = tostring(e.species):lower()
							local w = tonumber(e.w) or 1
							local mn = tonumber(e.min) or 1
							local mx = tonumber(e.max) or mn
							if not perSp[sk] then
								perSp[sk] = { id = tostring(e.species), w = w, min = mn, max = mx }
							else
								perSp[sk].w += w
								perSp[sk].min = math.min(perSp[sk].min, mn)
								perSp[sk].max = math.max(perSp[sk].max, mx)
							end
						end
					end
					for _, info in pairs(perSp) do
						local entry = ensure(info.id)
						local pct = (info.w / totalW) * 100
						local dup = false
						for _, ex in ipairs(entry.spawns) do
							if ex.kind == "wild" and ex.map == tostring(mapId) and math.abs((ex.pct or 0) - pct) < 0.5 and ex.min == info.min then
								dup = true break
							end
						end
						if not dup then
							table.insert(entry.spawns, {
								kind = "wild",
								map = tostring(mapId),
								zone = zoneKey,
								title = tostring(md.title or mapId) .. (zoneKey and (" [Zone " .. tostring(zoneKey) .. "]") or ""),
								pct = pct,
								min = info.min,
								max = info.max,
								hasGrass = hasGrass,
							})
						end
					end
				end
				indexList(md.encounters, nil)
				if type(md.tables) == "table" then
					for zk, zlist in pairs(md.tables) do
						indexList(zlist, tostring(zk))
					end
				end
			end
		end
	end

	-- 2. Scan Raids
	if Mod.Raids and type(Mod.Raids.list) == "table" then
		for rId, r in pairs(Mod.Raids.list) do
			if type(r) == "table" then
				local sp = r.species or r.boss or rId
				local entry = ensure(sp)
				table.insert(entry.spawns, { kind = "raid", map = tostring(rId), title = "Raid: " .. tostring(r.name or rId), pct = 100, min = tonumber(r.level) or 0, max = tonumber(r.level) or 0, hasGrass = false })
			end
		end
	end

	-- 3. Sort each species' spawns: wild grass highest % first, then other wild, then raid
	for _, entry in pairs(idx) do
		table.sort(entry.spawns, function(a, b)
			if a.kind ~= b.kind then return a.kind == "wild" end
			if a.hasGrass ~= b.hasGrass then return a.hasGrass end
			return (a.pct or 0) > (b.pct or 0)
		end)
	end

	Finder.index = idx
	return idx
end

function Finder.lookup(query: string)
	local q = string.gsub(tostring(query or ""), "^%s*(.-)%s*$", "%1"):lower()
	if #q == 0 then return nil end
	local idx = Finder.buildIndex()
	local speciesTbl = (Mod.Data and Mod.Data.Species) or {}

	local exact, matches = nil, {}
	for spId, spData in pairs(speciesTbl) do
		local idL = tostring(spId):lower()
		local nameStr = tostring((type(spData) == "table" and spData.name) or spId)
		local nameL = nameStr:lower()
		if idL == q or nameL == q then
			exact = { id = tostring(spId), name = nameStr, types = (type(spData) == "table" and spData.types) or {} }
			break
		elseif idL:find(q, 1, true) or nameL:find(q, 1, true) then
			table.insert(matches, { id = tostring(spId), name = nameStr, types = (type(spData) == "table" and spData.types) or {} })
		end
	end

	local chosen = exact
	if not chosen and #matches > 0 then
		table.sort(matches, function(a, b)
			local aHas = idx[a.id:lower()] and #idx[a.id:lower()].spawns > 0
			local bHas = idx[b.id:lower()] and #idx[b.id:lower()].spawns > 0
			if aHas ~= bHas then return aHas end
			return #a.name < #b.name
		end)
		chosen = matches[1]
	end
	if not chosen then return nil end

	local entry = idx[chosen.id:lower()]
	local spawns = (entry and entry.spawns) or {}
	local others = {}
	for i = 2, math.min(#matches, 5) do table.insert(others, matches[i].name) end
	return { id = chosen.id, name = chosen.name, types = chosen.types, spawns = spawns, others = others }
end

function Finder.findGrassTile(mapName: string, zoneKey: string?)
	local md = getMapEntry(mapName)
	if not md then return 5, 5 end
	if type(md.grass) == "string" then
		local w, h = tonumber(md.w) or 0, tonumber(md.h) or 0
		local fallbackX, fallbackY = nil, nil
		for y = 0, h - 1 do
			for x = 0, w - 1 do
				local i = y * w + x + 1
				if string.sub(md.grass, i, i) == "1" then
					local isSolid = (type(md.solid) == "string" and string.sub(md.solid, i, i) == "1")
					if not isSolid then
						if not fallbackX then fallbackX, fallbackY = x, y end
						if not zoneKey or (type(md.zones) == "string" and string.sub(md.zones, i, i) == zoneKey) then
							return x, y
						end
					end
				end
			end
		end
		if fallbackX then return fallbackX, fallbackY end
	end
	if md.spawn and md.spawn.x and md.spawn.y then return tonumber(md.spawn.x), tonumber(md.spawn.y) end
	return math.floor((tonumber(md.w) or 10) / 2), math.floor((tonumber(md.h) or 10) / 2)
end

function Finder.warpToBestSpawn(query: string)
	local res = Finder.lookup(query)
	if not res then return false, "Aniemon not found: " .. tostring(query) end
	local bestWild = nil
	for _, s in ipairs(res.spawns) do
		if s.kind == "wild" then bestWild = s break end
	end
	if not bestWild then
		if res.spawns[1] and res.spawns[1].kind == "raid" then
			return false, res.name .. " is Raid-only (" .. res.spawns[1].title .. ")"
		end
		return false, res.name .. " has no wild grass spawn (Starter / Evo / Boss)"
	end
	local gx, gy = Finder.findGrassTile(bestWild.map, bestWild.zone)
	if warpToMap(bestWild.map, gx, gy, "down") then
		return true, string.format("Warped → %s (%.0f%% · Lv.%d-%d)", bestWild.title, bestWild.pct, bestWild.min, bestWild.max)
	end
	return false, "Warp failed to " .. tostring(bestWild.map)
end

function Quest.stepWildGrass(zoneKey: string?)
	local G = Mod.Save and Mod.Save.G
	if not G or G.inBattle or not Mod.Overworld or not Mod.Overworld.state then return end
	if Mod.Overworld.isLocked and Mod.Overworld.isLocked() then return end
	local st = Mod.Overworld.state
	local m = st.map
	local pl = st.player
	if not m or not pl then return end

	-- Check if we are already standing on a valid grass tile (matching zoneKey if specified)
	local onGrass = false
	if type(m.grass) == "string" then
		local idx = (pl.y or 0) * (m.w or 0) + (pl.x or 0) + 1
		if string.sub(m.grass, idx, idx) == "1" then
			if not zoneKey or (type(m.zones) == "string" and string.sub(m.zones, idx, idx) == zoneKey) then
				onGrass = true
			end
		end
	end

	-- Only reposition if not already on a valid grass tile (avoids map reload & rubberbanding!)
	if not onGrass then
		local gx, gy = Finder.findGrassTile(st.mapName, zoneKey)
		if gx and gy then
			pcall(Mod.Overworld.load, st.mapName, gx, gy, "down")
			return
		end
	end

	-- Directly trigger the game's real grass encounter handler (handles zone tables + BatalhaVerificada.wild!)
	if Mod.Overworld.handlers and type(Mod.Overworld.handlers.grass) == "function" then
		task.spawn(function()
			pcall(Mod.Overworld.handlers.grass, m)
		end)
	end
end

local function useXpItemsOnSlot(slotIdx: number)
	local G = Mod.Save and Mod.Save.G
	local rf = Rem.SaveFolder and Rem.SaveFolder:FindFirstChild("UsarItemXP")
	if not G or not rf or type(G.party) ~= "table" or type(G.bag) ~= "table" then return 0 end
	local mon = G.party[slotIdx]
	if not mon or not mon.uid then return 0 end
	local used = 0
	for _, itemId in ipairs({ "xp_nivel", "xp_gg", "xp_g", "xp_m", "xp_p" }) do
		if (tonumber(G.bag[itemId]) or 0) > 0 then
			local ok = pcall(function() return rf:InvokeServer(mon.uid, itemId, HttpService:GenerateGUID(false), 1) end)
			if ok then used += 1 end
		end
	end
	return used
end

local notifyToast: ((string, Color3?) -> ())? = nil
local COL_GREEN = Color3.fromRGB(34, 197, 94)
local COL_AMBER = Color3.fromRGB(245, 158, 11)
local COL_RED = Color3.fromRGB(239, 68, 68)
local COL_CYAN = Color3.fromRGB(56, 189, 248)

local function raidStep(manualTrigger: boolean?)
	if not Mod.RaidScreen or not Mod.RaidScreen.call then
		if manualTrigger and notifyToast then notifyToast("RaidScreen module not loaded", COL_RED) end
		return
	end
	local G = Mod.Save and Mod.Save.G
	if not G or type(G.party) ~= "table" or #G.party == 0 then
		if manualTrigger and notifyToast then notifyToast("Party not loaded yet", COL_AMBER) end
		return
	end
	-- Ensure RaidScreen event listener is active so AA_RaidEv ("begin") launches RaidBattle
	if not Mod.RaidScreen._listening and type(Mod.RaidScreen.listen) == "function" then
		pcall(Mod.RaidScreen.listen, G)
	end

	-- Pick highest-level living Aniemon in party (fallback to highest-level overall)
	local bestSlot, bestMon, bestLv = 1, G.party[1], (G.party[1] and tonumber(G.party[1].level)) or 0
	for i, m in ipairs(G.party) do
		local lv = tonumber(m and m.level) or 0
		if lv > bestLv then
			bestSlot, bestMon, bestLv = i, m, lv
		end
	end

	local raidObj = (Mod.Raids and type(Mod.Raids.get) == "function") and Mod.Raids.get(cfg.raidId) or nil
	local raidName = (raidObj and raidObj.name) or tostring(cfg.raidId)
	local diff = tostring(cfg.raidDiff or "easy")
	if raidObj and raidObj.diffs and not raidObj.diffs[diff] then
		diff = "easy"
	end
	local minLv = (raidObj and Mod.Raids and type(Mod.Raids.minLevel) == "function" and Mod.Raids.minLevel(raidObj, diff)) or 50

	if bestLv < minLv then
		local msg = string.format("Need Lv.%d+ for %s (%s) · Best: %s Lv.%d", minLv, raidName, diff, getMonName(bestMon), bestLv)
		setHUD("AUTO RAID ⏸ Lv " .. minLv .. "+ Required", msg)
		if manualTrigger or State.lastRaidErr ~= msg then
			State.lastRaidErr = msg
			if notifyToast then notifyToast(msg, COL_AMBER) end
		end
		return
	end

	-- Sync save when raid has a requireFlag or before starting so server sees current level/flags
	if Mod.Save and type(Mod.Save.request) == "function" then
		pcall(Mod.Save.request, G, true)
	end

	local st = Mod.RaidScreen.call("state")
	if type(st) ~= "table" or not st.ok then
		local errMsg = (type(st) == "table" and st.err) or "Raid server didn't answer."
		setHUD("AUTO RAID ⚠ " .. tostring(errMsg), "Retrying shortly...")
		if manualTrigger or State.lastRaidErr ~= errMsg then
			State.lastRaidErr = errMsg
			if notifyToast then notifyToast("Raid: " .. tostring(errMsg), COL_RED) end
		end
		return
	end
	if st.enabled == false then
		local errMsg = "Raids aren't enabled on this server right now."
		setHUD("AUTO RAID ⏸ Disabled", errMsg)
		if manualTrigger or State.lastRaidErr ~= errMsg then
			State.lastRaidErr = errMsg
			if notifyToast then notifyToast(errMsg, COL_AMBER) end
		end
		return
	end

	-- Easy mode: use "solo" directly (same action as RaidScreen's SOLO button!)
	if diff ~= "hard" then
		-- If stuck in a stale solo party, leave it first so "solo" starts cleanly
		if st.party and (not Mod.RaidScreen.party or not Mod.RaidScreen.party.members or #Mod.RaidScreen.party.members <= 1) then
			pcall(Mod.RaidScreen.call, "leave")
			task.wait(0.2)
		end
		local res = Mod.RaidScreen.call("solo", cfg.raidId, bestSlot, diff)
		if type(res) == "table" and res.ok then
			State.lastRaidErr = nil
			setHUD("AUTO RAID ▶ " .. raidName .. " (Solo)", string.format("Entering %s with #%d %s Lv.%d...", diff, bestSlot, getMonName(bestMon), bestLv))
			if manualTrigger and notifyToast then notifyToast("Starting " .. raidName .. " Solo Raid!", COL_GREEN) end
		else
			local errMsg = (type(res) == "table" and res.err) or "Couldn't start solo raid."
			local subMsg = string.format("%s (%s) · Slot #%d Lv.%d", raidName, diff, bestSlot, bestLv)
			if string.find(string.lower(tostring(errMsg)), "busy", 1, true) then
				subMsg = "Server raid flag stuck — rejoin game once to clear!"
			end
			setHUD("AUTO RAID ⚠ " .. tostring(errMsg), subMsg)
			if manualTrigger or State.lastRaidErr ~= errMsg then
				State.lastRaidErr = errMsg
				if notifyToast then notifyToast("Raid: " .. tostring(errMsg), COL_AMBER) end
			end
		end
		return
	end

	-- Hard mode: requires 4 players (create party, pick strongest mon, start when 4/4 ready)
	local party = Mod.RaidScreen.party
	if not st.party then
		local cRes = Mod.RaidScreen.call("create", cfg.raidId, diff)
		if type(cRes) == "table" and cRes.ok then
			pcall(Mod.RaidScreen.call, "pick", bestSlot)
			State.lastRaidErr = nil
			setHUD("AUTO RAID (HARD) ▶ Party Created", "Waiting for 4 players (1/4) to join " .. raidName .. "...")
			if manualTrigger and notifyToast then notifyToast("Created Hard Raid party (needs 4 players)", COL_CYAN) end
		else
			local errMsg = (type(cRes) == "table" and cRes.err) or "Couldn't create raid party."
			setHUD("AUTO RAID ⚠ " .. tostring(errMsg), raidName .. " (Hard)")
			if manualTrigger or State.lastRaidErr ~= errMsg then
				State.lastRaidErr = errMsg
				if notifyToast then notifyToast("Raid: " .. tostring(errMsg), COL_AMBER) end
			end
		end
	else
		local members = (party and party.members) or {}
		local nMem = #members
		local allReady = nMem >= 4
		if allReady then
			for _, m in ipairs(members) do
				if not m.ready then allReady = false break end
			end
		end
		if allReady then
			local sRes = Mod.RaidScreen.call("start")
			if type(sRes) == "table" and sRes.ok then
				State.lastRaidErr = nil
				setHUD("AUTO RAID (HARD) ▶ Starting!", raidName .. " · 4/4 Ready")
			else
				local errMsg = (type(sRes) == "table" and sRes.err) or "Couldn't start party raid."
				setHUD("AUTO RAID ⚠ " .. tostring(errMsg), raidName .. " (Hard)")
			end
		else
			setHUD("AUTO RAID (HARD) ⏸ Waiting (" .. nMem .. "/4)", "Hard raids require 4 ready players · Use Easy for Solo!")
			if manualTrigger and notifyToast then notifyToast("Hard raid needs 4 players (" .. nMem .. "/4 in party). Switch to Easy for Solo!", COL_AMBER) end
		end
	end
end

-- ============================================================================
-- HOOKS (Formulas + BattleUI + Fast Battle)
-- ============================================================================
local function isInRaidSimulation(): boolean
	if LocalPlayer:GetAttribute("AA_InRaid") == true then return true end
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	local aa = pg and pg:FindFirstChild("AventuraAnime")
	local canvas = aa and aa:FindFirstChild("Canvas")
	local battle = canvas and canvas:FindFirstChild("Battle")
	return (battle and battle:FindFirstChild("RaidHUD") ~= nil) or false
end

local function installHooks()
	if Mod.Formulas then
		if not State.orig.catch and Mod.Formulas.catch then
			State.orig.catch = Mod.Formulas.catch
			Mod.Formulas.catch = function(a1, a2, a3, a4, a5)
				if cfg.catch100 then return 4, true end
				return State.orig.catch(a1, a2, a3, a4, a5)
			end
		end
		if not State.orig.flee and Mod.Formulas.flee then
			State.orig.flee = Mod.Formulas.flee
			Mod.Formulas.flee = function(a1, a2, a3)
				if cfg.flee100 or cfg.shinyHuntFlee then return true end
				return State.orig.flee(a1, a2, a3)
			end
		end
		if not State.orig.accStageMul and Mod.Formulas.accStageMul then
			State.orig.accStageMul = Mod.Formulas.accStageMul
			Mod.Formulas.accStageMul = function(a1)
				-- Never override accuracy in Raids (server runs deterministic lockstep simulation)
				if cfg.accuracy100 and not isInRaidSimulation() then return 99 end
				return State.orig.accStageMul(a1)
			end
		end
		if not State.orig.damage and Mod.Formulas.damage then
			State.orig.damage = Mod.Formulas.damage
			Mod.Formulas.damage = function(atkB, defB, move, opts)
				-- Never override damage/crit in Raids (prevents client-server lockstep desync & freeze!)
				if isInRaidSimulation() then
					return State.orig.damage(atkB, defB, move, opts)
				end
				local o = opts
				local atkIsP = atkB and atkB.mon and isPlayerMon(atkB.mon)
				local defIsP = defB and defB.mon and isPlayerMon(defB.mon)
				if cfg.alwaysCrit and atkIsP then
					o = table.clone(opts or {})
					o.critAdd = 3; o.noCrit = false
				end
				local dmg, crit, eff = State.orig.damage(atkB, defB, move, o)
				if atkIsP and cfg.dmgMult ~= 1 and type(dmg) == "number" and dmg > 0 then
					dmg = math.max(1, math.floor(dmg * math.clamp(tonumber(cfg.dmgMult) or 1, 1, 1000000)))
				elseif defIsP and not atkIsP and cfg.enemyDmgMult ~= 1 and type(dmg) == "number" then
					dmg = math.max(0, math.floor(dmg * cfg.enemyDmgMult))
				end
				return dmg, crit, eff
			end
		end
	end

	if Mod.BattleUI then
		if not State.orig.ChooseAction and Mod.BattleUI.ChooseAction then
			State.orig.ChooseAction = Mod.BattleUI.ChooseAction
			Mod.BattleUI.ChooseAction = function(self, playerMon, bag, ctx)
				if cfg.geniusAI then
					local ok, action = pcall(AI.decideAction, self, playerMon, bag, ctx)
					if ok and type(action) == "table" then
						task.wait(math.max(0.03, tonumber(cfg.thinkDelay) or 0.12))
						return action
					elseif not ok then
						warn("[X-HUB Aniemon] ChooseAction AI error: " .. tostring(action))
					end
				end
				return State.orig.ChooseAction(self, playerMon, bag, ctx)
			end
		end
		if not State.orig.moveMenu and Mod.BattleUI._moveMenu then
			State.orig.moveMenu = Mod.BattleUI._moveMenu
			Mod.BattleUI._moveMenu = function(self, mon, blocked)
				if cfg.geniusAI and mon then
					local foeMon = self and self.boxes and self.boxes.foe and self.boxes.foe.mon
					local ok, best = pcall(AI.bestMoveFor, mon, foeMon, blocked)
					if ok and best and best.slot then
						task.wait(math.max(0.03, tonumber(cfg.thinkDelay) or 0.12))
						return best.slot
					end
				end
				return State.orig.moveMenu(self, mon, blocked)
			end
		end
		if not State.orig.ChooseSwitch and Mod.BattleUI.ChooseSwitch then
			State.orig.ChooseSwitch = Mod.BattleUI.ChooseSwitch
			Mod.BattleUI.ChooseSwitch = function(self, party, forced, currentIdx)
				if cfg.geniusAI and cfg.autoSwitchOnFaint then
					local foeMon = self and self.boxes and self.boxes.foe and self.boxes.foe.mon
					local swIdx, _, reason = AI.bestSwitchFor(party, currentIdx, foeMon)
					if swIdx then
						setHUD("FAINT SWITCH ▶ #" .. swIdx, reason)
						task.wait(0.1)
						return swIdx
					end
				end
				return State.orig.ChooseSwitch(self, party, forced, currentIdx)
			end
		end
		if not State.orig.AskYesNo and Mod.BattleUI.AskYesNo then
			State.orig.AskYesNo = Mod.BattleUI.AskYesNo
			Mod.BattleUI.AskYesNo = function(self, prompt, ...)
				if cfg.geniusAI then
					task.wait(0.05)
					return false
				end
				return State.orig.AskYesNo(self, prompt, ...)
			end
		end
		if not State.orig.LearnMove and Mod.BattleUI.LearnMove then
			State.orig.LearnMove = Mod.BattleUI.LearnMove
			Mod.BattleUI.LearnMove = function(self, mon, newMoveId, opts)
				if cfg.autoLearnBestMove and not (opts and opts.relearn) then
					local ok, slot = pcall(AI.pickMoveToForget, mon, newMoveId)
					if ok then task.wait(0.1) return slot end
				end
				return State.orig.LearnMove(self, mon, newMoveId, opts)
			end
		end
		if not State.orig.ChooseMoveToForget and Mod.BattleUI.ChooseMoveToForget then
			State.orig.ChooseMoveToForget = Mod.BattleUI.ChooseMoveToForget
			Mod.BattleUI.ChooseMoveToForget = function(self, mon, newMoveId)
				if cfg.autoLearnBestMove then
					local ok, slot = pcall(AI.pickMoveToForget, mon, newMoveId)
					if ok then task.wait(0.1) return slot end
				end
				return State.orig.ChooseMoveToForget(self, mon, newMoveId)
			end
		end
	end

	if Mod.DuoBattleUI then
		if type(Mod.DuoBattleUI.ChooseTarget) == "function" and not State.orig.duoChooseTarget then
			State.orig.duoChooseTarget = Mod.DuoBattleUI.ChooseTarget
			Mod.DuoBattleUI.ChooseTarget = function(self, side, slot, candidates, ...)
				if cfg.geniusAI then
					task.wait(math.max(0.03, tonumber(cfg.thinkDelay) or 0.12))
					-- Pick first living candidate index (1..#candidates)
					if type(candidates) == "table" and #candidates > 0 then
						for i, c in ipairs(candidates) do
							if c then return i end
						end
					end
					return 1
				end
				return State.orig.duoChooseTarget(self, side, slot, candidates, ...)
			end
		end
		if type(Mod.DuoBattleUI.AskYesNo) == "function" and not State.orig.duoAskYesNo then
			State.orig.duoAskYesNo = Mod.DuoBattleUI.AskYesNo
			Mod.DuoBattleUI.AskYesNo = function(self, prompt, ...)
				if cfg.geniusAI then
					task.wait(0.05)
					return false
				end
				return State.orig.duoAskYesNo(self, prompt, ...)
			end
		end
	end

	-- Hook RaidUI's shared metatable method table (u62) so Genius AI fights instantly in Raid Battles
	if Mod.RaidUI and type(Mod.RaidUI.new) == "function" then
		local okR, rInst = pcall(Mod.RaidUI.new, {}, { mine = 1, slots = { {}, {}, {}, {} }, raid = {}, diff = {} })
		local rMt = okR and type(rInst) == "table" and getmetatable(rInst)
		local rIdx = rMt and type(rMt.__index) == "function" and debug and debug.getupvalue and select(2, pcall(debug.getupvalue, rMt.__index, 1))
		if type(rIdx) == "table" then
			State.raidUIMethods = rIdx
			if type(rIdx.ChooseAction) == "function" and not State.orig.raidChooseAction then
				State.orig.raidChooseAction = rIdx.ChooseAction
				rIdx.ChooseAction = function(self, playerMon, bag, ctx)
					if cfg.geniusAI and playerMon then
						local bossMon, targetObj = nil, nil
						local ds = self and self.ctx and self.ctx.duoState
						pcall(function()
							local foes = ds and ds.slots and ds.slots("foe")
							bossMon = foes and foes[1] and foes[1].b and foes[1].b.mon
						end)
						local blocked = (type(ctx) == "table" and ctx.blocked) or nil
						local ok, best = pcall(AI.bestMoveFor, playerMon, bossMon, blocked)
						local slot = (ok and best and best.slot) or 1
						pcall(function()
							if ds and ds.targetOptions and self.spec and self.spec.mine then
								local mySlot = ds.slots("player")[self.spec.mine]
								local mv = playerMon.moves and playerMon.moves[slot]
								local mData = mv and Mod.Data and Mod.Data.Moves and Mod.Data.Moves[mv.id]
								if mySlot and mData then
									local opts, defT = ds.targetOptions(mySlot, mData)
									targetObj = defT or (opts and opts[1]) or nil
								end
							end
						end)
						self.lastMove = slot
						setHUD("RAID AI ▶ " .. tostring((best and best.name) or ("Move #" .. slot)), bossMon and ("vs " .. getMonName(bossMon)) or "Raid Boss")
						task.wait(math.max(0.05, tonumber(cfg.thinkDelay) or 0.12))
						return { kind = "fight", slot = slot, target = targetObj }
					end
					return State.orig.raidChooseAction(self, playerMon, bag, ctx)
				end
			end
			if type(rIdx.ChooseTarget) == "function" and not State.orig.raidChooseTarget then
				State.orig.raidChooseTarget = rIdx.ChooseTarget
				rIdx.ChooseTarget = function(self, candidates, ...)
					if cfg.geniusAI then
						task.wait(0.04)
						if type(candidates) == "table" and candidates[1] ~= nil then
							return candidates[1]
						end
						return { kind = "foe", side = "foe", slot = 1 }
					end
					return State.orig.raidChooseTarget(self, candidates, ...)
				end
			end
			if type(rIdx.AskYesNo) == "function" and not State.orig.raidAskYesNo then
				State.orig.raidAskYesNo = rIdx.AskYesNo
				rIdx.AskYesNo = function(self, ...)
					if cfg.geniusAI then task.wait(0.04) return false end
					return State.orig.raidAskYesNo(self, ...)
				end
			end
		end
	end

	if Mod.BattleMenus and type(Mod.BattleMenus.actions) == "function" and not State.orig.bmActions then
		State.orig.bmActions = Mod.BattleMenus.actions
		Mod.BattleMenus.actions = function(labels, defaultIdx, opts)
			if cfg.geniusAI and type(labels) == "table" and labels[1] == "FIGHT" then
				task.wait(math.max(0.03, tonumber(cfg.thinkDelay) or 0.12))
				return 1
			end
			return State.orig.bmActions(labels, defaultIdx, opts)
		end
	end
	if Mod.BattleMenus and type(Mod.BattleMenus.moves) == "function" and not State.orig.bmMoves then
		State.orig.bmMoves = Mod.BattleMenus.moves
		Mod.BattleMenus.moves = function(mon, blocked, foeTypes, lastMove, extra)
			if cfg.geniusAI and mon then
				local ok, best = pcall(AI.bestMoveFor, mon, nil, blocked)
				if ok and best and best.slot then
					task.wait(math.max(0.03, tonumber(cfg.thinkDelay) or 0.12))
					return best.slot
				end
			end
			return State.orig.bmMoves(mon, blocked, foeTypes, lastMove, extra)
		end
	end

	-- Also hook BattlePanels.learnMove & Prancha.learnMove so direct calls (level-up, XP candy, evolution) never bypass Auto Learn
	if Mod.BattlePanels and type(Mod.BattlePanels.learnMove) == "function" and not State.orig.bpLearnMove then
		State.orig.bpLearnMove = Mod.BattlePanels.learnMove
		Mod.BattlePanels.learnMove = function(ui, mon, newMoveId, opts)
			if cfg.autoLearnBestMove and not (opts and opts.relearn) then
				local ok, slot = pcall(AI.pickMoveToForget, mon, newMoveId)
				if ok then task.wait(0.1) return slot end
			end
			return State.orig.bpLearnMove(ui, mon, newMoveId, opts)
		end
	end
	if Mod.Prancha and type(Mod.Prancha.learnMove) == "function" and not State.orig.pranchaLearnMove then
		State.orig.pranchaLearnMove = Mod.Prancha.learnMove
		Mod.Prancha.learnMove = function(mon, newMoveId, opts)
			if cfg.autoLearnBestMove and not (opts and opts.relearn) then
				local ok, slot = pcall(AI.pickMoveToForget, mon, newMoveId)
				if ok then task.wait(0.1) return slot end
			end
			return State.orig.pranchaLearnMove(mon, newMoveId, opts)
		end
	end

	if Mod.Dialog and type(Mod.Dialog.yesNo) == "function" and not State.orig.dialogYesNo then
		State.orig.dialogYesNo = Mod.Dialog.yesNo
		Mod.Dialog.yesNo = function(prompt, ...)
			local G = Mod.Save and Mod.Save.G
			if G and G.inBattle and cfg.geniusAI then
				task.wait(0.05)
				return false
			end
			if cfg.autoQuest and G and not G.inBattle and not isGameMenuOpen() then
				task.wait(0.08)
				return true
			end
			return State.orig.dialogYesNo(prompt, ...)
		end
	end

	if Mod.SkillAnim and type(Mod.SkillAnim.play) == "function" and not State.orig.skillPlay then
		State.orig.skillPlay = Mod.SkillAnim.play
		Mod.SkillAnim.play = function(...)
			if cfg.fastBattle then return end
			return State.orig.skillPlay(...)
		end
	end

	-- Auto-skip RaidChest ("CONTINUE" / "EXTRA CHEST") screen when Auto Raid is ON (loot is already granted server-side!)
	if Mod.RaidChest and type(Mod.RaidChest.run) == "function" and not State.orig.raidChestRun then
		State.orig.raidChestRun = Mod.RaidChest.run
		Mod.RaidChest.run = function(a1, a2, a3, ...)
			if cfg.autoRaid then
				if Mod.RaidScene and type(Mod.RaidScene.stopLoops) == "function" then
					pcall(Mod.RaidScene.stopLoops, 0)
				end
				local info = (type(a1) == "table" and a1.drop) and a1 or ((type(a2) == "table" and a2.drop) and a2 or nil)
				local dropTxt = "Raid reward claimed!"
				local isRare = false
				if info and type(info.drop) == "table" and info.drop.item then
					local itId = tostring(info.drop.item)
					local itData = Mod.Data and Mod.Data.Items and Mod.Data.Items[itId]
					local itName = (itData and (itData.name or itData.nome)) or itId
					local qty = tonumber(info.drop.qty) or 1
					local coins = tonumber(info.money) or 0
					isRare = info.drop.rare == true
					dropTxt = string.format("%s%s x%d%s", isRare and "[RARE] " or "", itName, qty, coins > 0 and ("  +" .. coins .. " coins") or "")
				end
				setHUD("AUTO RAID ▶ Chest Claimed!", dropTxt)
				if notifyToast then notifyToast("Raid Drop: " .. dropTxt, isRare and COL_AMBER or COL_GREEN) end
				task.wait(0.15)
				return
			end
			return State.orig.raidChestRun(a1, a2, a3, ...)
		end
	end

	-- Auto-Complete All Minigames (Resin Bubbles, CorteSelo, Minigames48: tag/surf/cura, Minigames49: pilar)
	if Mod.ResinaMinigame and type(Mod.ResinaMinigame.play) == "function" and not State.orig.resinaPlay then
		State.orig.resinaPlay = Mod.ResinaMinigame.play
		Mod.ResinaMinigame.play = function(...)
			if cfg.autoMinigames then
				setHUD("AUTO MINIGAME ▶ Resin Bubbles", "Auto-caught golden Yarukiman Resin!")
				task.wait(0.15)
				return true
			end
			return State.orig.resinaPlay(...)
		end
	end

	local function hookMiniMethod(modTbl, key, origKey, label, ret2)
		if not modTbl or type(modTbl[key]) ~= "function" or State.orig[origKey] then return end
		State.orig[origKey] = modTbl[key]
		modTbl[key] = function(...)
			if cfg.autoMinigames then
				setHUD("AUTO MINIGAME ▶ " .. label, "Auto-completed minigame!")
				task.wait(0.15)
				if ret2 ~= nil then return true, ret2 end
				return true
			end
			return State.orig[origKey](...)
		end
	end

	hookMiniMethod(Mod.CorteSelo, "jogar", "corteJogar", "Seal Cut (CorteSelo)")
	hookMiniMethod(Mod.Canhao, "jogar", "canhaoJogar", "Kukaku Reishi Cannon")
	hookMiniMethod(Mod.Minigames48, "tag", "m48Tag", "Hueco Mundo Tag")
	hookMiniMethod(Mod.Minigames48, "surf", "m48Surf", "Dune Surf")
	hookMiniMethod(Mod.Minigames48, "cura", "m48Cura", "Heal Minigame")
	hookMiniMethod(Mod.Minigames49, "pilar", "m49Pilar", "Pillar Minigame", 1)

	-- Soul Society Stealth (Furtividade), Sakura Petals (Petalas), and Dangai Cleaner (Limpador) immunity
	if Mod.Furtividade and type(Mod.Furtividade.escondido) == "function" and not State.orig.furtEscondido then
		State.orig.furtEscondido = Mod.Furtividade.escondido
		Mod.Furtividade.escondido = function(self, ...)
			if cfg.autoMinigames then return true end
			return State.orig.furtEscondido(self, ...)
		end
	end
	if Mod.Furtividade and type(Mod.Furtividade.pegarAgora) == "function" and not State.orig.furtPegar then
		State.orig.furtPegar = Mod.Furtividade.pegarAgora
		Mod.Furtividade.pegarAgora = function(self, ...)
			if cfg.autoMinigames then return end
			return State.orig.furtPegar(self, ...)
		end
	end
	if Mod.Petalas and type(Mod.Petalas.abrigado) == "function" and not State.orig.petalasAbrigado then
		State.orig.petalasAbrigado = Mod.Petalas.abrigado
		Mod.Petalas.abrigado = function(self, ...)
			if cfg.autoMinigames then return true end
			return State.orig.petalasAbrigado(self, ...)
		end
	end
	if Mod.Limpador and type(Mod.Limpador._pegar) == "function" and not State.orig.limpadorPegar then
		State.orig.limpadorPegar = Mod.Limpador._pegar
		Mod.Limpador._pegar = function(self, ...)
			if cfg.autoMinigames then return end
			return State.orig.limpadorPegar(self, ...)
		end
	end
end

local function restoreHooks()
	if Mod.Formulas then
		if State.orig.catch then Mod.Formulas.catch = State.orig.catch end
		if State.orig.flee then Mod.Formulas.flee = State.orig.flee end
		if State.orig.accStageMul then Mod.Formulas.accStageMul = State.orig.accStageMul end
		if State.orig.damage then Mod.Formulas.damage = State.orig.damage end
	end
	if Mod.BattleUI then
		if State.orig.ChooseAction then Mod.BattleUI.ChooseAction = State.orig.ChooseAction end
		if State.orig.moveMenu then Mod.BattleUI._moveMenu = State.orig.moveMenu end
		if State.orig.ChooseSwitch then Mod.BattleUI.ChooseSwitch = State.orig.ChooseSwitch end
		if State.orig.AskYesNo then Mod.BattleUI.AskYesNo = State.orig.AskYesNo end
		if State.orig.LearnMove then Mod.BattleUI.LearnMove = State.orig.LearnMove end
		if State.orig.ChooseMoveToForget then Mod.BattleUI.ChooseMoveToForget = State.orig.ChooseMoveToForget end
	end
	if Mod.DuoBattleUI then
		if State.orig.duoChooseTarget then Mod.DuoBattleUI.ChooseTarget = State.orig.duoChooseTarget end
		if State.orig.duoAskYesNo then Mod.DuoBattleUI.AskYesNo = State.orig.duoAskYesNo end
	end
	if type(State.raidUIMethods) == "table" then
		if State.orig.raidChooseAction then State.raidUIMethods.ChooseAction = State.orig.raidChooseAction end
		if State.orig.raidChooseTarget then State.raidUIMethods.ChooseTarget = State.orig.raidChooseTarget end
		if State.orig.raidAskYesNo then State.raidUIMethods.AskYesNo = State.orig.raidAskYesNo end
	end
	if Mod.BattleMenus then
		if State.orig.bmActions then Mod.BattleMenus.actions = State.orig.bmActions end
		if State.orig.bmMoves then Mod.BattleMenus.moves = State.orig.bmMoves end
	end
	if Mod.BattlePanels and State.orig.bpLearnMove then Mod.BattlePanels.learnMove = State.orig.bpLearnMove end
	if Mod.Prancha and State.orig.pranchaLearnMove then Mod.Prancha.learnMove = State.orig.pranchaLearnMove end
	if Mod.Dialog and State.orig.dialogYesNo then Mod.Dialog.yesNo = State.orig.dialogYesNo end
	if Mod.SkillAnim and State.orig.skillPlay then Mod.SkillAnim.play = State.orig.skillPlay end
	if Mod.RaidChest and State.orig.raidChestRun then Mod.RaidChest.run = State.orig.raidChestRun end
	if Mod.ResinaMinigame and State.orig.resinaPlay then Mod.ResinaMinigame.play = State.orig.resinaPlay end
	if Mod.CorteSelo and State.orig.corteJogar then Mod.CorteSelo.jogar = State.orig.corteJogar end
	if Mod.Canhao and State.orig.canhaoJogar then Mod.Canhao.jogar = State.orig.canhaoJogar end
	if Mod.Furtividade then
		if State.orig.furtEscondido then Mod.Furtividade.escondido = State.orig.furtEscondido end
		if State.orig.furtPegar then Mod.Furtividade.pegarAgora = State.orig.furtPegar end
	end
	if Mod.Petalas and State.orig.petalasAbrigado then Mod.Petalas.abrigado = State.orig.petalasAbrigado end
	if Mod.Limpador and State.orig.limpadorPegar then Mod.Limpador._pegar = State.orig.limpadorPegar end
	if Mod.Minigames48 then
		if State.orig.m48Tag then Mod.Minigames48.tag = State.orig.m48Tag end
		if State.orig.m48Surf then Mod.Minigames48.surf = State.orig.m48Surf end
		if State.orig.m48Cura then Mod.Minigames48.cura = State.orig.m48Cura end
	end
	if Mod.Minigames49 and State.orig.m49Pilar then Mod.Minigames49.pilar = State.orig.m49Pilar end
end

-- ============================================================================
-- EXACT ANIME PIXEL LEGEND X-HUB UI ENGINE
-- ============================================================================
local THEME = {
	Bg = Color3.fromRGB(14, 14, 19),
	Sidebar = Color3.fromRGB(16, 16, 22),
	Header = Color3.fromRGB(19, 19, 26),
	Card = Color3.fromRGB(22, 22, 28),
	CardHover = Color3.fromRGB(29, 29, 37),
	Input = Color3.fromRGB(12, 12, 17),
	Border = Color3.fromRGB(36, 36, 48),
	BorderHi = Color3.fromRGB(54, 54, 70),
	Text = Color3.fromRGB(244, 244, 246),
	Muted = Color3.fromRGB(154, 154, 166),
	Accent = Color3.fromRGB(46, 229, 157),
	AccentBright = Color3.fromRGB(92, 240, 184),
	AccentDark = Color3.fromRGB(6, 24, 16),
	AccentBg = Color3.fromRGB(17, 42, 36),
	AccentBorder = Color3.fromRGB(36, 118, 86),
	Cyan = Color3.fromRGB(56, 189, 248),
	Green = Color3.fromRGB(46, 229, 157),
	Amber = Color3.fromRGB(245, 158, 11),
	Red = Color3.fromRGB(239, 68, 68),
	ToggleOff = Color3.fromRGB(42, 42, 56),
}

local function mk(cls: string, props: { [string]: any }, parent: Instance?): any
	local inst: any = Instance.new(cls)
	for k, v in pairs(props) do inst[k] = v end
	if parent then inst.Parent = parent end
	return inst
end
local function corner(p: Instance, r: number) mk("UICorner", { CornerRadius = UDim.new(0, r) }, p) end
local function stroke(p: Instance, col: Color3, th: number)
	return mk("UIStroke", { Color = col, Thickness = th, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, p)
end
local function tw(inst: Instance, dur: number, props: { [string]: any })
	pcall(function() TweenService:Create(inst, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play() end)
end

local function buildXLogo(parent: Instance, sizePx: number, pos: UDim2): Frame
	local box: Frame = mk("Frame", {
		Size = UDim2.fromOffset(sizePx, sizePx), Position = pos,
		BackgroundColor3 = Color3.fromRGB(10, 12, 16), BorderSizePixel = 0, ClipsDescendants = true,
	}, parent)
	corner(box, math.max(7, math.floor(sizePx * 0.28)))
	mk("UIGradient", { Rotation = 135, Color = ColorSequence.new(Color3.fromRGB(18, 22, 30), Color3.fromRGB(9, 10, 14)) }, box)
	local ring = stroke(box, Color3.new(1, 1, 1), 1.8)
	mk("UIGradient", { Rotation = 45, Color = ColorSequence.new(THEME.Accent, THEME.Cyan) }, ring)

	local innerDim = math.floor(sizePx * 0.56)
	local diamond = mk("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(innerDim, innerDim), Rotation = 45, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1,
	}, box)
	corner(diamond, math.max(3, math.floor(sizePx * 0.09)))
	local dStroke = mk("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 0.68, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, diamond)
	mk("UIGradient", { Rotation = 45, Color = ColorSequence.new(THEME.Accent, THEME.Cyan) }, dStroke)

	local backBlade = mk("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(math.max(3, math.floor(sizePx * 0.14)), math.floor(sizePx * 0.68)), Rotation = 36,
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 2,
	}, box)
	corner(backBlade, 2)
	mk("UIGradient", { Rotation = 90, Color = ColorSequence.new(THEME.Cyan, THEME.Accent) }, backBlade)

	local frontW = math.max(4, math.floor(sizePx * 0.17))
	local frontH = math.floor(sizePx * 0.72)
	local cutout = mk("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(frontW + 4, frontH - 2), Rotation = -36,
		BackgroundColor3 = Color3.fromRGB(10, 12, 16), BorderSizePixel = 0, ZIndex = 3,
	}, box)
	corner(cutout, 3)

	local frontBlade = mk("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(frontW, frontH), Rotation = -36,
		BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 4,
	}, box)
	corner(frontBlade, 2)
	mk("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(218, 252, 238)),
			ColorSequenceKeypoint.new(1, THEME.Accent),
		}),
	}, frontBlade)
	return box
end

local hubGui: ScreenGui = mk("ScreenGui", { Name = "XHubAniemonUI", ResetOnSpawn = false, DisplayOrder = 9999, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, uiRoot)
local toggleGui: ScreenGui = mk("ScreenGui", { Name = "XHubAniemonToggle", ResetOnSpawn = false, DisplayOrder = 10001, IgnoreGuiInset = true, Enabled = false }, uiRoot)
local toastGui: ScreenGui = mk("ScreenGui", { Name = "XHubAniemonToasts", ResetOnSpawn = false, DisplayOrder = 10002, IgnoreGuiInset = true }, uiRoot)

local toastStack = mk("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16), Size = UDim2.fromOffset(290, 220), BackgroundTransparency = 1 }, toastGui)
mk("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right, Padding = UDim.new(0, 6) }, toastStack)

local function toast(msg: string, col: Color3?)
	local card = mk("Frame", { Size = UDim2.fromOffset(280, 36), BackgroundColor3 = THEME.Card, BorderSizePixel = 0 }, toastStack)
	corner(card, 9); stroke(card, col or THEME.Accent, 1.2)
	mk("TextLabel", { Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1, Text = msg, TextColor3 = THEME.Text, Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, card)
	task.delay(2.4, function() if card.Parent then card:Destroy() end end)
end
notifyToast = toast

-- Top-center Tactical HUD (APL Obsidian + Mint)
local hud = mk("Frame", { Size = UDim2.fromOffset(450, 50), Position = UDim2.new(0.5, -225, 0, 10), BackgroundColor3 = THEME.Bg, BackgroundTransparency = 0.06, Visible = cfg.tacticalHUD }, hubGui)
corner(hud, 12); stroke(hud, THEME.AccentBorder, 1.3)
State.ui.hudFrame = hud
State.ui.hudTitle = mk("TextLabel", { Size = UDim2.new(1, -20, 0, 20), Position = UDim2.fromOffset(12, 5), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = THEME.Accent, TextXAlignment = Enum.TextXAlignment.Left, Text = "X-HUB GENIUS AI  ·  Ready" }, hud)
State.ui.hudSub = mk("TextLabel", { Size = UDim2.new(1, -20, 0, 17), Position = UDim2.fromOffset(12, 26), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = THEME.Muted, TextXAlignment = Enum.TextXAlignment.Left, Text = "Simulating exact damage, effectiveness, speed & switch counters" }, hud)

-- Main APL-style Window
local win = mk("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(680, 456), BackgroundColor3 = THEME.Bg, BorderSizePixel = 0, Active = true, Draggable = true,
}, hubGui)
corner(win, 14); stroke(win, THEME.BorderHi, 1.2)
local winScale: UIScale = mk("UIScale", { Scale = 1 }, win)

-- Header (Exact APL Top Bar)
local header = mk("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = THEME.Header, BorderSizePixel = 0 }, win)
corner(header, 14)
mk("Frame", { Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -14), BackgroundColor3 = THEME.Header, BorderSizePixel = 0 }, header)
mk("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = THEME.Border, BorderSizePixel = 0 }, header)
buildXLogo(header, 28, UDim2.fromOffset(14, 10))
mk("TextLabel", { Size = UDim2.fromOffset(168, 22), Position = UDim2.fromOffset(50, 13), BackgroundTransparency = 1, Text = "X-HUB — Aniemon", TextColor3 = THEME.Text, Font = Enum.Font.GothamBold, TextSize = 14.5, TextXAlignment = Enum.TextXAlignment.Left }, header)

local verBadge = mk("Frame", { Size = UDim2.fromOffset(54, 20), Position = UDim2.fromOffset(196, 14), BackgroundColor3 = THEME.AccentBg, BorderSizePixel = 0 }, header)
corner(verBadge, 6); stroke(verBadge, THEME.AccentBorder, 1)
mk("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "v1.2.7", TextColor3 = THEME.Accent, Font = Enum.Font.Code, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Center }, verBadge)

local activePill = mk("Frame", { Size = UDim2.fromOffset(76, 22), Position = UDim2.new(1, -124, 0.5, -11), BackgroundColor3 = THEME.AccentBg, BorderSizePixel = 0 }, header)
corner(activePill, 11); stroke(activePill, THEME.AccentBorder, 1)
local activeDot = mk("Frame", { Size = UDim2.fromOffset(6, 6), Position = UDim2.new(0, 10, 0.5, -3), BackgroundColor3 = THEME.Accent, BorderSizePixel = 0 }, activePill)
corner(activeDot, 3)
mk("TextLabel", { Size = UDim2.new(1, -22, 1, 0), Position = UDim2.fromOffset(20, 0), BackgroundTransparency = 1, Text = "ACTIVE", TextColor3 = THEME.Accent, Font = Enum.Font.Code, TextSize = 10.5, TextXAlignment = Enum.TextXAlignment.Left }, activePill)

local minBtn: TextButton = mk("TextButton", {
	Size = UDim2.fromOffset(30, 26), Position = UDim2.new(1, -40, 0.5, -13),
	BackgroundColor3 = THEME.Card, Text = "–", TextColor3 = THEME.Muted, Font = Enum.Font.GothamBold, TextSize = 14, AutoButtonColor = false, BorderSizePixel = 0,
}, header)
corner(minBtn, 7); stroke(minBtn, THEME.Border, 1)
trackConn(minBtn.MouseEnter:Connect(function() tw(minBtn, 0.12, { BackgroundColor3 = THEME.CardHover }); minBtn.TextColor3 = THEME.Text end))
trackConn(minBtn.MouseLeave:Connect(function() tw(minBtn, 0.12, { BackgroundColor3 = THEME.Card }); minBtn.TextColor3 = THEME.Muted end))

-- Sidebar (Exact APL Left Rail)
local sidebar = mk("Frame", { Size = UDim2.new(0, 168, 1, -48), Position = UDim2.fromOffset(0, 48), BackgroundColor3 = THEME.Sidebar, BorderSizePixel = 0 }, win)
corner(sidebar, 14)
mk("Frame", { Size = UDim2.new(0, 14, 1, 0), Position = UDim2.new(1, -14, 0, 0), BackgroundColor3 = THEME.Sidebar, BorderSizePixel = 0 }, sidebar)
mk("Frame", { Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, 0), BackgroundColor3 = THEME.Sidebar, BorderSizePixel = 0 }, sidebar)
mk("Frame", { Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), BackgroundColor3 = THEME.Border, BorderSizePixel = 0 }, sidebar)

local navScroll = mk("Frame", { Size = UDim2.new(1, -16, 1, -46), Position = UDim2.fromOffset(8, 10), BackgroundTransparency = 1 }, sidebar)
mk("UIListLayout", { Padding = UDim.new(0, 4) }, navScroll)
mk("TextLabel", { Size = UDim2.new(1, -16, 0, 20), Position = UDim2.new(0, 8, 1, -28), BackgroundTransparency = 1, Text = "Toggle: RightShift", TextColor3 = THEME.Muted, Font = Enum.Font.Code, TextSize = 10.5 }, sidebar)

-- Floating 44x44 Draggable X-HUB Logo Toggle Button (Exact APL Style)
local toggleBtn: TextButton = mk("TextButton", {
	Name = "MinimizeButton", Size = UDim2.fromOffset(44, 44), Position = UDim2.new(0.5, -22, 0, 12),
	BackgroundTransparency = 1, Text = "", AutoButtonColor = false, BorderSizePixel = 0, Active = true,
}, toggleGui)
local pillScale: UIScale = mk("UIScale", { Scale = 1 }, toggleBtn)
buildXLogo(toggleBtn, 44, UDim2.fromOffset(0, 0))
trackConn(toggleBtn.MouseEnter:Connect(function() tw(pillScale, 0.12, { Scale = 1.08 }) end))
trackConn(toggleBtn.MouseLeave:Connect(function() tw(pillScale, 0.12, { Scale = 1 }) end))

local pillDragging, pillDragged = false, false
local pillDragStart, pillStartPos = Vector2.zero, toggleBtn.Position
trackConn(toggleBtn.InputBegan:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		pillDragging = true
		pillDragged = false
		pillDragStart = Vector2.new(inp.Position.X, inp.Position.Y)
		pillStartPos = toggleBtn.Position
	end
end))
trackConn(UserInputService.InputChanged:Connect(function(inp)
	if not pillDragging then return end
	if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
		local delta = Vector2.new(inp.Position.X, inp.Position.Y) - pillDragStart
		if delta.Magnitude > 6 then
			pillDragged = true
			local cam = workspace.CurrentCamera
			local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
			local absX = math.clamp(pillStartPos.X.Scale * vp.X + pillStartPos.X.Offset + delta.X, 4, vp.X - 48)
			local absY = math.clamp(pillStartPos.Y.Scale * vp.Y + pillStartPos.Y.Offset + delta.Y, 4, vp.Y - 48)
			toggleBtn.Position = UDim2.fromOffset(math.floor(absX + 0.5), math.floor(absY + 0.5))
		end
	end
end))
trackConn(UserInputService.InputEnded:Connect(function(inp)
	if pillDragging and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
		pillDragging = false
	end
end))

local hubVisible = true
local function setHubVisible(show: boolean)
	hubVisible = show
	if show then
		toggleGui.Enabled = false; win.Visible = true
		winScale.Scale = 0.93; tw(winScale, 0.16, { Scale = 1 })
	else
		tw(winScale, 0.12, { Scale = 0.93 })
		task.delay(0.13, function()
			if not hubVisible then
				win.Visible = false; toggleGui.Enabled = true
				pillScale.Scale = 0.85; tw(pillScale, 0.16, { Scale = 1 })
			end
		end)
	end
end

trackConn(minBtn.MouseButton1Click:Connect(function() setHubVisible(false) end))
trackConn(toggleBtn.MouseButton1Click:Connect(function()
	if not pillDragged then setHubVisible(true) end
end))
trackConn(UserInputService.InputBegan:Connect(function(i, gp)
	if not gp and i.UserInputType == Enum.UserInputType.Keyboard and i.KeyCode == Enum.KeyCode.RightShift then
		if UserInputService:GetFocusedTextBox() == nil then setHubVisible(not hubVisible) end
	end
end))

-- APL UI Kit Components
local kit = { pages = {}, navBtns = {}, ordN = 0 }
local function nextOrd() kit.ordN += 1 return kit.ordN end

function kit.tab(name: string)
	local page: ScrollingFrame = mk("ScrollingFrame", {
		Size = UDim2.new(1, -184, 1, -62), Position = UDim2.fromOffset(176, 56),
		BackgroundTransparency = 1, ScrollBarThickness = 4, ScrollBarImageColor3 = THEME.BorderHi,
		AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0), Visible = false,
	}, win)
	mk("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, page)
	mk("UIPadding", { PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 10) }, page)

	local nb: TextButton = mk("TextButton", {
		Size = UDim2.new(1, 0, 0, 35), BackgroundColor3 = THEME.Sidebar, Text = "", AutoButtonColor = false, BorderSizePixel = 0,
	}, navScroll)
	corner(nb, 8)
	local nbStroke = stroke(nb, THEME.Sidebar, 1)
	local bar = mk("Frame", { Size = UDim2.new(0, 3, 0, 18), Position = UDim2.new(0, 0, 0.5, -9), BackgroundColor3 = THEME.Accent, BorderSizePixel = 0, Visible = false }, nb)
	corner(bar, 2)
	local lbl = mk("TextLabel", { Size = UDim2.new(1, -18, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1, Text = name, TextColor3 = THEME.Muted, Font = Enum.Font.GothamBold, TextSize = 12.5, TextXAlignment = Enum.TextXAlignment.Left }, nb)

	trackConn(nb.MouseEnter:Connect(function()
		if not page.Visible then tw(nb, 0.1, { BackgroundColor3 = THEME.Card }); lbl.TextColor3 = THEME.Text end
	end))
	trackConn(nb.MouseLeave:Connect(function()
		if not page.Visible then tw(nb, 0.1, { BackgroundColor3 = THEME.Sidebar }); lbl.TextColor3 = THEME.Muted end
	end))
	trackConn(nb.MouseButton1Click:Connect(function()
		for k, p in pairs(kit.pages) do p.Visible = (k == name) end
		for k, info in pairs(kit.navBtns) do
			local on = (k == name)
			tw(info.btn, 0.12, { BackgroundColor3 = on and THEME.AccentBg or THEME.Sidebar })
			tw(info.stroke, 0.12, { Color = on and THEME.AccentBorder or THEME.Sidebar })
			info.lbl.TextColor3 = on and THEME.Accent or THEME.Muted
			info.bar.Visible = on
		end
	end))
	kit.pages[name] = page
	kit.navBtns[name] = { btn = nb, lbl = lbl, bar = bar, stroke = nbStroke }
	return page
end

function kit.section(page: ScrollingFrame, title: string)
	mk("TextLabel", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = string.upper(title), TextColor3 = THEME.Accent, Font = Enum.Font.Code, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = nextOrd() }, page)
end

function kit.toggle(page: ScrollingFrame, title: string, desc: string, key: string, cb: ((boolean) -> ())?)
	local isInitOn = cfg[key] == true
	local card: TextButton = mk("TextButton", { Size = UDim2.new(1, 0, 0, 50), BackgroundColor3 = THEME.Card, Text = "", AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = nextOrd() }, page)
	corner(card, 10)
	local cardStroke = stroke(card, isInitOn and THEME.AccentBorder or THEME.Border, 1)
	mk("TextLabel", { Size = UDim2.new(1, -76, 0, 17), Position = UDim2.fromOffset(14, 7), BackgroundTransparency = 1, Text = title, TextColor3 = THEME.Text, Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, card)
	mk("TextLabel", { Size = UDim2.new(1, -76, 0, 15), Position = UDim2.fromOffset(14, 26), BackgroundTransparency = 1, Text = desc, TextColor3 = THEME.Muted, Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, card)

	local track = mk("Frame", { Size = UDim2.fromOffset(42, 22), Position = UDim2.new(1, -56, 0.5, -11), BackgroundColor3 = isInitOn and THEME.Accent or THEME.ToggleOff, BorderSizePixel = 0 }, card)
	corner(track, 11)
	local knob = mk("Frame", { Size = UDim2.fromOffset(16, 16), Position = isInitOn and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3), BackgroundColor3 = isInitOn and THEME.AccentDark or Color3.new(1, 1, 1), BorderSizePixel = 0 }, track)
	corner(knob, 8)

	trackConn(card.MouseEnter:Connect(function() tw(card, 0.12, { BackgroundColor3 = THEME.CardHover }) end))
	trackConn(card.MouseLeave:Connect(function() tw(card, 0.12, { BackgroundColor3 = THEME.Card }) end))
	trackConn(card.MouseButton1Click:Connect(function()
		cfg[key] = not cfg[key]
		saveHubConfig()
		local on = cfg[key] == true
		tw(cardStroke, 0.14, { Color = on and THEME.AccentBorder or THEME.Border })
		tw(track, 0.14, { BackgroundColor3 = on and THEME.Accent or THEME.ToggleOff })
		tw(knob, 0.14, { Position = on and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3), BackgroundColor3 = on and THEME.AccentDark or Color3.new(1, 1, 1) })
		if cb then pcall(cb, on) end
	end))
end

function kit.segmented(page: ScrollingFrame, title: string, desc: string, opts: { { t: string, v: any } }, key: string, cb: ((any) -> ())?)
	local card = mk("Frame", { Size = UDim2.new(1, 0, 0, 76), BackgroundColor3 = THEME.Card, BorderSizePixel = 0, LayoutOrder = nextOrd() }, page)
	corner(card, 10); stroke(card, THEME.Border, 1)
	mk("TextLabel", { Size = UDim2.new(1, -28, 0, 17), Position = UDim2.fromOffset(14, 6), BackgroundTransparency = 1, Text = title, TextColor3 = THEME.Text, Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left }, card)
	mk("TextLabel", { Size = UDim2.new(1, -28, 0, 14), Position = UDim2.fromOffset(14, 23), BackgroundTransparency = 1, Text = desc, TextColor3 = THEME.Muted, Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left }, card)

	local bar = mk("Frame", { Size = UDim2.new(1, -28, 0, 26), Position = UDim2.new(0, 14, 1, -33), BackgroundColor3 = THEME.Input, BorderSizePixel = 0 }, card)
	corner(bar, 8); stroke(bar, THEME.Border, 1)
	mk("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3), PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3) }, bar)
	mk("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4) }, bar)

	local btns = {}
	local n = math.max(1, #opts)
	for _, opt in ipairs(opts) do
		local isSel = (cfg[key] == opt.v)
		local b: TextButton = mk("TextButton", {
			Size = UDim2.new(1 / n, -((n - 1) * 4) / n, 1, 0),
			BackgroundColor3 = isSel and THEME.Accent or THEME.Input,
			Text = opt.t, TextColor3 = isSel and THEME.AccentDark or THEME.Muted,
			Font = Enum.Font.GothamBold, TextSize = 11, AutoButtonColor = false, BorderSizePixel = 0,
		}, bar)
		corner(b, 6)
		table.insert(btns, { opt = opt, btn = b })
		trackConn(b.MouseButton1Click:Connect(function()
			cfg[key] = opt.v
			saveHubConfig()
			for _, it in ipairs(btns) do
				local on = (it.opt.v == cfg[key])
				tw(it.btn, 0.12, { BackgroundColor3 = on and THEME.Accent or THEME.Input })
				it.btn.TextColor3 = on and THEME.AccentDark or THEME.Muted
			end
			if cb then pcall(cb, opt.v) end
		end))
	end
end

function kit.input(page: ScrollingFrame, title: string, desc: string, placeholder: string, key: string, onCommit: ((string) -> ())?)
	local card = mk("Frame", { Size = UDim2.new(1, 0, 0, 68), BackgroundColor3 = THEME.Card, BorderSizePixel = 0, LayoutOrder = nextOrd() }, page)
	corner(card, 10); stroke(card, THEME.Border, 1)
	mk("TextLabel", { Size = UDim2.new(1, -28, 0, 16), Position = UDim2.fromOffset(14, 6), BackgroundTransparency = 1, Text = title, TextColor3 = THEME.Text, Font = Enum.Font.GothamBold, TextSize = 12.5, TextXAlignment = Enum.TextXAlignment.Left }, card)
	mk("TextLabel", { Size = UDim2.new(1, -28, 0, 13), Position = UDim2.fromOffset(14, 21), BackgroundTransparency = 1, Text = desc, TextColor3 = THEME.Muted, Font = Enum.Font.Gotham, TextSize = 10.5, TextXAlignment = Enum.TextXAlignment.Left }, card)
	local tb: TextBox = mk("TextBox", {
		Size = UDim2.new(1, -28, 0, 24), Position = UDim2.new(0, 14, 1, -30),
		BackgroundColor3 = THEME.Input, Text = tostring(cfg[key] or ""), PlaceholderText = placeholder,
		TextColor3 = THEME.Text, PlaceholderColor3 = THEME.Muted, Font = Enum.Font.Code, TextSize = 11.5, ClearTextOnFocus = false, BorderSizePixel = 0,
	}, card)
	corner(tb, 6); stroke(tb, THEME.Border, 1)
	trackConn(tb.FocusLost:Connect(function()
		if onCommit then pcall(onCommit, tb.Text) else cfg[key] = tb.Text end
		saveHubConfig()
	end))
	return tb
end

function kit.button(page: ScrollingFrame, title: string, desc: string, btnText: string, accent: Color3?, cb: (TextButton) -> ())
	local card = mk("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = THEME.Card, BorderSizePixel = 0, LayoutOrder = nextOrd() }, page)
	corner(card, 10); stroke(card, THEME.Border, 1)
	mk("TextLabel", { Size = UDim2.new(1, -138, 0, 17), Position = UDim2.fromOffset(14, 6), BackgroundTransparency = 1, Text = title, TextColor3 = THEME.Text, Font = Enum.Font.GothamBold, TextSize = 12.5, TextXAlignment = Enum.TextXAlignment.Left }, card)
	mk("TextLabel", { Size = UDim2.new(1, -138, 0, 14), Position = UDim2.fromOffset(14, 25), BackgroundTransparency = 1, Text = desc, TextColor3 = THEME.Muted, Font = Enum.Font.Gotham, TextSize = 10.5, TextXAlignment = Enum.TextXAlignment.Left }, card)
	local bgCol = accent or THEME.Accent
	local isBright = (bgCol == THEME.Accent or bgCol == THEME.Green or bgCol == THEME.Cyan or bgCol == THEME.Amber)
	local b: TextButton = mk("TextButton", {
		Size = UDim2.fromOffset(116, 28), Position = UDim2.new(1, -128, 0.5, -14),
		BackgroundColor3 = bgCol, Text = btnText, TextColor3 = isBright and THEME.AccentDark or THEME.Text,
		Font = Enum.Font.GothamBold, TextSize = 11.5, AutoButtonColor = false, BorderSizePixel = 0,
	}, card)
	corner(b, 7)
	if bgCol == THEME.CardHover then stroke(b, THEME.BorderHi, 1) end
	trackConn(b.MouseButton1Click:Connect(function() pcall(cb, b) end))
	return b
end

-- ============================================================================
-- POPULATE ALL 6 TABS
-- ============================================================================
local tAI = kit.tab("Genius AI")
local tMods = kit.tab("Combat Mods")
local tWild = kit.tab("Wild & Quest")
local tRaid = kit.tab("Raids & Bosses")
local tParty = kit.tab("Party & Bag")
local tWorld = kit.tab("World & Misc")

-- 1. Genius AI
kit.section(tAI, "Tactical Battle Engine")
kit.toggle(tAI, "Enable Genius Battle AI", "Exact damage sim, STAB, effectiveness, speed & 1-Hit KO", "geniusAI")
kit.toggle(tAI, "Show Live Tactical HUD", "Top-center banner showing live AI move & damage math", "tacticalHUD", function(on)
	if State.ui.hudFrame then State.ui.hudFrame.Visible = on end
end)
kit.toggle(tAI, "Smart Counter-Switch", "Switches when walled (<=0.5x) or facing lethal KO", "smartSwitch")
kit.toggle(tAI, "Smart In-Battle Auto Heal", "Uses best potion when HP <= 35% & enemy threatens KO", "smartHeal")
kit.toggle(tAI, "Smart Switch on Faint", "Automatically sends out strongest counter bench Aniemon", "autoSwitchOnFaint")
kit.toggle(tAI, "Genius Auto Learn Best Skills", "Analyzes Atk/SpA, STAB, Power & Priority to auto-learn/skip moves", "autoLearnBestMove")
kit.toggle(tAI, "Fast Battle / Skip Skill Animations", "Skips SkillAnim & sets instant battle dialog speed", "fastBattle")
kit.segmented(tAI, "AI Think Speed", "Delay before Genius AI submits each turn", {
	{ t = "0.05s", v = 0.05 }, { t = "0.12s", v = 0.12 }, { t = "0.40s", v = 0.40 }, { t = "0.90s", v = 0.90 },
}, "thinkDelay")

-- 2. Combat Mods (with up to 1,000,000x Damage Multiplier!)
kit.section(tMods, "Formula Overrides")
kit.toggle(tMods, "100% Catch Rate", "Any orb catches on 4 shakes guaranteed (Formulas.catch)", "catch100")
kit.toggle(tMods, "100% Instant Flee", "Never fail escaping wild encounters (Formulas.flee)", "flee100")
kit.toggle(tMods, "Always Critical Hit", "Forces 1.5x critical hits on all player moves", "alwaysCrit")
kit.toggle(tMods, "100% Accuracy", "Overrides accuracy stage multiplier to never miss", "accuracy100")

local dmgInputBox: TextBox? = nil
kit.segmented(tMods, "Player Damage Multiplier Presets", "Instant presets up to 1,000,000x damage", {
	{ t = "1x", v = 1 }, { t = "10x", v = 10 }, { t = "100x", v = 100 }, { t = "10,000x", v = 10000 }, { t = "1,000,000x", v = 1000000 },
}, "dmgMult", function(v)
	if dmgInputBox then dmgInputBox.Text = tostring(v) end
	toast("Damage Multiplier set to " .. tostring(v) .. "x", THEME.Green)
end)
dmgInputBox = kit.input(tMods, "Custom Damage Multiplier (1 – 1,000,000)", "Type any multiplier up to 1000000 and press Enter", "1 to 1000000", "dmgMult", function(txt)
	local n = math.clamp(math.floor(tonumber(txt) or 1), 1, 1000000)
	cfg.dmgMult = n
	if dmgInputBox then dmgInputBox.Text = tostring(n) end
	toast("Damage Multiplier: " .. tostring(n) .. "x", THEME.Green)
end)

kit.segmented(tMods, "Incoming Enemy Damage", "Reduce or nullify enemy damage in solo battles", {
	{ t = "100%", v = 1 }, { t = "50%", v = 0.5 }, { t = "10%", v = 0.1 }, { t = "God (0%)", v = 0 },
}, "enemyDmgMult")

-- 3. Wild, Shiny & Quest
kit.section(tWild, "Auto Quest")
local qCard = mk("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = THEME.Card, BorderSizePixel = 0, LayoutOrder = nextOrd() }, tWild)
corner(qCard, 10); stroke(qCard, THEME.Border, 1)
State.ui.questLbl = mk("TextLabel", { Size = UDim2.new(1, -24, 1, -8), Position = UDim2.fromOffset(12, 4), BackgroundTransparency = 1, Text = "Quest: Loading...", TextColor3 = THEME.Cyan, Font = Enum.Font.GothamBold, TextSize = 11.5, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true }, qCard)

kit.toggle(tWild, "Enable Auto Quest", "Auto-travels to ObjectiveHUD target, talks & fights with Genius AI", "autoQuest")
kit.toggle(tWild, "Auto Complete Minigames", "Auto-wins Resin Bubbles, Seal Cut, Tag, Surf, Heal & Pillar", "autoMinigames")
kit.segmented(tWild, "Auto Quest Travel Mode", "Choose whether your character walks or teleports to quests", {
	{ t = "Teleport", v = "Teleport" }, { t = "Walk", v = "Walk" },
}, "questMode")
kit.toggle(tWild, "Auto Skip Dialog & Cutscenes", "Instant text speed + auto-advances story dialog", "autoSkipDialog", function(on)
	if Mod.Dialog then Mod.Dialog.speed = on and 9999 or 45 end
end)
kit.button(tWild, "Teleport to Current Quest Target", "Warps directly to your active ObjectiveHUD NPC or map", "Teleport Now", THEME.Accent, function()
	local ok, msg = Quest.teleportToTarget()
	toast(msg, ok and THEME.Green or THEME.Amber)
end)

kit.section(tWild, "Aniemon Finder & Auto-Hunter")
local spawnCard = mk("Frame", { Size = UDim2.new(1, 0, 0, 76), BackgroundColor3 = THEME.Card, BorderSizePixel = 0, LayoutOrder = nextOrd() }, tWild)
corner(spawnCard, 10); stroke(spawnCard, THEME.Border, 1)
State.ui.spawnLbl = mk("TextLabel", { Size = UDim2.new(1, -24, 1, -10), Position = UDim2.fromOffset(12, 5), BackgroundTransparency = 1, Text = "Type an Aniemon name below to see where it spawns!", TextColor3 = THEME.Cyan, Font = Enum.Font.Code, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true }, spawnCard)

local function updateSpawnCard(query: string)
	if not State.ui.spawnLbl then return end
	local q = string.gsub(tostring(query or ""), "^%s*(.-)%s*$", "%1")
	if #q == 0 then
		State.ui.spawnLbl.TextColor3 = THEME.Muted
		State.ui.spawnLbl.Text = "Type any Aniemon name below (e.g. gojo, luffy, noelle, kisame) to see all spawn maps & rates!"
		return
	end
	local res = Finder.lookup(q)
	if not res then
		State.ui.spawnLbl.TextColor3 = THEME.Red
		State.ui.spawnLbl.Text = "No Aniemon matching '" .. q .. "' found in Data.Species."
		return
	end
	local typeStr = (#res.types > 0) and (" [" .. table.concat(res.types, "/") .. "]") or ""
	local lines = { res.name .. typeStr .. " (" .. res.id .. ")" }
	if #res.spawns == 0 then
		State.ui.spawnLbl.TextColor3 = THEME.Amber
		table.insert(lines, "No wild grass spawn (Starter / Evolution / Special Boss)")
	else
		State.ui.spawnLbl.TextColor3 = THEME.Green
		for i = 1, math.min(#res.spawns, 3) do
			local s = res.spawns[i]
			if s.kind == "wild" then
				table.insert(lines, string.format("%s %s (%s) · %.0f%% · Lv.%d-%d", i == 1 and "★" or "•", s.title, s.map, s.pct, s.min, s.max))
			else
				table.insert(lines, "• " .. s.title)
			end
		end
	end
	if #res.others > 0 and #lines < 4 then
		table.insert(lines, "Also matched: " .. table.concat(res.others, ", "))
	end
	State.ui.spawnLbl.Text = table.concat(lines, "\n")
end

local targetTb = kit.input(tWild, "Target Aniemon Finder / Sniper", "Shows exact spawn maps & rates + auto-catches when found", "e.g. gojo, noelle, tsuyu, kisame", "targetSpecies", function(txt)
	cfg.targetSpecies = txt
	updateSpawnCard(txt)
end)
trackConn(targetTb:GetPropertyChangedSignal("Text"):Connect(function()
	cfg.targetSpecies = targetTb.Text
	updateSpawnCard(targetTb.Text)
end))
updateSpawnCard(cfg.targetSpecies)

kit.button(tWild, "Warp to Selected Aniemon Spawn", "Teleports directly onto grass at the highest-% spawn map", "Warp to Mon", THEME.Green, function()
	local ok, msg = Finder.warpToBestSpawn(cfg.targetSpecies)
	toast(msg, ok and THEME.Green or THEME.Amber)
end)
kit.toggle(tWild, "Auto-Hunt Selected Aniemon", "Auto-warps to best spawn, farms grass, flees non-targets & catches target", "autoHuntTarget")
kit.toggle(tWild, "Auto Wild Farm (Current Zone)", "Auto-steps on grass, fights with Genius AI & auto-heals", "autoWildFarm")
kit.toggle(tWild, "Auto-Catch Shiny Aniemons", "Throws best orb + sends Webhook when Shiny spawns", "autoCatchShiny")
kit.toggle(tWild, "Auto-Catch Alpha Aniemons", "Throws best orb + sends Webhook when Alpha spawns", "autoCatchAlpha")
kit.toggle(tWild, "Shiny Hunt Auto-Flee", "Instantly flees non-Shiny / non-Alpha / non-target wilds", "shinyHuntFlee")
kit.toggle(tWild, "Infinite Repel", "Disables random wild encounters while exploring", "infiniteRepel")

-- 4. Raids & Bosses
kit.section(tRaid, "Multiplayer Raids (AA_Raid)")
local function unlockAllRaids(silent: boolean?): number
	local G = Mod.Save and Mod.Save.G
	if not G or not Mod.Raids or type(Mod.Raids.list) ~= "table" then
		if not silent then toast("Raids / Save module not available", THEME.Red) end
		return 0
	end
	G.flags = G.flags or {}
	local newly, total = 0, 0
	for _, r in pairs(Mod.Raids.list) do
		if type(r) == "table" then
			total += 1
			local changed = false
			if type(r.unlockFlag) == "string" and not G.flags[r.unlockFlag] then
				G.flags[r.unlockFlag] = true
				changed = true
			end
			if type(r.requireFlag) == "string" and not G.flags[r.requireFlag] then
				G.flags[r.requireFlag] = true
				changed = true
			end
			if changed then newly += 1 end
		end
	end
	if not G.flags.lua_garganta_cv then
		G.flags.lua_garganta_cv = true
	end
	if newly > 0 or not silent then
		pcall(function()
			if Mod.Save and type(Mod.Save.request) == "function" then
				Mod.Save.request(G, true)
			end
		end)
		pcall(function()
			if Mod.ObjectiveHUD and type(Mod.ObjectiveHUD.refresh) == "function" then
				Mod.ObjectiveHUD.refresh(G)
			end
		end)
	end
	if not silent then
		if newly > 0 then
			toast("Unlocked " .. newly .. " raid(s)! (" .. total .. " total synced)", THEME.Green)
		else
			toast("All " .. total .. " raids already unlocked & synced!", THEME.Cyan)
		end
	end
	return newly
end

local raidOpts = {}
if Mod.Raids and type(Mod.Raids.list) == "table" then
	local order = { "ulquiorra", "dio", "itachi", "lua_yoriichi", "lua_michikatsu" }
	local seen = {}
	for _, id in ipairs(order) do
		local r = Mod.Raids.list[id]
		if r then
			seen[id] = true
			local ml = (type(Mod.Raids.minLevel) == "function" and Mod.Raids.minLevel(r, "easy")) or 50
			table.insert(raidOpts, { t = tostring(r.name or id) .. " (" .. ml .. "+)", v = id })
		end
	end
	for id, r in pairs(Mod.Raids.list) do
		if not seen[id] and type(r) == "table" then
			local ml = (type(Mod.Raids.minLevel) == "function" and Mod.Raids.minLevel(r, "easy")) or 50
			table.insert(raidOpts, { t = tostring(r.name or id) .. " (" .. ml .. "+)", v = id })
		end
	end
end
if #raidOpts == 0 then raidOpts = { { t = "Ulquiorra (50+)", v = "ulquiorra" }, { t = "DIO (70+)", v = "dio" }, { t = "Itachi (75+)", v = "itachi" } } end
kit.segmented(tRaid, "Raid Target", "Select which Raid boss to farm (min Aniemon level shown)", raidOpts, "raidId")
kit.segmented(tRaid, "Raid Difficulty", "Easy (Solo + AI allies) or Hard (4 real players required)", { { t = "Easy (Solo)", v = "easy" }, { t = "Hard (4P)", v = "hard" } }, "raidDiff")
kit.toggle(tRaid, "Auto Raid Farm", "Auto-starts Solo raid with your strongest Aniemon, fights & loops rewards", "autoRaid", function(on)
	State.lastRaidErr = nil
	if on then
		State.lastRaidTick = 0
		task.spawn(function() raidStep(true) end)
	end
end)
kit.toggle(tRaid, "Auto Unlock All Raids", "Auto-unlocks Ulquiorra, DIO, Itachi, Yoriichi & Kokushibo in Raid Machine & syncs to server", "autoUnlockRaids", function(on)
	if on then unlockAllRaids(false) end
end)
kit.button(tRaid, "Unlock All Raids Now", "Instantly unlocks all 5 Raid rifts in Raid Machine (min Lv still applies)", "Unlock All", THEME.Green, function()
	unlockAllRaids(false)
end)
kit.button(tRaid, "Start Raid Now", "Immediately starts selected raid (shows exact error if Lv too low)", "Start Raid", THEME.Green, function()
	if cfg.autoUnlockRaids then unlockAllRaids(true) end
	task.spawn(function() raidStep(true) end)
end)
kit.button(tRaid, "Open Raid Machine Anywhere", "Opens the official Raid Machine UI without walking to Hub", "Open Machine", THEME.Accent, function()
	if Mod.RaidScreen and type(Mod.RaidScreen.machine) == "function" and Mod.Save and Mod.Save.G then
		if cfg.autoUnlockRaids then unlockAllRaids(true) end
		task.spawn(function() pcall(Mod.RaidScreen.machine, Mod.Save.G) end)
	else
		toast("RaidScreen not available", THEME.Red)
	end
end)
kit.button(tRaid, "Check Live Raid Pity", "Fetches your current raid drop pity from AA_Raid", "Check Pity", THEME.Cyan, function()
	if Mod.RaidScreen and Mod.RaidScreen.call then
		local res = Mod.RaidScreen.call("pity", cfg.raidId)
		toast((type(res) == "table" and res.ok) and ("Pity: " .. HttpService:JSONEncode(res.pity or {})) or "Pity unavailable", THEME.Cyan)
	end
end)

-- 5. Party & Bag
kit.section(tParty, "PC Storage Box, Coin Store & Healing")
kit.button(tParty, "Open PC Box (Anywhere)", "Opens the Aniemon PC Storage Box from any map and auto-saves changes", "Open Box", THEME.Cyan, function()
	local G = Mod.Save and Mod.Save.G
	if not G or not Mod.BoxPC or type(Mod.BoxPC.open) ~= "function" then
		toast("PC Box module not available", THEME.Red)
		return
	end
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	local aa = pg and pg:FindFirstChild("AventuraAnime")
	local canvas = aa and aa:FindFirstChild("Canvas")
	local battleLayer = canvas and canvas:FindFirstChild("Battle")
	if battleLayer and battleLayer:FindFirstChild("Batalha") then
		toast("Finish battle before opening PC Box!", THEME.Amber)
		return
	end
	local menuLayer = canvas and canvas:FindFirstChild("Menu")
	if State.boxOpen or (menuLayer and menuLayer:FindFirstChild("BoxPC")) then
		toast("PC Box is already open!", THEME.Amber)
		return
	end
	G.box = G.box or {}
	State.boxOpen = true
	setHubVisible(false)
	toast("Opening PC Box...", THEME.Cyan)
	task.spawn(function()
		local st = Mod.Overworld and Mod.Overworld.state
		if st then st.lock = (st.lock or 0) + 1 end
		pcall(function()
			if Mod.StoreClient and type(Mod.StoreClient.pcLegends) == "function" then
				Mod.StoreClient.pcLegends()
			end
		end)
		local okBox, errBox = pcall(Mod.BoxPC.open, G)
		if st then st.lock = math.max(0, (st.lock or 1) - 1) end
		State.boxOpen = false
		if okBox then
			pcall(function()
				if Mod.Overworld and type(Mod.Overworld.refreshFollower) == "function" then
					Mod.Overworld.refreshFollower(true)
				end
			end)
			pcall(function()
				if Mod.Save and type(Mod.Save.request) == "function" then
					Mod.Save.request(G)
				end
			end)
			toast("PC Box closed & saved!", THEME.Green)
		else
			warn("[X-HUB BoxPC] " .. tostring(errBox))
			toast("PC Box error: " .. tostring(errBox), THEME.Red)
		end
	end)
end)
local SHOP_TITLES = {
	kiy_orbes = "ORB SHOP",
	shop_glicinias = "WISTERIA MART",
	center_tsukimi = "TSUKIMI MART",
	shop_sabaody = "SABAODY MART",
	kiy_pedras = "EVO STONES",
	loja_urahara = "URAHARA SHOP",
}
kit.segmented(tParty, "Coin Store Stock", "Choose which in-game Coin shop to open (Orbs, Marts, Stones, Candies)", {
	{ t = "Orbs", v = "kiy_orbes" },
	{ t = "Wisteria", v = "shop_glicinias" },
	{ t = "Moon", v = "center_tsukimi" },
	{ t = "Marine", v = "shop_sabaody" },
	{ t = "Stones", v = "kiy_pedras" },
	{ t = "Candies", v = "loja_urahara" },
}, "shopId")
kit.button(tParty, "Open Coin Store (Anywhere)", "Buy Orbs, Potions & items using in-game Coins from any map", "Open Store", THEME.Accent, function()
	local G = Mod.Save and Mod.Save.G
	if not G or not Mod.Loja or type(Mod.Loja.open) ~= "function" then
		toast("Store (Loja) module not available", THEME.Red)
		return
	end
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	local aa = pg and pg:FindFirstChild("AventuraAnime")
	local canvas = aa and aa:FindFirstChild("Canvas")
	local battleLayer = canvas and canvas:FindFirstChild("Battle")
	if battleLayer and (battleLayer:FindFirstChild("Batalha") or battleLayer:FindFirstChild("RaidHUD")) then
		toast("Finish battle/raid before opening Store!", THEME.Amber)
		return
	end
	local menuLayer = canvas and canvas:FindFirstChild("Menu")
	if State.shopOpen or (menuLayer and menuLayer:FindFirstChild("Loja")) then
		toast("Store is already open!", THEME.Amber)
		return
	end
	local sId = tostring(cfg.shopId or "kiy_orbes")
	local sTitle = SHOP_TITLES[sId] or "SHOP"
	State.shopOpen = true
	setHubVisible(false)
	toast("Opening " .. sTitle .. "...", THEME.Green)
	task.spawn(function()
		local st = Mod.Overworld and Mod.Overworld.state
		if st then st.lock = (st.lock or 0) + 1 end
		local okS, errS = pcall(Mod.Loja.open, G, sId, { title = sTitle })
		if st then st.lock = math.max(0, (st.lock or 1) - 1) end
		State.shopOpen = false
		if okS then
			pcall(function()
				if Mod.Save and type(Mod.Save.request) == "function" then
					Mod.Save.request(G)
				end
			end)
			toast("Store closed & saved!", THEME.Green)
		else
			warn("[X-HUB Loja] " .. tostring(errS))
			toast("Store error: " .. tostring(errS), THEME.Red)
		end
	end)
end)
kit.button(tParty, "Instant Full Heal Party", "Restores full HP, PP, and clears status on all party slots", "Heal All", THEME.Green, function()
	local n = fullHealParty()
	toast("Healed " .. n .. " Aniemon(s)!", THEME.Green)
end)
kit.toggle(tParty, "Auto Full Heal After Battle", "Automatically restores full HP/PP right after each battle", "autoHealAfterBattle")
kit.segmented(tParty, "XP Item Target Slot", "Party slot to feed XP items from your bag", {
	{ t = "#1", v = 1 }, { t = "#2", v = 2 }, { t = "#3", v = 3 }, { t = "#4", v = 4 }, { t = "#5", v = 5 }, { t = "#6", v = 6 },
}, "xpSlot")
kit.button(tParty, "Use XP Items on Selected Slot", "Uses XP items in bag via AventuraAnimeSave.UsarItemXP", "Use XP", THEME.Accent, function()
	local u = useXpItemsOnSlot(cfg.xpSlot)
	toast(u > 0 and ("Used " .. u .. " XP item(s)!") or "No XP items in bag", THEME.Cyan)
end)
kit.button(tParty, "Claim Daily Store Reward", "Claims daily bonus via AventuraAnimeStore", "Claim Daily", THEME.Green, function()
	if Mod.StoreClient and Mod.StoreClient.call then
		local r = Mod.StoreClient.call("daily")
		toast((type(r) == "table" and r.ok) and "Daily Claimed!" or "Already claimed / unavailable", THEME.Cyan)
	end
end)
kit.input(tParty, "Redeem Promo Code", "Type code then click Redeem below", "Enter code...", "redeemCode")
kit.button(tParty, "Redeem Code", "Submits the promo code above to AventuraAnimeStore", "Redeem", THEME.Accent, function()
	if Mod.StoreClient and Mod.StoreClient.call and cfg.redeemCode ~= "" then
		local r = Mod.StoreClient.call("redeemCode", cfg.redeemCode)
		toast((type(r) == "table" and r.ok) and "Code Redeemed!" or tostring((type(r) == "table" and r.err) or "Failed"), THEME.Cyan)
	end
end)
kit.toggle(tParty, "Auto Cloud Save (Game)", "Auto-saves your Aniemon progress after battles & every 45s", "autoCloudSave")
kit.button(tParty, "Force Cloud Save", "Syncs current Save.G snapshot to server", "Save Now", THEME.CardHover, function()
	if Mod.Save and Mod.Save.request and Mod.Save.G then Mod.Save.request(Mod.Save.G, true); toast("Cloud Save Sent!", THEME.Green) end
end)

kit.section(tParty, "Live Party IV / EV Inspector")
local inspCard = mk("Frame", { Size = UDim2.new(1, 0, 0, 114), BackgroundColor3 = THEME.Card, BorderSizePixel = 0, LayoutOrder = nextOrd() }, tParty)
corner(inspCard, 10); stroke(inspCard, THEME.Border, 1)
State.ui.inspLbl = mk("TextLabel", { Size = UDim2.new(1, -20, 1, -12), Position = UDim2.fromOffset(10, 6), BackgroundTransparency = 1, Text = "Loading Party...", TextColor3 = THEME.Text, Font = Enum.Font.Code, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true }, inspCard)

-- 6. World & Misc
kit.section(tWorld, "Map / Zone Teleport")
local mapList = {}
if type(Mod.MapData) == "table" then
	for k, v in pairs(Mod.MapData) do
		if type(v) == "table" and v.w and v.h then table.insert(mapList, k) end
	end
	table.sort(mapList)
end
if #mapList == 0 then mapList = { "vila", "rota1", "lab", "konoha" } end
cfg.tpMap = mapList[1]
local mapIdx = 1
local tpBtnRef: TextButton? = nil
tpBtnRef = kit.button(tWorld, "Cycle Map (" .. #mapList .. " maps loaded)", "Click to pick destination map, then click Warp below", cfg.tpMap, THEME.CardHover, function(b)
	mapIdx = (mapIdx % #mapList) + 1
	cfg.tpMap = mapList[mapIdx]
	b.Text = cfg.tpMap
end)
kit.button(tWorld, "Teleport to Selected Map", "Warps to spawn/center of the map selected above", "Warp Now", THEME.Accent, function()
	if Mod.Overworld and Mod.Overworld.load then
		local md = getMapEntry(cfg.tpMap)
		local sx = (md and md.spawn and md.spawn.x) or (md and math.floor((md.w or 10) / 2)) or 5
		local sy = (md and md.spawn and md.spawn.y) or (md and math.floor((md.h or 10) / 2)) or 5
		warpToMap(cfg.tpMap, sx, sy, "down")
		toast("Warped → " .. cfg.tpMap, THEME.Green)
	end
end)

kit.section(tWorld, "World Chests & Item Pickups")
kit.button(tWorld, "Auto Collect All Chests & Pickups", "Remotely opens all uncollected world chests & ground items, then cloud-saves", "Collect All", THEME.Green, function(btnRef)
	if State.collectingChests then
		State.collectingChests = false
		btnRef.Text = "Collect All"
		toast("Stopped chest collector", THEME.Amber)
		return
	end
	local G = Mod.Save and Mod.Save.G
	if not G or type(Mod.MapData) ~= "table" or not Mod.Overworld or not Mod.Overworld.handlers or type(Mod.Overworld.handlers.sign) ~= "function" then
		toast("Game data not ready yet", THEME.Red)
		return
	end
	if G.inBattle then
		toast("Finish your current battle first!", THEME.Amber)
		return
	end

	-- Gather all unique uncollected chest/item pickup signs across every map
	local skipIds = { arm_cofre_final = true, arm_cofre_parede = true }
	local seen = {}
	local queue = {}
	local flags = G.flags or {}
	for mapId, md in pairs(Mod.MapData) do
		if type(md) == "table" and type(md.signs) == "table" then
			for _, s in ipairs(md.signs) do
				local id = tostring(s.id or "")
				local idL = string.lower(id)
				if id ~= "" and not seen[id] and not skipIds[id] then
					if string.find(idL, "bau", 1, true) or string.find(idL, "item_", 1, true) or string.find(idL, "chest", 1, true) or string.find(idL, "cofre", 1, true) then
						seen[id] = true
						if not flags["got_" .. id] and not flags["presente_" .. id] and not flags[id] then
							table.insert(queue, { map = tostring(mapId), sign = s, id = id })
						end
					end
				end
			end
		end
	end
	table.sort(queue, function(a, b) return a.id < b.id end)

	if #queue == 0 then
		toast("All world chests already collected!", THEME.Cyan)
		return
	end

	State.collectingChests = true
	btnRef.Text = "Stop (" .. #queue .. ")"
	toast("Collecting " .. #queue .. " uncollected chests...", THEME.Green)

	task.spawn(function()
		local opened = 0
		local prevSpeed = Mod.Dialog and Mod.Dialog.speed
		if Mod.Dialog then Mod.Dialog.speed = 9999 end

		for i, item in ipairs(queue) do
			if not State.collectingChests or not State.alive or G.inBattle then break end
			local f = G.flags or {}
			if not f["got_" .. item.id] and not f["presente_" .. item.id] then
				setHUD(string.format("AUTO CHESTS ▶ %d / %d", i, #queue), "Opening " .. item.id .. " (" .. item.map .. ")...")
				local done = false
				task.spawn(function()
					pcall(Mod.Overworld.handlers.sign, item.sign)
					done = true
				end)
				local t0 = os.clock()
				while not done and (os.clock() - t0) < 1.6 and State.collectingChests and State.alive do
					pcall(function() if Mod.Input and Mod.Input.pressed then Mod.Input.pressed:Fire("A") end end)
					task.wait(0.08)
				end
				if f["got_" .. item.id] or f["presente_" .. item.id] then
					opened += 1
				end
				-- Clear any lingering dialog/lock between chests
				if Mod.Overworld and Mod.Overworld.state and (tonumber(Mod.Overworld.state.lock) or 0) > 0 and not G.inBattle then
					Mod.Overworld.state.lock = 0
				end
				task.wait(0.04)
			end
		end

		if Mod.Dialog and prevSpeed then Mod.Dialog.speed = prevSpeed end
		if Mod.Save and Mod.Save.request then pcall(Mod.Save.request, G, true) end
		State.collectingChests = false
		if btnRef and btnRef.Parent then btnRef.Text = "Collect All" end
		setHUD("AUTO CHESTS ▶ Done!", "Collected " .. opened .. " chest(s) & saved!")
		toast("Collected " .. opened .. " chest(s) & Cloud Saved!", THEME.Green)
	end)
end)

kit.section(tWorld, "Movement & Utility")
kit.button(tWorld, "Unstick / Unlock Movement", "Clears stuck Overworld lock if you get rubberbanded after a cutscene", "Unstick", THEME.Amber, function()
	if Mod.Overworld and Mod.Overworld.state then
		Mod.Overworld.state.lock = 0
		Mod.Overworld.state.moving = false
		toast("Movement unlocked!", THEME.Green)
	end
end)
kit.segmented(tWorld, "WalkSpeed", "Boost character running speed", {
	{ t = "16", v = 16 }, { t = "26", v = 26 }, { t = "40", v = 40 }, { t = "56", v = 56 },
}, "walkSpeed")
kit.button(tWorld, "Toggle Mount", "Fires MountRemote toggle", "Toggle", THEME.Cyan, function()
	if Rem.Mount then pcall(function() Rem.Mount:FireServer("toggle") end); toast("Mount toggled!", THEME.Cyan) end
end)
kit.toggle(tWorld, "Anti-AFK", "Prevents 20-minute idle disconnect", "antiAfk")

kit.section(tWorld, "Discord Webhook Alerts")
kit.input(tWorld, "Webhook URL", "Receives Shiny / Alpha encounter alerts", "https://discord.com/api/webhooks/...", "webhookUrl")
kit.toggle(tWorld, "Alert on Shiny / Alpha", "Sends Discord embed when a Shiny or Alpha spawns", "whShiny")
kit.button(tWorld, "Send Test Webhook", "Sends a test embed to your webhook URL", "Test", THEME.Green, function()
	sendWebhook("X-HUB Aniemon Connected", "Webhook alerts active for **" .. LocalPlayer.Name .. "**!", 6514161)
	toast("Test Webhook Sent!", THEME.Green)
end)

-- Activate first tab (APL Mint highlight)
kit.pages["Genius AI"].Visible = true
kit.navBtns["Genius AI"].btn.BackgroundColor3 = THEME.AccentBg
kit.navBtns["Genius AI"].stroke.Color = THEME.AccentBorder
kit.navBtns["Genius AI"].lbl.TextColor3 = THEME.Accent
kit.navBtns["Genius AI"].bar.Visible = true

installHooks()

-- Background Automation Loop
trackConn(LocalPlayer.Idled:Connect(function()
	if cfg.antiAfk and State.alive then
		pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end)
	end
end))

task.spawn(function()
	while State.alive and (_G :: any).__xhub_aniemon_run_id == MY_RUN_ID do
		pcall(function()
			if State.hudDirty then
				State.hudDirty = false
				if State.ui.hudTitle and State.hudTitle then State.ui.hudTitle.Text = State.hudTitle end
				if State.ui.hudSub and State.hudDetail then State.ui.hudSub.Text = State.hudDetail end
			end
			if cfg.autoLearnBestMove then autoResolveOpenLearnMoveUI() end
			local G = Mod.Save and Mod.Save.G
			if G then
				local aaGui0 = PlayerGui:FindFirstChild("AventuraAnime")
				local canvas0 = aaGui0 and aaGui0:FindFirstChild("Canvas")
				local battleLayer0 = canvas0 and canvas0:FindFirstChild("Battle")
				local inRaidHud = battleLayer0 and battleLayer0:FindFirstChild("RaidHUD") ~= nil
				local inB = (G.inBattle == true) or inRaidHud
				if State.lastBattle and not inB then
					if cfg.autoHealAfterBattle then fullHealParty() end
					if cfg.autoCloudSave and Mod.Save and Mod.Save.request then
						pcall(Mod.Save.request, G, true)
						State.lastCloudSave = os.clock()
					end
				end
				State.lastBattle = inB

				if cfg.autoCloudSave and not inB and (os.clock() - State.lastCloudSave) >= 45 then
					if Mod.Save and Mod.Save.request then
						pcall(Mod.Save.request, G, false)
						State.lastCloudSave = os.clock()
					end
				end

				if cfg.infiniteRepel and not cfg.autoHuntTarget and not cfg.autoWildFarm then G.repel = { steps = 999, item = "repel_max" } end
				if (cfg.autoHuntTarget or cfg.autoWildFarm) and G.repel then G.repel = nil end
				if (cfg.fastBattle or cfg.geniusAI or cfg.autoSkipDialog or cfg.autoQuest) and Mod.Dialog then
					Mod.Dialog.speed = 9999
				end

				-- Auto-advance battle & story dialogs ONLY when an actual dialog box is visible AND no Menu / Battle choice UI is open
				local aaGui = PlayerGui:FindFirstChild("AventuraAnime")
				local canvasLayer = aaGui and aaGui:FindFirstChild("Canvas")
				local dlgLayer = canvasLayer and canvasLayer:FindFirstChild("Dialog")
				local menuOpen = isGameMenuOpen()
				local golpesOpen = dlgLayer and dlgLayer:FindFirstChild("Golpes")
				local acoesOpen = dlgLayer and dlgLayer:FindFirstChild("Acoes")
				local alvosOpen = dlgLayer and dlgLayer:FindFirstChild("Alvos")
				local escolhaOpen = dlgLayer and dlgLayer:FindFirstChild("Escolha")
				local raidPremioOpen = dlgLayer and dlgLayer:FindFirstChild("RaidPremio")
				local dialogoFrame = dlgLayer and dlgLayer:FindFirstChild("Dialogo")
				local dialogoVisible = false
				if dialogoFrame and dialogoFrame:IsA("GuiObject") and dialogoFrame.Visible then
					for _, dc in ipairs(dialogoFrame:GetChildren()) do
						if dc:IsA("GuiObject") and dc.Visible then dialogoVisible = true break end
					end
				end

				-- Auto-complete already-open Canhao44 (Kukaku Reishi Cannon) minigame when Auto Minigames is ON
				local canhaoOpen = canvasLayer and canvasLayer:FindFirstChild("Menu") and canvasLayer.Menu:FindFirstChild("Canhao44")
				if canhaoOpen and cfg.autoMinigames then
					for _, d in ipairs(canhaoOpen:GetDescendants()) do
						if d:IsA("ImageButton") and d.Name == "Reishi" and d.Active then
							fireBtnActivated(d)
						end
					end
				end

				-- Fallback: if Escolha ("Switch Animon? YES / NO") is already open in battle while Genius AI is ON, click NO (bottom button)
				if inB and cfg.geniusAI and escolhaOpen then
					local eBtns = {}
					for _, d in ipairs(escolhaOpen:GetDescendants()) do
						if d:IsA("TextButton") and d.Visible then
							table.insert(eBtns, d)
						end
					end
					table.sort(eBtns, function(a, b) return a.AbsolutePosition.Y < b.AbsolutePosition.Y end)
					if eBtns[2] then
						fireBtnActivated(eBtns[2])
					elseif eBtns[1] then
						fireBtnActivated(eBtns[1])
					else
						pcall(function() if Mod.Input and Mod.Input.pressed then Mod.Input.pressed:Fire("B") end end)
					end
				end

				-- Auto-dismiss Raid Reward / Fail screen & RaidBau chest screen so Auto Raid loops seamlessly
				if raidPremioOpen and (cfg.autoRaid or cfg.autoSkipDialog) then
					local okBtn = nil
					for _, d in ipairs(raidPremioOpen:GetDescendants()) do
						if d:IsA("TextButton") and d.Visible then okBtn = d break end
					end
					if okBtn then
						fireBtnActivated(okBtn)
					else
						pcall(function() if Mod.Input and Mod.Input.pressed then Mod.Input.pressed:Fire("A") end end)
					end
				end
				local raidBauOpen = (dlgLayer and dlgLayer:FindFirstChild("RaidBau")) or (battleLayer0 and battleLayer0:FindFirstChild("RaidBau"))
				if raidBauOpen and cfg.autoRaid then
					-- Only click CONTINUE (never EXTRA CHEST!)
					local contBtns = {}
					for _, d in ipairs(raidBauOpen:GetDescendants()) do
						if d:IsA("TextButton") and d.Visible then
							local isExtra = false
							local p = d.Parent
							if p then
								for _, sib in ipairs(p:GetDescendants()) do
									if sib:IsA("TextLabel") and string.find(string.upper(sib.Text), "EXTRA", 1, true) then
										isExtra = true break
									end
								end
							end
							if not isExtra then table.insert(contBtns, d) end
						end
					end
					-- If 2 buttons remain (pixel-text labels have empty .Text), CONTINUE is the left/primary or first non-extra; pressing A advances CONTINUE safely
					if #contBtns == 1 then
						fireBtnActivated(contBtns[1])
					else
						pcall(function() if Mod.Input and Mod.Input.pressed then Mod.Input.pressed:Fire("A") end end)
					end
				end

				-- Fallback: if Alvos (2v2 Duo target select) is already open while Genius AI is ON, click the first target button
				if cfg.geniusAI and alvosOpen then
					local tBtns = {}
					for _, d in ipairs(alvosOpen:GetDescendants()) do
						if (d:IsA("TextButton") or d:IsA("ImageButton")) and d.Visible then
							table.insert(tBtns, d)
						end
					end
					if tBtns[1] then
						fireBtnActivated(tBtns[1])
					else
						pcall(function() if Mod.Input and Mod.Input.pressed then Mod.Input.pressed:Fire("A") end end)
					end
				-- Fallback: if Acoes (FIGHT/BAG/TEAM/RUN) is already open while Genius AI is ON, click FIGHT
				elseif cfg.geniusAI and acoesOpen then
					local aBtns = {}
					for _, d in ipairs(acoesOpen:GetDescendants()) do
						if d:IsA("TextButton") and d.Name == "Botao" then
							table.insert(aBtns, d)
						end
					end
					table.sort(aBtns, function(a, b)
						if math.abs(a.AbsolutePosition.Y - b.AbsolutePosition.Y) > 20 then
							return a.AbsolutePosition.Y < b.AbsolutePosition.Y
						end
						return a.AbsolutePosition.X < b.AbsolutePosition.X
					end)
					if aBtns[1] then fireBtnActivated(aBtns[1]) end
				-- Fallback: if Golpes is already open while Genius AI is ON, click the best usable move (pp > 0) immediately
				elseif cfg.geniusAI and golpesOpen and G.party and G.party[1] then
					local activeMon = nil
					for _, pm in ipairs(G.party) do
						if pm and (tonumber(pm.hp) or 0) > 0 then activeMon = pm break end
					end
					if activeMon then
						local okB, best = pcall(AI.bestMoveFor, activeMon, nil, nil)
						local targetSlot = (okB and best and best.slot) or nil
						if targetSlot then
							local mBtns = {}
							for _, d in ipairs(golpesOpen:GetDescendants()) do
								if d:IsA("TextButton") and d.Name == "Botao" and d.AbsoluteSize.X > 120 then
									table.insert(mBtns, d)
								end
							end
							table.sort(mBtns, function(a, b)
								if math.abs(a.AbsolutePosition.Y - b.AbsolutePosition.Y) > 20 then
									return a.AbsolutePosition.Y < b.AbsolutePosition.Y
								end
								return a.AbsolutePosition.X < b.AbsolutePosition.X
							end)
							if mBtns[targetSlot] then
								fireBtnActivated(mBtns[targetSlot])
							end
						end
					end
				elseif not menuOpen and dialogoVisible and ((cfg.geniusAI and inB) or ((cfg.autoSkipDialog or cfg.autoQuest) and not inB)) then
					safeFireInput("A")
				end

				if cfg.autoQuest and not inB then
					-- Sports Festival Cavalry Battle real-time arena minigame: auto-chase & tag rival teams in Entidades3D!
					local cavHud = canvasLayer and canvasLayer:FindFirstChild("Menu") and canvasLayer.Menu:FindFirstChild("A3Cavalaria")
					local curMapNow = Mod.Overworld and Mod.Overworld.state and Mod.Overworld.state.mapName
					if cavHud and curMapNow == "estadio_arena" and G.flags and not G.flags.a3_cavalaria and not isGameMenuOpen() then
						local ch = LocalPlayer.Character
						local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
						local hum = ch and ch:FindFirstChildOfClass("Humanoid")
						local ent = workspace:FindFirstChild("Entidades3D", true)
						if hrp and hum and ent then
							local bestHrp, bestDist = nil, 1e9
							for _, m in ipairs(ent:GetChildren()) do
								if m:IsA("Model") and m.Name ~= "A3PE_Momo" and string.sub(m.Name, 1, 2) == "A3" then
									local rHrp = m:FindFirstChild("HumanoidRootPart")
									if rHrp then
										local d = (rHrp.Position - hrp.Position).Magnitude
										if d < bestDist then bestDist, bestHrp = d, rHrp end
									end
								end
							end
							if bestHrp then
								pcall(function() hum:MoveTo(bestHrp.Position) end)
								if bestDist <= 10 then safeFireInput("A") end
								setHUD("AUTO CAVALRY ▶ Chasing " .. bestHrp.Parent.Name, string.format("Dist %.0f studs · Stealing headbands!", bestDist))
							end
						end
					elseif G.flags and G.flags.a4_portao and not G.flags.a4_laco and (curMapNow == "escola_corredor" or curMapNow == "escola_hall") and not isGameMenuOpen() then
						-- Karakura High Exit-8 Loop Puzzle: complete loop flag cleanly & warp straight to Hollow boss in escola_sala!
						if (os.clock() - State.lastQuestTp) >= 2.0 then
							State.lastQuestTp = os.clock()
							if Mod.Overworld and Mod.Overworld.state and (tonumber(Mod.Overworld.state.lock) or 0) > 0 then
								Mod.Overworld.state.lock = 0
							end
							G.flags.a4_laco_n = 3
							G.flags.a4_laco = true
							if Mod.ObjectiveHUD and Mod.ObjectiveHUD.refresh then pcall(Mod.ObjectiveHUD.refresh, G) end
							if Mod.Save and Mod.Save.request then pcall(Mod.Save.request, G) end
							setHUD("AUTO QUEST ▶ Karakura Loop Cleared!", "Warping to Classroom (escola_sala) → Hollow boss...")
							warpToMap("escola_sala", 6, 9, "up")
						end
					elseif Mod.Arco43 and Mod.Arco43.atual and Mod.Arco43.atual.sis and Mod.Arco43.atual.sis.alma and not isGameMenuOpen() then
						-- Arc 4.3 Soul Form (FormaAlma) auto-switch for "Leave your body" (Tessai's bell) & "In your body" (ofuda tag)
						local alma = Mod.Arco43.atual.sis.alma
						local objNow = tostring((Mod.ObjectiveHUD and Mod.ObjectiveHUD.current and Mod.ObjectiveHUD.current(G)) or "")
						local objLow = string.lower(objNow)
						local inSoul = (type(alma.ehAlma) == "function") and (alma:ehAlma() == true) or (alma.alma == true)
						local needSoul = (string.find(objLow, "leave your body", 1, true) ~= nil) or (string.find(objLow, "saia do corpo", 1, true) ~= nil)
						local needBody = (string.find(objLow, "in your body", 1, true) ~= nil) or (string.find(objLow, "no seu corpo", 1, true) ~= nil)
						if needSoul and not inSoul and (os.clock() - State.lastQuestTp) >= 1.5 then
							State.lastQuestTp = os.clock()
							setHUD("AUTO QUEST ▶ Entering Soul Form", "Leaving body to ring Tessai's bell...")
							task.spawn(function() pcall(alma.sair, alma) end)
						elseif needSoul and inSoul and curMapNow == "campo_treino" and (os.clock() - State.lastQuestTp) >= 1.5 then
							-- Ring Tessai's bell directly while in Soul Form (calling warpToMap would fire aoTrocarMapa and cancel Soul Form!)
							State.lastQuestTp = os.clock()
							setHUD("AUTO QUEST ▶ Ringing Tessai's Bell", "Soul Form active · Triggering bell...")
							if Mod.Overworld and Mod.Overworld.handlers and type(Mod.Overworld.handlers.sign) == "function" then
								task.spawn(function() pcall(Mod.Overworld.handlers.sign, { id = "sino_tessai", x = 36, y = 5, text = "" }) end)
							else
								safeFireInput("A")
							end
						elseif needBody and inSoul and (os.clock() - State.lastQuestTp) >= 1.5 then
							State.lastQuestTp = os.clock()
							setHUD("AUTO QUEST ▶ Returning to Body", "Returning to body for physical interaction...")
							task.spawn(function() pcall(alma.voltar, alma, true) end)
						elseif cfg.questMode == "Walk" then
							local okW, msg = Quest.walkToTarget()
							if okW then setHUD("AUTO QUEST (WALK) ▶ " .. msg, "Moving to quest objective...") end
						elseif (curMapNow == "esgoto_seireitei" or curMapNow == "jardim_4div") and G.flags and G.flags.a4_hanataro and not G.flags.a4_esgoto and (os.clock() - State.lastQuestTp) >= 2.0 then
							-- Seireitei Sewers north-district exit: mark a4_esgoto at (27,2) and warp to north Seireitei (avoids jardim_4div <-> esgoto ping-pong)
							State.lastQuestTp = os.clock()
							G.flags.a4_esgoto = true
							if Mod.ObjectiveHUD and Mod.ObjectiveHUD.refresh then pcall(Mod.ObjectiveHUD.refresh, G) end
							if Mod.Save and Mod.Save.request then pcall(Mod.Save.request, G) end
							setHUD("AUTO QUEST ▶ Sewers Cleared!", "Warping to North Seireitei...")
							warpToMap("seireitei", 50, 15, "up")
						elseif (curMapNow == "torre_salao" or curMapNow == "torre_sala3" or curMapNow == "torre_sala4") and G.flags and G.flags.a4_torre and not G.flags.insignia_sakura and (os.clock() - State.lastQuestTp) >= 2.2 then
							-- Arc 4.6 Tower: defeat Byakuya's 4 required officers before challenging Byakuya for the Flower Badge!
							G.flags.a4_petalas1 = true
							G.flags.a4_petalas2 = true
							local officers = {
								{ id = "tr_t6_guarda3", map = "torre_sala3", x = 2, y = 25 },
								{ id = "tr_t6_guarda4", map = "torre_sala3", x = 12, y = 13 },
								{ id = "tr_t6_guarda5", map = "torre_sala4", x = 2, y = 21 },
								{ id = "tr_t6_guarda6", map = "torre_sala4", x = 12, y = 9 },
							}
							local nextOf = nil
							for _, o in ipairs(officers) do
								if not G.flags["tr_" .. o.id] then nextOf = o break end
							end
							if nextOf then
								State.lastQuestTp = os.clock()
								setHUD("AUTO QUEST ▶ Fighting " .. nextOf.id, "Clearing Byakuya's officers for Flower Badge...")
								warpToMap(nextOf.map, nextOf.x, nextOf.y, "up")
								task.delay(0.35, function()
									if Mod.Overworld and Mod.Overworld.handlers and type(Mod.Overworld.handlers.trigger) == "function" then
										pcall(Mod.Overworld.handlers.trigger, { id = "tr:" .. nextOf.id, x = nextOf.x, y = nextOf.y })
									end
								end)
							elseif (os.clock() - State.lastQuestTp) >= 3.0 then
								local okTp, msg = Quest.teleportToTarget()
								if okTp then setHUD("AUTO QUEST (TP) ▶ " .. msg, "Challenging Captain Byakuya!") end
							end
						elseif (os.clock() - State.lastQuestTp) >= 3.0 then
							local okTp, msg = Quest.teleportToTarget()
							if okTp then setHUD("AUTO QUEST (TP) ▶ " .. msg, "Talking / advancing quest...") end
						end
					elseif cfg.questMode == "Walk" then
						local okW, msg = Quest.walkToTarget()
						if okW then setHUD("AUTO QUEST (WALK) ▶ " .. msg, "Moving to quest objective...") end
					elseif (os.clock() - State.lastQuestTp) >= 3.0 then
						local okTp, msg = Quest.teleportToTarget()
						if okTp then setHUD("AUTO QUEST (TP) ▶ " .. msg, "Talking / advancing quest...") end
					end
				elseif cfg.autoHuntTarget and not inB and not isGameMenuOpen() then
					local q = string.gsub(tostring(cfg.targetSpecies or ""), "^%s*(.-)%s*$", "%1")
					if #q > 0 then
						local res = Finder.lookup(q)
						local curMapNow = Mod.Overworld and Mod.Overworld.state and Mod.Overworld.state.mapName
						local onSpawnMap = false
						local bestWild = nil
						if res then
							for _, s in ipairs(res.spawns) do
								if s.kind == "wild" then
									if not bestWild then bestWild = s end
									if s.map == curMapNow then onSpawnMap = true break end
								end
							end
						end
						if bestWild and not onSpawnMap and (os.clock() - State.lastQuestTp) >= 1.8 then
							local gx, gy = Finder.findGrassTile(bestWild.map, bestWild.zone)
							if warpToMap(bestWild.map, gx, gy, "down") then
								State.lastQuestTp = os.clock()
								setHUD("AUTO HUNT ▶ " .. res.name, string.format("Warped → %s (%.0f%%)", bestWild.title, bestWild.pct))
							end
						elseif onSpawnMap and (os.clock() - State.lastWildStep) >= 0.65 then
							State.lastWildStep = os.clock()
							Quest.stepWildGrass(bestWild and bestWild.zone)
							setHUD("AUTO HUNT ▶ " .. (res and res.name or q), "Rolling grass in " .. tostring(curMapNow) .. "...")
						end
					end
				elseif cfg.autoWildFarm and not inB and not isGameMenuOpen() and (os.clock() - State.lastWildStep) >= 1.2 then
					State.lastWildStep = os.clock()
					Quest.stepWildGrass()
				elseif cfg.autoRaid and not inB and (os.clock() - State.lastRaidTick) >= 4.0 then
					State.lastRaidTick = os.clock()
					raidStep()
				end

				if win.Visible then
					if State.ui.questLbl then
						local tgt, objText = Quest.resolveTarget()
						local loc = tgt and string.format(" [%s %d,%d]", tgt.map, tgt.x, tgt.y) or ""
						State.ui.questLbl.Text = "Quest: " .. tostring(objText) .. loc
					end
					if State.ui.inspLbl then
						local lines = {}
						for i, m in ipairs(G.party or {}) do
							local ivs = m.ivs or {}
							local ivSum = (ivs.hp or 0) + (ivs.atk or 0) + (ivs.def or 0) + (ivs.spa or 0) + (ivs.spd or 0) + (ivs.spe or 0)
							local tags = {}
							if m.shiny or m.isShiny then table.insert(tags, "SHINY") end
							if m.alpha or m.isAlpha then table.insert(tags, "ALPHA") end
							table.insert(lines, string.format("#%d %s Lv.%d | HP %d/%d | IV %d/186%s", i, getMonName(m), m.level or 1, m.hp or 0, (m.stats and m.stats.hp) or 0, ivSum, #tags > 0 and (" [" .. table.concat(tags, "/") .. "]") or ""))
						end
						State.ui.inspLbl.Text = #lines > 0 and table.concat(lines, "\n") or "Party not loaded yet."
					end
				end
			end

			local ch = LocalPlayer.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if hum and cfg.walkSpeed ~= 16 then hum.WalkSpeed = cfg.walkSpeed end
		end)
		task.wait(0.35)
	end
end)

;(_G :: any).__xhub_aniemon_cleanup = function()
	State.alive = false
	pcall(restoreHooks)
	for _, c in ipairs(State.conns) do pcall(function() c:Disconnect() end) end
	for _, g in ipairs({ hubGui, toggleGui, toastGui }) do if g then pcall(function() g:Destroy() end) end end
end

if cfg.autoUnlockRaids then
	task.defer(function() unlockAllRaids(true) end)
end

toast("X-HUB Aniemon v1.2.7 Loaded!", THEME.Green)
print("[X-HUB Aniemon] v1.2.7 loaded — Authentic APL UI + Coin Orb Store + Draggable Logo + Sync-Safe Raid AI + Auto Unlock Raids + PC Box!")
