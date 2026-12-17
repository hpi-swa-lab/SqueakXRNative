"
Tracked hand input from XR_FB_hand_tracking_aim.
"
Class {
	#name : #SRHandTrackingAimInputState,
	#superclass : #Object,
	#instVars : [
		'status',
		'aimPose',
		'indexPinch',
		'middlePinch',
		'ringPinch',
		'littlePinch',
		'aimReady'
	],
	#category : #'SqueakXR-Input',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:49'
}
SRHandTrackingAimInputState >> aimPose [

	^ aimPose
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/16/2026 18:22'
}
SRHandTrackingAimInputState >> aimReady [

	^ aimReady
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:48'
}
SRHandTrackingAimInputState >> hasFlag: aFlagBit [

	^ (status bitAnd: aFlagBit value) ~= 0
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:49'
}
SRHandTrackingAimInputState >> indexPinch [

	^ indexPinch
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'leo-MCPServer 12/16/2026 18:22'
}
SRHandTrackingAimInputState >> initialize [

	status := 0.
	aimReady := SRInputButtonState new.
	indexPinch := SRInputFloatState new.
	middlePinch := SRInputFloatState new.
	ringPinch := SRInputFloatState new.
	littlePinch := SRInputFloatState new.
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:48'
}
SRHandTrackingAimInputState >> isComputed [

	^ self hasFlag: XrHandTrackingAimFlagBitsFB XR_HAND_TRACKING_AIM_COMPUTED_BIT_FB
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:48'
}
SRHandTrackingAimInputState >> isDominantHand [

	^ self hasFlag: XrHandTrackingAimFlagBitsFB XR_HAND_TRACKING_AIM_DOMINANT_HAND_BIT_FB
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:48'
}
SRHandTrackingAimInputState >> isMenuPressed [

	^ self hasFlag: XrHandTrackingAimFlagBitsFB XR_HAND_TRACKING_AIM_MENU_PRESSED_BIT_FB
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:48'
}
SRHandTrackingAimInputState >> isSystemGesture [

	^ self hasFlag: XrHandTrackingAimFlagBitsFB XR_HAND_TRACKING_AIM_SYSTEM_GESTURE_BIT_FB
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:48'
}
SRHandTrackingAimInputState >> isValid [

	^ self hasFlag: XrHandTrackingAimFlagBitsFB XR_HAND_TRACKING_AIM_VALID_BIT_FB
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:49'
}
SRHandTrackingAimInputState >> littlePinch [

	^ littlePinch
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:49'
}
SRHandTrackingAimInputState >> middlePinch [

	^ middlePinch
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:49'
}
SRHandTrackingAimInputState >> ringPinch [

	^ ringPinch
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:49'
}
SRHandTrackingAimInputState >> status [

	^ status
]

{
	#category : #updating,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:48'
}
SRHandTrackingAimInputState >> updateActions: actionStates handIndex: handIndex [

	self updateFrom: (actionStates handTrackingAim at: handIndex).
]

{
	#category : #updating,
	#'squeak_changestamp' : 'leo-MCPServer 12/16/2026 18:22'
}
SRHandTrackingAimInputState >> updateFrom: anAimState [

	status := anAimState status value.
	aimPose := anAimState aimPose.
	aimReady isPressed: (self isValid and: [self isSystemGesture not]).
	{indexPinch -> anAimState pinchStrengthIndex.
	middlePinch -> anAimState pinchStrengthMiddle.
	ringPinch -> anAimState pinchStrengthRing.
	littlePinch -> anAimState pinchStrengthLittle} do: [:each |
		each key updateValue: (aimReady isPressed
			ifTrue: [each value]
			ifFalse: [0])].
]
