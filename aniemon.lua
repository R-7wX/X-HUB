-- X-HUB — Aniemon v1.0.0 (Full Suite + Genius Battle AI + Auto Quest + Raids + Same X-HUB UI)
-- PlaceId: 119054758278810 | GameId: 10775161240

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Single-instance guard & clean reload
do
	local G: any = _G
	if typeof(G.__xhub_aniemon_cleanup) == "function" then
		pcall(G.__xhub_aniemon_cleanup)
	end
	G.__xhub_aniemon_run_id = tostring(os.clock()) .. "_" .. tostring(math.random(100000, 999999))
end
local MY_RUN_ID = (_G :: any).__xhub_aniemon_run_id

local uiRoot = (gethui and gethui()) or game:GetService("CoreGui")
for _, c in ipairs(uiRoot:GetChildren()) do
	if c.Name == "XHubAniemonUI" or c.Name == "XHubAniemonToggle" or c.Name == "XHubKeyGate" then
		c:Destroy()
	end
end
for _, c in ipairs(PlayerGui:GetChildren()) do
	if c.Name == "XHubAniemonUI" or c.Name == "XHubAniemonToggle" or c.Name == "XHubKeyGate" then
		c:Destroy()
	end
end

-- ============================================================================
-- X-HUB License Key Gate (Shared across all X-HUB games via RollBrawlHub/key.txt)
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
		kg.Name = "XHubKeyGate"
		kg.ResetOnSpawn = false
		kg.IgnoreGuiInset = true
		kg.DisplayOrder = 1000
		kg.Parent = uiRoot

		local dim = Instance.new("Frame")
		dim.Size = UDim2.fromScale(1, 1)
		dim.BackgroundColor3 = Color3.fromRGB(6, 8, 14)
		dim.BackgroundTransparency = 0.25
		dim.BorderSizePixel = 0
		dim.Parent = kg

		local card = Instance.new("Frame")
		card.Size = UDim2.fromOffset(396, 252)
		card.AnchorPoint = Vector2.new(0.5, 0.5)
		card.Position = UDim2.fromScale(0.5, 0.5)
		card.BackgroundColor3 = Color3.fromRGB(16, 19, 29)
		card.BorderSizePixel = 0
		card.Parent = kg
		Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)
		local st = Instance.new("UIStroke", card)
		st.Color = Color3.fromRGB(60, 110, 190)
		st.Thickness = 1.2

		local hdr = Instance.new("TextLabel")
		hdr.Size = UDim2.new(1, -28, 0, 28)
		hdr.Position = UDim2.fromOffset(14, 14)
		hdr.BackgroundTransparency = 1
		hdr.Font = Enum.Font.GothamBold
		hdr.TextSize = 18
		hdr.TextColor3 = Color3.fromRGB(240, 244, 255)
		hdr.TextXAlignment = Enum.TextXAlignment.Left
		hdr.Text = "X-HUB  ·  License Verification"
		hdr.Parent = card

		local sub = Instance.new("TextLabel")
		sub.Size = UDim2.new(1, -28, 0, 20)
		sub.Position = UDim2.fromOffset(14, 42)
		sub.BackgroundTransparency = 1
		sub.Font = Enum.Font.Gotham
		sub.TextSize = 12
		sub.TextColor3 = Color3.fromRGB(148, 163, 184)
		sub.TextXAlignment = Enum.TextXAlignment.Left
		sub.Text = "Aniemon · 1 Key works across all X-HUB games"
		sub.Parent = card

		local box = Instance.new("TextBox")
		box.Size = UDim2.new(1, -28, 0, 38)
		box.Position = UDim2.fromOffset(14, 76)
		box.BackgroundColor3 = Color3.fromRGB(24, 29, 44)
		box.Font = Enum.Font.Code
		box.TextSize = 14
		box.TextColor3 = Color3.fromRGB(240, 244, 255)
		box.PlaceholderText = "XHUB-XXXX-XXXX-XXXX"
		box.PlaceholderColor3 = Color3.fromRGB(100, 116, 139)
		box.Text = savedKey
		box.ClearTextOnFocus = false
		box.Parent = card
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)

		local msgLbl = Instance.new("TextLabel")
		msgLbl.Size = UDim2.new(1, -28, 0, 28)
		msgLbl.Position = UDim2.fromOffset(14, 122)
		msgLbl.BackgroundTransparency = 1
		msgLbl.Font = Enum.Font.Gotham
		msgLbl.TextSize = 11.5
		msgLbl.TextColor3 = initialErr ~= "" and Color3.fromRGB(248, 113, 113) or Color3.fromRGB(148, 163, 184)
		msgLbl.TextXAlignment = Enum.TextXAlignment.Left
		msgLbl.TextWrapped = true
		msgLbl.Text = initialErr ~= "" and initialErr or "Get a free 12h/24h/48h key at getkey.xhub.aytk.space"
		msgLbl.Parent = card

		local verifyBtn = Instance.new("TextButton")
		verifyBtn.Size = UDim2.new(0.5, -18, 0, 38)
		verifyBtn.Position = UDim2.fromOffset(14, 162)
		verifyBtn.BackgroundColor3 = Color3.fromRGB(46, 229, 157)
		verifyBtn.Font = Enum.Font.GothamBold
		verifyBtn.TextSize = 13
		verifyBtn.TextColor3 = Color3.fromRGB(8, 22, 16)
		verifyBtn.Text = "Verify Key"
		verifyBtn.Parent = card
		Instance.new("UICorner", verifyBtn).CornerRadius = UDim.new(0, 8)

		local getKeyBtn = Instance.new("TextButton")
		getKeyBtn.Size = UDim2.new(0.5, -18, 0, 38)
		getKeyBtn.Position = UDim2.new(0.5, 4, 0, 162)
		getKeyBtn.BackgroundColor3 = Color3.fromRGB(37, 99, 235)
		getKeyBtn.Font = Enum.Font.GothamBold
		getKeyBtn.TextSize = 13
		getKeyBtn.TextColor3 = Color3.fromRGB(240, 246, 255)
		getKeyBtn.Text = "Get Key (Copy URL)"
		getKeyBtn.Parent = card
		Instance.new("UICorner", getKeyBtn).CornerRadius = UDim.new(0, 8)

		local closeKg = Instance.new("TextButton")
		closeKg.Size = UDim2.new(1, -28, 0, 28)
		closeKg.Position = UDim2.fromOffset(14, 210)
		closeKg.BackgroundColor3 = Color3.fromRGB(28, 34, 50)
		closeKg.Font = Enum.Font.Gotham
		closeKg.TextSize = 12
		closeKg.TextColor3 = Color3.fromRGB(148, 163, 184)
		closeKg.Text = "Cancel"
		closeKg.Parent = card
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
			busy = true
			verifyBtn.Text = "Checking..."
			local okV, msgV = verifyKeyRemote(box.Text, hwid)
			if okV then
				if typeof(env.makefolder) == "function" then pcall(env.makefolder, "RollBrawlHub") end
				if typeof(env.writefile) == "function" then pcall(env.writefile, KEY_FILE, box.Text) end
				unlocked = true
			else
				msgLbl.TextColor3 = Color3.fromRGB(248, 113, 113)
				msgLbl.Text = msgV
				verifyBtn.Text = "Verify Key"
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
if not AA then
	warn("[X-HUB Aniemon] AventuraAnime folder not found.")
	return
