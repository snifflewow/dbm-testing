local mod	= DBM:NewMod("Golemagg", "DBM-MoltenCore")
local L		= mod:GetLocalizedStrings()

local PYROBLAST_ID = 20228
local EARTHQUAKE_ID = 19798

local PYRO_CD = 7

mod:SetRevision("20261213120000")
mod:SetCreatureID(11988)
mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 20228 19798",
	"SPELL_CAST_SUCCESS 19798",
	"UNIT_HEALTH"
)

local warnPyro		= mod:NewTargetNoFilterAnnounce(PYROBLAST_ID, 4)
local warnQuake		= mod:NewSpecialWarningSpell(EARTHQUAKE_ID, nil, nil, nil, 3, 2)

local timerPyro		= mod:NewCDTimer(PYRO_CD, PYROBLAST_ID, nil, nil, nil, 3)
local timerQuake	= mod:NewCastTimer(8, EARTHQUAKE_ID, nil, nil, nil, 4)

mod.vb.QuakeWarned = false

function mod:OnCombatStart()
	timerPyro:Start(PYRO_CD)
	self.vb.QuakeWarned = false
end

function mod:SPELL_CAST_START(args)
	if args.spellId == PYROBLAST_ID then
		timerPyro:Start()
	elseif args.spellId == EARTHQUAKE_ID then
		warnQuake:Show()
		warnQuake:Play("gather")
		timerQuake:Start()
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == PYROBLAST_ID then
		warnPyro:Show(args.destName)
	end
end

function mod:UNIT_HEALTH(uId)
	local cId = self:GetUnitCreatureId(uId)
	if cId ~= 11988 then
		return
	end
	if not self.vb.QuakeWarned and UnitHealth(uId) / UnitHealthMax(uId) <= 0.10 then
		self.vb.QuakeWarned = true
		self:SendSync("QuakeSoon")
	end
end

function mod:OnSync(msg)
	if not self:IsInCombat() then return end
	if msg == "QuakeSoon" and not self.vb.QuakeWarned then
		self.vb.QuakeWarned = true
	end
end
