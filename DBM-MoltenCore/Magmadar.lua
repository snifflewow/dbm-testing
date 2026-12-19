local mod	= DBM:NewMod("Magmadar", "DBM-MoltenCore")

local PANIC_ID = 19408
local ENRAGE_ID = 19451
local LAVA_BOMB_19411_ID = 19411
local LAVA_BOMB_20474_ID = 20474
local PANIC_FIRST = 25
local ENRAGE_FIRST = 11
local LAVA_BOMB_19411_FIRST = 12
local LAVA_BOMB_20474_FIRST = 22
local LAVA_BOMB_CD = 20
-- Earliest observed repeat windows, not exact predictions of the next cast.
-- EpochSniff: Panic repeats in 48–55s; Enrage repeats in 15–20s.
local PANIC_CD = 48
local ENRAGE_CD = 15

mod:SetRevision("20261219000004")
mod:SetCreatureID(11982)
mod:RegisterCombat("combat")

mod:RegisterEventsInCombat(
	"SPELL_CAST_SUCCESS 19408 19451 19411 20474",
	"SPELL_AURA_APPLIED 19451"
)

local timerPanic = mod:NewCDTimer(PANIC_CD, PANIC_ID, nil, nil, nil, 2)
local timerEnrage = mod:NewCDTimer(ENRAGE_CD, ENRAGE_ID, nil, nil, nil, 5)
local timerLavaBomb19411 = mod:NewCDTimer(LAVA_BOMB_CD, LAVA_BOMB_19411_ID, "TimerLavaBombMelee", nil, nil, 3)
local timerLavaBomb20474 = mod:NewCDTimer(LAVA_BOMB_CD, LAVA_BOMB_20474_ID, nil, nil, nil, 3)
-- Lava Bomb warnings are intentionally disabled. Uncomment these constructors
-- and the matching handler lines below to enable them later.
-- local warnLavaBomb19411 = mod:NewTargetNoFilterAnnounce(LAVA_BOMB_19411_ID, 3)
-- local warnLavaBomb20474 = mod:NewTargetNoFilterAnnounce(LAVA_BOMB_20474_ID, 3)
-- local warnLavaBomb19411You = mod:NewSpecialWarningYou(LAVA_BOMB_19411_ID, nil, nil, nil, 1, 2)
-- local warnLavaBomb20474You = mod:NewSpecialWarningYou(LAVA_BOMB_20474_ID, nil, nil, nil, 1, 2)
-- Enabled for all roles while testing, not only Hunters.
local soundEnrage = mod:NewSound(ENRAGE_ID, nil, true)

function mod:OnCombatStart()
	timerPanic:Start(PANIC_FIRST)
	timerEnrage:Start(ENRAGE_FIRST)
	timerLavaBomb19411:Start(LAVA_BOMB_19411_FIRST)
	timerLavaBomb20474:Start(LAVA_BOMB_20474_FIRST)
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == PANIC_ID then
		timerPanic:Start()
	elseif args.spellId == ENRAGE_ID then
		timerEnrage:Start()
	elseif args.spellId == LAVA_BOMB_19411_ID then
		timerLavaBomb19411:Start()
		-- warnLavaBomb19411:Show(args.destName)
		-- if args:IsPlayer() then
		-- 	warnLavaBomb19411You:Show()
		-- end
	elseif args.spellId == LAVA_BOMB_20474_ID then
		timerLavaBomb20474:Start()
		-- warnLavaBomb20474:Show(args.destName)
		-- if args:IsPlayer() then
		-- 	warnLavaBomb20474You:Show()
		-- end
	end
end

function mod:SPELL_AURA_APPLIED(args)
	if args.spellId == ENRAGE_ID and self:GetCIDFromGUID(args.destGUID) == 11982 then
		soundEnrage:Play("Interface\\AddOns\\DBM-Core\\sounds\\Info.mp3")
	end
end