end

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
	CombatAnim = reqMod(ClientFolder and ClientFolder:FindFirstChild("CombatAnim")),
	SkillAnim = reqMod(ClientFolder and ClientFolder:FindFirstChild("SkillAnim")),
	Save = reqMod(ClientFolder and ClientFolder:FindFirstChild("Save")),
	StoreClient = reqMod(ClientFolder and ClientFolder:FindFirstChild("StoreClient")),
	ObjectiveHUD = reqMod(ClientFolder and ClientFolder:FindFirstChild("ObjectiveHUD")),
	Overworld = reqMod(ClientFolder and ClientFolder:FindFirstChild("Overworld")),
	Dialog = reqMod(ClientFolder and ClientFolder:FindFirstChild("Dialog")),
	Input = reqMod(ClientFolder and ClientFolder:FindFirstChild("Input")),
	RaidScreen = reqMod(ClientFolder and ClientFolder:FindFirstChild("RaidScreen")),
}

local Rem = {
	Raid = ReplicatedStorage:FindFirstChild("AA_Raid"),
	RaidEv = ReplicatedStorage:FindFirstChild("AA_RaidEv"),
	SaveFolder = ReplicatedStorage:FindFirstChild("AventuraAnimeSave"),
	Mount = AA:FindFirstChild("MountRemote"),
}

-- ============================================================================
-- CONFIG & STATE
-- ============================================================================
local cfg = {
	-- Genius Battle AI
	geniusAI = true,
	tacticalHUD = true,
	smartSwitch = true,
	smartHeal = true,
	healThresholdPct = 35,
	autoSwitchOnFaint = true,
	fastBattle = true,
	thinkDelay = 0.12,

	-- Combat Mods
	catch100 = false,
	flee100 = false,
	alwaysCrit = false,
	accuracy100 = false,
	dmgMult = 1,
	enemyDmgMult = 1,

	-- Wild, Shiny & Quest
	autoWildFarm = false,
	autoCatchShiny = true,
	autoCatchAlpha = true,
	targetSpecies = "",
	shinyHuntFlee = false,
	autoQuest = false,
	autoSkipDialog = false,
	infiniteRepel = false,

	-- Raids & Bosses
	autoRaid = false,
	raidId = "ulquiorra",
	raidDiff = "easy",
	autoBoss = false,
	bossId = "kizaru",

	-- Party & Bag
	autoHealAfterBattle = true,
	autoUseXp = false,
	xpSlot = 1,
	autoSaveInterval = false,

	-- World & Misc
	walkSpeed = 16,
	antiAfk = true,
	webhookUrl = "",
	whShiny = true,
	whRaid = true,
	redeemCode = "",
	tpMap = "vila",
}

local State = {
	alive = true,
	lastBattle = false,
	lastQuestTp = 0,
	lastRaidTick = 0,
	lastSaveTick = 0,
	lastWildStep = 0,
	shinyAlertedUid = "",
	orig = {},
	ui = {},
}

