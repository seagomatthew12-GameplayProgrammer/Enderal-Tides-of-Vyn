Scriptname SV_MCM extends MCM_ConfigBase
{Survive Vyn - MCM Helper menu. Layout is in Data/MCM/Config/SurviveVyn/config.json,
defaults in Data/MCM/Config/SurviveVyn/settings.ini.
Attach to SV_MCMQuest (Start Game Enabled) with a Player alias that has SKI_PlayerLoadGameAlias.}

SV_Core Property Core Auto
SV_Berserk Property Berserk Auto

Event OnConfigInit()
	Core.LoadSettings()
EndEvent

Event OnSettingChange(string a_ID)
	Core.LoadSettings()
	if a_ID == "bRegional:Modules" && !Core.bRegional
		Core.Regions.ResetRegional()
		Core.Regions.SetSuncoastPenalty(0.0)
	endif
EndEvent

; --- buttons (CallFunction actions in config.json)
Function ShowCondition()
	Core.ShowCondition()
EndFunction

Function EmergencyRelease()
	Berserk.Release()
	ShowMessage("Control returned to the player.", false)
EndFunction

Function ResetNeeds()
	Core.ResetNeeds()
	ShowMessage("All Survive Vyn needs were reset.", false)
EndFunction

Function Uninstall()
	Berserk.Release()
	Core.ResetNeeds()
	Core.Regions.SetSuncoastPenalty(0.0)
	SetModSettingBool("bEnabled:Modules", false)
	Core.LoadSettings()
	ShowMessage("Survive Vyn is disabled and every stat change it made was removed. Save, quit, and remove the mod.", false)
EndFunction
