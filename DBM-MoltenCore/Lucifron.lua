local mod	= DBM:NewMod("Lucifron", "DBM-MoltenCore")
local L		= mod:GetLocalizedStrings()

local IMPENDING_DOOM_ID = 19702
local LUCIFRONS_CURSE_ID = 19703
local DOMINATE_MIND_ID = 20740
local SHADOW_SHOCK_ID = 19460

local DOOM_CD = 20
local CURSE_CD = 20
local SHADOW_SHOCK_CD = 6

mod:SetRevision("20261213120000")
mod:SetCreatureID(12118)
mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 19702 19703",
	"SPELL_AURA_APPLIED 19702 19703 20740",
	"SPELL_AURA_REMOVED 19702",
	"SPELL_CAST_START 19460"
)

local warnDoom		= mod:NewSpecialWarningDispel(IMPENDING_DOOM_ID, nil, nil, nil, 2, 2)
local warnCurse		= mod:NewSpecialWarningDispel(LUCIFRONS_CURSE_ID, nil, nil, nil, 2, 2)
local warnMindControl	= mod:NewTargetNoFilterAnnounce(DOMINATE_MIND_ID, 3)
local warnShadowShock	= mod:NewSpellAnnounce(SHADOW_SHOCK_ID, 2)

local timerDoom		= mod:NewCDTimer(DOOM_CD, IMPENDING_DOOM_ID, nil, nil, nil, 3)
local timerCurse	= mod:NewCDTimer(CURSE_CD, LUCIFRONS_CURSE_ID, nil, nil, nil, 5)
local timerShadowShock	= mod:NewCDTimer(SHADOW_SHOCK_CD, SHADOW_SHOCK_ID, nil, nil, nil, 3)

local berserkTimer	= mod:NewBerserkTimer(600)

function mod:OnCombatStart()
	timerDoom:Start(DOOM_CD)
	timerCurse:Start(CURSE_CD)
	berserkTimer:Start()
end

function mod:SPELL_CAST_START(args)
	if args.spellId == IMPENDING_DOOM_ID then
		timerDoom:Start()
	elseif args.spellId == LUCIFRONS_CURSE_ID then
		timerCurse:Start()
	elseif args.spellId == SHADOW_SHOCK_ID then
		warnShadowShock:Show()
		timerShadowShock:Start()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == IMPENDING_DOOM_ID then
		warnDoom:Show()
	elseif args.spellId == LUCIFRONS_CURSE_ID then
		warnCurse:Show()
	elseif args.spellId == DOMINATE_MIND_ID then
		warnMindControl:Show(args.destName)
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == IMPENDING_DOOM_ID and args:IsPlayer() then
		warnDoom:Show() -- refreshed doom on self is still dangerous if not dispelled fast
	end
end
