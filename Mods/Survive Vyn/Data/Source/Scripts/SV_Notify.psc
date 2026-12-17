Scriptname SV_Notify Hidden
{Survive Vyn - "Dear Diary" style notifications.
Every warning is written as a short first-person diary line and sent to the HUD
notification area, which Dear Diary - Paper UI restyles as paper. Lines are picked
by stat, stage and direction (getting worse or getting better), with two variants
per case so repeated warnings do not read the same.}

; Stat ids used by SV_Core / SV_Regions
; 0 Stress, 1 Sleep, 2 Hunger, 3 Thirst, 4 Temperature, 5 Oxygen, 6 Radiation, 7 Toxin

Function Say(string asLine) global
	if asLine != ""
		Debug.Notification(asLine)
	endif
EndFunction

string Function Pick(string a, string b) global
	if Utility.RandomInt(0, 1) == 0
		return a
	endif
	return b
EndFunction

; aiStage: 0 fine, 1 mild, 2 moderate, 3 severe, 4 critical (for temperature: -3..3)
; abWorse: true when the stat moved toward danger
Function Need(int aiStat, int aiStage, bool abWorse) global
	Say(NeedLine(aiStat, aiStage, abWorse))
EndFunction

string Function NeedLine(int aiStat, int aiStage, bool abWorse) global
	if aiStat == 0 ; Stress
		if !abWorse
			if aiStage == 0
				return Pick("My hands have stopped shaking.", "The weight on my chest has lifted.")
			endif
			return Pick("I can breathe a little easier now.", "The dread is fading, slowly.")
		endif
		if aiStage == 1
			return Pick("My heart will not slow down.", "I am on edge.")
		elseif aiStage == 2
			return Pick("The fighting gnaws at me. My magic feels thin.", "I keep hearing steel in my head.")
		elseif aiStage == 3
			return Pick("Something is cracking inside me. I must rest.", "I can barely hold my thoughts together.")
		endif
		return "I can't... I CAN'T..."
	elseif aiStat == 1 ; Sleep
		if !abWorse
			if aiStage == 0
				return Pick("I feel rested.", "A good rest. My mind is clear.")
			endif
			return Pick("That helped, but I need more sleep.", "My eyes are a little less heavy.")
		endif
		if aiStage == 1
			return Pick("I could use some sleep.", "I keep yawning.")
		elseif aiStage == 2
			return Pick("I am tired. My magic is slipping.", "My eyelids are heavy.")
		elseif aiStage == 3
			return Pick("I am exhausted. I need a bed, a chair, anything.", "I can barely focus a spell.")
		endif
		return "I am dead on my feet."
	elseif aiStat == 2 ; Hunger
		if !abWorse
			if aiStage == 0
				return Pick("I am full.", "That was a good meal.")
			endif
			return Pick("That took the edge off my hunger.", "Better. But I could eat more.")
		endif
		if aiStage == 1
			return Pick("I am getting peckish.", "My stomach growls.")
		elseif aiStage == 2
			return Pick("I am hungry. I feel weaker.", "I need to eat something soon.")
		elseif aiStage == 3
			return Pick("I am starving. My body is failing me.", "Hunger claws at me.")
		endif
		return "I will die if I do not eat."
	elseif aiStat == 3 ; Thirst
		if !abWorse
			if aiStage == 0
				return Pick("My thirst is quenched.", "Cool and refreshing.")
			endif
			return Pick("That helped. I still need water.", "My throat is less dry.")
		endif
		if aiStage == 1
			return Pick("I am thirsty.", "My lips are dry.")
		elseif aiStage == 2
			return Pick("I need water. I tire quickly.", "My throat burns.")
		elseif aiStage == 3
			return Pick("I am badly dehydrated.", "My head pounds. Water, please.")
		endif
		return "I will die without water."
	elseif aiStat == 4 ; Temperature, signed stage
		if aiStage == 0
			return Pick("The air is pleasant again.", "I feel comfortable.")
		elseif aiStage == -1
			return Pick("It is chilly.", "A cold wind bites.")
		elseif aiStage == -2
			return Pick("I am cold. My fingers ache.", "I am shivering.")
		elseif aiStage == -3
			return Pick("I am freezing to death!", "I can't feel my hands!")
		elseif aiStage == 1
			return Pick("It is warm.", "I am starting to sweat.")
		elseif aiStage == 2
			return Pick("This heat is draining me.", "I am overheating.")
		endif
		return Pick("The heat is killing me!", "I am burning up!")
	elseif aiStat == 5 ; Oxygen
		if !abWorse
			return Pick("I can breathe again.", "Air, at last.")
		endif
		if aiStage <= 2
			return Pick("The air is thin here.", "I am short of breath.")
		elseif aiStage == 3
			return Pick("I am gasping for air!", "My lungs are burning!")
		endif
		return "I can't breathe!"
	elseif aiStat == 6 ; Radiation
		if !abWorse
			return Pick("The sickness in my blood is fading.", "My skin stops tingling.")
		endif
		if aiStage <= 1
			return Pick("My skin tingles strangely.", "Something here poisons the blood.")
		elseif aiStage == 2
			return Pick("I feel sick to my bones.", "My hair comes out in my hand.")
		elseif aiStage == 3
			return Pick("The tainted ground is killing me.", "I am vomiting blood.")
		endif
		return "The taint will finish me."
	elseif aiStat == 7 ; Toxin
		if !abWorse
			return Pick("The poison is clearing.", "The world stops spinning.")
		endif
		if aiStage <= 1
			return Pick("The dust stings my throat.", "Something toxic is in the air.")
		elseif aiStage == 2
			return Pick("I feel sick. The ground sways.", "The poison spreads.")
		elseif aiStage == 3
			return Pick("I need a healing draught, now.", "Everything spins.")
		endif
		return "The poison is killing me."
	endif
	return ""
EndFunction

Function Disease(string asName, bool abContracted) global
	if abContracted
		Say(Pick("I feel ill. ", "Something is wrong with me. ") + asName + ".")
	else
		Say("The " + asName + " is gone. I feel myself again.")
	endif
EndFunction

Function Region(int aiRegion) global
	if aiRegion == 1
		Say("Suncoast. The heat and the damp sap my strength.")
	elseif aiRegion == 3
		Say("The Heartlands. Storms here swallow the road.")
	elseif aiRegion == 4
		Say("Whisperwood. Spores hang in the air.")
	elseif aiRegion == 5
		Say("The Dark Valley. Something rotten whispers to me.")
	elseif aiRegion == 6
		Say("Frostcliff. The cold here could kill.")
	elseif aiRegion == 7
		Say("The Crystal Forest. The crystals hum in my blood.")
	elseif aiRegion == 10
		Say("Thalgard. The land itself is tainted.")
	elseif aiRegion == 11
		Say("The Powder Desert. The dust is poison.")
	elseif aiRegion == 12
		Say("King's Mountain Pass. The air is so thin.")
	endif
EndFunction
