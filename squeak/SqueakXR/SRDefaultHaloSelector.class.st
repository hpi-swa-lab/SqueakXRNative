"
A SRCursorHaloSelector is an action to open the halo on the current cursor target.

Instance Variables

"
Class {
	#name : #SRDefaultHaloSelector,
	#superclass : #SRHaloSelectorAction,
	#category : #'SqueakXR-Halo',
	#'squeak_changestamp' : 'phkeese 12/17/2026 14:24'
}

{
	#category : #actions,
	#'squeak_changestamp' : 'phkeese 12/14/2026 17:00'
}
SRDefaultHaloSelector >> openHalo [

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
SRDefaultHaloSelector >> run: inputState [ 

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
SRDefaultHaloSelector >> target [ 

	^ SRHalo findHaloTargetStartingAt: self hand cursorTarget
]
