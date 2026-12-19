local mod	= DBM:NewMod("OrtorgTheSentinel", "DBM-Onyxia")
local L		= mod:GetLocalizedStrings()

-- Guttural Shout
local SILENCE_ID = 85598
local SILENCE_CD = 25
local FIRST_SHOUT_DELAY = 29
local BROODS_FURY_ID = 85591

local EMBER_BONDS_ID = 85596
local EMBER_BONDS_CD = 26 -- Earliest observed normal-phase repeat was 26.4s.
local CRIPPLING_BONDS_ID = 85595

local CRUMBLING_LAIR_ID = 85592

local LAVA_SLASH_ID = 85600
local LAVA_SLASH_CD = 16 -- Observed repeats: 16.2-17.8s, excluding the barrage.
local LAVA_SLASH_CAST_TIME = 2
local LAVA_SLASH_PULL_CD = 15
local LAVA_SLASH_HIGHSTACK = 2

-- December patch notes: Fury's normal rotation cooldown is 25s; actual
-- Fury/Shout execution in the log is often delayed to 30s or later.
local MOLTEN_UPHEAVAL_ID = 85602
local MOLTEN_UPHEAVAL_CAST_TIME = 4.5
local BONDS_RECOVERY_TIME = 2

local P2_MOLTEN_UPHEAVAL_ID = 85603
local P2_MOLTEN_UPHEAVAL_CAST_TIME = 3.5
local INTERMISSION_CD = 75

mod:SetRevision("20261219000002")
mod:SetCreatureID(45136)
mod:SetUsedIcons(1, 2, 3, 4, 5, 6)

mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_AURA_APPLIED 85591 85596 85595 85600",
	"SPELL_AURA_APPLIED_DOSE 85591 85600",
	"SPELL_AURA_REMOVED 85596 85595",
	"SPELL_PERIODIC_DAMAGE 85592",
	"SPELL_PERIODIC_MISSED 85592",
	"SPELL_CAST_START 85598 85602 85603 85600",
	"CHAT_MSG_MONSTER_YELL"
)

local silenceCDTimer	= mod:NewCDTimer(SILENCE_CD, SILENCE_ID, nil, nil, nil, 2)
local furyWarnStack = mod:NewStackAnnounce(BROODS_FURY_ID, 3)
-- local silencePreWarn	= mod:NewPreWarnAnnounce(SILENCE_ID, SILENCE_CD, 2)

local emberBondsWarn			= mod:NewSpecialWarningTarget(EMBER_BONDS_ID, nil, nil, nil, 1, 2)
local emberBondsYell			= mod:NewYell(EMBER_BONDS_ID)
local emberBondsMove			= mod:NewSpecialWarningMoveAway(EMBER_BONDS_ID, nil, nil, nil, 4, 2)
local cripplingBondsFadesYell	= mod:NewShortFadesYell(CRIPPLING_BONDS_ID)
local emberBondsCDTimer			= mod:NewCDTimer(EMBER_BONDS_CD, EMBER_BONDS_ID, nil, nil, nil, 2)

local crumblingLairWarnGTFO = mod:NewSpecialWarningMove(CRUMBLING_LAIR_ID, nil, nil, nil, 1, 8)

local lavaSlashWarnStack		= mod:NewStackAnnounce(LAVA_SLASH_ID, 2, nil, "Tank|Healer")
local lavaSlashWarnHighStack	= mod:NewSpecialWarningStack(LAVA_SLASH_ID, nil, LAVA_SLASH_HIGHSTACK, nil, nil, 1, 6)
local lavaSlashWarnSoak		= mod:NewSpecialWarningSoak(LAVA_SLASH_ID, nil, nil, nil, 1, 2)
local lavaSlashCD				= mod:NewCDTimer(LAVA_SLASH_CD, LAVA_SLASH_ID, nil, nil, nil, 2)
local lavaSlashCast = mod:NewCastTimer(LAVA_SLASH_CAST_TIME, LAVA_SLASH_ID, nil, nil, nil, 2)
local lavaSlashReadySound		= mod:NewSound(LAVA_SLASH_ID, "SoundLavaSlashReady", true)

