-- X-HUB — Aniemon v1.1.0 (Exact APL X-HUB UI + Fixed Genius Battle AI + Auto Quest + 1,000,000x DMG)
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
		card.BackgroundColor3 = Color3.fromRGB(16, 19, 29); card.BorderSizePixel = 0; card.Parent = kg
		Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)
		local st = Instance.new("UIStroke", card); st.Color = Color3.fromRGB(99, 102, 241); st.Thickness = 1.3

		local hdr = Instance.new("TextLabel")
		hdr.Size = UDim2.new(1, -28, 0, 28); hdr.Position = UDim2.fromOffset(14, 14); hdr.BackgroundTransparency = 1
		hdr.Font = Enum.Font.GothamBold; hdr.TextSize = 18; hdr.TextColor3 = Color3.fromRGB(241, 245, 253)
		hdr.TextXAlignment = Enum.TextXAlignment.Left; hdr.Text = "X-HUB  ·  License Key Gate"; hdr.Parent = card

		local sub = Instance.new("TextLabel")
		sub.Size = UDim2.new(1, -28, 0, 20); sub.Position = UDim2.fromOffset(14, 42); sub.BackgroundTransparency = 1
		sub.Font = Enum.Font.Gotham; sub.TextSize = 12; sub.TextColor3 = Color3.fromRGB(148, 160, 186)
		sub.TextXAlignment = Enum.TextXAlignment.Left; sub.Text = "Aniemon · 1 Key works across all X-HUB games"; sub.Parent = card

		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, -28, 0, 38); box.Position = UDim2.fromOffset(14, 76); box.BackgroundColor3 = Color3.fromRGB(22, 26, 38)
		box.Font = Enum.Font.Code; box.TextSize = 14; box.TextColor3 = Color3.fromRGB(241, 245, 253)
		box.PlaceholderText = "XHUB-XXXX-XXXX-XXXX"; box.PlaceholderColor3 = Color3.fromRGB(100, 116, 139)
		box.Text = savedKey; box.ClearTextOnFocus = false; box.Parent = card
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)

		local msgLbl = Instance.new("TextLabel")
		msgLbl.Size = UDim2.new(1, -28, 0, 28); msgLbl.Position = UDim2.fromOffset(14, 122); msgLbl.BackgroundTransparency = 1
		msgLbl.Font = Enum.Font.Gotham; msgLbl.TextSize = 11.5; msgLbl.TextWrapped = true; msgLbl.TextXAlignment = Enum.TextXAlignment.Left
		msgLbl.TextColor3 = initialErr ~= "" and Color3.fromRGB(239, 68, 68) or Color3.fromRGB(148, 160, 186)
		msgLbl.Text = initialErr ~= "" and initialErr or "Get a free key at getkey.xhub.aytk.space"; msgLbl.Parent = card

		local verifyBtn = Instance.new("TextButton")
		verifyBtn.Size = UDim2.new(0.5, -18, 0, 38); verifyBtn.Position = UDim2.fromOffset(14, 162)
		verifyBtn.BackgroundColor3 = Color3.fromRGB(99, 102, 241); verifyBtn.Font = Enum.Font.GothamBold; verifyBtn.TextSize = 13
		verifyBtn.TextColor3 = Color3.new(1, 1, 1); verifyBtn.Text = "Verify Key"; verifyBtn.Parent = card
		Instance.new("UICorner", verifyBtn).CornerRadius = UDim.new(0, 8)

		local getKeyBtn = Instance.new("TextButton")
		getKeyBtn.Size = UDim2.new(0.5, -18, 0, 38); getKeyBtn.Position = UDim2.new(0.5, 4, 0, 162)
		getKeyBtn.BackgroundColor3 = Color3.fromRGB(34, 197, 94); getKeyBtn.Font = Enum.Font.GothamBold; getKeyBtn.TextSize = 13
		getKeyBtn.TextColor3 = Color3.fromRGB(6, 20, 12); getKeyBtn.Text = "Get Key (Copy URL)"; getKeyBtn.Parent = card
		Instance.new("UICorner", getKeyBtn).CornerRadius = UDim.new(0, 8)

		local closeKg = Instance.new("TextButton")
		closeKg.Size = UDim2.new(1, -28, 0, 28); closeKg.Position = UDim2.fromOffset(14, 210)
		closeKg.BackgroundColor3 = Color3.fromRGB(28, 33, 48); closeKg.Font = Enum.Font.Gotham; closeKg.TextSize = 12
		closeKg.TextColor3 = Color3.fromRGB(148, 160, 186); closeKg.Text = "Cancel"; closeKg.Parent = card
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
	Creature = reqMod(AA:FindFirstChild("Creature")),
	Raids = reqMod(AA:FindFirstChild("Raids")),
	Bosses = reqMod(AA:FindFirstChild("Bosses")),
	BattleUI = reqMod(ClientFolder and ClientFolder:FindFirstChild("BattleUI")),
	BattleMenus = reqMod(ClientFolder and ClientFolder:FindFirstChild("BattleMenus")),
	SkillAnim = reqMod(ClientFolder and ClientFolder:FindFirstChild("SkillAnim")),
	Save = reqMod(ClientFolder and ClientFolder:FindFirstChild("Save")),
	StoreClient = reqMod(ClientFolder and ClientFolder:FindFirstChild("StoreClient")),
	ObjectiveHUD = reqMod(ClientFolder and ClientFolder:FindFirstChild("ObjectiveHUD")),
	Overworld = reqMod(ClientFolder and ClientFolder:FindFirstChild("Overworld")),
	Dialog = reqMod(ClientFolder and ClientFolder:FindFirstChild("Dialog")),
	Input = reqMod(ClientFolder and ClientFolder:FindFirstChild("Input")),
	RaidScreen = reqMod(ClientFolder and ClientFolder:FindFirstChild("RaidScreen")),
	ResinaMinigame = reqMod(ClientFolder and ClientFolder:FindFirstChild("ResinaMinigame")),
	CorteSelo = reqMod(ClientFolder and ClientFolder:FindFirstChild("Arco4") and ClientFolder.Arco4:FindFirstChild("CorteSelo")),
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
	raidId = "ulquiorra",
	raidDiff = "easy",
	bossId = "kizaru",

	autoHealAfterBattle = true,
	autoCloudSave = true,
	xpSlot = 1,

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
					embeds = {{ title = title, description = desc, color = color or 6514161, footer = { text = "X-HUB Aniemon v1.1 · " .. LocalPlayer.Name } }},
				}),
			})
		end)
	end)
