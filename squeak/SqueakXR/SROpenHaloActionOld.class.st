Class {
	#name : #SROpenHaloActionOld,
	#superclass : #SRGrabAction,
	#instVars : [
		'state',
		'limboTarget',
		'limboPoint',
		'grabTarget',
		'limboTime'
	],
	#category : #'SqueakXR-Halo'
}

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'SqueakXR 10/28/2026 14:59'
}
SROpenHaloActionOld class >> limboTimeout [ 

	^0.2 "seconds"
]

{
	#category : #states,
	#'squeak_changestamp' : 'phkeese 10/27/2026 14:29'
}
SROpenHaloActionOld >> closingState: inputState [ 

	inputState bottomButton isJustReleased ifTrue: [
		self hand haloState closeHalo.
		state := #idleState:.
	].
	^false
]

{
	#category : #states,
	#'squeak_changestamp' : 'phkeese 10/27/2026 14:32'
}
SROpenHaloActionOld >> grabProgress [ 

	^self timeInLimbo / self class limboTimeout
]

{
	#category : #states,
	#'squeak_changestamp' : 'phkeese 10/27/2026 14:54'
}
SROpenHaloActionOld >> grabbingState: inputState [ 

	inputState bottomButton isJustReleased ifTrue: [
		self stopGrabbing.
		self hand cursor progress: 0.
		state := #idleState:.
		^false
	].
	self hand cursor progress: 1.
	self dragGrabbedObject.
	^false
]

{
	#category : #states,
	#'squeak_changestamp' : 'MCPServer (jl) 11/16/2026 11:25'
}
SROpenHaloActionOld >> idleState: inputState [ 

	inputState bottomButton isJustPressed ifFalse: [^true].
	limboTarget := self hand cursorTarget.
	limboTarget ifNil: [
		state := #closingState:.
		^false
	].
	limboTime := Time now.
	limboPoint := self hand cursorPoint.
	grabTarget := limboTarget grabTarget.
	grabTarget ifNil: [
		state := #closingState:.
		^false
	].
	grabTarget grabbingHand 
		ifNil: [
			self prepareGrab: grabTarget.
			state := #limboState:.
		] ifNotNil: [
			state := #openingState:.
		].
	^false
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 10/27/2026 14:19'
}
SROpenHaloActionOld >> initialize [ 

	super initialize.
	state := #idleState:.
]

{
	#category : #states,
	#'squeak_changestamp' : 'phkeese 10/27/2026 14:55'
}
SROpenHaloActionOld >> limboState: inputState [ 

	inputState bottomButton isJustReleased ifTrue: [
		self openHalo.
		self hand cursor progress: 0.
		state := #idleState:.
		^false
	].
	
	self shouldGrab ifTrue: [
		grabTarget ifNotNil: [ self startGrabbing: grabTarget ].
		state := #grabbingState:.
		^false.
	].

	"No transitions, update progress!"
	self hand cursor progress: self grabProgress.

	^false


]

{
	#category : #states,
	#'squeak_changestamp' : 'phkeese 12/14/2026 12:50'
}
SROpenHaloActionOld >> openHalo [ 

	| target |
	target := SRHalo findHaloTargetStartingAt: limboTarget.
	target ifNotNil: [ 
			Transcript showln: 'Opening halo on ', (target ancestorChain collect: [:node | node name]) reverse.
			target addHalo: (SRInputEventButton new
			target: target;
			point: limboPoint;
			hand: self hand;
			button: #bottomButton;
			pressed: true
		)
	] ifNil: [ self hand haloState closeHalo ].
	
	^ false	
]

{
	#category : #states,
	#'squeak_changestamp' : 'phkeese 10/27/2026 14:46'
}
SROpenHaloActionOld >> openingState: inputState [ 

	inputState bottomButton isJustReleased ifFalse: [^false].
	self shouldGrab ifFalse: [self openHalo].
	state := #idleState:.
	^false
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 10/26/2026 16:06'
}
SROpenHaloActionOld >> run: inputState [ 

	^self perform: state with: inputState
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 10/27/2026 14:30'
}
SROpenHaloActionOld >> shouldGrab [ 

	^self timeInLimbo >= self class limboTimeout
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 10/27/2026 14:32'
}
SROpenHaloActionOld >> timeInLimbo [ 

	^(limboTime to: Time now) duration asMilliSeconds / 1000
]
