local mod = DBM:NewMod("Moltara", "DBM-MoltenCore")
local L = mod:GetLocalizedStrings()

local FIERY_WEB_WRAP_ID = 150541
local KINDLING_ID = 150545
-- Provisional timings from logs/Moltara.txt (one kill).
local FIRST_WRAP_DELAY = 14
local WRAP_CD = 24 -- Earliest observed repeat; actual intervals were 24.1-28.0s.
local BROODLINGS_DELAY = 12

mod:SetRevision("20261214000005")
mod:SetCreatureID(45134)
mod:SetUsedIcons(8, 7)
mod:RegisterCombat("combat")
mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 150541 150545",
	"SPELL_AURA_APPLIED_DOSE 150545",
	"SPELL_AURA_REMOVED 150541",
	"SPELL_MISSED 150541"
)

local warnWrap = mod:NewTargetNoFilterAnnounce(FIERY_WEB_WRAP_ID, 4)
local warnWrapYou = mod:NewSpecialWarningYou(FIERY_WEB_WRAP_ID, nil, nil, nil, 1, 2)
local yellWrap = mod:NewYell(FIERY_WEB_WRAP_ID, L.YellWrap)
local warnCocoon = mod:NewSpecialWarningSwitch(FIERY_WEB_WRAP_ID, "Dps", nil, nil, 1, 2)
local warnKindling = mod:NewStackAnnounce(KINDLING_ID, 3)
local warnBroodlings = mod:NewAnnounce("WarnBroodlings", 3, KINDLING_ID)

local timerWrap = mod:NewCDTimer(WRAP_CD, FIERY_WEB_WRAP_ID, "TimerWrap", nil, nil, 3)
local timerBroodlings = mod:NewTimer(BROODLINGS_DELAY, "TimerBroodlings", KINDLING_ID, nil, nil, 1)

mod:AddSetIconOption("SetIconOnWrap", FIERY_WEB_WRAP_ID, true, false, { 8, 7 })

-- Epoch's custom spell IDs can resolve to unrelated names in the client.
-- Keep the event IDs and saved option keys, but use explicit encounter labels.
warnWrap:SetText(L.FieryWebWrap)
warnWrapYou:SetText(L.FieryWebWrap)
warnCocoon:SetText(L.FieryWebWrap)
warnKindling:SetText(L.Kindling)
L.options[warnWrap.option] = L.options.WarnWrap
L.options[warnWrapYou.option] = L.options.WarnWrapYou
L.options[warnCocoon.option] = L.options.WarnCocoon
L.options[warnKindling.option] = L.options.WarnKindling
L.options[yellWrap.option] = L.options.YellWrap
L.options[timerWrap.option] = L.options.TimerWrap

mod.vb.WrapIcon = 8
mod.vb.WrapTargets = {}

function mod:OnCombatStart()
	self.vb.WrapIcon = 8
	self.vb.WrapTargets = {}
	timerWrap:Start(FIRST_WRAP_DELAY)
end

function mod:OnCombatEnd()
	timerWrap:Stop()
	timerBroodlings:Stop()
	if self.Options.SetIconOnWrap then
		for target in pairs(self.vb.WrapTargets) do
			self:SetIcon(target, 0)
		end
	end
	self.vb.WrapTargets = {}
end

function mod:StartWrapWave()
	-- Multi-target and resisted applications belong to the same wave.
	if self:AntiSpam(2, 1) then
		self.vb.WrapIcon = 8
		timerWrap:Start()
		timerBroodlings:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == FIERY_WEB_WRAP_ID then
		self:StartWrapWave()
		warnWrap:CombinedShow(0.3, args.destName)
		if self.Options.SetIconOnWrap and self.vb.WrapIcon >= 7 then
			self:SetIcon(args.destName, self.vb.WrapIcon)
			self.vb.WrapTargets[args.destName] = true
			self.vb.WrapIcon = self.vb.WrapIcon - 1
		end
		if args:IsPlayer() then
			warnWrapYou:Show()
			yellWrap:Yell()
		elseif self:AntiSpam(2, 2) then
			warnCocoon:Show()
			warnCocoon:Play("killmob")
		end
	elseif args.spellId == KINDLING_ID then
		warnKindling:Show(args.destName, args.amount or 1)
		-- Kindling increases coincide with broodling appearances in the log.
		timerBroodlings:Stop()
		if self:AntiSpam(2, 3) then
			warnBroodlings:Show()
		end
	end
end

mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_MISSED(args)
	if args.spellId == FIERY_WEB_WRAP_ID then
		self:StartWrapWave()
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == FIERY_WEB_WRAP_ID then
		if self.Options.SetIconOnWrap and self.vb.WrapTargets[args.destName] then
			self:SetIcon(args.destName, 0)
		end
		self.vb.WrapTargets[args.destName] = nil
	end
end