end

local function setHUD(title: string, detail: string)
	if State.ui.hudTitle then State.ui.hudTitle.Text = title end
	if State.ui.hudSub then State.ui.hudSub.Text = detail end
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
	if Mod.BattleLogic and Mod.BattleLogic.hitsOf then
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

	for slot = 1, 4 do
		local mv = myMon and myMon.moves and myMon.moves[slot]
		if mv and (tonumber(mv.pp) or 0) > 0 and not (blocked and blocked[slot]) then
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
				elseif mData.cat == "sta" then
					if (mData.heal or mData.drain) and (myHp / myMaxHp) < 0.45 and surviveHits >= 1.1 then
						score, tag = 45000, "Tactical Heal"
					elseif mData.status and foeMon and not foeMon.status and surviveHits >= 2.2 then
						score, tag = 12000 * acc, "Inflict " .. tostring(mData.status)
					elseif mData.boosts and surviveHits >= 2.5 then
						score, tag = 9000, "Setup Boost"
					else
						score, tag = 1, "Status"
					end
				end

				if not best or score > best.score then
					best = { slot = slot, name = mData.name or mv.id, score = score, minDmg = minDmg, avgDmg = avgDmg, eff = eff, tag = tag, isKO = (math.floor(minDmg * math.max(1, cfg.dmgMult)) >= foeHp) }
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

-- Genius Skill Analyzer: evaluates a move specifically for this character's stats (Atk vs SpA) & STAB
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
		if mData.heal or mData.drain then return 72 end
		if mData.boosts then return 68 end
		if mData.status then return 58 end
		return 35
	end

	local power = tonumber(mData.power) or 0
	if power <= 0 then return 20 end
	local hits = 1
	if Mod.BattleLogic and Mod.BattleLogic.hitsOf then
		local ok, h = pcall(Mod.BattleLogic.hitsOf, mData)
		if ok and tonumber(h) and tonumber(h) > 1 then hits = tonumber(h) end
	end

	local statRatio = (mData.cat == "fis") and (atk / avgOff) or (spa / avgOff)
	local stab = (mData.type and table.find(myTypes, mData.type) ~= nil) and 1.45 or 1.0
	local acc = math.clamp(tonumber(mData.acc) or 100, 30, 100) / 100
	local prio = tonumber(mData.prio or mData.priority) or 0
	local crit = tonumber(mData.crit) or 0

	local score = (power * hits) * statRatio * stab * (0.35 + 0.65 * acc)
	if prio > 0 then score = score * (1 + prio * 0.18) end
	if crit > 0 then score = score * (1 + crit * 0.1) end
	return score
end

