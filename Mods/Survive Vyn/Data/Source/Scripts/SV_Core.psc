Scriptname SV_Core extends Quest
{Survive Vyn - core needs simulation.
Runs a light update every few real seconds and simulates Stress, Sleep, Hunger,
Thirst, Temperature and Oxygen, plus the 3-day thirst and 7-day hunger death
timers, water bottles, and disease contraction. Regional rules live in SV_Regions,
loss of control (insanity / Lost One) lives in SV_Berserk.
Attach to quest SV_MainQuest (Start Game Enabled, Run Once).}

; ---------------------------------------------------------------- properties
Actor Property PlayerRef Auto
SV_Regions Property Regions Auto        ; SV_MainQuest (SV_Regions is attached to the same quest)
SV_Berserk Property Berserk Auto        ; SV_BerserkQuest

Spell Property SV_FillBottlesPower Auto
Spell Property SV_ConditionPower Auto

MiscObject Property SV_EmptyBottle Auto
Potion Property SV_WaterClean Auto
Potion Property SV_WaterDirty Auto
Potion Property SV_WaterSalt Auto
Potion Property SV_RadPurge Auto
Potion Property SV_OxygenTonic Auto

FormList Property SV_EmptyBottles Auto     ; every empty bottle that can be filled (SV_EmptyBottle + any others)
FormList Property SV_Drinks Auto           ; extra food items that count as drinks
FormList Property SV_BottledDrinks Auto    ; extra drinks that give back an empty bottle

Spell Property SV_DiseaseRiverRot Auto     ; dirty water
Spell Property SV_DiseaseBrineSickness Auto ; survived salt water
Spell Property SV_DiseaseFrostLung Auto    ; long exposure to extreme cold
Spell Property SV_DiseaseSunFever Auto     ; long exposure to extreme heat
Spell Property SV_DiseaseFungalBloom Auto  ; Whisperwood (see SV_Regions)

; ---------------------------------------------------------------- settings (MCM Helper)
string Property ModName = "SurviveVyn" AutoReadOnly

bool Property bEnabled = true Auto Hidden
bool Property bStress = true Auto Hidden
bool Property bSleep = true Auto Hidden
bool Property bHunger = true Auto Hidden
bool Property bThirst = true Auto Hidden
bool Property bTemperature = true Auto Hidden
bool Property bOxygen = true Auto Hidden
bool Property bDiseases = true Auto Hidden
bool Property bRegional = true Auto Hidden
bool Property bNotifications = true Auto Hidden
bool Property bDeathTimers = true Auto Hidden
bool Property bBerserk = true Auto Hidden

float Property fTickSeconds = 5.0 Auto Hidden
float Property fHungerPerHour = 2.0 Auto Hidden
float Property fThirstPerHour = 3.0 Auto Hidden
float Property fFatiguePerHour = 1.5 Auto Hidden
float Property fChairRestPerHour = 6.0 Auto Hidden
float Property fBedRestPerHour = 14.0 Auto Hidden
float Property fStressCombatPerSec = 0.4 Auto Hidden
float Property fStressDecayPerHour = 3.0 Auto Hidden
float Property fDrainMult = 1.0 Auto Hidden
float Property fTempChangePerHour = 30.0 Auto Hidden

float Property fStarveDays = 7.0 Auto Hidden
float Property fDehydrateDays = 3.0 Auto Hidden
float Property fSaltDeathChance = 85.0 Auto Hidden
float Property fDirtyDiseaseChance = 50.0 Auto Hidden
float Property fExtremeDiseaseChance = 10.0 Auto Hidden

float Property fUnderwaterSeconds = 60.0 Auto Hidden
float Property fHighAltitudeZ = 20000.0 Auto Hidden
float Property fAltitudeDrainPerHour = 10.0 Auto Hidden
float Property fKingsPassDrainPerHour = 20.0 Auto Hidden

; ---------------------------------------------------------------- state
float Property Stress = 0.0 Auto Hidden
float Property Fatigue = 0.0 Auto Hidden
float Property Hunger = 0.0 Auto Hidden
float Property Thirst = 0.0 Auto Hidden
float Property Temperature = 0.0 Auto Hidden   ; -100 freezing .. 0 comfortable .. +100 scorching
float Property Oxygen = 100.0 Auto Hidden

