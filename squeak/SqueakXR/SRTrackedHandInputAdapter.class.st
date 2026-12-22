"
Presents a tracked hand input state as the input state SRHand expects.
"
Class {
	#name : #SRTrackedHandInputAdapter,
	#superclass : #Object,
	#instVars : [
		'trackedState'
	],
	#category : #'SqueakXR-Input',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:48'
}
SRTrackedHandInputAdapter >> aimPose [

	^ trackedState aimPose
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/16/2026 18:22'
}
SRTrackedHandInputAdapter >> aimReady [

	self subclassResponsibility.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:48'
}
SRTrackedHandInputAdapter >> axisNames [

	^ #(#trigger)
]

{
	#category : #'unsupported controls',
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRTrackedHandInputAdapter >> bottomButton [

	^ SRInputButtonState new
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:48'
}
SRTrackedHandInputAdapter >> buttonNames [

	^ #(#trigger)
]

{
	#category : #'unsupported controls',
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRTrackedHandInputAdapter >> squeeze [

	^ SRInputFloatState new
]

{
	#category : #'unsupported controls',
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRTrackedHandInputAdapter >> topButton [

	^ SRInputButtonState new
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:48'
}
SRTrackedHandInputAdapter >> trackedState [

	^ trackedState
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 18:42'
}
SRTrackedHandInputAdapter >> trigger [

	self subclassResponsibility.
]

{
	#category : #updating,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:48'
}
SRTrackedHandInputAdapter >> updateActionsLeft: actionStates [

	trackedState updateActions: actionStates handIndex: SRHand leftIndex.
]

{
	#category : #updating,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:48'
}
SRTrackedHandInputAdapter >> updateActionsRight: actionStates [

	trackedState updateActions: actionStates handIndex: SRHand rightIndex.
]
