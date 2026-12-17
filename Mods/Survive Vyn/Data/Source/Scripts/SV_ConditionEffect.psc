Scriptname SV_ConditionEffect extends ActiveMagicEffect
{Survive Vyn - "Check Condition" lesser power. Shows every survival stat in one diary page.}

SV_Core Property Core Auto

Event OnEffectStart(Actor akTarget, Actor akCaster)
	Core.ShowCondition()
EndEvent
