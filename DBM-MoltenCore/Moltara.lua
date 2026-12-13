-- TODO(Epoch): fill in from EpochSniff data — creature ID, spell IDs, yells, timers.
-- Placeholder so the mod loads; replace every *_ID / *_CD below with real values.
local mod	= DBM:NewMod("Moltara", "DBM-MoltenCore")
local L		= mod:GetLocalizedStrings()

-- mod:SetRevision("20261213120000")
-- mod:SetCreatureID(0) -- TODO: Epoch creature ID
mod:RegisterCombat("combat")

-- mod:RegisterEventsInCombat(
-- 	"SPELL_CAST_START <id>",
-- 	"SPELL_AURA_APPLIED <id>",
-- 	"CHAT_MSG_MONSTER_YELL"
-- )

-- local warnSomething	= mod:NewSpecialWarningSpell(<id>, nil, nil, nil, 2, 2)
-- local timerSomething	= mod:NewCDTimer(<cd>, <id>, nil, nil, nil, 3)

-- function mod:OnCombatStart()
-- 	timerSomething:Start()
-- end

-- function mod:SPELL_CAST_START(args)
-- 	if args.spellId == <id> then
-- 		warnSomething:Show()
-- 		timerSomething:Start()
-- 	end
-- end
