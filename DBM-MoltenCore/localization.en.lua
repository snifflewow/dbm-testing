local L

------------------
--  Lucifron  --
------------------
L = DBM:GetModLocalization("Lucifron")

L:SetGeneralLocalization({
	name = "Lucifron"
})

L:SetWarningLocalization({
	WarnDoom		= "Impending Doom - dispel now",
	WarnCurse		= "Lucifron's Curse - decurse now",
	WarnMindControl	= "Dominate Mind on >%s<"
})

L:SetTimerLocalization({
	TimerDoom		= "Impending Doom CD",
	TimerCurse		= "Lucifron's Curse CD",
	TimerShadowShock = "Shadow Shock CD"
})

L:SetOptionLocalization({
	WarnDoom		= "Announce Impending Doom (dispel)",
	WarnCurse		= "Announce Lucifron's Curse (decurse)",
	WarnMindControl	= "Announce Dominate Mind target",
	TimerDoom		= "Show timer for next Impending Doom",
	TimerCurse		= "Show timer for next Lucifron's Curse",
	TimerShadowShock = "Show timer for next Shadow Shock"
})

L:SetMiscLocalization({
	YellMindControl	= "Your will is mine"
})

------------------
--  Magmadar  --
------------------
L = DBM:GetModLocalization("Magmadar")

L:SetGeneralLocalization({
	name = "Magmadar"
})

L:SetWarningLocalization({
	WarnFrenzy	= "Frenzy - tranq shot now",
	WarnBomb	= "Lava Bomb on >%s<"
})

L:SetTimerLocalization({
	TimerFrenzy	= "Frenzy CD",
	TimerBomb	= "Lava Bomb CD",
	TimerPanic	= "Panic CD"
})

L:SetOptionLocalization({
	WarnFrenzy	= "Announce Frenzy (tranq shot)",
	WarnBomb	= "Announce Lava Bomb target",
	TimerFrenzy	= "Show timer for next Frenzy",
	TimerBomb	= "Show timer for next Lava Bomb",
	TimerPanic	= "Show timer for next Panic"
})

------------------
--  Gehennas  --
------------------
L = DBM:GetModLocalization("Gehennas")

L:SetGeneralLocalization({
	name = "Gehennas"
})

L:SetWarningLocalization({
	WarnCurse	= "Gehennas' Curse - decurse now",
	WarnRain	= "Rain of Fire - move"
})

L:SetTimerLocalization({
	TimerCurse	= "Gehennas' Curse CD",
	TimerRain	= "Rain of Fire CD"
})

L:SetOptionLocalization({
	WarnCurse	= "Announce Gehennas' Curse (decurse)",
	WarnRain	= "Announce Rain of Fire",
	TimerCurse	= "Show timer for next Gehennas' Curse",
	TimerRain	= "Show timer for next Rain of Fire"
})

------------------
--  Garr  --
------------------
L = DBM:GetModLocalization("Garr")

L:SetGeneralLocalization({
	name = "Garr"
})

L:SetWarningLocalization({
	WarnShackles	= "Magma Shackles - dispel now",
	WarnEruption	= "Firesworn erupting - move away"
})

L:SetTimerLocalization({
	TimerShackles	= "Magma Shackles CD",
	TimerPulse	= "Antimagic Pulse CD"
})