float Property LastAteDay = 0.0 Auto Hidden
float Property LastDrankDay = 0.0 Auto Hidden
float LastTickDay = 0.0
float LastRealTime = 0.0
float SleepStartDay = 0.0
float ExtremeHours = 0.0
int[] LastStage
bool[] HadDisease

; ================================================================ lifecycle
Event OnInit()
	LastStage = new int[8]
	HadDisease = new bool[5]
	float now = Utility.GetCurrentGameTime()
	LastAteDay = now
	LastDrankDay = now
	LastTickDay = now
	LastRealTime = Utility.GetCurrentRealTime()
	LoadSettings()
	GivePowers()
	RegisterForSingleUpdate(fTickSeconds)
EndEvent

; called by SV_PlayerAlias.OnPlayerLoadGame
Function OnGameLoaded()
	if !LastStage
		LastStage = new int[8]
	endif
	if !HadDisease
		HadDisease = new bool[5]
	endif
	LastRealTime = Utility.GetCurrentRealTime()
	LoadSettings()
	GivePowers()
	Regions.OnGameLoaded()
	Berserk.OnGameLoaded()
	RegisterForSingleUpdate(fTickSeconds)
EndFunction

Function GivePowers()
	if SV_FillBottlesPower && !PlayerRef.HasSpell(SV_FillBottlesPower)
		PlayerRef.AddSpell(SV_FillBottlesPower, false)
	endif
	if SV_ConditionPower && !PlayerRef.HasSpell(SV_ConditionPower)
		PlayerRef.AddSpell(SV_ConditionPower, false)
	endif
EndFunction

Function LoadSettings()
	bEnabled = MCM.GetModSettingBool(ModName, "bEnabled:Modules")
	bStress = MCM.GetModSettingBool(ModName, "bStress:Modules")
	bSleep = MCM.GetModSettingBool(ModName, "bSleep:Modules")
	bHunger = MCM.GetModSettingBool(ModName, "bHunger:Modules")
	bThirst = MCM.GetModSettingBool(ModName, "bThirst:Modules")
	bTemperature = MCM.GetModSettingBool(ModName, "bTemperature:Modules")
	bOxygen = MCM.GetModSettingBool(ModName, "bOxygen:Modules")
	bDiseases = MCM.GetModSettingBool(ModName, "bDiseases:Modules")
	bRegional = MCM.GetModSettingBool(ModName, "bRegional:Modules")
	bNotifications = MCM.GetModSettingBool(ModName, "bNotifications:Modules")
	bDeathTimers = MCM.GetModSettingBool(ModName, "bDeathTimers:Modules")
	bBerserk = MCM.GetModSettingBool(ModName, "bBerserk:Modules")

	fHungerPerHour = MCM.GetModSettingFloat(ModName, "fHungerPerHour:Rates")
	fThirstPerHour = MCM.GetModSettingFloat(ModName, "fThirstPerHour:Rates")
	fFatiguePerHour = MCM.GetModSettingFloat(ModName, "fFatiguePerHour:Rates")
	fStressCombatPerSec = MCM.GetModSettingFloat(ModName, "fStressCombatPerSec:Rates")
	fStressDecayPerHour = MCM.GetModSettingFloat(ModName, "fStressDecayPerHour:Rates")
	fDrainMult = MCM.GetModSettingFloat(ModName, "fDrainMult:Rates")
	fTempChangePerHour = MCM.GetModSettingFloat(ModName, "fTempChangePerHour:Rates")

	fStarveDays = MCM.GetModSettingFloat(ModName, "fStarveDays:Survival")
	fDehydrateDays = MCM.GetModSettingFloat(ModName, "fDehydrateDays:Survival")
	fSaltDeathChance = MCM.GetModSettingFloat(ModName, "fSaltDeathChance:Survival")
	fDirtyDiseaseChance = MCM.GetModSettingFloat(ModName, "fDirtyDiseaseChance:Survival")
	fExtremeDiseaseChance = MCM.GetModSettingFloat(ModName, "fExtremeDiseaseChance:Survival")

	fUnderwaterSeconds = MCM.GetModSettingFloat(ModName, "fUnderwaterSeconds:Oxygen")
	fHighAltitudeZ = MCM.GetModSettingFloat(ModName, "fHighAltitudeZ:Oxygen")
	fAltitudeDrainPerHour = MCM.GetModSettingFloat(ModName, "fAltitudeDrainPerHour:Oxygen")
	fKingsPassDrainPerHour = MCM.GetModSettingFloat(ModName, "fKingsPassDrainPerHour:Oxygen")

	if fTickSeconds < 1.0
		fTickSeconds = 5.0
	endif
	Regions.LoadSettings()
	Berserk.LoadSettings()
