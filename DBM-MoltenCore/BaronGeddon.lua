local mod = DBM:NewMod("BaronGeddon", "DBM-MoltenCore")
local L = mod:GetLocalizedStrings()
local _, playerClass = UnitClass("player")
-- Include Druids temporarily for testing the Ignite Mana cast warning.
local canDispelMagic = playerClass == "PRIEST" or playerClass == "PALADIN" or playerClass == "DRUID"

local LIVING_BOMB_ID = 20475
local INFERNO_ID = 19695
local IGNITE_MANA_ID = 19659

local BOMB_CD = 12
local INFERNO_CD = 30
local FINAL_SERVICE_DELAY = 60
local TACHMAGEDDON_DELAY = 35
local TACHMAGEDDON_AURA_DURATION = 7.5

mod:SetRevision("20261219000008")
mod:SetCreatureID(12056)
mod:RegisterCombat("combat")
mod:SetUsedIcons(8)

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 20475 19695 19659",
	"SPELL_AURA_APPLIED 20475",
	"SPELL_AURA_REMOVED 20475",
	"UNIT_HEALTH",
	"CHAT_MSG_MONSTER_YELL"
)

local warnBomb = mod:NewTargetNoFilterAnnounce(LIVING_BOMB_ID, 4)
local warnBombYou = mod:NewSpecialWarningYou(LIVING_BOMB_ID, nil, nil, nil, 3, 2)
local warnBombYell = mod:NewYell(LIVING_BOMB_ID)
local warnInferno = mod:NewSpecialWarningMove(INFERNO_ID, nil, nil, nil, 3, 2)
local warnIgnite = mod:NewSpecialWarningSpell(IGNITE_MANA_ID, canDispelMagic, nil, nil, 1, 2)

local timerBomb = mod:NewCDTimer(BOMB_CD, LIVING_BOMB_ID, nil, nil, nil, 3)
local timerInferno = mod:NewCDTimer(INFERNO_CD, INFERNO_ID, nil, nil, nil, 3)

-- Scripted soft-enrage chain; use named timers until the spell ID is known.
local timerFinalService = mod:NewTimer(FINAL_SERVICE_DELAY, "TimerFinalService", "Interface\\Icons\\Spell_Fire_SelfDestruct", nil, nil, 6)
local timerTachmageddon = mod:NewTimer(TACHMAGEDDON_DELAY, "TimerTachmageddon", "Interface\\Icons\\Spell_Fire_SelfDestruct", nil, nil, 6)
local timerTachmageddonExplosion = mod:NewTimer(TACHMAGEDDON_AURA_DURATION, "TimerTachmageddonExplosion", "Interface\\Icons\\Spell_Fire_SelfDestruct", nil, nil, 6)

mod.vb.SoftEnrageStage = 0
mod.vb.FinalServiceYellSeen = false

mod:AddSetIconOption("SetIconOnBomb", LIVING_BOMB_ID, true, false, { 8 })

function mod:OnCombatStart()
	self.vb.SoftEnrageStage = 0
	self.vb.FinalServiceYellSeen = false
	timerBomb:Start(BOMB_CD)
	timerInferno:Start(INFERNO_CD)
end

function mod:OnCombatEnd()
	self:UnscheduleMethod("StartFinalService")
	self:UnscheduleMethod("StartTachmageddonAura")
	timerFinalService:Stop()
	timerTachmageddon:Stop()
	timerTachmageddonExplosion:Stop()
end

function mod:StartFinalService()
	if self.vb.SoftEnrageStage >= 3 then
		return
	end
	self.vb.SoftEnrageStage = 2
	timerFinalService:Stop()
	timerTachmageddon:Start()
	self:ScheduleMethod(TACHMAGEDDON_DELAY, "StartTachmageddonAura")
end

function mod:StartTachmageddonAura()
	self.vb.SoftEnrageStage = 3
	timerTachmageddon:Stop()
	-- Instant raid-wide aura; the explosion happens when its 7.5s duration ends.
	-- Predict application from the yell chain until the aura spell ID is known.
	timerTachmageddonExplosion:Start()
end

function mod:CHAT_MSG_MONSTER_YELL(msg)
	if msg:find(L.YellSoftEnrage, 1, true) then
		if self.vb.SoftEnrageStage ~= 0 then
			return
		end
		self.vb.SoftEnrageStage = 1
		timerFinalService:Start()
		self:ScheduleMethod(FINAL_SERVICE_DELAY, "StartFinalService")
	elseif msg:find(L.YellFinalService, 1, true) then
		if self.vb.FinalServiceYellSeen or self.vb.SoftEnrageStage >= 3 then
			return
		end
		self.vb.FinalServiceYellSeen = true
		-- Re-anchor to the actual yell, or recover if the opening yell was missed.
		self:UnscheduleMethod("StartFinalService")
		self:UnscheduleMethod("StartTachmageddonAura")
		self:StartFinalService()
	end
end

function mod:SPELL_CAST_START(args)
	if args.spellId == LIVING_BOMB_ID then
		timerBomb:Start()
	elseif args.spellId == INFERNO_ID then
		warnInferno:Show()
		warnInferno:Play("runout")
		timerInferno:Start()
	elseif args.spellId == IGNITE_MANA_ID and canDispelMagic then
		warnIgnite:Show()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == LIVING_BOMB_ID then
		warnBomb:Show(args.destName)
		if self.Options.SetIconOnBomb then
			self:SetIcon(args.destName, 8, 8)
		end
		if args:IsPlayer() then
			warnBombYou:Show()
			warnBombYou:Play("runout")
			warnBombYell:Yell()
		end
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == LIVING_BOMB_ID then
		if self.Options.SetIconOnBomb then
			self:SetIcon(args.destName, 0)
		end
	end
end

function mod:UNIT_HEALTH(uId)
	local cId = self:GetUnitCreatureId(uId)
	if cId ~= 12056 then
		return
	end
end

function mod:OnSync(msg)
	if not self:IsInCombat() then
		return
	end
	if msg == "ArmageddonSoon" and not self.vb.ArmageddonWarned then
		self.vb.ArmageddonWarned = true
	end
end
