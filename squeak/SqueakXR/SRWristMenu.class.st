"
Buttons along one tracked forearm, tapped with the other index finger.
"
Class {
	#name : #SRWristMenu,
	#superclass : #SRObject,
	#instVars : [
		'avatar',
		'buttons',
		'previousTip'
	],
	#classVars : [
		'OnRightHand'
	],
	#category : #'SqueakXR-HandTracking',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:04'
}
SRWristMenu class >> buttonRotation [
	"Faces the palm side, with the text upright towards the fingers."

	^ (Quaternion angle: 180 axis: Vector3 forward negated) * (Quaternion angle: 90 axis: Vector3 right)
]

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:54'
}
SRWristMenu class >> buttonSpacing [

	^ 4.5cm
]

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 18:01'
}
SRWristMenu class >> firstButtonDistance [

	^ 5cm
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:04'
}
SRWristMenu class >> onRightHand [

	<preference: 'Wrist menu on the right hand'
		category: 'SqueakXR'
		description: 'Show the tracked-hand wrist menu along the right forearm instead of the left; the other index finger taps it.'
		type: #Boolean>
	^ OnRightHand ifNil: [false]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:04'
}
SRWristMenu class >> onRightHand: aBoolean [

	OnRightHand := aBoolean.
]

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 18:00'
}
SRWristMenu class >> surfaceDistance [

	^ 2cm
]

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:58'
}
SRWristMenu class >> worldMenuDistance [

	^ 75cm
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:04'
}
SRWristMenu >> addButton: aString do: aBlock [

	| button |
	button := SRWristMenuButton new
		text: aString;
		onClick: aBlock;
		position: 0 @ self class surfaceDistance negated @ (self class firstButtonDistance + (buttons size * self class buttonSpacing));
		rotation: self class buttonRotation;
		yourself.
	buttons add: button.
	self addChild: button.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:04'
}
SRWristMenu >> avatar [

	^ avatar
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:04'
}
SRWristMenu >> avatar: anAvatar [

	avatar := anAvatar.
]

{
	#category : #tapping,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:45'
}
SRWristMenu >> buttonSweptTo: tip [

	| movement hit |
	previousTip ifNil: [^ nil].
	movement := tip - previousTip.
	(movement length closeTo: 0) ifTrue: [^ nil].
	hit := (SRRay origin: previousTip forward: movement normalized) castNearestObjects: buttons.
	^ (hit notNil and: [hit distance <= movement length]) ifTrue: [hit object]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:04'
}
SRWristMenu >> buttons [

	^ buttons
]

{
	#category : #tapping,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 18:09'
}
SRWristMenu >> detectTapAt: tip along: aFingerDirection [

	| button |
	(self isPushing: tip along: aFingerDirection) ifFalse: [^ self].
	button := (self buttonSweptTo: tip) ifNil: [^ self].
	(button isInFrontOf: previousTip) ifTrue: [self tap: button].
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 18:39'
}
SRWristMenu >> initialize [

	super initialize.
	buttons := OrderedCollection new.
	self
		addButton: 'menu' do: [avatar toggleWorldMenuAt: self worldMenuPosition];
		addButton: 'test' do: [Transcript showln: 'button test'].
]

{
	#category : #tapping,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:54'
}
SRWristMenu >> isPushing: tip along: aFingerDirection [
	"Pulling the finger back out of a button must not tap it again."

	^ previousTip notNil and: [((tip - previousTip) dot: aFingerDirection) > 0]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:04'
}
SRWristMenu >> menuHand [

	^ self trackedHandOnRight: self class onRightHand
]

{
	#category : #stepping,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 18:09'
}
SRWristMenu >> step: deltaTime [

	| menuHand tappingHand |
	menuHand := self menuHand ifNil: [^ self].
	tappingHand := self tappingHand ifNil: [^ self].
	self globalTransform: menuHand wrist globalTransform.
	self updateFinger: tappingHand.
]

{
	#category : #tapping,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:04'
}
SRWristMenu >> tap: aButton [

	aButton handleInput: (SRInputEventButton new
		button: #trigger;
		pressed: true;
		hand: self tappingInteractionHand;
		target: aButton;
		point: aButton globalTranslation;
		yourself).
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:04'
}
SRWristMenu >> tappingHand [

	^ self trackedHandOnRight: self class onRightHand not
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:04'
}
SRWristMenu >> tappingInteractionHand [

	^ avatar handTrackingHands
		detect: [:each | each isRight = self class onRightHand not]
		ifNone: [nil]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:04'
}
SRWristMenu >> trackedHandOnRight: aBoolean [

	^ avatar trackedHands ifNotNil: [:someHands |
		someHands detect: [:each | each isRight = aBoolean] ifNone: [nil]]
]

{
	#category : #tapping,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 18:39'
}
SRWristMenu >> updateFinger: aTrackedHand [

	| distal tip |
	distal := aTrackedHand indexDistal globalTranslation.
	tip := aTrackedHand indexTip globalTranslation.
	self detectTapAt: tip along: tip - distal.
	buttons do: [:each | each highlighted: (each isPressedBy: tip)].
	previousTip := tip.
]

{
	#category : #actions,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:58'
}
SRWristMenu >> worldMenuPosition [

	| camera |
	camera := avatar camera.
	^ camera globalTranslation + (camera forward * self class worldMenuDistance)
]