L:SetOptionLocalization({
	WarnShackles	= "Announce Magma Shackles (dispel)",
	WarnEruption	= "Announce Firesworn Eruption",
	TimerShackles	= "Show timer for next Magma Shackles",
	TimerPulse	= "Show timer for next Antimagic Pulse"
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

------------------
--  Shazzrah  --
------------------
L = DBM:GetModLocalization("Shazzrah")

L:SetGeneralLocalization({
	name = "Shazzrah"
})

L:SetWarningLocalization({
	WarnCurse	= "Shazzrah's Curse - decurse now",
	WarnBlink	= "Gate of Shazzrah - re-establish aggro",
	WarnDeaden	= "Deaden Magic - dispel now",
	WarnAE		= "Arcane Explosion - move"
})

L:SetTimerLocalization({
	TimerCurse	= "Shazzrah's Curse CD",
	TimerBlink	= "Gate of Shazzrah CD",
	TimerAE		= "Arcane Explosion CD",
	TimerDeaden	= "Deaden Magic CD"
})

L:SetOptionLocalization({
	WarnCurse	= "Announce Shazzrah's Curse (decurse)",
	WarnBlink	= "Announce Gate of Shazzrah (blink)",
	WarnDeaden	= "Announce Deaden Magic (dispel)",
	WarnAE		= "Announce Arcane Explosion",
	TimerCurse	= "Show timer for next Shazzrah's Curse",
	TimerBlink	= "Show timer for next Gate of Shazzrah",
	TimerAE		= "Show timer for next Arcane Explosion",
	TimerDeaden	= "Show timer for next Deaden Magic"
})

------------------
--  Sulfuron Harbinger  --
------------------
L = DBM:GetModLocalization("Sulfuron")

L:SetGeneralLocalization({
	name = "Sulfuron Harbinger"
})

L:SetWarningLocalization({
	WarnShout	= "Demoralizing Shout",
	WarnInspire	= "Inspire",
	WarnHand	= "Hand of Ragnaros - knockback"
})

L:SetTimerLocalization({
	TimerShout	= "Demoralizing Shout CD",
	TimerHand	= "Hand of Ragnaros CD",
	TimerInspire	= "Inspire CD"
})

L:SetOptionLocalization({
	WarnShout	= "Announce Demoralizing Shout",
	WarnInspire	= "Announce Inspire",
	WarnHand	= "Announce Hand of Ragnaros",
	TimerShout	= "Show timer for next Demoralizing Shout",
	TimerHand	= "Show timer for next Hand of Ragnaros",
	TimerInspire	= "Show timer for next Inspire"
})

------------------
--  Golemagg  --
------------------
L = DBM:GetModLocalization("Golemagg")

L:SetGeneralLocalization({
	name = "Golemagg the Incinerator"
})

L:SetWarningLocalization({
	WarnPyro	= "Pyroblast on >%s<",
	WarnQuake	= "Earthquake at 10% - burn him down"
})

L:SetTimerLocalization({
	TimerPyro	= "Pyroblast CD",
	TimerQuake	= "Earthquake"
})

L:SetOptionLocalization({
	WarnPyro	= "Announce Pyroblast target",
	WarnQuake	= "Announce Earthquake at 10%",
	TimerPyro	= "Show timer for next Pyroblast",
	TimerQuake	= "Show timer for Earthquake"
})

------------------
--  Majordomo Executus  --
------------------
L = DBM:GetModLocalization("Majordomo")

L:SetGeneralLocalization({
	name = "Majordomo Executus"
})

L:SetWarningLocalization({
	WarnShield	= "Damage Shield - stop DPS",
	WarnReflect	= "Magic Reflection - stop casting",
	WarnTeleport	= "Teleport",
	WarnAegis	= "Aegis of Ragnaros"
})

L:SetTimerLocalization({
	TimerShield	= "Damage Shield CD",
	TimerReflect	= "Magic Reflection CD",
	TimerTeleport	= "Teleport CD"
})

L:SetOptionLocalization({
	WarnShield	= "Announce Damage Shield",
	WarnReflect	= "Announce Magic Reflection",
	WarnTeleport	= "Announce Teleport",
	WarnAegis	= "Announce Aegis of Ragnaros",
	TimerShield	= "Show timer for next Damage Shield",
	TimerReflect	= "Show timer for next Magic Reflection",
	TimerTeleport	= "Show timer for next Teleport"
})

------------------
--  Ragnaros  --
------------------
L = DBM:GetModLocalization("Ragnaros")

L:SetGeneralLocalization({
	name = "Ragnaros"
})

L:SetWarningLocalization({
	WarnWrath	= "Wrath of Ragnaros - knockback",
	WarnSubmerge	= "Ragnaros submerged - Sons of Flame incoming",
	WarnEmerge	= "Ragnaros emerging",
	WarnHammer	= "Hand of Ragnaros - stun",
	WarnManaBurn	= "Son of Flame mana burn"
})

L:SetTimerLocalization({
	TimerWrath	= "Wrath of Ragnaros CD",
	TimerSubmerge	= "Submerge",
	TimerEmerge	= "Emerge",
	TimerMagmaBlast	= "Magma Blast CD"
})

L:SetOptionLocalization({
	WarnWrath	= "Announce Wrath of Ragnaros (knockback)",
	WarnSubmerge	= "Announce submerge and Sons of Flame",
	WarnEmerge	= "Announce emerge",
	WarnHammer	= "Announce Hand of Ragnaros",
	WarnManaBurn	= "Announce Son of Flame mana burn",
	TimerWrath	= "Show timer for next Wrath of Ragnaros",
	TimerSubmerge	= "Show timer for submerge",
	TimerEmerge	= "Show timer for emerge",
	TimerMagmaBlast	= "Show timer for next Magma Blast"
})

L:SetMiscLocalization({
	YellSubmerge	= "COME FORTH, MY SERVANTS",
	YellWrath	= "BY FIRE BE PURGED"
})