-- ============================================================================
-- HELPERS + WEBHOOK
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
				Url = url,
				Method = "POST",
				Headers = { ["Content-Type"] = "application/json" },
				Body = HttpService:JSONEncode({
					username = "X-HUB · Aniemon",
					embeds = {{
						title = title,
						description = desc,
						color = color or 3073437,
						footer = { text = "X-HUB Aniemon v1.0 · " .. LocalPlayer.Name },
					}},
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
-- GENIUS TACTICAL BATTLE AI ENGINE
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

	if Mod.Data and Mod.Data.Abilities and atkMon.ability then
		local ab = Mod.Data.Abilities[atkMon.ability]
		local maxHp = math.max(1, tonumber(atkStats.hp) or 1)
		if ab and ab.pinch == moveData.type and (atkMon.hp or maxHp) <= math.floor(maxHp / 3) then
			power = math.floor(power * 1.5)
		end
	end

	local hits = 1
	if Mod.BattleLogic and Mod.BattleLogic.hitsOf then
		local ok, h = pcall(Mod.BattleLogic.hitsOf, moveData)
		if ok and tonumber(h) and tonumber(h) > 1 then hits = tonumber(h) end
	end

	local base = math.floor(math.floor(math.floor(2 * level / 5 + 2) * power * atkVal / defVal) / 50) + 2
	local stab = (moveData.type and table.find(atkTypes, moveData.type) ~= nil) and 1.5 or 1.0
	local burn = (isPhys and atkMon.status == "BRN") and 0.5 or 1.0

	local heldMul = 1.0
	if Mod.BattleLogic and Mod.BattleLogic.heldRule then
		local ok, hr = pcall(Mod.BattleLogic.heldRule, atkMon)
		if ok and type(hr) == "table" and hr.kind == "boost" and hr.type == moveData.type then
			heldMul = hr.mult or 1.2
		end
	end

	local minDmg = math.max(1, math.floor(math.floor(math.floor(base * 85 / 100) * stab) * eff * burn * heldMul)) * hits
	local avgDmg = math.max(1, math.floor(math.floor(math.floor(base * 93 / 100) * stab) * eff * burn * heldMul)) * hits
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
		local mv = myMon.moves and myMon.moves[slot]
		if mv and (tonumber(mv.pp) or 0) > 0 and not (blocked and blocked[slot]) then
			local mData = Mod.Data and Mod.Data.Moves and Mod.Data.Moves[mv.id]
			if mData then
				local acc = math.clamp(tonumber(mData.acc) or 100, 1, 100) / 100
				local prio = tonumber(mData.prio or mData.priority) or 0
				local minDmg, avgDmg, eff = AI.estimateMoveDamage(myMon, foeMon, mData)
				local score, tag = 0, ""

				if mData.cat ~= "sta" and avgDmg > 0 then
					if minDmg >= foeHp then
						score = 100000 + prio * 10000 + acc * 5000 + (mv.pp or 1) * 10
						tag = string.format("%.1fx · 1-HIT KO! (%d+ dmg)", eff, minDmg)
					elseif avgDmg >= foeHp then
						score = 70000 + prio * 5000 + acc * 3000 + avgDmg
						tag = string.format("%.1fx · Likely KO (~%d dmg)", eff, avgDmg)
					else
						local prioBonus = (not iOutspeed and surviveHits <= 1.2 and prio > 0) and 8000 or (prio * 150)
						score = (avgDmg * acc) + prioBonus
						if mData.recoil and surviveHits <= 1.5 then score = score * 0.75 end
						tag = string.format("%.1fx · ~%d dmg (%.0f%% acc)", eff, avgDmg, acc * 100)
					end
				elseif mData.cat == "sta" then
					if (mData.heal or mData.drain or tostring(mv.id):lower():find("recover") or tostring(mv.id):lower():find("cura")) and (myHp / myMaxHp) < 0.45 and surviveHits >= 1.1 then
						score, tag = 45000, "Tactical Heal"
					elseif mData.status and not foeMon.status and surviveHits >= 2.2 then
						score, tag = 12000 * acc, "Inflict " .. tostring(mData.status)
					elseif mData.boosts and surviveHits >= 2.5 then
						score, tag = 9000, "Setup Boost"
					else
						score, tag = 1, "Status"
					end
				end

				if not best or score > best.score then
					best = { slot = slot, name = mData.name or mv.id, score = score, minDmg = minDmg, avgDmg = avgDmg, eff = eff, tag = tag, isKO = (minDmg >= foeHp) }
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

function AI.decideAction(playerMon, foeMon, ctx)
	ctx = ctx or {}
	local party = ctx.playerParty or (Mod.Save and Mod.Save.G and Mod.Save.G.party) or {}
	local curIdx = table.find(party, playerMon) or 1

	if ctx.wild and not ctx.onlyFight then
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
	local myHp = tonumber(playerMon.hp) or 1
	local myMaxHp = math.max(1, tonumber(playerMon.stats and playerMon.stats.hp) or myHp)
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

	if cfg.smartSwitch and not ctx.onlyFight and #party > 1 then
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

	-- 1. Resolve NPC coordinates directly from MapData[mapName] or Save.G.npcPos
	if isNpc and type(Mod.MapData) == "table" then
		local function findIn(mk, md)
			if type(md) ~= "table" or type(md.npcs) ~= "table" then return nil end
			if G.npcPos and G.npcPos[mk .. "." .. tostring(tgt.npc)] then
				local p = G.npcPos[mk .. "." .. tostring(tgt.npc)]
				return mk, tonumber(p.x), tonumber(p.y)
			end
			for _, n in ipairs(md.npcs) do
				if n and (n.id == tgt.npc or n.name == tgt.npc) then
					return mk, tonumber(n.x), tonumber(n.y)
				end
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

	-- 2. If target only specifies a destination map (e.g. "Cross Wisteria Forest to Konoha"), resolve entry/spawn tile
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

function Quest.teleportToTarget()
	local G = Mod.Save and Mod.Save.G
	if not G or G.inBattle or not Mod.Overworld or not Mod.Overworld.load then return false, "Busy / in battle" end
	local tgt, objText = Quest.resolveTarget()
	if not tgt then return false, "No target: " .. tostring(objText) end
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
		task.delay(0.3, function()
			if Mod.Input and Mod.Input.pressed then pcall(function() Mod.Input.pressed:Fire("A") end) end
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
		local qty = tonumber(G.bag[itemId]) or 0
		if qty > 0 then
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
-- INSTALL HOOKS (Formulas + BattleUI + Fast Battle)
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
					o.critAdd = 3
					o.noCrit = false
				end
				local dmg, crit, eff = State.orig.damage(atkB, defB, move, o)
				if atkIsP and cfg.dmgMult ~= 1 and type(dmg) == "number" and dmg > 0 then
					dmg = math.max(1, math.floor(dmg * cfg.dmgMult))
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
			Mod.BattleUI.ChooseAction = function(self, playerMon, foeMon, ctx)
				if cfg.geniusAI then
					local ok, action = pcall(AI.decideAction, playerMon, foeMon, ctx)
					if ok and type(action) == "table" then
						task.wait(math.max(0.03, tonumber(cfg.thinkDelay) or 0.12))
						return action
					end
				end
				return State.orig.ChooseAction(self, playerMon, foeMon, ctx)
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
	end

	if Mod.SkillAnim and type(Mod.SkillAnim.play) == "function" and not State.orig.skillPlay then
		State.orig.skillPlay = Mod.SkillAnim.play
		Mod.SkillAnim.play = function(...)
			if cfg.fastBattle then return end
			return State.orig.skillPlay(...)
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
		if State.orig.ChooseSwitch then Mod.BattleUI.ChooseSwitch = State.orig.ChooseSwitch end
	end
	if Mod.SkillAnim and State.orig.skillPlay then Mod.SkillAnim.play = State.orig.skillPlay end
end

-- ============================================================================
-- X-HUB PREMIUM UI (Matching Anime Pixel Legend X-HUB Layout & Theme)
-- ============================================================================
local TH = {
	bg = Color3.fromRGB(13, 16, 24),
	side = Color3.fromRGB(16, 20, 30),
	card = Color3.fromRGB(22, 27, 41),
	card2 = Color3.fromRGB(29, 36, 54),
	stroke = Color3.fromRGB(45, 56, 82),
	accent = Color3.fromRGB(88, 166, 255),
	mint = Color3.fromRGB(46, 229, 157),
	text = Color3.fromRGB(240, 244, 255),
	dim = Color3.fromRGB(148, 163, 184),
}

local SG = Instance.new("ScreenGui")
SG.Name = "XHubAniemonUI"
SG.ResetOnSpawn = false
SG.DisplayOrder = 999
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
SG.Parent = uiRoot

local function mkCorner(p, r) Instance.new("UICorner", p).CornerRadius = UDim.new(0, r or 10) end
local function mkStroke(p, col, th) local s = Instance.new("UIStroke", p); s.Color = col or TH.stroke; s.Thickness = th or 1; return s end

-- Top-center Tactical HUD
local hud = Instance.new("Frame")
hud.Size = UDim2.fromOffset(440, 52)
hud.Position = UDim2.new(0.5, -220, 0, 10)
hud.BackgroundColor3 = TH.bg
hud.BackgroundTransparency = 0.1
hud.Visible = cfg.tacticalHUD
hud.Parent = SG
mkCorner(hud, 12); mkStroke(hud, TH.mint, 1.2)
State.ui.hudFrame = hud

local hudT = Instance.new("TextLabel")
hudT.Size = UDim2.new(1, -20, 0, 22); hudT.Position = UDim2.fromOffset(10, 5)
hudT.BackgroundTransparency = 1; hudT.Font = Enum.Font.GothamBold; hudT.TextSize = 13
hudT.TextColor3 = TH.mint; hudT.TextXAlignment = Enum.TextXAlignment.Left
hudT.Text = "X-HUB GENIUS AI  ·  Ready"
hudT.Parent = hud; State.ui.hudTitle = hudT

local hudS = Instance.new("TextLabel")
hudS.Size = UDim2.new(1, -20, 0, 18); hudS.Position = UDim2.fromOffset(10, 27)
hudS.BackgroundTransparency = 1; hudS.Font = Enum.Font.Gotham; hudS.TextSize = 11
hudS.TextColor3 = TH.dim; hudS.TextXAlignment = Enum.TextXAlignment.Left
hudS.Text = "Simulating exact damage, effectiveness, speed & switch counters"
hudS.Parent = hud; State.ui.hudSub = hudS

-- Floating X-HUB Pill
local pill = Instance.new("TextButton")
pill.Size = UDim2.fromOffset(92, 32)
pill.Position = UDim2.new(0, 14, 0, 52)
pill.BackgroundColor3 = TH.bg
pill.Font = Enum.Font.GothamBold; pill.TextSize = 12; pill.TextColor3 = TH.mint
pill.Text = "X-HUB"
pill.Parent = SG
mkCorner(pill, 999); mkStroke(pill, TH.accent, 1.3)

-- Main Window (Left Sidebar + Content Area matching Anime Pixel Legend X-HUB)
local win = Instance.new("Frame")
win.Size = UDim2.fromOffset(620, 420)
win.Position = UDim2.new(0.5, -310, 0.5, -210)
win.BackgroundColor3 = TH.bg
win.Active = true; win.Draggable = true
win.Parent = SG
mkCorner(win, 14); mkStroke(win, TH.stroke, 1.2)

pill.MouseButton1Click:Connect(function() win.Visible = not win.Visible end)

-- Top Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 44)
header.BackgroundColor3 = TH.side
header.BorderSizePixel = 0
header.Parent = win
mkCorner(header, 14)

local hTitle = Instance.new("TextLabel")
hTitle.Size = UDim2.new(1, -90, 1, 0); hTitle.Position = UDim2.fromOffset(16, 0)
hTitle.BackgroundTransparency = 1; hTitle.Font = Enum.Font.GothamBold; hTitle.TextSize = 15
hTitle.TextColor3 = TH.text; hTitle.TextXAlignment = Enum.TextXAlignment.Left
hTitle.Text = "X-HUB  ·  Aniemon v1.0"
hTitle.Parent = header

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(28, 24); minBtn.Position = UDim2.new(1, -38, 0.5, -12)
minBtn.BackgroundColor3 = TH.card2; minBtn.Font = Enum.Font.GothamBold; minBtn.TextSize = 13
minBtn.TextColor3 = TH.dim; minBtn.Text = "–"; minBtn.Parent = header
mkCorner(minBtn, 6)
minBtn.MouseButton1Click:Connect(function() win.Visible = false end)

-- Left Sidebar
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 148, 1, -52)
sidebar.Position = UDim2.fromOffset(8, 48)
sidebar.BackgroundColor3 = TH.side
sidebar.Parent = win
mkCorner(sidebar, 10); mkStroke(sidebar, TH.stroke, 1)

local sideLay = Instance.new("UIListLayout", sidebar)
sideLay.Padding = UDim.new(0, 5)
local sidePad = Instance.new("UIPadding", sidebar)
sidePad.PaddingTop = UDim.new(0, 8); sidePad.PaddingLeft = UDim.new(0, 7); sidePad.PaddingRight = UDim.new(0, 7)

-- UI Kit Helpers
local UI = { pages = {}, btns = {} }

function UI.tab(name: string)
	local sf = Instance.new("ScrollingFrame")
	sf.Size = UDim2.new(1, -172, 1, -56)
	sf.Position = UDim2.fromOffset(164, 50)
	sf.BackgroundTransparency = 1; sf.ScrollBarThickness = 4
	sf.AutomaticCanvasSize = Enum.AutomaticSize.Y; sf.CanvasSize = UDim2.new(0, 0, 0, 0)
	sf.Visible = false; sf.Parent = win
	local lay = Instance.new("UIListLayout", sf); lay.Padding = UDim.new(0, 7)

	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 34); b.BackgroundColor3 = TH.card
	b.Font = Enum.Font.GothamBold; b.TextSize = 12; b.TextColor3 = TH.dim
	b.Text = name; b.Parent = sidebar
	mkCorner(b, 8)
	b.MouseButton1Click:Connect(function()
		for k, p in pairs(UI.pages) do p.Visible = (k == name) end
		for k, tb in pairs(UI.btns) do
			tb.BackgroundColor3 = (k == name) and TH.accent or TH.card
			tb.TextColor3 = (k == name) and Color3.fromRGB(8, 14, 24) or TH.dim
		end
	end)
	UI.pages[name] = sf; UI.btns[name] = b
	return sf
