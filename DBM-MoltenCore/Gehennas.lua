local mod	= DBM:NewMod("Gehennas", "DBM-MoltenCore")
local L		= mod:GetLocalizedStrings()

local GEHENNAS_CURSE_ID = 19716
local RAIN_OF_FIRE_ID = 19717

local CURSE_CD = 20
local RAIN_CD = 12

mod:SetRevision("20261213120000")
mod:SetCreatureID(12259)
mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 19716",
	"SPELL_AURA_APPLIED 19716",
	"SPELL_CAST_START 19717"
)

local warnCurse		= mod:NewSpecialWarningDispel(GEHENNAS_CURSE_ID, nil, nil, nil, 2, 2)
local warnRain		= mod:NewSpecialWarningMove(RAIN_OF_FIRE_ID, nil, nil, nil, 1, 2)

local timerCurse	= mod:NewCDTimer(CURSE_CD, GEHENNAS_CURSE_ID, nil, nil, nil, 5)
local timerRain		= mod:NewCDTimer(RAIN_CD, RAIN_OF_FIRE_ID, nil, nil, nil, 3)

local berserkTimer	= mod:NewBerserkTimer(600)

function mod:OnCombatStart()
	timerCurse:Start(CURSE_CD)
	timerRain:Start(RAIN_CD)
	berserkTimer:Start()
end

function mod:SPELL_CAST_START(args)
	if args.spellId == GEHENNAS_CURSE_ID then
		timerCurse:Start()
	elseif args.spellId == RAIN_OF_FIRE_ID then
		warnRain:Show()
		warnRain:Play("watchfeet")
		timerRain:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == GEHENNAS_CURSE_ID then
		warnCurse:Show()
	end
end
