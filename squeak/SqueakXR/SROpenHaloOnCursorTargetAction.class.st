"
A SROpenHaloOnCursorTargetAction is an action to open the halo on the current cursor target.

Instance Variables

"
Class {
	#name : #SROpenHaloOnCursorTargetAction,
	#superclass : #SROpenHaloAction,
	#category : #'SqueakXR-Halo',
	#'squeak_changestamp' : 'phkeese 12/14/2026 16:44'
}

{
	#category : #actions,
	#'squeak_changestamp' : 'phkeese 12/14/2026 17:00'
}
SROpenHaloOnCursorTargetAction >> openHalo [

	self target ifNil: [ self hand haloState closeHalo ]
		ifNotNil: [:target |
			target addHalo: (SRInputEventButton new
			target: target;
			point: self hand cursorPoint;
			hand: self hand;
			button: #bottomButton;
			pressed: true
			)
		]

]

{
	#category : #actions,
	#'squeak_changestamp' : 'phkeese 12/14/2026 16:59'
}
SROpenHaloOnCursorTargetAction >> run: inputState [ 

	inputState bottomButton isJustPressed ifTrue: [
		self openHalo.
		^ false
	].
	^true
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 12/14/2026 16:55'
}
SROpenHaloOnCursorTargetAction >> target [ 

	^ SRHalo findHaloTargetStartingAt: self hand cursorTarget
]
