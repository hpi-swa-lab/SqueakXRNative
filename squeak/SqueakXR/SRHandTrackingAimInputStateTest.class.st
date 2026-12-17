Class {
	#name : #SRHandTrackingAimInputStateTest,
	#superclass : #TestCase,
	#instVars : [
		'aimState',
		'state'
	],
	#category : #'SqueakXR-Tests-Input'
}

{
	#category : #running,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:50'
}
SRHandTrackingAimInputStateTest >> setUp [

	aimState := XrHandTrackingAimStateFB externalNew.
	aimState zeroMemory.
	aimState pinchStrengthIndex: 1.0.
	state := SRHandTrackingAimInputState new.
]

{
	#category : #running,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:50'
}
SRHandTrackingAimInputStateTest >> tearDown [

	aimState free.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:50'
}
SRHandTrackingAimInputStateTest >> testPinchIsIgnoredUntilValid [

	self updateWithFlags: #().
	self deny: state indexPinch isPressed.
	self updateWithFlags: {XrHandTrackingAimFlagBitsFB XR_HAND_TRACKING_AIM_VALID_BIT_FB}.
	self assert: state indexPinch isJustPressed.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/16/2026 18:23'
}
SRHandTrackingAimInputStateTest >> testTheSystemGestureSuppressesPinching [

	self updateWithFlags: {
		XrHandTrackingAimFlagBitsFB XR_HAND_TRACKING_AIM_VALID_BIT_FB.
		XrHandTrackingAimFlagBitsFB XR_HAND_TRACKING_AIM_SYSTEM_GESTURE_BIT_FB}.
	self assert: state isValid.
	self deny: state aimReady isPressed.
	self deny: state indexPinch isPressed.
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:50'
}
SRHandTrackingAimInputStateTest >> updateWithFlags: someFlagBits [

	aimState status: (XrHandTrackingAimFlagsFB new value: (someFlagBits inject: 0 into: [:flags :each | flags bitOr: each value])).
	state updateFrom: aimState.
]