EndFunction

; ================================================================ main loop
Event OnUpdate()
	float now = Utility.GetCurrentGameTime()
	float dtH = (now - LastTickDay) * 24.0
	LastTickDay = now
	float realNow = Utility.GetCurrentRealTime()
	float dtReal = realNow - LastRealTime
	LastRealTime = realNow
	if dtH < 0.0
		dtH = 0.0
	endif
	if dtReal < 0.0 || dtReal > fTickSeconds * 4.0
		dtReal = fTickSeconds
	endif

	; Skip scripted scenes (controls locked) and death, unless we are the ones holding control.
	bool inScene = !Game.IsMovementControlsEnabled() && !Berserk.Active
	if bEnabled && !inScene && !PlayerRef.IsDead()
		Simulate(dtH, dtReal, false)
	endif
	RegisterForSingleUpdate(fTickSeconds)
EndEvent

Function Simulate(float dtH, float dtReal, bool abSleeping)
	; damage-over-time never applies more than one game hour per tick,
	; so a long wait hurts without killing the player outright
	float dotH = dtH
	if dotH > 1.0
		dotH = 1.0
	endif
	bool sitting = PlayerRef.GetSitState() == 3

	if bRegional
		Regions.Tick(dtH, dtReal)
	endif

	; --- Hunger
	if bHunger
		Hunger = Clamp(Hunger + fHungerPerHour * dtH)
		if Hunger >= 50.0
			PlayerRef.DamageActorValue("Health", (Hunger - 40.0) * 0.3 * fDrainMult * dotH)
		endif
	endif

	; --- Thirst (heat makes you thirstier)
	if bThirst
		float thirstMult = 1.0
		if Temperature > 25.0
			thirstMult = 1.5
		endif
		Thirst = Clamp(Thirst + fThirstPerHour * thirstMult * dtH)
		if Thirst >= 50.0
			PlayerRef.DamageActorValue("Stamina", (Thirst - 40.0) * 0.6 * fDrainMult * dotH)
		endif
		if Thirst >= 75.0
			PlayerRef.DamageActorValue("Health", (Thirst - 70.0) * 0.5 * fDrainMult * dotH)
		endif
	endif

	; --- Sleep: beds/bedrolls/tents restore through OnSlept, chairs restore while seated (also while waiting)
	if bSleep && !abSleeping
		if sitting
			Fatigue = Clamp(Fatigue - fChairRestPerHour * dtH)
		else
			Fatigue = Clamp(Fatigue + fFatiguePerHour * dtH)
		endif
		if Fatigue >= 50.0
			PlayerRef.DamageActorValue("Magicka", (Fatigue - 40.0) * 0.5 * fDrainMult * dotH)
		endif
	endif

	; --- Stress
	if bStress
		if PlayerRef.IsInCombat()
			Stress = Clamp(Stress + fStressCombatPerSec * dtReal)
		else
			float decay = fStressDecayPerHour
			if sitting
				decay = decay * 3.0
			endif
			Stress = Clamp(Stress - decay * dtH)
		endif
		if Stress >= 25.0
			PlayerRef.DamageActorValue("Magicka", (Stress - 20.0) * 0.4 * fDrainMult * dotH)
		endif
		if Stress >= 100.0 && bBerserk && !Berserk.Active
			Berserk.Begin(1)
		endif
	endif

	; --- Temperature
	if bTemperature
		float target = Regions.GetTargetTemperature()
		float rate = fTempChangePerHour
		if PO3_SKSEFunctions.IsActorInWater(PlayerRef)
			rate = rate * 4.0
		endif
		Temperature = MoveToward(Temperature, target, rate * dtH)
		float extreme = Math.abs(Temperature)
		if extreme >= 60.0
			PlayerRef.DamageActorValue("Health", (extreme - 55.0) * 0.8 * fDrainMult * dotH)
		endif
		if extreme >= 75.0
			ExtremeHours += dtH
			if ExtremeHours >= 1.0
				ExtremeHours -= 1.0
				if Temperature < 0.0
					TryContract(SV_DiseaseFrostLung, fExtremeDiseaseChance)
				else
					TryContract(SV_DiseaseSunFever, fExtremeDiseaseChance)
				endif
			endif
		else
			ExtremeHours = 0.0
		endif
	endif

	; --- Oxygen
	if bOxygen
		UpdateOxygen(dtH, dtReal)
	endif

	; --- Death timers: 3 days without drinking, 7 days without eating
	if bDeathTimers
		float now = Utility.GetCurrentGameTime()
		if bThirst && now - LastDrankDay >= fDehydrateDays
			Die("I have not had a drop to drink in days. This is the end.")
			return
		endif
		if bHunger && now - LastAteDay >= fStarveDays
			Die("I have not eaten in a week. My body gives out.")
			return
		endif
	endif

	CheckStages()
	CheckDiseases()