function AI.pickMoveToForget(mon, newMoveId)
	if not mon or not newMoveId or type(mon.moves) ~= "table" then return nil end
	local newScore = AI.scoreMoveForMon(mon, newMoveId)
	local worstSlot, worstScore, worstName = nil, 1e9, "?"
	for slot = 1, 4 do
		local mv = mon.moves[slot]
		if mv and mv.id then
			local sc = AI.scoreMoveForMon(mon, mv.id)
			if sc < worstScore then
				worstScore = sc
				worstSlot = slot
				local md = Mod.Data and Mod.Data.Moves and Mod.Data.Moves[mv.id]
				worstName = (md and md.name) or tostring(mv.id)
			end
		end
	end
	local newMd = Mod.Data and Mod.Data.Moves and Mod.Data.Moves[newMoveId]
	local newName = (newMd and newMd.name) or tostring(newMoveId)
	if worstSlot and newScore > worstScore * 1.04 then
		setHUD("SKILL AI ▶ Learned " .. newName, string.format("%s forgot %s (%.0f → %.0f)", getMonName(mon), worstName, worstScore, newScore))
		return worstSlot
	end
	setHUD("SKILL AI ▶ Skipped " .. newName, string.format("%s kept stronger moveset (%.0f <= %.0f)", getMonName(mon), newScore, worstScore))
	return nil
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
		elseif cfg.shinyHuntFlee then
			setHUD("FLEE ▶ Shiny Hunt", "Skipping " .. getMonName(foeMon))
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
		setHUD("FIGHT ▶ " .. bestMove.name, bestMove.tag .. " · Outspeeds")
		return { kind = "fight", slot = bestMove.slot }
	end

	if cfg.smartHeal and not ctx.onlyFight and hpPct <= cfg.healThresholdPct and foeThreat >= myHp * 0.65 then
		local healItem = AI.pickBestHealItem()
		if healItem then
			setHUD("HEAL ▶ " .. healItem, string.format("HP %.0f%% · Threat ~%d dmg", hpPct, foeThreat))
			return { kind = "item", item = healItem, target = curIdx }
		end
	end

	if cfg.smartSwitch and not ctx.onlyFight and #party > 1 and foeMon then
		local walled = (not bestMove) or (bestMove.eff <= 0.5 and not bestMove.isKO)
		local lethalDanger = (not outspeeds) and (foeThreat >= myHp) and (foeEff >= 2)
		if walled or lethalDanger then
			local swIdx, _, swReason = AI.bestSwitchFor(party, curIdx, foeMon)
			if swIdx then
				setHUD("SWITCH ▶ Slot #" .. swIdx, (walled and "Walled! " or "Danger! ") .. swReason)
				return { kind = "switch", index = swIdx }
			end
		end
	end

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
		return { map = mapName, x = tx, y = ty, npc = tgt.npc, isNpc = isNpc }, objText
	end
	return nil, objText
end

local function findAdjacentWarp(mapName, tx, ty)
	local md = getMapEntry(mapName)
	if not md then return nil end
	for _, list in ipairs({ md.warps, md.exits }) do
		if type(list) == "table" then
			for _, w in ipairs(list) do
				if type(w) == "table" and w.to and w.x and w.y then
					if math.abs(tonumber(w.x) - tx) + math.abs(tonumber(w.y) - ty) <= 1 then
						return w
					end
				end
			end
		end
	end
	return nil
end

function Quest.walkToTarget()
	local G = Mod.Save and Mod.Save.G
	if not G or G.inBattle then return false, "In battle / busy" end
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
				local w = findAdjacentWarp(tgt.map, tgt.x, tgt.y)
				if w and Mod.Overworld and Mod.Overworld.load then
					pcall(Mod.Overworld.load, w.to, tonumber(w.tx) or 5, tonumber(w.ty) or 5, w.dir or "up")
					State.lastQuestTp = os.clock()
					return true, "Entered portal → " .. tostring(w.to)
				end
			end
			if Mod.Input and Mod.Input.pressed then pcall(function() Mod.Input.pressed:Fire("A") end) end
			return true, string.format("Reached %s — interacting!", tostring(tgt.npc or tgt.map))
		end
		hum:MoveTo(destPos)
		return true, string.format("Walking → %s (%.0f studs)", tostring(tgt.npc or tgt.map), dist)
	end
	return Quest.teleportToTarget()
end

