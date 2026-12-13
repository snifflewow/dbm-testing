local mod	= DBM:NewMod("Garr", "DBM-MoltenCore")
local L		= mod:GetLocalizedStrings()

local MAGMA_SHACKLES_ID = 19496
local ANTIMAGIC_PULSE_ID = 19492
local ERUPTION_ID = 19497

local SHACKLES_CD = 15
local PULSE_CD = 20

mod:SetRevision("20261213120000")
mod:SetCreatureID(12057)
mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 19496 19492",
	"SPELL_AURA_APPLIED 19496",
	"SPELL_DAMAGE 19497"
)

local warnShackles	= mod:NewSpecialWarningDispel(MAGMA_SHACKLES_ID, nil, nil, nil, 2, 2)
local warnEruption	= mod:NewSpecialWarningMove(ERUPTION_ID, nil, nil, nil, 3, 2)

local timerShackles	= mod:NewCDTimer(SHACKLES_CD, MAGMA_SHACKLES_ID, nil, nil, nil, 5)
local timerPulse	= mod:NewCDTimer(PULSE_CD, ANTIMAGIC_PULSE_ID, nil, nil, nil, 3)

local berserkTimer	= mod:NewBerserkTimer(720)

function mod:OnCombatStart()
	timerShackles:Start(SHACKLES_CD)
	timerPulse:Start(PULSE_CD)
	berserkTimer:Start()
end

function mod:SPELL_CAST_START(args)
	if args.spellId == MAGMA_SHACKLES_ID then
		timerShackles:Start()
	elseif args.spellId == ANTIMAGIC_PULSE_ID then
		timerPulse:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == MAGMA_SHACKLES_ID then
		warnShackles:Show()
	end
end

function mod:SPELL_DAMAGE(_, _, _, _, _, _, spellId)
	if spellId == ERUPTION_ID and self:AntiSpam(3, 1) then
		warnEruption:Show()
		warnEruption:Play("runaway")
	end
end