EndFunction

Function UpdateOxygen(float dtH, float dtReal)
	bool interior = PlayerRef.IsInInterior()
	bool underwater = PO3_SKSEFunctions.IsActorUnderwater(PlayerRef)
	bool kingsPass = bRegional && Regions.CurrentRegion == 12 && !interior
	bool highUp = !interior && PlayerRef.GetPositionZ() >= fHighAltitudeZ

	if underwater
		Oxygen -= (100.0 / fUnderwaterSeconds) * dtReal
	elseif kingsPass
		Oxygen -= fKingsPassDrainPerHour * dtH
	elseif highUp
		Oxygen -= fAltitudeDrainPerHour * dtH
	else
		Oxygen += 60.0 * dtH + 10.0 * dtReal
	endif
	Oxygen = Clamp(Oxygen)

	if Oxygen <= 0.0
		if kingsPass
			Die("The air of King's Mountain Pass is gone from my lungs.")
		elseif underwater
			PlayerRef.DamageActorValue("Health", 10.0 * dtReal)
		else
			PlayerRef.DamageActorValue("Health", 20.0 * dtH)
		endif
	endif
EndFunction

; ================================================================ events forwarded from SV_PlayerAlias
Function OnConsumed(Form akItem)
	if !bEnabled || !akItem
		return
	endif
	float now = Utility.GetCurrentGameTime()

	Ingredient ing = akItem as Ingredient
	if ing
		Hunger = Clamp(Hunger - 5.0)
		LastAteDay = now
		return
	endif

	Potion p = akItem as Potion
	if !p
		return
	endif

	if p == SV_WaterSalt
		DrinkSaltWater()
	elseif p == SV_WaterDirty
		Drink(30.0)
		TryContract(SV_DiseaseRiverRot, fDirtyDiseaseChance)
	elseif p == SV_WaterClean
		Drink(35.0)
	elseif p == SV_RadPurge
		Regions.Rads = Regions.Rads - 300.0
		if Regions.Rads < 0.0
			Regions.Rads = 0.0
		endif
	elseif p == SV_OxygenTonic
		Oxygen = Clamp(Oxygen + 60.0)
	elseif p.IsFood()
		if IsDrink(p)
			Drink(25.0)
			if IsAlcohol(p)
				Stress = Clamp(Stress - 8.0)
			endif
			if IsAlcohol(p) || (SV_BottledDrinks && SV_BottledDrinks.HasForm(p))
				PlayerRef.AddItem(SV_EmptyBottle, 1, true)
			endif
		else
			float food = 8.0 + p.GetGoldValue() * 0.6
			if food > 40.0
				food = 40.0
			endif
			Hunger = Clamp(Hunger - food)
			LastAteDay = now
			if HasWord(p.GetName(), "Soup") || HasWord(p.GetName(), "Stew")
				Drink(10.0)
			endif
		endif
	else
		; any potion is a sip of liquid; healing draughts also fight desert toxin
		Thirst = Clamp(Thirst - 5.0)
		if RestoresHealth(p)
			Regions.Toxin = Regions.Toxin - 25.0
			if Regions.Toxin < 0.0
				Regions.Toxin = 0.0
			endif
		endif
	endif
	CheckStages()