function Quest.teleportToTarget()
	local G = Mod.Save and Mod.Save.G
	if not G or G.inBattle or not Mod.Overworld or not Mod.Overworld.load then return false, "In battle / busy" end
	local tgt, objText = Quest.resolveTarget()
	if not tgt then return false, "No target: " .. tostring(objText) end

	-- If target is a cave/door/portal warp tile (or 1 tile adjacent to one), step straight through it!
	if not tgt.isNpc then
		local w = findAdjacentWarp(tgt.map, tgt.x, tgt.y)
		if w then
			local okW = pcall(Mod.Overworld.load, w.to, tonumber(w.tx) or 5, tonumber(w.ty) or 5, w.dir or "up")
			if okW then
				State.lastQuestTp = os.clock()
				return true, string.format("Portal → %s (%d,%d)", tostring(w.to), tonumber(w.tx) or 5, tonumber(w.ty) or 5)
			end
		end
	end

	-- If already on tgt.map and within 2 tiles of target, DO NOT reload the map! Just walk/interact to trigger onStep/NPC.
	local curMap = (Mod.Overworld and Mod.Overworld.state and Mod.Overworld.state.mapName) or (G.location and G.location.map)
	local pl = Mod.Overworld and Mod.Overworld.state and Mod.Overworld.state.player
	if curMap == tgt.map and pl and pl.x and pl.y then
		local manDist = math.abs(tonumber(pl.x) - tgt.x) + math.abs(tonumber(pl.y) - tgt.y)
		if manDist <= 2 then
			State.lastQuestTp = os.clock()
			if tgt.isNpc then
				if Mod.Input and Mod.Input.pressed then pcall(function() Mod.Input.pressed:Fire("A") end) end
				return true, "Talking to " .. tostring(tgt.npc)
			else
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
		for _, off in ipairs({ { 0, 1, "up" }, { 0, -1, "down" }, { -1, 0, "right" }, { 1, 0, "left" } }) do
			local cx, cy = tgt.x + off[1], tgt.y + off[2]
			if not md or (cx >= 0 and cy >= 0 and cx < (md.w or 999) and cy < (md.h or 999)) then
				px, py, dir = cx, cy, off[3]
				break
			end
		end
	end

	local ok = pcall(Mod.Overworld.load, tgt.map, px, py, dir)
	if ok then
		State.lastQuestTp = os.clock()
		task.delay(0.35, function()
			if tgt.isNpc then
				if Mod.Input and Mod.Input.pressed then pcall(function() Mod.Input.pressed:Fire("A") end) end
			else
				-- Trigger onStep callbacks for tile/causeway/stealth quest triggers (e.g. Pacifista y >= 9)
				local ch = LocalPlayer.Character
				local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
				local hum = ch and ch:FindFirstChildOfClass("Humanoid")
				if hrp and hum then
					pcall(function() hum:MoveTo(hrp.Position + Vector3.new(0, 0, 5)) end)
				end
				if Mod.Input and Mod.Input.pressed then
					pcall(function() Mod.Input.pressed:Fire("down") end)
					task.wait(0.15)
					pcall(function() Mod.Input.pressed:Fire("A") end)
				end
			end
		end)
		return true, string.format("TP → %s (%d,%d)", tgt.map, px, py)
	end
	return false, "Warp failed"
end

function Quest.stepWildGrass()
	local G = Mod.Save and Mod.Save.G
	if not G or G.inBattle or not Mod.Overworld or not Mod.Overworld.state then return end
	local st = Mod.Overworld.state
	local m = st.map
	if not m or not m.grass then return end
	local w, h = m.w or 0, m.h or 0
	for y = 0, h - 1 do
		for x = 0, w - 1 do
			local idx = y * w + x + 1
			if string.sub(m.grass, idx, idx) == "1" then
				pcall(Mod.Overworld.load, st.mapName, x, y, (math.random(1, 2) == 1) and "left" or "right")
				if Mod.Input and Mod.Input.pressed then
					pcall(function() Mod.Input.pressed:Fire((math.random(1, 2) == 1) and "left" or "right") end)
				end
				return
			end
		end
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

local function raidStep()
	if not Mod.RaidScreen or not Mod.RaidScreen.call then return end
	local st = Mod.RaidScreen.call("state")
	if type(st) ~= "table" then return end
	if not st.party and not st.inRaid then
		Mod.RaidScreen.call("create", cfg.raidId, cfg.raidDiff)
		task.wait(0.4)
		Mod.RaidScreen.call("start")
	elseif st.party and not st.started then
		Mod.RaidScreen.call("start")
	end
end

