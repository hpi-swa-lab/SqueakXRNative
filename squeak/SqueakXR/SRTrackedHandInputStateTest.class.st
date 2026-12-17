Class {
	#name : #SRTrackedHandInputStateTest,
	#superclass : #TestCase,
	#category : #'SqueakXR-Tests-Input'
}

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 18:37'
}
SRTrackedHandInputStateTest >> testReadsOnlyTheGivenHand [

	| actionStates state |
	actionStates := SRXrActionStates externalNew.
	[actionStates zeroMemory.
	actionStates handPinchValues at: SRHand rightIndex put: 1.0.
	actionStates handPinchReady at: SRHand rightIndex put: true.
	actionStates handGraspReady at: SRHand rightIndex put: true.
	(actionStates handPokePoses at: SRHand rightIndex) position x: 0.5.
	state := SRTrackedHandInputState new.
	state updateActions: actionStates handIndex: SRHand leftIndex.
	self deny: state pinch isPressed.
	self deny: state graspReady isPressed.
	self assert: 0 equals: state pokePose position x.
	state updateActions: actionStates handIndex: SRHand rightIndex.
	self assert: state pinch isPressed.
	self assert: state graspReady isJustPressed.
	self assert: 0.5 equals: state pokePose position x]
		ensure: [actionStates free].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 18:37'
}
SRTrackedHandInputStateTest >> testValuesAreIgnoredUntilReady [

	| actionStates state |
	actionStates := SRXrActionStates externalNew.
	[actionStates zeroMemory.
	actionStates handAimActivateValues at: SRHand rightIndex put: 1.0.
	state := SRTrackedHandInputState new.
	state updateActions: actionStates handIndex: SRHand rightIndex.
	self deny: state trigger isPressed.
	actionStates handAimActivateReady at: SRHand rightIndex put: true.
	state updateActions: actionStates handIndex: SRHand rightIndex.
	self assert: state isAimReady.
	self assert: state trigger isJustPressed]
		ensure: [actionStates free].
]
