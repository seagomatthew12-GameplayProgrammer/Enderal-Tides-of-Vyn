Scriptname SV_FillWaterEffect extends ActiveMagicEffect
{Survive Vyn - "Fill Bottles" lesser power. Stand in any water and cast it to fill every empty bottle you carry.}

SV_Core Property Core Auto

Event OnEffectStart(Actor akTarget, Actor akCaster)
	Core.FillBottles()
EndEvent
