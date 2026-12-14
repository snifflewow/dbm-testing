local L

-- NOTE: only Baron Geddon has full localization for now; the other bosses are
-- placeholders pending EpochSniff data (see Moltara/Magmaw pattern).

local function stub(name, displayName)
	local M = DBM:GetModLocalization(name)
	M:SetGeneralLocalization({
		name = displayName
	})
	-- TODO(Epoch): add warning/timer/option strings once this boss's real
	-- spell IDs and abilities are sniffed with EpochSniff.
end

stub("Lucifron", "Lucifron")
stub("Magmadar", "Magmadar")
stub("Gehennas", "Gehennas")
stub("Garr", "Garr")
stub("Shazzrah", "Shazzrah")
stub("Moltara", "Moltara")
stub("Magmaw", "Magmaw")
stub("Golemagg", "Golemagg the Incinerator")
stub("Majordomo", "Majordomo Executus")
stub("Ragnaros", "Ragnaros")

------------------
--  Baron Geddon  --
------------------
L = DBM:GetModLocalization("BaronGeddon")

L:SetGeneralLocalization({
	name = "Baron Geddon"
})

L:SetWarningLocalization({
	WarnBomb	= "Living Bomb on >%s<",
	WarnInferno	= "Inferno - melee run out",
	WarnIgnite	= "Ignite Mana on >%s<"
})

L:SetTimerLocalization({
	TimerBomb	= "Living Bomb CD",
	TimerInferno	= "Inferno CD",
	TimerIgnite	= "Ignite Mana CD",
	TimerArmageddon	= "Armageddon"
})

L:SetOptionLocalization({
	WarnBomb	= "Announce Living Bomb target",
	WarnInferno	= "Announce Inferno",
	WarnIgnite	= "Announce Ignite Mana target",
	TimerBomb	= "Show timer for next Living Bomb",
	TimerInferno	= "Show timer for next Inferno",
	TimerIgnite	= "Show timer for next Ignite Mana",
	TimerArmageddon	= "Show timer for Armageddon at 2%"
})

L:SetMiscLocalization({
	YellBomb	= "I am the bomb!"
})