end

function UI.section(parent, text)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -6, 0, 20); l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBold; l.TextSize = 11.5; l.TextColor3 = TH.accent
	l.TextXAlignment = Enum.TextXAlignment.Left; l.Text = string.upper(text)
	l.Parent = parent
end

function UI.toggle(parent, label, desc, key, cb)
	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, -6, 0, 44); row.BackgroundColor3 = TH.card; row.Text = ""; row.Parent = parent
	mkCorner(row, 9); mkStroke(row, TH.stroke, 1)

	local l1 = Instance.new("TextLabel")
	l1.Size = UDim2.new(1, -68, 0, 19); l1.Position = UDim2.fromOffset(12, 4)
	l1.BackgroundTransparency = 1; l1.Font = Enum.Font.GothamBold; l1.TextSize = 12.5
	l1.TextColor3 = TH.text; l1.TextXAlignment = Enum.TextXAlignment.Left; l1.Text = label; l1.Parent = row

	local l2 = Instance.new("TextLabel")
	l2.Size = UDim2.new(1, -68, 0, 15); l2.Position = UDim2.fromOffset(12, 24)
	l2.BackgroundTransparency = 1; l2.Font = Enum.Font.Gotham; l2.TextSize = 10.5
	l2.TextColor3 = TH.dim; l2.TextXAlignment = Enum.TextXAlignment.Left; l2.Text = desc; l2.Parent = row

	local b = Instance.new("TextLabel")
	b.Size = UDim2.fromOffset(44, 22); b.Position = UDim2.new(1, -54, 0.5, -11)
	b.Font = Enum.Font.GothamBold; b.TextSize = 11; b.Parent = row; mkCorner(b, 6)

	local function ref()
		local on = cfg[key] == true
		b.BackgroundColor3 = on and TH.mint or TH.card2
		b.TextColor3 = on and Color3.fromRGB(6, 20, 14) or TH.dim
		b.Text = on and "ON" or "OFF"
	end
	ref()
	row.MouseButton1Click:Connect(function()
		cfg[key] = not cfg[key]; ref()
		if cb then pcall(cb, cfg[key]) end
	end)