local upheavalWarn = mod:NewSpecialWarningSpell(MOLTEN_UPHEAVAL_ID, nil, nil, nil, 2, 2)
local upheavalCast = mod:NewCastTimer(MOLTEN_UPHEAVAL_CAST_TIME, MOLTEN_UPHEAVAL_ID, nil, nil, nil, 2)
-- This is a recovery window, not a promise that Upheaval will cast next.
local bondsRecovery = mod:NewTimer(BONDS_RECOVERY_TIME, "TimerBondsRecovery", MOLTEN_UPHEAVAL_ID, nil, nil, 6)
local phase2Counter					= mod:NewCountAnnounce(P2_MOLTEN_UPHEAVAL_ID, 2)

local phase1Warn = mod:NewPhaseAnnounce(1)
local phase2Warn = mod:NewPhaseAnnounce(2)
-- Start-to-start cooldown; the actual yell/cast remains the phase trigger.
local intermissionCD = mod:NewTimer(INTERMISSION_CD, "TimerIntermission", P2_MOLTEN_UPHEAVAL_ID, nil, nil, 6)

mod:AddRangeFrameOption(10, EMBER_BONDS_ID)
mod:AddSetIconOption("SetIconOnEmberBonds", EMBER_BONDS_ID, true, false, {1,2,3,4,5,6})

mod.vb.EmberBondsIcon = 1
mod.vb.P2Counter = 0
mod.vb.InBarrage = false
mod.vb.EmberTargets = {}
mod.vb.CripplingTargets = {}

function mod:LavaSlashReady()
	lavaSlashReadySound:Play("Interface\\AddOns\\DBM-Core\\sounds\\Info.mp3")
end

function mod:StartLavaSlashCooldown(duration)
	duration = duration or LAVA_SLASH_CD
	lavaSlashCD:Start(duration)
	self:UnscheduleMethod("LavaSlashReady")
	self:ScheduleMethod(duration, "LavaSlashReady")
end

function mod:AnnouncePhase1()
	self.vb.InBarrage = false
	self.vb.P2Counter = 0
	phase1Warn:Show()
	silenceCDTimer:Start()
	emberBondsCDTimer:Start()
	-- The log shows Lava Slash immediately on return; wait for its actual cast.
end

function mod:OnCombatStart()
	self.vb.EmberBondsIcon = 1
	self.vb.P2Counter = 0
	self.vb.InBarrage = false
	self.vb.EmberTargets = {}
	self.vb.CripplingTargets = {}
	silenceCDTimer:Start(FIRST_SHOUT_DELAY)
	emberBondsCDTimer:Start()
	self:StartLavaSlashCooldown(LAVA_SLASH_PULL_CD)
	intermissionCD:Start()
end

function mod:OnCombatEnd()
	self:UnscheduleMethod("LavaSlashReady")
	self:UnscheduleMethod("AnnouncePhase1")
	self:UnscheduleMethod("CheckBondsRecovery")
	bondsRecovery:Stop()
	intermissionCD:Stop()
	if self.Options.RangeFrame then
		DBM.RangeCheck:Hide(true)
	end
end

function mod:StartBarrage()
	if self.vb.InBarrage then return end
	self.vb.InBarrage = true
	self.vb.P2Counter = 0
	phase2Warn:Show()
	intermissionCD:Start()
	silenceCDTimer:Stop()
	emberBondsCDTimer:Stop()
	lavaSlashCD:Stop()
	lavaSlashCast:Stop()
	upheavalCast:Stop()
	bondsRecovery:Stop()
	self:UnscheduleMethod("LavaSlashReady")
	self:UnscheduleMethod("CheckBondsRecovery")
	self:UnscheduleMethod("AnnouncePhase1")
end

