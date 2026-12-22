"
Tracked hand input from XR_EXT_hand_interaction.
"
Class {
	#name : #SRTrackedHandInputState,
	#superclass : #Object,
	#instVars : [
		'aimPose',
		'gripPose',
		'pinchPose',
		'pokePose',
		'pinch',
		'grasp',
		'aimActivate',
		'pinchReady',
		'graspReady',
		'aimActivateReady'
	],
	#category : #'SqueakXR-Input',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 16:12'
}
SRTrackedHandInputState >> aimActivate [

	^ aimActivate
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 16:12'
}
SRTrackedHandInputState >> aimActivateReady [

	^ aimActivateReady
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 16:12'
}
SRTrackedHandInputState >> aimPose [

	^ aimPose
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 18:36'
}
SRTrackedHandInputState >> axisNames [

	^ #(#trigger)
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 18:36'
}
SRTrackedHandInputState >> buttonNames [

	^ #(#trigger)
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 16:12'
}
SRTrackedHandInputState >> grasp [

	^ grasp
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 16:12'
}
SRTrackedHandInputState >> graspReady [

	^ graspReady
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 16:12'
}
SRTrackedHandInputState >> gripPose [

	^ gripPose
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 16:12'
}
SRTrackedHandInputState >> initialize [

	pinch := SRInputFloatState new.
	grasp := SRInputFloatState new.
	aimActivate := SRInputFloatState new.
	pinchReady := SRInputButtonState new.
	graspReady := SRInputButtonState new.
	aimActivateReady := SRInputButtonState new.
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 18:36'
}
SRTrackedHandInputState >> isAimReady [

	^ aimActivateReady isPressed
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 16:12'
}
SRTrackedHandInputState >> pinch [

	^ pinch
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 16:12'
}
SRTrackedHandInputState >> pinchPose [

	^ pinchPose
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 16:12'
}
SRTrackedHandInputState >> pinchReady [

	^ pinchReady
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 16:12'
}
SRTrackedHandInputState >> pokePose [

	^ pokePose
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 18:36'
}
SRTrackedHandInputState >> trigger [

	^ aimActivate
]

{
	#category : #updating,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 18:37'
}
SRTrackedHandInputState >> updateActions: actionStates handIndex: handIndex [

	self updatePosesFrom: actionStates handIndex: handIndex.
	pinchReady isPressed: (actionStates handPinchReady at: handIndex).
	graspReady isPressed: (actionStates handGraspReady at: handIndex).
	aimActivateReady isPressed: (actionStates handAimActivateReady at: handIndex).
	pinch updateValue: (pinchReady isPressed
		ifTrue: [actionStates handPinchValues at: handIndex]
		ifFalse: [0]).
	grasp updateValue: (graspReady isPressed
		ifTrue: [actionStates handGraspValues at: handIndex]
		ifFalse: [0]).
	aimActivate updateValue: (aimActivateReady isPressed
		ifTrue: [actionStates handAimActivateValues at: handIndex]
		ifFalse: [0]).
]

{
	#category : #updating,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 16:12'
}
SRTrackedHandInputState >> updatePosesFrom: actionStates handIndex: handIndex [

	aimPose := actionStates handAimPoses at: handIndex.
	gripPose := actionStates handGripPoses at: handIndex.
	pinchPose := actionStates handPinchPoses at: handIndex.
	pokePose := actionStates handPokePoses at: handIndex.
]
