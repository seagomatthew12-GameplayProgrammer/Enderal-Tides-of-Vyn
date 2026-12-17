Scriptname SV_PlayerAlias extends ReferenceAlias
{Survive Vyn - player events. Put on the Player alias of SV_MainQuest (Specific Reference: PlayerRef).}

SV_Core Property Core Auto

Event OnInit()
	RegisterForSleep()
EndEvent

Event OnPlayerLoadGame()
	RegisterForSleep()
	Core.OnGameLoaded()
EndEvent

; Fires when the player eats food, drinks, takes a potion or eats an ingredient.
Event OnObjectEquipped(Form akBaseObject, ObjectReference akReference)
	if akBaseObject as Potion || akBaseObject as Ingredient
		Core.OnConsumed(akBaseObject)
	endif
EndEvent

; Beds, bedrolls and tents (Campfire tents place a bedroll) all use the sleep menu.
Event OnSleepStart(float afSleepStartTime, float afDesiredSleepEndTime)
	Core.OnSleepStarted()
EndEvent

Event OnSleepStop(bool abInterrupted)
	Core.OnSlept()
EndEvent

Event OnDeath(Actor akKiller)
	Core.Berserk.Release()
EndEvent