EndFunction

Function Drink(float afAmount)
	Thirst = Clamp(Thirst - afAmount)
	LastDrankDay = Utility.GetCurrentGameTime()
EndFunction

Function DrinkSaltWater()
	if Utility.RandomFloat(0.0, 100.0) < fSaltDeathChance
		Die("Salt water... my body is burning from the inside.")
		return
	endif
	Thirst = Clamp(Thirst + 20.0)
	TryContract(SV_DiseaseBrineSickness, 100.0)
EndFunction

Function OnSleepStarted()
	SleepStartDay = Utility.GetCurrentGameTime()
EndFunction

Function OnSlept()
	float now = Utility.GetCurrentGameTime()
	float hours = (now - SleepStartDay) * 24.0
	if SleepStartDay <= 0.0 || hours < 0.0
		hours = 0.0
	endif
	SleepStartDay = 0.0
	; needs still grow while asleep, fatigue does not
	float dtH = (now - LastTickDay) * 24.0
	LastTickDay = now
	if bEnabled
		Simulate(dtH, 0.0, true)
		if bSleep
			Fatigue = Clamp(Fatigue - fBedRestPerHour * hours)
		endif
		if bStress
			Stress = Clamp(Stress - 10.0 * hours)
		endif
		CheckStages()
	endif
EndFunction

; ================================================================ water
Function FillBottles()
	if !PO3_SKSEFunctions.IsActorInWater(PlayerRef)
		SV_Notify.Say("There is no water here to fill my bottles.")
		return
	endif
	int waterType = Regions.GetWaterType()   ; 0 clean, 1 dirty, 2 salt
	Potion water = SV_WaterDirty
	string what = "murky river water"
	if waterType == 0
		water = SV_WaterClean
		what = "clean water"
	elseif waterType == 2
		water = SV_WaterSalt
		what = "salt water"
	endif

	int filled = 0
	int i = SV_EmptyBottles.GetSize()
	while i > 0
		i -= 1
		Form bottle = SV_EmptyBottles.GetAt(i)
		int n = PlayerRef.GetItemCount(bottle)
		if n > 0
			PlayerRef.RemoveItem(bottle, n, true)
			filled += n
		endif
	endwhile

	if filled <= 0
		SV_Notify.Say("I have no empty bottles to fill.")
		return
	endif
	PlayerRef.AddItem(water, filled, true)
	SV_Notify.Say("I filled " + filled + " bottle(s) with " + what + ".")
EndFunction

; ================================================================ diseases
Function TryContract(Spell akDisease, float afChance)
	if !bDiseases || !akDisease || PlayerRef.HasSpell(akDisease)
		return
	endif
	if Utility.RandomFloat(0.0, 100.0) < afChance
		PlayerRef.AddSpell(akDisease, false)
	endif
EndFunction

Function CheckDiseases()
	CheckDisease(0, SV_DiseaseRiverRot)
	CheckDisease(1, SV_DiseaseBrineSickness)
	CheckDisease(2, SV_DiseaseFrostLung)
	CheckDisease(3, SV_DiseaseSunFever)
	CheckDisease(4, SV_DiseaseFungalBloom)
EndFunction

Function CheckDisease(int aiIndex, Spell akDisease)
	if !akDisease
		return
	endif
	bool has = PlayerRef.HasSpell(akDisease)
	if has != HadDisease[aiIndex]
		HadDisease[aiIndex] = has
		if bNotifications
			SV_Notify.Disease(akDisease.GetName(), has)
		endif
	endif
EndFunction

; ================================================================ notifications
Function CheckStages()
	if !bNotifications
		return
	endif
	CheckStage(0, Stress, bStress)
	CheckStage(1, Fatigue, bSleep)
	CheckStage(2, Hunger, bHunger)
	CheckStage(3, Thirst, bThirst)
	CheckStage(5, 100.0 - Oxygen, bOxygen)
	if bTemperature
		int t = TempStage(Temperature)
		if t != LastStage[4]
			LastStage[4] = t
			SV_Notify.Need(4, t, Math.abs(t) > 0)
		endif
	endif
EndFunction

