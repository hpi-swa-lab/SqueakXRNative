Class {
	#name : #SRWristMenuTest,
	#superclass : #TestCase,
	#instVars : [
		'avatar',
		'menu',
		'taps',
		'savedSide'
	],
	#category : #'SqueakXR-Tests-Objects'
}

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 18:09'
}
SRWristMenuTest >> moveFingerTo: aDistance [

	| button face |
	button := menu buttons first.
	face := button faceNormal.
	self
		pointIndexOf: avatar trackedHands last
		from: button globalTranslation + (face * (aDistance + 1cm))
		to: button globalTranslation + (face * aDistance).
	menu step: 0.
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:05'
}
SRWristMenuTest >> pointIndexOf: aTrackedHand from: aDistalPoint to: aTipPoint [

	aTrackedHand indexDistal position: aDistalPoint.
	aTrackedHand indexTip position: aTipPoint.
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:58'
}
SRWristMenuTest >> pokeFirstButton [

	self moveFingerTo: 3cm; moveFingerTo: 0.
]

{
	#category : #running,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:05'
}
SRWristMenuTest >> setUp [

	savedSide := SRWristMenu onRightHand.
	SRWristMenu onRightHand: false.
	avatar := SRAvatar new.
	avatar enableHandTracking; useTrackedHands.
	menu := avatar wristMenu.
	taps := 0.
	menu buttons first onClick: [taps := taps + 1].
	self pointIndexOf: avatar trackedHands last from: 1m @ 1m @ 1m to: 1m @ 1m @ 1.02m.
]

{
	#category : #running,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:05'
}
SRWristMenuTest >> tearDown [

	SRWristMenu onRightHand: savedSide.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:55'
}
SRWristMenuTest >> testAFastPushThroughTheButtonStillTaps [

	self moveFingerTo: 8cm; moveFingerTo: -5cm.
	self assert: 1 equals: taps.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:05'
}
SRWristMenuTest >> testButtonsLieAlongTheForearmFacingThePalmSide [

	| first second |
	menu step: 0.
	first := menu buttons first.
	second := menu buttons second.
	self assert: first globalTranslation y < 0.
	self assert: second globalTranslation z > first globalTranslation z.
	self assert: ((first globalTransform localDirToGlobal: Vector3 backward) closeTo: Vector3 down).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:58'
}
SRWristMenuTest >> testHoveringWithoutPushingInDoesNotTap [

	self moveFingerTo: 3cm; moveFingerTo: 1cm.
	self assert: 0 equals: taps.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:05'
}
SRWristMenuTest >> testItFollowsTheWristOfTheMenuHand [

	avatar trackedHands first wrist position: 0.2m @ 1m @ -0.3m.
	menu step: 0.
	self assert: (0.2m @ 1m @ -0.3m closeTo: menu globalTranslation).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 18:09'
}
SRWristMenuTest >> testMovingInsideTheButtonDoesNotTapAgain [

	self pokeFirstButton.
	self moveFingerTo: 0.1cm; moveFingerTo: -0.1cm.
	self assert: 1 equals: taps.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:55'
}
SRWristMenuTest >> testPullingBackOutDoesNotTap [

	self moveFingerTo: 0; moveFingerTo: 3cm.
	self assert: 0 equals: taps.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:55'
}
SRWristMenuTest >> testPushingInAgainTapsAgain [

	self pokeFirstButton; pokeFirstButton.
	self assert: 2 equals: taps.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:58'
}
SRWristMenuTest >> testPushingInTapsOnceWhileTouching [

	self pokeFirstButton.
	self moveFingerTo: -0.1cm.
	self assert: 1 equals: taps.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 18:09'
}
SRWristMenuTest >> testPushingOnFromBehindTheButtonDoesNotTap [

	self moveFingerTo: 0; moveFingerTo: -2cm.
	self assert: 0 equals: taps.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:05'
}
SRWristMenuTest >> testRayCursorsIgnoreTheButtons [

	self assert: (SRCursor new targetsIn: menu) isEmpty.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 18:40'
}
SRWristMenuTest >> testTheMenuButtonTogglesTheWorldMenuInFront [

	| world camera menuButton |
	world := SRWorld new.
	world addChild: avatar.
	camera := avatar camera.
	menuButton := (SRWristMenu new avatar: avatar; yourself) buttons first.
	menuButton doClick: nil.
	self assert: avatar contextMenu isOpen.
	self assert: (camera globalTranslation + (camera forward * 75cm) closeTo: avatar contextMenu globalTranslation).
	menuButton doClick: nil.
	self assert: avatar contextMenu isNil.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:05'
}
SRWristMenuTest >> testTheMenuIsShownWithTheTrackedHands [

	self assert: menu parent == avatar.
	avatar useControllerHands.
	self assert: menu parent isNil.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:05'
}
SRWristMenuTest >> testTheOtherIndexFingerTapsWhenTheMenuIsOnTheRight [

	SRWristMenu onRightHand: true.
	menu step: 0.
	self pokeFirstButton.
	self assert: 0 equals: taps.
	self assert: avatar trackedHands last wrist globalTranslation equals: menu globalTranslation.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 18:06'
}
SRWristMenuTest >> testTheTouchedButtonIsHighlighted [

	self moveFingerTo: 1cm.
	self assert: SRWristMenuButton idleColor equals: menu buttons first color.
	self moveFingerTo: 0.
	self assert: SRWristMenuButton hoverColor equals: menu buttons first color.
	self assert: SRWristMenuButton idleColor equals: menu buttons second color.
	self moveFingerTo: 3cm.
	self assert: SRWristMenuButton idleColor equals: menu buttons first color.
]
