Scriptname SV_Regions extends Quest
{Survive Vyn - regional debuffs and environment.
Attach to SV_MainQuest next to SV_Core. Has no OnUpdate of its own: SV_Core calls Tick().

Regions use Enderal's own region borders. SVGen writes SV_RegionData.psc from the
Region records in Enderal's masters. Each shape is a polygon in one worldspace, and the
player's X/Y is tested against them, so a region works across the whole map and not only
in named towns.

Region ids:
 1 Suncoast        humid heat, stamina (endurance) lowered while in the region
 2 Ark             no debuffs; its city districts and Vorland shapes feed water and temperature
 3 Heartlands      rain/thunderstorms cut visibility and wash Dirt and Blood off
 4 Whisperwood     Fungal Bloom disease (-50 health, stamina, magicka until cured)
 5 Dark Valley     40% chance on entry to become a Lost One (no control until death)
 6 Frostcliff      dramatic cold
 7 Crystal Forest  arcane fever rises every N real minutes spent here
 8 Farmers Coast   none
 9 Goldenforst     none
10 Thalgard        radiation that lowers max health, purge with SV_RadPurge
11 Powder Desert   toxin, managed with healing potions, nausea screen effect
12 King's Mountain Pass  oxygen drain, death at zero (handled in SV_Core)}

Actor Property PlayerRef Auto
SV_Core Property Core Auto
SV_Berserk Property Berserk Auto

FormList Property SV_Worldspaces Auto        ; worldspaces used by SV_RegionData, in index order
FormList Property SV_HeatSources Auto        ; base objects (campfires, forges, braziers, hearths)
FormList Property SV_CleanWaterSources Auto  ; base objects (wells, springs, pumps) that mark clean water
FormList Property SV_DirtAndBloodSpells Auto ; Dirt and Blood dirt/blood spells that rain washes off

Spell Property SV_DiseaseFungalBloom Auto
ImageSpaceModifier Property SV_FogIMOD Auto
ImageSpaceModifier Property SV_NauseaIMOD Auto

; settings
float Property fSeaLevelZ = 0.0 Auto Hidden
float Property fSuncoastStaminaPenalty = 30.0 Auto Hidden
float Property fFungalChance = 100.0 Auto Hidden
float Property fDarkValleyChance = 40.0 Auto Hidden
float Property fCrystalMinutes = 30.0 Auto Hidden
float Property fCrystalFever = 10.0 Auto Hidden
float Property fRadsPerHour = 60.0 Auto Hidden
float Property fToxinPerHour = 25.0 Auto Hidden

; state
int Property CurrentRegion = 0 Auto Hidden
float Property Rads = 0.0 Auto Hidden
float Property Toxin = 0.0 Auto Hidden
float CrystalSeconds = 0.0
float SuncoastApplied = 0.0
float RadHealthApplied = 0.0
bool FogOn = false
bool NauseaOn = false
float NauseaStrength = 0.0
int LastRadStage = 0
int LastToxinStage = 0
int OutsideTicks = 0

Function LoadSettings()
	string m = Core.ModName
	fSeaLevelZ = MCM.GetModSettingFloat(m, "fSeaLevelZ:Regions")
	fSuncoastStaminaPenalty = MCM.GetModSettingFloat(m, "fSuncoastStaminaPenalty:Regions")
	fFungalChance = MCM.GetModSettingFloat(m, "fFungalChance:Regions")
	fDarkValleyChance = MCM.GetModSettingFloat(m, "fDarkValleyChance:Regions")
	fCrystalMinutes = MCM.GetModSettingFloat(m, "fCrystalMinutes:Regions")
	fCrystalFever = MCM.GetModSettingFloat(m, "fCrystalFever:Regions")
	fRadsPerHour = MCM.GetModSettingFloat(m, "fRadsPerHour:Regions")
	fToxinPerHour = MCM.GetModSettingFloat(m, "fToxinPerHour:Regions")
	if fCrystalMinutes < 1.0
		fCrystalMinutes = 30.0
	endif
EndFunction

Function OnGameLoaded()
	; image space modifiers do not survive a load, re-apply them
	if FogOn && SV_FogIMOD
		SV_FogIMOD.Apply(1.0)
	endif
	if NauseaOn && SV_NauseaIMOD
		SV_NauseaIMOD.Apply(NauseaStrength)
	endif
EndFunction

; ================================================================ tick
Function Tick(float dtH, float dtReal)
	int r = DetectRegion()
	if r != CurrentRegion
		int old = CurrentRegion
		CurrentRegion = r
		OnRegionChanged(old, r)
	endif
	bool outside = !PlayerRef.IsInInterior()

	; Suncoast: humid heat saps endurance (stamina) while you stay in the region
	if r == 1
		SetSuncoastPenalty(fSuncoastStaminaPenalty)
	else
		SetSuncoastPenalty(0.0)
	endif

	; Heartlands: rain and thunderstorms blind you and wash you clean
	bool storm = r == 3 && outside && IsRaining()
	SetFog(storm)
	if storm
		WashDirtAndBlood()
	endif

	; Crystal Forest: arcane fever every N real minutes spent in the region
	if r == 7
		CrystalSeconds += dtReal
		if CrystalSeconds >= fCrystalMinutes * 60.0
			CrystalSeconds -= fCrystalMinutes * 60.0
			IncreaseArcaneFever(fCrystalFever)
		endif
	endif

	; Thalgard: radiation builds up while you are in the region and stays until purged
	if r == 10
		float exposure = fRadsPerHour
		if !outside
			exposure = exposure * 0.25
		endif
		if IsRaining()
			exposure = exposure * 2.0
		endif
		Rads += exposure * dtH
	endif
	if Rads > 1000.0
		Rads = 1000.0
	endif
	SetRadHealthPenalty(Rads / 10.0)
	CheckRegionalStage(6, Rads / 10.0)
	if Rads >= 1000.0
		Core.Die("The taint of Thalgard has eaten me alive.")
		return
	endif

	; Powder Desert: toxin builds up in the region, fades slowly elsewhere, cured by healing potions
	if r == 11 && outside
		Toxin += fToxinPerHour * dtH
	else
		Toxin -= 5.0 * dtH
	endif
	Toxin = SV_Core.Clamp(Toxin)
	float dotH = dtH
	if dotH > 1.0
		dotH = 1.0
	endif
	if Toxin >= 25.0
		PlayerRef.DamageActorValue("Health", (Toxin - 20.0) * 0.5 * Core.fDrainMult * dotH)
	endif
	SetNausea(Toxin)
	CheckRegionalStage(7, Toxin)
EndFunction

Function OnRegionChanged(int aiOld, int aiNew)
	if Core.bNotifications
		SV_Notify.Region(aiNew)
	endif
	; Whisperwood: fungal bloom
	if aiNew == 4 && Core.bDiseases && SV_DiseaseFungalBloom && !PlayerRef.HasSpell(SV_DiseaseFungalBloom)
		if Utility.RandomFloat(0.0, 100.0) < fFungalChance
			PlayerRef.AddSpell(SV_DiseaseFungalBloom, false)
		endif
	endif
	; Dark Valley: undead plague, chance to turn into a Lost One on entering
	if aiNew == 5 && Core.bBerserk && !Berserk.Active
		if Utility.RandomFloat(0.0, 100.0) < fDarkValleyChance
			Berserk.Begin(2)
		endif
	endif
EndFunction

; Finds the region from the player's position. Indoors the last known region is kept.
; Outside every shape the last region is kept for 3 ticks (about 15 real seconds), so a
; thin gap between two shapes does not reroll the Dark Valley chance when you cross it.
int Function DetectRegion()
	if PlayerRef.IsInInterior()
		return CurrentRegion
	endif
	WorldSpace ws = PlayerRef.GetWorldSpace()
	if !ws
		return CurrentRegion
	endif
	Form wsForm = ws
	float px = PlayerRef.GetPositionX()
	float py = PlayerRef.GetPositionY()
	int n = SV_RegionData.ShapeCount()
	int i = 0
	while i < n
		Form shapeWorld = SV_Worldspaces.GetAt(SV_RegionData.ShapeWorld(i))
		if shapeWorld == wsForm && PointInShape(i, px, py)
			OutsideTicks = 0
			return SV_RegionData.ShapeRegion(i)
		endif
		i += 1
	endwhile
	OutsideTicks += 1
	if OutsideTicks >= 3
		return 0
	endif
	return CurrentRegion
EndFunction

; Even-odd (ray casting) test of X/Y against the polygon of one shape.
bool Function PointInShape(int aiShape, float afX, float afY)
	float[] xs = SV_RegionData.ShapeX(aiShape)
	float[] ys = SV_RegionData.ShapeY(aiShape)
	int n = xs.Length
	bool inside = false
	int j = n - 1
	int k = 0
	while k < n
		if (ys[k] > afY) != (ys[j] > afY)
			float xCross = (xs[j] - xs[k]) * (afY - ys[k]) / (ys[j] - ys[k]) + xs[k]
			if afX < xCross
				inside = !inside
			endif
		endif
		j = k
		k += 1
	endwhile
	return inside
EndFunction

; ================================================================ temperature and water
float Function GetTargetTemperature()
	int r = CurrentRegion
	float base = RegionBaseTemperature(r)
	bool interior = PlayerRef.IsInInterior()
	float t = base

	if interior
		t = base * 0.25
	else
		Weather w = Weather.GetCurrentWeather()
		if w
			int c = w.GetClassification()
			if c == 2      ; rain / thunderstorm
				t -= 10.0
			elseif c == 3  ; snow
				t -= 25.0
			endif
		endif
		float hour = (Utility.GetCurrentGameTime() - Math.Floor(Utility.GetCurrentGameTime())) * 24.0
		if hour < 6.0 || hour >= 20.0
			if r == 11
				t -= 35.0 ; desert nights are cold
			else
				t -= 15.0
			endif
		endif
	endif

	; water pulls you toward the region's water temperature (warms or cools depending on region)
	if PO3_SKSEFunctions.IsActorInWater(PlayerRef)
		t = RegionWaterTemperature(r)
	endif

	if SV_HeatSources && Game.FindClosestReferenceOfAnyTypeInListFromRef(SV_HeatSources, PlayerRef, 600.0)
		t += 45.0
		if t > 20.0 && base < 20.0
			t = 20.0 ; a fire warms you up, it does not cook you
		endif
	endif

	if t < -100.0
		t = -100.0
	elseif t > 100.0
		t = 100.0
	endif
	return t
EndFunction

float Function RegionBaseTemperature(int r)
	if r == 1
		return 45.0   ; Suncoast: hot and humid
	elseif r == 2
		return 5.0
	elseif r == 4
		return 5.0
	elseif r == 5
		return -10.0
	elseif r == 6
		return -70.0  ; Frostcliff: dramatically cold
	elseif r == 7
		return -5.0
	elseif r == 8
		return 10.0
	elseif r == 10
		return 15.0
	elseif r == 11
		return 60.0   ; Powder Desert
	elseif r == 12
		return -50.0  ; King's Mountain Pass
	endif
	return 0.0
EndFunction

float Function RegionWaterTemperature(int r)
	if r == 1 || r == 8
		return 10.0   ; warm coast: water cools you down
	elseif r == 11
		return 20.0
	elseif r == 6 || r == 12
		return -95.0  ; mountain water is lethal
	endif
	return RegionBaseTemperature(r) - 25.0
EndFunction

; 0 clean, 1 dirty, 2 salt
int Function GetWaterType()
	if SV_CleanWaterSources && Game.FindClosestReferenceOfAnyTypeInListFromRef(SV_CleanWaterSources, PlayerRef, 400.0)
		return 0
	endif
	; open water at sea level in the coastal regions (Suncoast, Ark, Farmers Coast) is the sea
	bool coastal = CurrentRegion == 1 || CurrentRegion == 8 || CurrentRegion == 2
	if coastal && !PlayerRef.IsInInterior() && PlayerRef.GetPositionZ() <= fSeaLevelZ + 200.0
		return 2
	endif
	return 1
EndFunction

bool Function IsRaining()
	Weather w = Weather.GetCurrentWeather()
	return w && w.GetClassification() == 2
EndFunction

; ================================================================ effects
Function SetSuncoastPenalty(float afValue)
	float delta = afValue - SuncoastApplied
	if delta != 0.0
		PlayerRef.ModActorValue("Stamina", -delta)
		SuncoastApplied = afValue
	endif
EndFunction

Function SetRadHealthPenalty(float afValue)
	; round to whole points to avoid constant tiny changes
	afValue = Math.Floor(afValue) as float
	float delta = afValue - RadHealthApplied
	if delta != 0.0
		PlayerRef.ModActorValue("Health", -delta)
		RadHealthApplied = afValue
	endif
EndFunction

Function SetFog(bool abOn)
	if abOn == FogOn || !SV_FogIMOD
		return
	endif
	FogOn = abOn
	if abOn
		SV_FogIMOD.Apply(1.0)
	else
		SV_FogIMOD.Remove()
	endif
EndFunction

Function SetNausea(float afToxin)
	if !SV_NauseaIMOD
		return
	endif
	if afToxin >= 40.0
		float strength = 0.3 + (afToxin - 40.0) / 60.0 * 0.7
		if !NauseaOn || Math.abs(strength - NauseaStrength) >= 0.1
			SV_NauseaIMOD.Remove()
			SV_NauseaIMOD.Apply(strength)
			NauseaStrength = strength
		endif
		NauseaOn = true
	elseif NauseaOn
		SV_NauseaIMOD.Remove()
		NauseaOn = false
	endif
EndFunction

Function WashDirtAndBlood()
	if !SV_DirtAndBloodSpells
		return
	endif
	int i = SV_DirtAndBloodSpells.GetSize()
	while i > 0
		i -= 1
		Spell s = SV_DirtAndBloodSpells.GetAt(i) as Spell
		if s && PlayerRef.HasSpell(s)
			PlayerRef.RemoveSpell(s)
		endif
	endwhile
EndFunction

; Enderal stores arcane fever in the LastFlattered actor value: lowering it raises the fever
Function IncreaseArcaneFever(float afAmount)
	PlayerRef.ModActorValue("LastFlattered", -afAmount)
	if Core.bNotifications
		SV_Notify.Say("The crystals sing in my veins. My arcane fever rises.")
	endif
EndFunction

Function CheckRegionalStage(int aiStat, float afValue)
	int s = SV_Core.Stage(afValue)
	int old = LastToxinStage
	if aiStat == 6
		old = LastRadStage
		LastRadStage = s
	else
		LastToxinStage = s
	endif
	if s != old && Core.bNotifications
		SV_Notify.Need(aiStat, s, s > old)
	endif
EndFunction

Function ResetRegional()
	Rads = 0.0
	Toxin = 0.0
	CrystalSeconds = 0.0
	SetRadHealthPenalty(0.0)
	SetNausea(0.0)
	SetFog(false)
EndFunction
