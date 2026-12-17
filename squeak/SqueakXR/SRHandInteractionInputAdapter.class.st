"
Adapts XR_EXT_hand_interaction input.
"
Class {
	#name : #SRHandInteractionInputAdapter,
	#superclass : #SRTrackedHandInputAdapter,
	#category : #'SqueakXR-Input',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/16/2026 18:22'
}
SRHandInteractionInputAdapter >> aimReady [

	^ trackedState aimActivateReady
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 18:54'
}
SRHandInteractionInputAdapter >> initialize [

	trackedState := SRTrackedHandInputState new.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 18:54'
}
SRHandInteractionInputAdapter >> trigger [

	^ trackedState aimActivate
]
