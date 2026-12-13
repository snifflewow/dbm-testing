local mod	= DBM:NewMod("Ragnaros", "DBM-MoltenCore")
local L		= mod:GetLocalizedStrings()

local WRATH_OF_RAGNAROS_ID = 20566
local SUBMERGE_VISUAL_ID = 20567
local MAGMA_BLAST_ID = 20565
local HAND_OF_RAGNAROS_ID = 19780
local SUMMON_RAGNAROS_ID = 19774
local SON_OF_FLAME_CID = 12143

local WRATH_CD = 25
local SUBMERGE_TIME = 180
local EMERGE_TIME = 90
local MAGMA_BLAST_CD = 2

mod:SetRevision("20261213120000")
mod:SetCreatureID(11502)
mod:RegisterCombat("combat")
mod:SetUsedIcons(8)

mod:RegisterEventsInCombat(
	"SPELL_CAST_START 20566 20565 19780 19774",
	"SPELL_CAST_SUCCESS 20567",
	"SPELL_AURA_REMOVED 20567",
	"CHAT_MSG_MONSTER_YELL",
	"UNIT_DIED"
)

local warnWrath		= mod:NewSpecialWarningSpell(WRATH_OF_RAGNAROS_ID, nil, nil, nil, 3, 2)
local warnSubmerge	= mod:NewSpecialWarningSpell(SUBMERGE_VISUAL_ID, nil, nil, nil, 3, 2)
local warnEmerge	= mod:NewSpecialWarningSpell(SUBMERGE_VISUAL_ID, nil, nil, nil, 2, 2)
local warnHand		= mod:NewSpecialWarningSpell(HAND_OF_RAGNAROS_ID, nil, nil, nil, 2, 2)
local warnMagmaBlast	= mod:NewSpellAnnounce(MAGMA_BLAST_ID, 2)

local timerWrath	= mod:NewCDTimer(WRATH_CD, WRATH_OF_RAGNAROS_ID, nil, nil, nil, 3)
local timerSubmerge	= mod:NewTimer(SUBMERGE_TIME, L.TimerSubmerge, nil, nil, nil, 6)
local timerEmerge	= mod:NewTimer(EMERGE_TIME, L.TimerEmerge, nil, nil, nil, 6)
local timerMagmaBlast	= mod:NewCDTimer(MAGMA_BLAST_CD, MAGMA_BLAST_ID, nil, false, nil, 3)

local berserkTimer	= mod:NewBerserkTimer(1800)

mod.vb.sonsDead = 0
mod.vb.submerged = false

local function resetSubmerge(self)
	self.vb.sonsDead = 0
	self.vb.submerged = false
end

function mod:OnCombatStart()
	timerWrath:Start(WRATH_CD)
	timerSubmerge:Start()
	berserkTimer:Start()
	resetSubmerge(self)
end

function mod:SPELL_CAST_START(args)
	if args.spellId == WRATH_OF_RAGNAROS_ID then
		warnWrath:Show()
		warnWrath:Play("pushbackincoming")
		timerWrath:Start()
	elseif args.spellId == MAGMA_BLAST_ID then
		if self.vb.submerged and self:AntiSpam(3, 2) then
			warnMagmaBlast:Show()
		end
		timerMagmaBlast:Start()
	elseif args.spellId == HAND_OF_RAGNAROS_ID then
		warnHand:Show()
	elseif args.spellId == SUMMON_RAGNAROS_ID then
		-- Majordomo channel; Ragnaros spawns shortly after
	end
end

function mod:SPELL_CAST_SUCCESS(args)
	if args.spellId == SUBMERGE_VISUAL_ID then
		self:SendSync("Submerge")
	end
end

function mod:SPELL_AURA_REMOVED(args)
	if args.spellId == SUBMERGE_VISUAL_ID then
		self:SendSync("Emerge")
	end
end

function mod:CHAT_MSG_MONSTER_YELL(msg)
	if msg:find(L.YellSubmerge) then
		self:SendSync("Submerge")
	end
end

function mod:UNIT_DIED(args)
	local guid = args.destGUID
	if guid and self:GetCIDFromGUID(guid) == SON_OF_FLAME then
		self.vb.sonsDead = self.vb.sonsDead + 1
		if self.vb.submerged and self.vb.sonsDead >= 8 then
			self:SendSync("AllSonsDead")
		end
	end
end

function mod:OnSync(msg)
	if not self:IsInCombat() then return end
	if msg == "Submerge" then
		if not self.vb.submerged then
			self.vb.submerged = true
			self.vb.sonsDead = 0
			warnSubmerge:Show()
			warnSubmerge:Play("bigmobsoon")
			timerWrath:Stop()
			timerSubmerge:Stop()
			timerEmerge:Start()
		end
	elseif msg == "Emerge" then
		if self.vb.submerged then
			self.vb.submerged = false
			warnEmerge:Show()
			timerEmerge:Stop()
			timerWrath:Start(WRATH_CD)
			timerSubmerge:Start()
		end
	elseif msg == "AllSonsDead" then
		if self.vb.submerged then
			self.vb.submerged = false
			warnEmerge:Show()
			timerEmerge:Stop()
			timerWrath:Start(WRATH_CD)
			timerSubmerge:Start()
		end
	end
end
