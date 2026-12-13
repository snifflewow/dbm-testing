local mod	= DBM:NewMod("Magmadar", "DBM-MoltenCore")
local L		= mod:GetLocalizedStrings()

local PANIC_ID = 19408
local LAVA_BOMB_ID = 19411
local FRENZY_ID = 19451

local PANIC_CD = 20
local BOMB_CD = 12
local FRENZY_CD = 30

mod:SetRevision("20261213120000")
mod:SetCreatureID(11982)
mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 19408 19411",
	"SPELL_AURA_APPLIED 19411 19451",
	"SPELL_AURA_REMOVED 19451"
)

local warnPanic		= mod:NewSpellAnnounce(PANIC_ID, 3)
local warnBomb		= mod:NewTargetNoFilterAnnounce(LAVA_BOMB_ID, 4)
local warnFrenzy	= mod:NewSpecialWarningSpell(FRENZY_ID, nil, nil, nil, 2, 2)

local timerPanic	= mod:NewCDTimer(PANIC_CD, PANIC_ID, nil, nil, nil, 3)
local timerBomb		= mod:NewCDTimer(BOMB_CD, LAVA_BOMB_ID, nil, nil, nil, 3)
local timerFrenzy	= mod:NewCDTimer(FRENZY_CD, FRENZY_ID, nil, nil, nil, 2)

local berserkTimer	= mod:NewBerserkTimer(600)

function mod:OnCombatStart()
	timerPanic:Start(PANIC_CD)
	timerBomb:Start(BOMB_CD)
	timerFrenzy:Start(FRENZY_CD)
	berserkTimer:Start()
end

function mod:SPELL_CAST_START(args)
	if args.spellId == PANIC_ID then
		warnPanic:Show()
		timerPanic:Start()
	elseif args.spellId == LAVA_BOMB_ID then
		timerBomb:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == LAVA_BOMB_ID then
		warnBomb:Show(args.destName)
	elseif args.spellId == FRENZY_ID then
		warnFrenzy:Show()
		warnFrenzy:Play("trannow")
		timerFrenzy:Start()
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == FRENZY_ID then
		timerFrenzy:Stop()
	end
end
