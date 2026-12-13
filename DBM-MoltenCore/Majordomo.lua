local mod	= DBM:NewMod("Majordomo", "DBM-MoltenCore")
local L		= mod:GetLocalizedStrings()

local DAMAGE_SHIELD_ID = 20619
local MAGIC_REFLECTION_ID = 21075
local TELEPORT_ID = 20618
local AEGIS_ID = 20620

local SHIELD_CD = 30
local REFLECT_CD = 30
local TELEPORT_CD = 30

mod:SetRevision("20261213120000")
mod:SetCreatureID(12018)
mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 20619 21075 20618 20620",
	"SPELL_AURA_APPLIED 20619 21075 20620"
)

local warnShield	= mod:NewSpecialWarningSpell(DAMAGE_SHIELD_ID, nil, nil, nil, 3, 2)
local warnReflect	= mod:NewSpecialWarningSpell(MAGIC_REFLECTION_ID, nil, nil, nil, 3, 2)
local warnTeleport	= mod:NewTargetNoFilterAnnounce(TELEPORT_ID, 3)
local warnAegis		= mod:NewSpecialWarningSpell(AEGIS_ID, nil, nil, nil, 2, 2)

local timerShield	= mod:NewCDTimer(SHIELD_CD, DAMAGE_SHIELD_ID, nil, nil, nil, 2)
local timerReflect	= mod:NewCDTimer(REFLECT_CD, MAGIC_REFLECTION_ID, nil, nil, nil, 5)
local timerTeleport	= mod:NewCDTimer(TELEPORT_CD, TELEPORT_ID, nil, nil, nil, 3)

local berserkTimer	= mod:NewBerserkTimer(600)

function mod:OnCombatStart()
	timerShield:Start(SHIELD_CD)
	timerReflect:Start(REFLECT_CD)
	timerTeleport:Start(TELEPORT_CD)
	berserkTimer:Start()
end

function mod:SPELL_CAST_START(args)
	if args.spellId == DAMAGE_SHIELD_ID then
		warnShield:Show()
		warnShield:Play("stopattack")
		timerShield:Start()
	elseif args.spellId == MAGIC_REFLECTION_ID then
		warnReflect:Show()
		warnReflect:Play("stopcast")
		timerReflect:Start()
	elseif args.spellId == TELEPORT_ID then
		timerTeleport:Start()
	elseif args.spellId == AEGIS_ID then
		warnAegis:Show()
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == TELEPORT_ID then
		warnTeleport:Show(args.destName)
	end
end
