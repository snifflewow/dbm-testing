local mod	= DBM:NewMod("BaronGeddon", "DBM-MoltenCore")
local L		= mod:GetLocalizedStrings()

local LIVING_BOMB_ID = 20475
local INFERNO_ID = 19695
local IGNITE_MANA_ID = 19659
local ARMAGEDDON_ID = 20478

local BOMB_CD = 12
local INFERNO_CD = 30
local IGNITE_CD = 20

mod:SetRevision("20261213120000")
mod:SetCreatureID(12056)
mod:RegisterCombat("combat")
mod:SetUsedIcons(8)

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 20475 19695 19659",
	"SPELL_AURA_APPLIED 20475 19659",
	"SPELL_AURA_REMOVED 20475",
	"SPELL_CAST_START 20478",
	"UNIT_HEALTH"
)

local warnBomb		= mod:NewTargetNoFilterAnnounce(LIVING_BOMB_ID, 4)
local warnBombYou	= mod:NewSpecialWarningYou(LIVING_BOMB_ID, nil, nil, nil, 3, 2)
local warnBombYell	= mod:NewYell(LIVING_BOMB_ID)
local warnInferno	= mod:NewSpecialWarningMove(INFERNO_ID, nil, nil, nil, 3, 2)
local warnIgnite	= mod:NewTargetNoFilterAnnounce(IGNITE_MANA_ID, 2)
local warnArmageddon	= mod:NewSpecialWarningSpell(ARMAGEDDON_ID, nil, nil, nil, 4, 2)

local timerBomb		= mod:NewCDTimer(BOMB_CD, LIVING_BOMB_ID, nil, nil, nil, 3)
local timerInferno	= mod:NewCDTimer(INFERNO_CD, INFERNO_ID, nil, nil, nil, 3)
local timerIgnite	= mod:NewCDTimer(IGNITE_CD, IGNITE_MANA_ID, nil, nil, nil, 5)
local timerArmageddon	= mod:NewCastTimer(5, ARMAGEDDON_ID, nil, nil, nil, 4)

mod:AddSetIconOption("SetIconOnBomb", LIVING_BOMB_ID, true, false, {8})

mod.vb.ArmageddonWarned = false

function mod:OnCombatStart()
	timerBomb:Start(BOMB_CD)
	timerInferno:Start(INFERNO_CD)
	timerIgnite:Start(IGNITE_CD)
	self.vb.ArmageddonWarned = false
end

function mod:SPELL_CAST_START(args)
	if args.spellId == LIVING_BOMB_ID then
		timerBomb:Start()
	elseif args.spellId == INFERNO_ID then
		warnInferno:Show()
		warnInferno:Play("runout")
		timerInferno:Start()
	elseif args.spellId == IGNITE_MANA_ID then
		timerIgnite:Start()
	elseif args.spellId == ARMAGEDDON_ID then
		warnArmageddon:Show()
		warnArmageddon:Play("gather")
		timerArmageddon:Start()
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
	elseif args.spellId == IGNITE_MANA_ID then
		warnIgnite:Show(args.destName)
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
	if not self.vb.ArmageddonWarned and UnitHealth(uId) / UnitHealthMax(uId) <= 0.02 then
		self.vb.ArmageddonWarned = true
		self:SendSync("ArmageddonSoon")
	end
end

function mod:OnSync(msg)
	if not self:IsInCombat() then return end
	if msg == "ArmageddonSoon" and not self.vb.ArmageddonWarned then
		self.vb.ArmageddonWarned = true
	end
end