Function CheckStage(int aiStat, float afValue, bool abOn)
	if !abOn
		return
	endif
	int s = Stage(afValue)
	int old = LastStage[aiStat]
	if s != old
		LastStage[aiStat] = s
		SV_Notify.Need(aiStat, s, s > old)
	endif
EndFunction

int Function Stage(float afValue) global
	if afValue >= 100.0
		return 4
	elseif afValue >= 75.0
		return 3
	elseif afValue >= 50.0
		return 2
	elseif afValue >= 25.0
		return 1
	endif
	return 0
EndFunction

int Function TempStage(float t) global
	if t <= -75.0
		return -3
	elseif t <= -50.0
		return -2
	elseif t <= -25.0
		return -1
	elseif t >= 75.0
		return 3
	elseif t >= 50.0
		return 2
	elseif t >= 25.0
		return 1
	endif
	return 0
EndFunction

Function ShowCondition()
	string s = "Survive Vyn - my condition\n\n"
	s += "Stress: " + Round(Stress) + " / 100\n"
	s += "Tiredness: " + Round(Fatigue) + " / 100\n"
	s += "Hunger: " + Round(Hunger) + " / 100\n"
	s += "Thirst: " + Round(Thirst) + " / 100\n"
	s += "Temperature: " + Round(Temperature) + " (0 is comfortable)\n"
	s += "Oxygen: " + Round(Oxygen) + " / 100\n"
	s += "Radiation: " + Round(Regions.Rads) + " / 1000\n"
	s += "Toxin: " + Round(Regions.Toxin) + " / 100\n"
	float now = Utility.GetCurrentGameTime()
	s += "\nDays since I last drank: " + Round((now - LastDrankDay) * 10.0) / 10.0
	s += "\nDays since I last ate: " + Round((now - LastAteDay) * 10.0) / 10.0
	Debug.MessageBox(s)
EndFunction

; ================================================================ helpers
Function Die(string asLine)
	SV_Notify.Say(asLine)
	if Berserk.Active
		Berserk.Release()
	endif
	PlayerRef.Kill()
EndFunction

Function ResetNeeds()
	Stress = 0.0
	Fatigue = 0.0
	Hunger = 0.0
	Thirst = 0.0
	Temperature = 0.0
	Oxygen = 100.0
	float now = Utility.GetCurrentGameTime()
	LastAteDay = now
	LastDrankDay = now
	Regions.ResetRegional()
EndFunction

bool Function IsDrink(Potion p)
	if SV_Drinks && SV_Drinks.HasForm(p)
		return true
	endif
	string n = p.GetName()
	return IsAlcohol(p) || HasWord(n, "Water") || HasWord(n, "Milk") || HasWord(n, "Tea") || HasWord(n, "Coffee") || HasWord(n, "Juice")
EndFunction

bool Function IsAlcohol(Potion p)
	string n = p.GetName()
	return HasWord(n, "Wine") || HasWord(n, "Ale") || HasWord(n, "Mead") || HasWord(n, "Rum") || HasWord(n, "Beer") || HasWord(n, "Brandy") || HasWord(n, "Grog") || HasWord(n, "Cider") || HasWord(n, "Whisk") || HasWord(n, "Spirit")
EndFunction

bool Function RestoresHealth(Potion p)
	Keyword k = Keyword.GetKeyword("MagicAlchRestoreHealth")
	int i = p.GetNumEffects()
	while i > 0
		i -= 1
		MagicEffect e = p.GetNthEffectMagicEffect(i)
		if e && k && e.HasKeyword(k)
			return true
		endif
	endwhile
	return false
EndFunction

bool Function HasWord(string asText, string asWord) global
	return StringUtil.Find(asText, asWord) >= 0
EndFunction

float Function Clamp(float v) global
	if v < 0.0
		return 0.0
	elseif v > 100.0
		return 100.0
	endif
	return v
EndFunction

float Function MoveToward(float afFrom, float afTo, float afStep) global
	if afFrom < afTo
		afFrom += afStep
		if afFrom > afTo
			afFrom = afTo
		endif
	elseif afFrom > afTo
		afFrom -= afStep
		if afFrom < afTo
			afFrom = afTo
		endif
	endif
	return afFrom
EndFunction

int Function Round(float v) global
	if v < 0.0
		return -Math.Floor(-v + 0.5)
	endif
	return Math.Floor(v + 0.5)
EndFunction