-- ============================================================================
-- HOOKS (Formulas + BattleUI + Fast Battle)
-- ============================================================================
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
				if cfg.accuracy100 then return 99 end
				return State.orig.accStageMul(a1)
			end
		end
		if not State.orig.damage and Mod.Formulas.damage then
			State.orig.damage = Mod.Formulas.damage
			Mod.Formulas.damage = function(atkB, defB, move, opts)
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
					end
				end
				return State.orig.ChooseAction(self, playerMon, bag, ctx)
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
		if not State.orig.LearnMove and Mod.BattleUI.LearnMove then
			State.orig.LearnMove = Mod.BattleUI.LearnMove
			Mod.BattleUI.LearnMove = function(self, mon, newMoveId)
				if cfg.autoLearnBestMove then
					local ok, slot = pcall(AI.pickMoveToForget, mon, newMoveId)
					if ok then task.wait(0.1) return slot end
				end
				return State.orig.LearnMove(self, mon, newMoveId)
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

	if Mod.SkillAnim and type(Mod.SkillAnim.play) == "function" and not State.orig.skillPlay then
		State.orig.skillPlay = Mod.SkillAnim.play
		Mod.SkillAnim.play = function(...)
			if cfg.fastBattle then return end
			return State.orig.skillPlay(...)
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
	hookMiniMethod(Mod.Minigames48, "tag", "m48Tag", "Hueco Mundo Tag")
	hookMiniMethod(Mod.Minigames48, "surf", "m48Surf", "Dune Surf")
	hookMiniMethod(Mod.Minigames48, "cura", "m48Cura", "Heal Minigame")
	hookMiniMethod(Mod.Minigames49, "pilar", "m49Pilar", "Pillar Minigame", 1)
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
		if State.orig.ChooseSwitch then Mod.BattleUI.ChooseSwitch = State.orig.ChooseSwitch end
		if State.orig.LearnMove then Mod.BattleUI.LearnMove = State.orig.LearnMove end
		if State.orig.ChooseMoveToForget then Mod.BattleUI.ChooseMoveToForget = State.orig.ChooseMoveToForget end
	end
	if Mod.SkillAnim and State.orig.skillPlay then Mod.SkillAnim.play = State.orig.skillPlay end
	if Mod.ResinaMinigame and State.orig.resinaPlay then Mod.ResinaMinigame.play = State.orig.resinaPlay end
	if Mod.CorteSelo and State.orig.corteJogar then Mod.CorteSelo.jogar = State.orig.corteJogar end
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
	Bg = Color3.fromRGB(13, 15, 22),
	Sidebar = Color3.fromRGB(17, 20, 29),
	Header = Color3.fromRGB(16, 19, 28),
	Card = Color3.fromRGB(22, 26, 38),
	CardHover = Color3.fromRGB(28, 33, 48),
	Input = Color3.fromRGB(15, 18, 27),
	Border = Color3.fromRGB(40, 47, 68),
	Text = Color3.fromRGB(241, 245, 253),
	Muted = Color3.fromRGB(148, 160, 186),
	Accent = Color3.fromRGB(99, 102, 241),
	AccentBright = Color3.fromRGB(129, 140, 248),
	Cyan = Color3.fromRGB(56, 189, 248),
	Green = Color3.fromRGB(34, 197, 94),
	Amber = Color3.fromRGB(245, 158, 11),
	Red = Color3.fromRGB(239, 68, 68),
	ToggleOff = Color3.fromRGB(46, 53, 74),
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
		BackgroundColor3 = Color3.fromRGB(14, 17, 27), BorderSizePixel = 0, ClipsDescendants = true,
	}, parent)
	corner(box, math.max(8, math.floor(sizePx * 0.28)))
	mk("UIGradient", { Rotation = 135, Color = ColorSequence.new(Color3.fromRGB(28, 34, 54), Color3.fromRGB(10, 12, 20)) }, box)
	local ring = stroke(box, Color3.new(1, 1, 1), 1.8)
	mk("UIGradient", { Rotation = 45, Color = ColorSequence.new(THEME.Accent, THEME.Cyan) }, ring)

	local innerDim = math.floor(sizePx * 0.56)
	local diamond = mk("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(innerDim, innerDim), Rotation = 45, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1,
	}, box)
	corner(diamond, math.max(3, math.floor(sizePx * 0.09)))
	local dStroke = mk("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 0.72, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, diamond)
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
		BackgroundColor3 = Color3.fromRGB(14, 17, 27), BorderSizePixel = 0, ZIndex = 3,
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
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(228, 236, 255)),
			ColorSequenceKeypoint.new(1, THEME.AccentBright),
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

-- Top-center Tactical HUD
local hud = mk("Frame", { Size = UDim2.fromOffset(450, 52), Position = UDim2.new(0.5, -225, 0, 10), BackgroundColor3 = THEME.Bg, BackgroundTransparency = 0.08, Visible = cfg.tacticalHUD }, hubGui)
corner(hud, 12); stroke(hud, THEME.Accent, 1.3)
State.ui.hudFrame = hud
State.ui.hudTitle = mk("TextLabel", { Size = UDim2.new(1, -20, 0, 22), Position = UDim2.fromOffset(10, 5), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = THEME.Cyan, TextXAlignment = Enum.TextXAlignment.Left, Text = "X-HUB GENIUS AI  ·  Ready" }, hud)
State.ui.hudSub = mk("TextLabel", { Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(10, 27), BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = THEME.Muted, TextXAlignment = Enum.TextXAlignment.Left, Text = "Simulating exact damage, effectiveness, speed & switch counters" }, hud)