end

function UI.cycle(parent, label, options, key)
	local row = Instance.new("TextButton")
	row.Size = UDim2.new(1, -6, 0, 36); row.BackgroundColor3 = TH.card; row.Text = ""; row.Parent = parent
	mkCorner(row, 9); mkStroke(row, TH.stroke, 1)

	local l1 = Instance.new("TextLabel")
	l1.Size = UDim2.new(1, -138, 1, 0); l1.Position = UDim2.fromOffset(12, 0)
	l1.BackgroundTransparency = 1; l1.Font = Enum.Font.GothamBold; l1.TextSize = 12.5
	l1.TextColor3 = TH.text; l1.TextXAlignment = Enum.TextXAlignment.Left; l1.Text = label; l1.Parent = row

	local v = Instance.new("TextLabel")
	v.Size = UDim2.fromOffset(120, 24); v.Position = UDim2.new(1, -128, 0.5, -12)
	v.BackgroundColor3 = TH.card2; v.Font = Enum.Font.GothamBold; v.TextSize = 11
	v.TextColor3 = TH.accent; v.Parent = row; mkCorner(v, 6)

	local idx = 1
	for i, o in ipairs(options) do if o.v == cfg[key] then idx = i break end end
	v.Text = options[idx].t
	row.MouseButton1Click:Connect(function()
		idx = (idx % #options) + 1; cfg[key] = options[idx].v; v.Text = options[idx].t
	end)
end

function UI.input(parent, label, placeholder, key)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -6, 0, 38); row.BackgroundColor3 = TH.card; row.Parent = parent
	mkCorner(row, 9); mkStroke(row, TH.stroke, 1)

	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(0, 130, 1, 0); l.Position = UDim2.fromOffset(12, 0)
	l.BackgroundTransparency = 1; l.Font = Enum.Font.GothamBold; l.TextSize = 12
	l.TextColor3 = TH.text; l.TextXAlignment = Enum.TextXAlignment.Left; l.Text = label; l.Parent = row

	local tb = Instance.new("TextBox")
	tb.Size = UDim2.new(1, -152, 0, 26); tb.Position = UDim2.new(0, 142, 0.5, -13)
	tb.BackgroundColor3 = TH.card2; tb.Font = Enum.Font.Code; tb.TextSize = 11.5
	tb.TextColor3 = TH.text; tb.PlaceholderText = placeholder; tb.PlaceholderColor3 = TH.dim
	tb.Text = tostring(cfg[key] or ""); tb.ClearTextOnFocus = false; tb.Parent = row
	mkCorner(tb, 6)
	tb.FocusLost:Connect(function() cfg[key] = tb.Text end)
