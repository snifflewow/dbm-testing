local L

-- Baron Geddon and Moltara have active mechanics; the other bosses are
-- placeholders pending EpochSniff data.

local function stub(name, displayName)
	local M = DBM:GetModLocalization(name)
	M:SetGeneralLocalization({
		name = displayName
	})
	-- TODO(Epoch): add warning/timer/option strings once this boss's real
	-- spell IDs and abilities are sniffed with EpochSniff.
end

stub("Lucifron", "Lucifron")
L = DBM:GetModLocalization("Magmadar")
L:SetGeneralLocalization({
	name = "Magmadar"
})
L:SetTimerLocalization({
	TimerLavaBombMelee = "Lava Bomb (Melee)"
})
stub("Gehennas", "Gehennas")
stub("Garr", "Garr")
stub("Shazzrah", "Shazzrah")
stub("Magmaw", "Magmaw")
stub("Golemagg", "Golemagg the Incinerator")
stub("Majordomo", "Majordomo Executus")
L = DBM:GetModLocalization("Ragnaros")
L:SetGeneralLocalization({
	name = "Ragnaros"
})
L:SetOptionLocalization({
	SoundWrathCast = "Play a sound when Wrath of Ragnaros is cast (melee and off-tank step in)"
})

------------------
--  Moltara     --
------------------
L = DBM:GetModLocalization("Moltara")

L:SetGeneralLocalization({
	name = "Moltara"
})

L:SetWarningLocalization({
	WarnBroodlings = "Molten Broodlings incoming!"
})

L:SetTimerLocalization({
	TimerWrap = "Fiery Web Wrap CD",
	TimerBroodlings = "Molten Broodlings"
})

L:SetOptionLocalization({
	WarnWrap = "Announce Fiery Web Wrap targets",
	WarnWrapYou = "Show special warning when you are affected by Fiery Web Wrap",
	WarnCocoon = "Show special warning to switch to Fiery Web Wrap cocoons",
	WarnKindling = "Announce Broodmother's Kindling stacks",
	YellWrap = "Say when you are affected by Fiery Web Wrap",
	TimerWrap = "Show cooldown timer for Fiery Web Wrap",
	WarnBroodlings = "Announce broodling waves when Broodmother's Kindling increases",
	TimerBroodlings = "Show provisional 12-second timer for broodlings after Fiery Web Wrap",
	SetIconOnWrap = "Set icons on Fiery Web Wrap targets (skull, cross)"
})

L:SetMiscLocalization({
	FieryWebWrap = "Fiery Web Wrap",
	Kindling = "Broodmother's Kindling",
	YellWrap = "Fiery Web Wrap on me!"
})

------------------
--  Baron Geddon  --
------------------
L = DBM:GetModLocalization("BaronGeddon")

L:SetGeneralLocalization({
	name = "Baron Geddon"
})

L:SetWarningLocalization({
	WarnBomb	= "Living Bomb on >%s<",
	WarnInferno	= "Inferno - melee run out"
})

L:SetTimerLocalization({
	TimerBomb	= "Living Bomb CD",
	TimerInferno	= "Inferno CD",
	TimerArmageddon	= "Armageddon",
	TimerFinalService = "Final service",
	TimerTachmageddon = "Tachmageddon",
	TimerTachmageddonExplosion = "Tachmageddon explosion"
})

L:SetOptionLocalization({
	WarnBomb	= "Announce Living Bomb target",
	WarnInferno	= "Announce Inferno",
	TimerBomb	= "Show timer for next Living Bomb",
	TimerInferno	= "Show timer for next Inferno",
	TimerArmageddon	= "Show timer for Armageddon at 2%",
	TimerFinalService = "Show timer for the final-service yell during soft enrage",
	TimerTachmageddon = "Show timer for Tachmageddon aura during soft enrage",
	TimerTachmageddonExplosion = "Show 7.5-second countdown to explosion after Tachmageddon aura application"
})

L:SetMiscLocalization({
	YellBomb	= "I am the bomb!",
	YellSoftEnrage = "You survived the first blaze. Flamewakers, finish them!",
	YellFinalService = "Baron Geddon performs one last service for Ragnaros"
})