-- Main APL-style Window
local win = mk("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(660, 448), BackgroundColor3 = THEME.Bg, BorderSizePixel = 0, Active = true, Draggable = true,
}, hubGui)
corner(win, 14); stroke(win, THEME.Border, 1.3)
local winScale: UIScale = mk("UIScale", { Scale = 1 }, win)

-- Header
local header = mk("Frame", { Size = UDim2.new(1, 0, 0, 50), BackgroundColor3 = THEME.Header, BorderSizePixel = 0 }, win)
corner(header, 14)
mk("Frame", { Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 1, -14), BackgroundColor3 = THEME.Header, BorderSizePixel = 0 }, header)
mk("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = THEME.Border, BorderSizePixel = 0 }, header)
buildXLogo(header, 30, UDim2.fromOffset(12, 10))
mk("TextLabel", { Size = UDim2.fromOffset(180, 20), Position = UDim2.fromOffset(50, 7), BackgroundTransparency = 1, Text = "X-HUB", TextColor3 = THEME.Text, Font = Enum.Font.GothamBold, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left }, header)
mk("TextLabel", { Size = UDim2.fromOffset(260, 14), Position = UDim2.fromOffset(50, 27), BackgroundTransparency = 1, Text = "Aniemon · v1.1.0", TextColor3 = THEME.Muted, Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left }, header)

local minBtn: TextButton = mk("TextButton", {
	Size = UDim2.fromOffset(30, 26), Position = UDim2.new(1, -40, 0.5, -13),
	BackgroundColor3 = THEME.Card, Text = "–", TextColor3 = THEME.Muted, Font = Enum.Font.GothamBold, TextSize = 14, AutoButtonColor = false, BorderSizePixel = 0,
}, header)
corner(minBtn, 7); stroke(minBtn, THEME.Border, 1)

-- Sidebar
local sidebar = mk("Frame", { Size = UDim2.new(0, 156, 1, -50), Position = UDim2.fromOffset(0, 50), BackgroundColor3 = THEME.Sidebar, BorderSizePixel = 0 }, win)
corner(sidebar, 14)
mk("Frame", { Size = UDim2.new(0, 14, 1, 0), Position = UDim2.new(1, -14, 0, 0), BackgroundColor3 = THEME.Sidebar, BorderSizePixel = 0 }, sidebar)
mk("Frame", { Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, 0), BackgroundColor3 = THEME.Sidebar, BorderSizePixel = 0 }, sidebar)
mk("Frame", { Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), BackgroundColor3 = THEME.Border, BorderSizePixel = 0 }, sidebar)

local navScroll = mk("Frame", { Size = UDim2.new(1, -16, 1, -46), Position = UDim2.fromOffset(8, 10), BackgroundTransparency = 1 }, sidebar)
mk("UIListLayout", { Padding = UDim.new(0, 5) }, navScroll)
mk("TextLabel", { Size = UDim2.new(1, -16, 0, 20), Position = UDim2.new(0, 8, 1, -28), BackgroundTransparency = 1, Text = "Toggle: RightShift", TextColor3 = THEME.Muted, Font = Enum.Font.Gotham, TextSize = 11 }, sidebar)

