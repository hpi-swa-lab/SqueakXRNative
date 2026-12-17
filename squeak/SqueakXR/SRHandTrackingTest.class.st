Class {
	#name : #SRHandTrackingTest,
	#superclass : #TestCase,
	#instVars : [
		'actionStates',
		'trackedHand',
		'hand',
		'target',
		'events',
		'world'
	],
	#category : #'SqueakXR-Tests-Objects'
}

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 18:55'
}
SRHandTrackingTest >> pollActivation: aNumber ready: aBoolean [

	actionStates handAimActivateValues at: SRHand rightIndex put: aNumber.
	actionStates handAimActivateReady at: SRHand rightIndex put: aBoolean.
	hand actionsUpdated: actionStates.
]

{
	#category : #running,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:18'
}
SRHandTrackingTest >> setUp [

	world := SRHandInputTestWorld new.
	world handInteractionAvailable: true.
	target := SRCube new translation: 0 @ 0 @ -2m.
	hand := SRHand trackedWithHandIndex: SRHand rightIndex.
	trackedHand := hand trackedHand.
	world addChild: target; addChild: hand.
	events := OrderedCollection new.
	target addDependent: self.
	actionStates := SRXrActionStates externalNew.
	actionStates zeroMemory.
	(actionStates handAimPoses at: SRHand rightIndex) orientation w: 1.0.
]

{
	#category : #running,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 18:55'
}
SRHandTrackingTest >> tearDown [

	target removeDependent: self.
	actionStates free.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 18:55'
}
SRHandTrackingTest >> testActivatingWhileReadyClicksTheTargetUnderTheRay [

	self pollActivation: 1.0 ready: true.
	self assert: target equals: hand cursorTarget.
	self assert: 1 equals: (self triggerEventsPressed: true) size.
	self assert: hand equals: (self triggerEventsPressed: true) first hand.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 18:55'
}
SRHandTrackingTest >> testActivationWithoutReadinessNeitherAimsNorClicks [

	self pollActivation: 1.0 ready: false.
	self assert: nil equals: hand cursorTarget.
	self deny: hand cursor visible.
	self assert: events isEmpty.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:32'
}
SRHandTrackingTest >> testControllerHandsGetAFreshControllerInputInANewWorld [

	| controller input |
	controller := SRHand right.
	input := controller inputState.
	world addChild: controller.
	self deny: input == controller inputState.
	self assert: (controller inputState isKindOf: SRHandInputState).
	self assert: controller cursor visible.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRHandTrackingTest >> testHandInteractionIsPreferredOverTheTrackingAim [

	world handTrackingAimAvailable: true.
	hand onWorldStarted.
	self assert: (hand inputState isKindOf: SRHandInteractionInputAdapter).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRHandTrackingTest >> testLeavingTheWorldDropsTheInputAndReturningGetsAFreshOne [

	| input |
	input := hand inputState.
	world removeChild: hand.
	self assert: (hand inputState isKindOf: SRNullHandInputAdapter).
	world addChild: hand.
	self assert: (hand inputState isKindOf: SRHandInteractionInputAdapter).
	self deny: hand inputState == input.
	self deny: hand cursor visible.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 18:55'
}
SRHandTrackingTest >> testLosingReadinessReleasesTheClick [

	self pollActivation: 1.0 ready: true.
	self pollActivation: 1.0 ready: false.
	self assert: 1 equals: (self triggerEventsPressed: false) size.
	self pollActivation: 1.0 ready: false.
	self assert: nil equals: hand cursorTarget.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRHandTrackingTest >> testPinchingAlongTheTrackingAimClicksTheTargetUnderTheRay [

	| aimState |
	world handInteractionAvailable: false; handTrackingAimAvailable: true.
	hand onWorldStarted.
	aimState := actionStates handTrackingAim at: SRHand rightIndex.
	aimState aimPose orientation w: 1.0.
	aimState status: (XrHandTrackingAimFlagsFB new value: XrHandTrackingAimFlagBitsFB XR_HAND_TRACKING_AIM_VALID_BIT_FB value).
	aimState pinchStrengthIndex: 1.0.
	hand actionsUpdated: actionStates.
	self assert: target equals: hand cursorTarget.
	self assert: 1 equals: (self triggerEventsPressed: true) size.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRHandTrackingTest >> testStartingTheWorldPicksUpItsInput [

	world handInteractionAvailable: false; handTrackingAimAvailable: true.
	world allDo: #onWorldStarted.
	self assert: (hand inputState isKindOf: SRHandTrackingAimInputAdapter).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:18'
}
SRHandTrackingTest >> testTrackedHandsProvideTheirVisualization [

	self assert: (SRHand trackedWithHandIndex: SRHand leftIndex) trackedHand isLeft.
	self assert: trackedHand isRight.
	self assert: SRHand right trackedHand isNil.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRHandTrackingTest >> testTrackedHandsTakeOverWhileTracking [

	| avatar |
	avatar := SRAvatar new.
	world addChild: avatar.
	avatar enableHandTracking; useTrackedHands.
	self assert: avatar handTrackingHands asArray equals: avatar activeHands asArray.
	self assert: (avatar handTrackingHands allSatisfy: [:each | each inputState isKindOf: SRHandInteractionInputAdapter]).
	self assert: (avatar trackedHands allSatisfy: [:each | each parent == avatar]).
	avatar useControllerHands.
	self assert: avatar hands asArray equals: avatar activeHands asArray.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRHandTrackingTest >> testTrackingWithoutAnInputSourceOnlyShowsTheHands [

	| avatar |
	world handInteractionAvailable: false.
	avatar := SRAvatar new.
	world addChild: avatar.
	avatar enableHandTracking; useTrackedHands.
	self assert: (avatar trackedHands allSatisfy: [:each | each parent == avatar]).
	self assert: (avatar handTrackingHands allSatisfy: [:each | each inputState isKindOf: SRNullHandInputAdapter]).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRHandTrackingTest >> testWithoutAnInputSourceTheHandNeverAimsOrClicks [

	world handInteractionAvailable: false.
	hand onWorldStarted.
	self assert: (hand inputState isKindOf: SRNullHandInputAdapter).
	self pollActivation: 1.0 ready: true.
	self assert: nil equals: hand cursorTarget.
	self deny: hand cursor visible.
	self assert: events isEmpty.
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 18:55'
}
SRHandTrackingTest >> triggerEventsPressed: aBoolean [

	^ events select: [:each |
		each isButtonEvent and: [each button = #trigger and: [each pressed = aBoolean]]]
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 18:55'
}
SRHandTrackingTest >> update: anAspect with: anEvent [

	anAspect = #inputReceived ifTrue: [events add: anEvent].
]
