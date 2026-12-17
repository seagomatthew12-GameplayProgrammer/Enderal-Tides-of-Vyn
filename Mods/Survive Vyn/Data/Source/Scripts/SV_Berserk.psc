Scriptname SV_Berserk extends Quest
{Survive Vyn - loss of control.
Mode 1 Insanity: stress reached 100.
Mode 2 Lost One: undead plague from the Dark Valley.
The player is AI driven with all controls disabled and attacks the nearest NPC or
creature until the player dies. If nothing is around to fight, health slowly drains
so the episode always ends in death. The MCM has an emergency release.
Attach to its own quest, SV_BerserkQuest (Start Game Enabled), so its OnUpdate does
not collide with SV_Core's.}

Actor Property PlayerRef Auto
SV_Core Property Core Auto
ImageSpaceModifier Property SV_InsanityIMOD Auto
ImageSpaceModifier Property SV_LostOneIMOD Auto
EffectShader Property SV_LostOneShader Auto     ; optional, e.g. a pale/undead skin shader

bool Property Active = false Auto Hidden
int Property Mode = 0 Auto Hidden
float Property fDrainPerSec = 2.0 Auto Hidden
float Property fSearchRadius = 6000.0 Auto Hidden

float IdleSeconds = 0.0

Function LoadSettings()
	fDrainPerSec = MCM.GetModSettingFloat(Core.ModName, "fBerserkDrainPerSec:Regions")
EndFunction

Function Begin(int aiMode)
	if Active || PlayerRef.IsDead()
		return
	endif
	Active = true
	Mode = aiMode
	IdleSeconds = 0.0
	if aiMode == 2
		SV_Notify.Say("The plague takes me. I am... Lost...")
	else
		SV_Notify.Say("Blood. I need to see blood.")
	endif
	TakeControl()
	RegisterForSingleUpdate(0.5)
EndFunction

Function TakeControl()
	Game.ForceThirdPerson()
	Game.DisablePlayerControls(true, true, true, false, true, true, true, true)
	Game.SetPlayerAIDriven(true)
	if Mode == 2
		if SV_LostOneIMOD
			SV_LostOneIMOD.Apply(1.0)
		endif
		if SV_LostOneShader
			SV_LostOneShader.Play(PlayerRef)
		endif
	elseif SV_InsanityIMOD
		SV_InsanityIMOD.Apply(1.0)
	endif
	PlayerRef.DrawWeapon()
EndFunction

Function OnGameLoaded()
	if Active
		TakeControl()
		RegisterForSingleUpdate(0.5)
	endif
EndFunction

Event OnUpdate()
	if !Active
		return
	endif
	if PlayerRef.IsDead()
		Release()
		return
	endif

	Actor target = FindTarget()
	if target
		IdleSeconds = 0.0
		if PlayerRef.GetCombatTarget() != target
			PlayerRef.StartCombat(target)
			target.StartCombat(PlayerRef)
		endif
	else
		IdleSeconds += 1.0
		if IdleSeconds >= 10.0
			PlayerRef.DamageActorValue("Health", fDrainPerSec)
		endif
	endif
	RegisterForSingleUpdate(1.0)
EndEvent

Actor Function FindTarget()
	Actor current = PlayerRef.GetCombatTarget()
	if current && !current.IsDead() && current.Is3DLoaded()
		return current
	endif
	Actor[] actors = PO3_SKSEFunctions.GetActorsByProcessingLevel(0)
	Actor best = None
	float bestDist = fSearchRadius
	int i = actors.Length
	while i > 0
		i -= 1
		Actor a = actors[i]
		if a && a != PlayerRef && !a.IsDead() && !a.IsDisabled() && a.Is3DLoaded()
			float d = PlayerRef.GetDistance(a)
			if d < bestDist
				bestDist = d
				best = a
			endif
		endif
	endwhile
	return best
EndFunction

; Only called on death, from the MCM emergency button, or by SV_Core before a scripted death.
Function Release()
	if !Active
		return
	endif
	Active = false
	UnregisterForUpdate()
	if SV_InsanityIMOD
		SV_InsanityIMOD.Remove()
	endif
	if SV_LostOneIMOD
		SV_LostOneIMOD.Remove()
	endif
	if SV_LostOneShader
		SV_LostOneShader.Stop(PlayerRef)
	endif
	Game.SetPlayerAIDriven(false)
	Game.EnablePlayerControls()
	PlayerRef.StopCombat()
	if Mode == 1
		Core.Stress = 50.0
	endif
	Mode = 0
EndFunction