-- Floating 44x44 Circular X-HUB Logo Toggle Button (Exact APL Style)
local toggleBtn: TextButton = mk("TextButton", {
	Name = "MinimizeButton", Size = UDim2.fromOffset(44, 44), Position = UDim2.new(0.5, -22, 0, 12),
	BackgroundTransparency = 1, Text = "", AutoButtonColor = false, BorderSizePixel = 0,
}, toggleGui)
local pillScale: UIScale = mk("UIScale", { Scale = 1 }, toggleBtn)
buildXLogo(toggleBtn, 44, UDim2.fromOffset(0, 0))
trackConn(toggleBtn.MouseEnter:Connect(function() tw(pillScale, 0.12, { Scale = 1.08 }) end))
trackConn(toggleBtn.MouseLeave:Connect(function() tw(pillScale, 0.12, { Scale = 1 }) end))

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
trackConn(toggleBtn.MouseButton1Click:Connect(function() setHubVisible(true) end))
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
		Size = UDim2.new(1, -172, 1, -64), Position = UDim2.fromOffset(164, 58),
		BackgroundTransparency = 1, ScrollBarThickness = 4, ScrollBarImageColor3 = THEME.Border,
		AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0), Visible = false,
	}, win)
	mk("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, page)
	mk("UIPadding", { PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 10) }, page)

	local nb: TextButton = mk("TextButton", {
		Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = THEME.Card, Text = "", AutoButtonColor = false, BorderSizePixel = 0,
	}, navScroll)
	corner(nb, 9)
	local bar = mk("Frame", { Size = UDim2.new(0, 3, 0, 18), Position = UDim2.new(0, 0, 0.5, -9), BackgroundColor3 = THEME.Accent, BorderSizePixel = 0, Visible = false }, nb)
	corner(bar, 2)
	local lbl = mk("TextLabel", { Size = UDim2.new(1, -18, 1, 0), Position = UDim2.fromOffset(12, 0), BackgroundTransparency = 1, Text = name, TextColor3 = THEME.Muted, Font = Enum.Font.GothamBold, TextSize = 12.5, TextXAlignment = Enum.TextXAlignment.Left }, nb)

	trackConn(nb.MouseButton1Click:Connect(function()
		for k, p in pairs(kit.pages) do p.Visible = (k == name) end
		for k, info in pairs(kit.navBtns) do
			local on = (k == name)
			tw(info.btn, 0.12, { BackgroundColor3 = on and THEME.CardHover or THEME.Sidebar })
			info.lbl.TextColor3 = on and THEME.Text or THEME.Muted
			info.bar.Visible = on
		end
	end))
	kit.pages[name] = page
	kit.navBtns[name] = { btn = nb, lbl = lbl, bar = bar }
	return page
end

function kit.section(page: ScrollingFrame, title: string)
	mk("TextLabel", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, Text = string.upper(title), TextColor3 = THEME.AccentBright, Font = Enum.Font.GothamBold, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = nextOrd() }, page)
end