function mod:CheckBondsRecovery()
	if not self.vb.InBarrage and not next(self.vb.EmberTargets) and not next(self.vb.CripplingTargets) then
		bondsRecovery:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == EMBER_BONDS_ID then
		self.vb.EmberTargets[args.destGUID] = true
		bondsRecovery:Stop()
		self:UnscheduleMethod("CheckBondsRecovery")
		if self:AntiSpam(2, 2) then
			self.vb.EmberBondsIcon = 1
			if not self.vb.InBarrage then emberBondsCDTimer:Start() end
		end

		if self.Options.SetIconOnEmberBonds and self.vb.EmberBondsIcon <= 5 then
			self:SetIcon(args.destName, self.vb.EmberBondsIcon)
			self.vb.EmberBondsIcon = self.vb.EmberBondsIcon + 1
		end

		if args:IsPlayer() then
			emberBondsMove:Show()
			emberBondsMove:Play("runout")
			emberBondsYell:Yell()
			if self.Options.RangeFrame then
				DBM.RangeCheck:Show(10, nil, true)
			end
		else
			emberBondsWarn:CombinedShow(0.3, args.destName)
		end
	elseif args.spellId == CRIPPLING_BONDS_ID then
		self.vb.CripplingTargets[args.destGUID] = true
		bondsRecovery:Stop()
		self:UnscheduleMethod("CheckBondsRecovery")
		if args:IsPlayer() then
			cripplingBondsFadesYell:Countdown(args.spellId)
		end
	elseif args.spellId == BROODS_FURY_ID then
		furyWarnStack:Show(args.destName, args.amount or 1)
	elseif args.spellId == LAVA_SLASH_ID then
		local amount = args.amount or 1
		if amount >= LAVA_SLASH_HIGHSTACK then
			if args:IsPlayer() then
				lavaSlashWarnHighStack:Show(amount)
				lavaSlashWarnHighStack:Play("stackhigh")
			else
				lavaSlashWarnStack:Show(args.destName, amount)
			end
		else
			lavaSlashWarnStack:Show(args.destName, amount)
		end
	end
end

mod.SPELL_AURA_APPLIED_DOSE = mod.SPELL_AURA_APPLIED

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == EMBER_BONDS_ID then
		self.vb.EmberTargets[args.destGUID] = nil
		-- Allow the same-tick transition to Crippling Bonds to arrive first.
		self:UnscheduleMethod("CheckBondsRecovery")
		self:ScheduleMethod(0.1, "CheckBondsRecovery")
		if args:IsPlayer() and self.Options.RangeFrame then
			DBM.RangeCheck:Hide(true)
		end
	elseif args.spellId == CRIPPLING_BONDS_ID then
		self.vb.CripplingTargets[args.destGUID] = nil
		self:UnscheduleMethod("CheckBondsRecovery")
		self:ScheduleMethod(0.1, "CheckBondsRecovery")

		if self.Options.SetIconOnEmberBonds then
			self:SetIcon(args.destName, 0)
		end

		if args:IsPlayer() then
			cripplingBondsFadesYell:Cancel()
		end
	end
end

function mod:SPELL_PERIODIC_DAMAGE(_, _, _, destGUID, _, _, spellId, spellName)
	if spellId == CRUMBLING_LAIR_ID and destGUID == UnitGUID("player") and self:AntiSpam(3, 1) then
		crumblingLairWarnGTFO:Show()
		crumblingLairWarnGTFO:Play("watchfeet")
	end
end

mod.SPELL_PERIODIC_MISSED = mod.SPELL_PERIODIC_DAMAGE

function mod:SPELL_CAST_START(args)
	if args.spellId == SILENCE_ID then
		silenceCDTimer:Start()
	elseif args.spellId == MOLTEN_UPHEAVAL_ID then
		bondsRecovery:Stop()
		upheavalWarn:Show()
		upheavalCast:Start()
	elseif args.spellId == P2_MOLTEN_UPHEAVAL_ID then
		self:StartBarrage()
		self.vb.P2Counter = self.vb.P2Counter + 1
		phase2Counter:Show(self.vb.P2Counter)
		if self.vb.P2Counter == 10 then
			self:ScheduleMethod(P2_MOLTEN_UPHEAVAL_CAST_TIME, "AnnouncePhase1")
		end
	elseif args.spellId == LAVA_SLASH_ID then
		self:StartLavaSlashCooldown()
		lavaSlashCast:Start()
		lavaSlashWarnSoak:Show()
		lavaSlashWarnSoak:Play("gathershare")
	end
end

function mod:CHAT_MSG_MONSTER_YELL(msg)
	local isPhase2 = msg == L.YellP2_1 or msg:find(L.YellP2_1) or
		msg == L.YellP2_2 or msg:find(L.YellP2_2) or
		msg == L.YellP2_3 or msg:find(L.YellP2_3) or
		msg == L.YellP2_4 or msg:find(L.YellP2_4) or
		msg == L.YellP2_5 or msg:find(L.YellP2_5, 1, true)
	if isPhase2 then
		self:StartBarrage()
	end
end
