Class {
	#name : #SRRayCursorHaloAction,
	#superclass : #SROpenHaloAction,
	#instVars : [
		'distance',
		'target'
	],
	#category : #'SqueakXR-Halo'
}

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/7/2026 16:55'
}
SRRayCursorHaloAction class >> radius [
	
	^50cm
]

{
	#category : #states,
	#'squeak_changestamp' : 'phkeese 12/7/2026 17:22'
}
SRRayCursorHaloAction >> activate [

	self active: true.
	self distance: (self hand cursorPoint ifNotNil: [:p | p distanceTo: self hand globalTranslation] ifNil: [0]).
	self hand cursor disabled: true.
]

{
	#category : #states,
	#'squeak_changestamp' : 'phkeese 12/7/2026 16:25'
}
SRRayCursorHaloAction >> candidates [

	^self hand world
		ifNil: [#()]
		ifNotNil: [:world | world allDescendantsSelect: [:object | object wantsHalo]]
]

{
	#category : #states,
	#'squeak_changestamp' : 'phkeese 12/7/2026 17:22'
}
SRRayCursorHaloAction >> deactivate [

	self active: false.
	self hand cursor disabled: false.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 12/7/2026 16:00'
}
SRRayCursorHaloAction >> distance [
	^ distance
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 12/7/2026 16:00'
}
SRRayCursorHaloAction >> distance: anObject [
	distance := anObject
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/7/2026 15:58'
}
SRRayCursorHaloAction >> initialize [ 

	super initialize.
	active := false.
	distance := 0.
]

{
	#category : #states,
	#'squeak_changestamp' : 'phkeese 12/7/2026 15:58'
}
SRRayCursorHaloAction >> openHaloOn: target at: aPoint [

	target ifNotNil: [ 
			Transcript showln: 'Opening halo on ', (target ancestorChain collect: [:node | node name]) reverse.
			target addHalo: (SRInputEventButton new
			target: target;
			point: aPoint;
			hand: self hand;
			button: #bottomButton;
			pressed: true
		)
	] ifNil: [ self hand haloState closeHalo ].
	
	^ false	
]

{
	#category : #states,
	#'squeak_changestamp' : 'phkeese 12/7/2026 16:18'
}
SRRayCursorHaloAction >> point [
	^self hand globalTransform localPointToGlobal: (Vector3 forward * self distance)
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/7/2026 15:59'
}
SRRayCursorHaloAction >> run: inputState [ 

	^self active ifTrue: [
		self runActive: inputState 
	] ifFalse: [
		self runInactive: inputState
	]
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/7/2026 17:15'
}
SRRayCursorHaloAction >> runActive: inputState [ 

	| vert |
	vert := inputState joystick vertical.
	vert abs > 0 ifTrue: [
		self distance: (((self distance + (vert * 0.1)) min: 10) max: 0)
	].

	self updateTarget.

	inputState bottomButton isJustPressed ifTrue: [
		self openHaloOn: self target at: self point.
		self deactivate.
		^false
	].
	inputState topButton isJustPressed ifTrue: [
		self deactivate.
		^false
	].


	self hand gizmoPainter 
		gizmoLine: self hand globalTranslation to: (self hand globalTransform localPointToGlobal: Vector3 forward * 10) color: self hand color;
		gizmoPoint: self point color: self hand color.

	self target ifNotNil: [:tgt | | dist |
		dist := tgt globalTranslation distanceTo: self point.
		tgt gizmoPainter 
			gizmoWireSphere: tgt globalTranslation radius: dist color: self hand color;
			gizmoWireSphere: self point radius: (dist min: self class radius) color: self hand color.
	] ifNil: [
		self hand gizmoPainter gizmoWireSphere: self point radius: self class radius color: self hand color.
	].

	^true
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/7/2026 16:05'
}
SRRayCursorHaloAction >> runInactive: inputState [ 

	inputState bottomButton isJustPressed ifTrue: [
		self activate.
		^false
	].
	^true
]

{
	#category : #states,
	#'squeak_changestamp' : 'phkeese 12/7/2026 16:50'
}
SRRayCursorHaloAction >> target [
	
	^target
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/7/2026 17:11'
}
SRRayCursorHaloAction >> updateTarget [ 

	"Find objects"
	| best point closest |
	point := self point.
	best := self class radius.
	closest := nil.
	self candidates do: [:object |
		object safeCollisionGeometry ifNotNil: [:geo | | dist |
			dist := geo distanceTo: point.
			dist < best ifTrue: [
				object findHaloTarget ifNotNil: [:tgt | 
					closest := tgt.
					best := dist.
				]
			]
		]
	].
	target := closest ifNotNil: [
		self class findHaloTarget: closest
	]
]