end

function UI.button(parent, label, cb)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -6, 0, 34); b.BackgroundColor3 = TH.card2
	b.Font = Enum.Font.GothamBold; b.TextSize = 12; b.TextColor3 = TH.mint
	b.Text = label; b.Parent = parent
	mkCorner(b, 8); mkStroke(b, TH.mint, 1)
	b.MouseButton1Click:Connect(function() pcall(cb, b) end)
	return b
end

-- ============================================================================
-- POPULATE ALL 6 TABS
-- ============================================================================
local tAI = UI.tab("Genius AI")
local tMods = UI.tab("Combat Mods")
local tWild = UI.tab("Wild & Quest")
local tRaid = UI.tab("Raids & Bosses")
local tParty = UI.tab("Party & Bag")
local tWorld = UI.tab("World & Misc")

-- 1. Genius AI
UI.section(tAI, "Tactical Battle Engine")
UI.toggle(tAI, "Enable Genius Battle AI", "Exact damage sim, STAB, effectiveness, speed & 1-Hit KO", "geniusAI")
UI.toggle(tAI, "Show Live Tactical HUD", "Top-center banner showing live AI math & move picks", "tacticalHUD", function(on)
	if State.ui.hudFrame then State.ui.hudFrame.Visible = on end
end)
UI.toggle(tAI, "Smart Counter-Switch", "Switches when walled (<=0.5x) or threatened with KO", "smartSwitch")
UI.toggle(tAI, "Smart In-Battle Auto Heal", "Uses best potion when HP <= 35% & enemy threatens KO", "smartHeal")
UI.toggle(tAI, "Smart Switch on Faint", "Sends out strongest counter bench Aniemon on faint", "autoSwitchOnFaint")
UI.toggle(tAI, "Fast Battle / Skip Skill Animations", "Skips SkillAnim & sets instant battle dialog speed", "fastBattle")
UI.cycle(tAI, "AI Think Speed", {
	{ t = "Instant (0.05s)", v = 0.05 }, { t = "Fast (0.12s)", v = 0.12 }, { t = "Natural (0.45s)", v = 0.45 },
}, "thinkDelay")

-- 2. Combat Mods
UI.section(tMods, "Formula Overrides")
UI.toggle(tMods, "100% Catch Rate", "Every orb guarantees 4 shakes (Formulas.catch)", "catch100")
UI.toggle(tMods, "100% Instant Flee", "Never fail escaping wild encounters (Formulas.flee)", "flee100")
UI.toggle(tMods, "Always Critical Hit", "Forces 1.5x crits on all player attacks", "alwaysCrit")
UI.toggle(tMods, "100% Accuracy", "Overrides accuracy stage multiplier to never miss", "accuracy100")
UI.cycle(tMods, "Player Damage Multiplier", {
	{ t = "Normal (1x)", v = 1 }, { t = "2x", v = 2 }, { t = "5x", v = 5 }, { t = "10x", v = 10 }, { t = "1-Hit KO (100x)", v = 100 },
}, "dmgMult")
UI.cycle(tMods, "Enemy Incoming Damage", {
	{ t = "Normal (100%)", v = 1 }, { t = "Half (50%)", v = 0.5 }, { t = "Tank (10%)", v = 0.1 }, { t = "God Mode (0%)", v = 0 },
}, "enemyDmgMult")

-- 3. Wild, Shiny & Quest
UI.section(tWild, "Auto Quest")
local qLbl = Instance.new("TextLabel")
qLbl.Size = UDim2.new(1, -6, 0, 46); qLbl.BackgroundColor3 = TH.card
qLbl.Font = Enum.Font.GothamBold; qLbl.TextSize = 11.5; qLbl.TextColor3 = TH.accent
qLbl.TextWrapped = true; qLbl.Text = "Quest: Loading..."; qLbl.Parent = tWild
mkCorner(qLbl, 9); mkStroke(qLbl, TH.stroke, 1); State.ui.questLbl = qLbl

