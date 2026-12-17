"
Input of a tracked hand without any input extension: never ready, never pressed.
"
Class {
	#name : #SRNullHandInputAdapter,
	#superclass : #SRTrackedHandInputAdapter,
	#instVars : [
		'aimReady',
		'trigger'
	],
	#category : #'SqueakXR-Input',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRNullHandInputAdapter >> aimPose [

	^ nil
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRNullHandInputAdapter >> aimReady [

	^ aimReady
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRNullHandInputAdapter >> initialize [

	aimReady := SRInputButtonState new.
	trigger := SRInputFloatState new.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRNullHandInputAdapter >> trigger [

	^ trigger
]

{
	#category : #updating,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRNullHandInputAdapter >> updateActionsLeft: actionStates [
]

{
	#category : #updating,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRNullHandInputAdapter >> updateActionsRight: actionStates [
]
