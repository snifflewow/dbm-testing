local mod	= DBM:NewMod("Shazzrah", "DBM-MoltenCore")
local L		= mod:GetLocalizedStrings()

local SHAZZRAHS_CURSE_ID = 19713
local ARCANE_EXPLOSION_ID = 19712
local GATE_OF_SHAZZRAH_ID = 23138
local DEADEN_MAGIC_ID = 19714
local COUNTERSPELL_ID = 19715

local CURSE_CD = 25
local BLINK_CD = 45
local AE_CD = 6
local DEADEN_CD = 20

mod:SetRevision("20261213120000")
mod:SetCreatureID(12264)
mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 19713 19712 23138 19714 19715",
	"SPELL_AURA_APPLIED 19713"
)

local warnCurse		= mod:NewSpecialWarningDispel(SHAZZRAHS_CURSE_ID, nil, nil, nil, 2, 2)
local warnBlink		= mod:NewSpecialWarningSpell(GATE_OF_SHAZZRAH_ID, nil, nil, nil, 3, 2)
local warnDeaden	= mod:NewSpecialWarningDispel(DEADEN_MAGIC_ID, nil, nil, nil, 2, 2)
local warnAE		= mod:NewSpecialWarningMove(ARCANE_EXPLOSION_ID, nil, nil, nil, 2, 2)
local warnCounterspell	= mod:NewSpecialWarningInterrupt(COUNTERSPELL_ID, nil, nil, nil, 1, 2)

local timerCurse	= mod:NewCDTimer(CURSE_CD, SHAZZRAHS_CURSE_ID, nil, nil, nil, 5)
local timerBlink	= mod:NewCDTimer(BLINK_CD, GATE_OF_SHAZZRAH_ID, nil, nil, nil, 2)
local timerAE		= mod:NewCDTimer(AE_CD, ARCANE_EXPLOSION_ID, nil, nil, nil, 3)
local timerDeaden	= mod:NewCDTimer(DEADEN_CD, DEADEN_MAGIC_ID, nil, nil, nil, 5)

local berserkTimer	= mod:NewBerserkTimer(600)

function mod:OnCombatStart()
	timerCurse:Start(CURSE_CD)
	timerBlink:Start(BLINK_CD)
	timerAE:Start(AE_CD)
	timerDeaden:Start(DEADEN_CD)
	berserkTimer:Start()
end

function mod:SPELL_CAST_START(args)
	if args.spellId == SHAZZRAHS_CURSE_ID then
		timerCurse:Start()
	elseif args.spellId == ARCANE_EXPLOSION_ID then
		warnAE:Show()
		timerAE:Start()
	elseif args.spellId == GATE_OF_SHAZZRAH_ID then
		warnBlink:Show()
		warnBlink:Play("targetyou")
		timerBlink:Start()
	elseif args.spellId == DEADEN_MAGIC_ID then
		timerDeaden:Start()
	elseif args.spellId == COUNTERSPELL_ID then
		if self:AntiSpam(2, 1) then
			warnCounterspell:Show(args.destName)
		end
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == SHAZZRAHS_CURSE_ID then
		warnCurse:Show()
	end
end
