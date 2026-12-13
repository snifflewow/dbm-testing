local mod	= DBM:NewMod("Sulfuron", "DBM-MoltenCore")
local L		= mod:GetLocalizedStrings()

local DEMORALIZING_SHOUT_ID = 19778
local INSPIRE_ID = 19779
local HAND_OF_RAGNAROS_ID = 19780
local FLAME_SPEAR_ID = 19781

local SHOUT_CD = 20
local HAND_CD = 20
local INSPIRE_CD = 25

mod:SetRevision("20261213120000")
mod:SetCreatureID(12098)
mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 19778 19780 19779 19781",
	"SPELL_AURA_APPLIED 19779"
)

local warnShout		= mod:NewSpellAnnounce(DEMORALIZING_SHOUT_ID, 2)
local warnHand		= mod:NewSpecialWarningSpell(HAND_OF_RAGNAROS_ID, nil, nil, nil, 2, 2)
local warnInspire	= mod:NewSpecialWarningSpell(INSPIRE_ID, nil, nil, nil, 2, 2)
local warnSpear		= mod:NewTargetNoFilterAnnounce(FLAME_SPEAR_ID, 2)

local timerShout	= mod:NewCDTimer(SHOUT_CD, DEMORALIZING_SHOUT_ID, nil, nil, nil, 3)
local timerHand		= mod:NewCDTimer(HAND_CD, HAND_OF_RAGNAROS_ID, nil, nil, nil, 3)
local timerInspire	= mod:NewCDTimer(INSPIRE_CD, INSPIRE_ID, nil, nil, nil, 2)

local berserkTimer	= mod:NewBerserkTimer(600)

function mod:OnCombatStart()
	timerShout:Start(SHOUT_CD)
	timerHand:Start(HAND_CD)
	timerInspire:Start(INSPIRE_CD)
	berserkTimer:Start()
end

function mod:SPELL_CAST_START(args)
	if args.spellId == DEMORALIZING_SHOUT_ID then
		warnShout:Show()
		timerShout:Start()
	elseif args.spellId == HAND_OF_RAGNAROS_ID then
		warnHand:Show()
		timerHand:Start()
	elseif args.spellId == INSPIRE_ID then
		timerInspire:Start()
	elseif args.spellId == FLAME_SPEAR_ID then
		warnSpear:Show(args.destName)
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == INSPIRE_ID then
		warnInspire:Show()
	end
end