UI.toggle(tWild, "Enable Auto Quest", "Auto-TPs to ObjectiveHUD target, talks & fights with Genius AI", "autoQuest")
UI.toggle(tWild, "Auto Skip Dialog & Cutscenes", "Instant dialog speed + auto-advances story text", "autoSkipDialog", function(on)
	if Mod.Dialog then Mod.Dialog.speed = on and 9999 or 45 end
end)
UI.button(tWild, "Teleport to Current Quest Target Now", function(b)
	local _, msg = Quest.teleportToTarget()
	b.Text = msg; task.delay(1.8, function() b.Text = "Teleport to Current Quest Target Now" end)
end)

UI.section(tWild, "Wild Farm, Shiny & Alpha Hunter")
UI.toggle(tWild, "Auto Wild Farm (Current Zone)", "Auto-steps on grass tiles, fights with Genius AI & heals", "autoWildFarm")
UI.toggle(tWild, "Auto-Catch Shiny Aniemons", "Throws best orb + sends Webhook when Shiny spawns", "autoCatchShiny")
UI.toggle(tWild, "Auto-Catch Alpha Aniemons", "Throws best orb + sends Webhook when Alpha spawns", "autoCatchAlpha")
UI.toggle(tWild, "Shiny Hunt Auto-Flee", "Instantly flees non-Shiny / non-Alpha / non-target wilds", "shinyHuntFlee")
UI.input(tWild, "Target Species Sniper", "e.g. gojo, sukuna, luffy", "targetSpecies")
UI.toggle(tWild, "Infinite Repel", "Disables random wild encounters while exploring", "infiniteRepel")

-- 4. Raids & Bosses
UI.section(tRaid, "Multiplayer Raids (AA_Raid)")
local raidOpts = {}
if Mod.Raids and type(Mod.Raids.list) == "table" then
	for id, r in pairs(Mod.Raids.list) do
		table.insert(raidOpts, { t = tostring(r.name or id), v = id })
	end
end
if #raidOpts == 0 then raidOpts = { { t = "Ulquiorra", v = "ulquiorra" }, { t = "DIO", v = "dio" } } end
UI.cycle(tRaid, "Raid Target", raidOpts, "raidId")
UI.cycle(tRaid, "Raid Difficulty", { { t = "Easy", v = "easy" }, { t = "Hard", v = "hard" } }, "raidDiff")
UI.toggle(tRaid, "Auto Raid Farm", "Auto-creates/starts selected raid & fights with Genius AI", "autoRaid")
UI.button(tRaid, "Check Live Raid Pity", function(b)
	if Mod.RaidScreen and Mod.RaidScreen.call then
		local res = Mod.RaidScreen.call("pity", cfg.raidId)
		b.Text = (type(res) == "table" and res.ok) and ("Pity: " .. HttpService:JSONEncode(res.pity or {})) or "Pity unavailable"
		task.delay(3, function() b.Text = "Check Live Raid Pity" end)
	end
end)

UI.section(tRaid, "Bosses")
local bossOpts = {}
if Mod.Bosses and type(Mod.Bosses.list) == "table" then
	for id, bo in pairs(Mod.Bosses.list) do
		table.insert(bossOpts, { t = tostring(bo.name or id), v = id })
	end
end
if #bossOpts == 0 then bossOpts = { { t = "Almirante Kizaru", v = "kizaru" } } end
UI.cycle(tRaid, "Boss Target", bossOpts, "bossId")

-- 5. Party & Bag
UI.section(tParty, "Healing, XP Items & Store")
UI.button(tParty, "Instant Full Heal Party (HP + PP + Status)", function(b)
	local n = fullHealParty()
	b.Text = "Healed " .. n .. " Aniemon(s)!"
	task.delay(1.5, function() b.Text = "Instant Full Heal Party (HP + PP + Status)" end)
end)
UI.toggle(tParty, "Auto Full Heal After Every Battle", "Restores full HP/PP/status right after each battle", "autoHealAfterBattle")
UI.cycle(tParty, "XP Target Party Slot", {
	{ t = "Slot #1", v = 1 }, { t = "Slot #2", v = 2 }, { t = "Slot #3", v = 3 },
	{ t = "Slot #4", v = 4 }, { t = "Slot #5", v = 5 }, { t = "Slot #6", v = 6 },
}, "xpSlot")
UI.button(tParty, "Use XP Items on Selected Slot Now", function(b)
	local used = useXpItemsOnSlot(cfg.xpSlot)
	b.Text = used > 0 and ("Used " .. used .. " XP item(s)!") or "No XP items in bag"
	task.delay(1.8, function() b.Text = "Use XP Items on Selected Slot Now" end)
end)
UI.button(tParty, "Claim Daily Reward (Store)", function(b)
	if Mod.StoreClient and Mod.StoreClient.call then
		local r = Mod.StoreClient.call("daily")
		b.Text = (type(r) == "table" and r.ok) and "Daily Claimed!" or "Already Claimed / N/A"
		task.delay(2, function() b.Text = "Claim Daily Reward (Store)" end)
	end
end)
UI.input(tParty, "Redeem Code", "Enter promo code", "redeemCode")
UI.button(tParty, "Redeem Code Now", function(b)
	if Mod.StoreClient and Mod.StoreClient.call and cfg.redeemCode ~= "" then
		local r = Mod.StoreClient.call("redeemCode", cfg.redeemCode)
		b.Text = (type(r) == "table" and r.ok) and "Redeemed!" or tostring((type(r) == "table" and r.err) or "Failed")
		task.delay(2, function() b.Text = "Redeem Code Now" end)
	end
end)
UI.button(tParty, "Force Cloud Save", function(b)
	if Mod.Save and Mod.Save.request and Mod.Save.G then
		Mod.Save.request(Mod.Save.G, true)
		b.Text = "Saved!"
		task.delay(1.5, function() b.Text = "Force Cloud Save" end)
	end
end)

