"
Adapts XR_FB_hand_tracking_aim input.
"
Class {
	#name : #SRHandTrackingAimInputAdapter,
	#superclass : #SRTrackedHandInputAdapter,
	#category : #'SqueakXR-Input',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/16/2026 18:22'
}
SRHandTrackingAimInputAdapter >> aimReady [

	^ trackedState aimReady
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:49'
}
SRHandTrackingAimInputAdapter >> initialize [

	trackedState := SRHandTrackingAimInputState new.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:49'
}
SRHandTrackingAimInputAdapter >> trigger [

	^ trackedState indexPinch
]