function kit.toggle(page: ScrollingFrame, title: string, desc: string, key: string, cb: ((boolean) -> ())?)
	local card: TextButton = mk("TextButton", { Size = UDim2.new(1, 0, 0, 50), BackgroundColor3 = THEME.Card, Text = "", AutoButtonColor = false, BorderSizePixel = 0, LayoutOrder = nextOrd() }, page)
	corner(card, 10); stroke(card, THEME.Border, 1)
	mk("TextLabel", { Size = UDim2.new(1, -76, 0, 17), Position = UDim2.fromOffset(14, 7), BackgroundTransparency = 1, Text = title, TextColor3 = THEME.Text, Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, card)
	mk("TextLabel", { Size = UDim2.new(1, -76, 0, 15), Position = UDim2.fromOffset(14, 26), BackgroundTransparency = 1, Text = desc, TextColor3 = THEME.Muted, Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, card)

	local track = mk("Frame", { Size = UDim2.fromOffset(42, 22), Position = UDim2.new(1, -56, 0.5, -11), BackgroundColor3 = cfg[key] and THEME.Accent or THEME.ToggleOff, BorderSizePixel = 0 }, card)
	corner(track, 11)
	local knob = mk("Frame", { Size = UDim2.fromOffset(16, 16), Position = cfg[key] and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, track)
	corner(knob, 8)

	trackConn(card.MouseEnter:Connect(function() tw(card, 0.12, { BackgroundColor3 = THEME.CardHover }) end))
	trackConn(card.MouseLeave:Connect(function() tw(card, 0.12, { BackgroundColor3 = THEME.Card }) end))
	trackConn(card.MouseButton1Click:Connect(function()
		cfg[key] = not cfg[key]
		saveHubConfig()
		local on = cfg[key] == true
		tw(track, 0.14, { BackgroundColor3 = on and THEME.Accent or THEME.ToggleOff })
		tw(knob, 0.14, { Position = on and UDim2.fromOffset(23, 3) or UDim2.fromOffset(3, 3) })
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
		local b: TextButton = mk("TextButton", {
			Size = UDim2.new(1 / n, -((n - 1) * 4) / n, 1, 0),
			BackgroundColor3 = (cfg[key] == opt.v) and THEME.Accent or THEME.Input,
			Text = opt.t, TextColor3 = (cfg[key] == opt.v) and Color3.new(1, 1, 1) or THEME.Muted,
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
				it.btn.TextColor3 = on and Color3.new(1, 1, 1) or THEME.Muted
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
	local b: TextButton = mk("TextButton", {
		Size = UDim2.fromOffset(116, 28), Position = UDim2.new(1, -128, 0.5, -14),
		BackgroundColor3 = accent or THEME.Accent, Text = btnText, TextColor3 = Color3.new(1, 1, 1),
		Font = Enum.Font.GothamBold, TextSize = 11.5, AutoButtonColor = false, BorderSizePixel = 0,
	}, card)
	corner(b, 7)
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

kit.section(tWild, "Wild Farm, Shiny & Alpha Hunter")
kit.toggle(tWild, "Auto Wild Farm (Current Zone)", "Auto-steps on grass, fights with Genius AI & auto-heals", "autoWildFarm")
kit.toggle(tWild, "Auto-Catch Shiny Aniemons", "Throws best orb + sends Webhook when Shiny spawns", "autoCatchShiny")
kit.toggle(tWild, "Auto-Catch Alpha Aniemons", "Throws best orb + sends Webhook when Alpha spawns", "autoCatchAlpha")
kit.toggle(tWild, "Shiny Hunt Auto-Flee", "Instantly flees non-Shiny / non-Alpha / non-target wilds", "shinyHuntFlee")
kit.input(tWild, "Target Species Sniper", "Auto-catch matching Aniemon name (leave blank to disable)", "e.g. gojo, sukuna, luffy", "targetSpecies")
kit.toggle(tWild, "Infinite Repel", "Disables random wild encounters while exploring", "infiniteRepel")

-- 4. Raids & Bosses
kit.section(tRaid, "Multiplayer Raids (AA_Raid)")
local raidOpts = {}
if Mod.Raids and type(Mod.Raids.list) == "table" then
	for id, r in pairs(Mod.Raids.list) do table.insert(raidOpts, { t = tostring(r.name or id), v = id }) end
end
if #raidOpts == 0 then raidOpts = { { t = "Ulquiorra", v = "ulquiorra" }, { t = "DIO", v = "dio" } } end
kit.segmented(tRaid, "Raid Target", "Select which Raid boss to create/farm", raidOpts, "raidId")
kit.segmented(tRaid, "Raid Difficulty", "Easy (1-4 players, AI fill) or Hard (4 players)", { { t = "Easy", v = "easy" }, { t = "Hard", v = "hard" } }, "raidDiff")
kit.toggle(tRaid, "Auto Raid Farm", "Auto-creates/starts selected raid & fights with Genius AI", "autoRaid")
kit.button(tRaid, "Check Live Raid Pity", "Fetches your current raid drop pity from AA_Raid", "Check Pity", THEME.Cyan, function()
	if Mod.RaidScreen and Mod.RaidScreen.call then
		local res = Mod.RaidScreen.call("pity", cfg.raidId)
		toast((type(res) == "table" and res.ok) and ("Pity: " .. HttpService:JSONEncode(res.pity or {})) or "Pity unavailable", THEME.Cyan)
	end
end)

-- 5. Party & Bag
kit.section(tParty, "Healing, XP Items & Store")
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
		pcall(Mod.Overworld.load, cfg.tpMap, sx, sy, "down")
		toast("Warped → " .. cfg.tpMap, THEME.Green)
	end
end)

kit.section(tWorld, "Movement & Utility")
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

-- Activate first tab
kit.pages["Genius AI"].Visible = true
kit.navBtns["Genius AI"].btn.BackgroundColor3 = THEME.CardHover
kit.navBtns["Genius AI"].lbl.TextColor3 = THEME.Text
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
			local G = Mod.Save and Mod.Save.G
			if G then
				local inB = (G.inBattle == true)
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

				if cfg.infiniteRepel then G.repel = { steps = 999, item = "repel_max" } end
				if (cfg.fastBattle or cfg.geniusAI or cfg.autoSkipDialog or cfg.autoQuest) and Mod.Dialog then
					Mod.Dialog.speed = 9999
				end

				-- Auto-advance battle & story dialogs so Genius AI / Auto Quest never stalls on text boxes
				if (cfg.geniusAI and inB) or ((cfg.autoSkipDialog or cfg.autoQuest) and not inB) then
					if Mod.Input and Mod.Input.pressed then
						pcall(function() Mod.Input.pressed:Fire("A") end)
					end
				end

				if cfg.autoQuest and not inB then
					if cfg.questMode == "Walk" then
						local okW, msg = Quest.walkToTarget()
						if okW then setHUD("AUTO QUEST (WALK) ▶ " .. msg, "Moving to quest objective...") end
					elseif (os.clock() - State.lastQuestTp) >= 3.0 then
						local okTp, msg = Quest.teleportToTarget()
						if okTp then setHUD("AUTO QUEST (TP) ▶ " .. msg, "Talking / advancing quest...") end
					end
				elseif cfg.autoWildFarm and not inB and (os.clock() - State.lastWildStep) >= 1.2 then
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

toast("X-HUB Aniemon v1.1.0 Loaded!", THEME.Green)
print("[X-HUB Aniemon] v1.1.0 loaded — Exact APL UI + Fixed Genius AI + Auto Quest + 1,000,000x DMG!")