UI.section(tParty, "Live Party IV / EV Inspector")
local insp = Instance.new("TextLabel")
insp.Size = UDim2.new(1, -6, 0, 112); insp.BackgroundColor3 = TH.card
insp.Font = Enum.Font.Code; insp.TextSize = 11; insp.TextColor3 = TH.text
insp.TextXAlignment = Enum.TextXAlignment.Left; insp.TextYAlignment = Enum.TextYAlignment.Top
insp.TextWrapped = true; insp.Text = "Loading Party..."; insp.Parent = tParty
mkCorner(insp, 9); mkStroke(insp, TH.stroke, 1); State.ui.inspLbl = insp

-- 6. World & Misc
UI.section(tWorld, "Map / Zone Teleport")
local mapOpts = {}
if type(Mod.MapData) == "table" then
	for k, v in pairs(Mod.MapData) do
		if type(v) == "table" and v.w and v.h then
			table.insert(mapOpts, { t = k, v = k })
		end
	end
	table.sort(mapOpts, function(a, b) return a.t < b.t end)
end
if #mapOpts == 0 then mapOpts = { { t = "vila", v = "vila" }, { t = "rota1", v = "rota1" }, { t = "lab", v = "lab" } } end
cfg.tpMap = mapOpts[1].v
UI.cycle(tWorld, "Destination Map", mapOpts, "tpMap")
UI.button(tWorld, "Teleport to Selected Map", function(b)
	if Mod.Overworld and Mod.Overworld.load then
		local md = getMapEntry(cfg.tpMap)
		local sx = (md and md.spawn and md.spawn.x) or (md and math.floor((md.w or 10) / 2)) or 5
		local sy = (md and md.spawn and md.spawn.y) or (md and math.floor((md.h or 10) / 2)) or 5
		pcall(Mod.Overworld.load, cfg.tpMap, sx, sy, "down")
		b.Text = "Warped → " .. cfg.tpMap
		task.delay(1.5, function() b.Text = "Teleport to Selected Map" end)
	end
end)

UI.section(tWorld, "Movement & Utility")
UI.cycle(tWorld, "WalkSpeed", {
	{ t = "Normal (16)", v = 16 }, { t = "Fast (26)", v = 26 }, { t = "Sprint (40)", v = 40 }, { t = "Turbo (56)", v = 56 },
}, "walkSpeed")
UI.button(tWorld, "Toggle Mount (MountRemote)", function(b)
	if Rem.Mount then pcall(function() Rem.Mount:FireServer("toggle") end) end
	b.Text = "Toggled Mount!"
	task.delay(1.2, function() b.Text = "Toggle Mount (MountRemote)" end)
end)
UI.toggle(tWorld, "Anti-AFK", "Prevents 20-minute idle kick", "antiAfk")

UI.section(tWorld, "Discord Webhook Alerts")
UI.input(tWorld, "Webhook URL", "https://discord.com/api/webhooks/...", "webhookUrl")
UI.toggle(tWorld, "Alert on Shiny / Alpha", "Sends Discord embed when Shiny or Alpha spawns", "whShiny")
UI.button(tWorld, "Send Test Webhook", function(b)
	sendWebhook("X-HUB Aniemon Connected", "Webhook alerts are active for **" .. LocalPlayer.Name .. "**!", 3073437)
	b.Text = "Sent!"
	task.delay(1.5, function() b.Text = "Send Test Webhook" end)
end)

-- Activate first tab
UI.pages["Genius AI"].Visible = true
UI.btns["Genius AI"].BackgroundColor3 = TH.accent
UI.btns["Genius AI"].TextColor3 = Color3.fromRGB(8, 14, 24)

installHooks()

-- Background Automation & QoL Loop
local idleConn = LocalPlayer.Idled:Connect(function()
	if cfg.antiAfk and State.alive then
		pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end)
	end
end)

task.spawn(function()
	while State.alive and (_G :: any).__xhub_aniemon_run_id == MY_RUN_ID do
		pcall(function()
			local G = Mod.Save and Mod.Save.G
			if G then
				local inB = (G.inBattle == true)
				if State.lastBattle and not inB and cfg.autoHealAfterBattle then fullHealParty() end
				State.lastBattle = inB

				if cfg.infiniteRepel then G.repel = { steps = 999, item = "repel_max" } end
				if cfg.fastBattle and Mod.Dialog then Mod.Dialog.speed = 9999 end

				if (cfg.autoSkipDialog or cfg.autoQuest) and not inB then
					if Mod.Dialog then Mod.Dialog.speed = 9999 end
					if Mod.Input and Mod.Input.pressed then pcall(function() Mod.Input.pressed:Fire("A") end) end
				end

				if cfg.autoQuest and not inB and (os.clock() - State.lastQuestTp) >= 3.2 then
					local okTp, msg = Quest.teleportToTarget()
					if okTp then setHUD("AUTO QUEST ▶ " .. msg, "Interacting with quest target...") end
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
		task.wait(0.6)
	end
end)

;(_G :: any).__xhub_aniemon_cleanup = function()
	State.alive = false
	pcall(restoreHooks)
	pcall(function() idleConn:Disconnect() end)
	if SG then pcall(function() SG:Destroy() end) end
end

print("[X-HUB Aniemon] v1.0.0 Full Suite loaded!")
