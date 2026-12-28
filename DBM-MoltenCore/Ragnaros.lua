local mod = DBM:NewMod("Ragnaros", "DBM-MoltenCore")

local WRATH_ID = 20566
local WRATH_FIRST = 25
-- Cooldown, not an exact next-cast prediction; actual casts may vary slightly.
-- Provisional duration based on current Epoch observations.
local WRATH_CD = 60

mod:SetRevision("20261228000001")
mod:SetCreatureID(11502)
mod:RegisterCombat("combat")

mod:RegisterEventsInCombat("SPELL_CAST_SUCCESS 20566")

local timerWrath = mod:NewCDTimer(WRATH_CD, WRATH_ID, nil, nil, nil, 2)

local wrathCast = mod:NewSound(WRATH_ID, "SoundWrathCast", true)

function mod:OnCombatStart()
	timerWrath:Start(WRATH_FIRST)
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == WRATH_ID then
		timerWrath:Start()
		wrathCast:Play("Interface\\AddOns\\DBM-Core\\sounds\\Info.mp3")
	end
end
