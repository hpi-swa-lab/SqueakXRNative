Class {
	#name : #SRDefaultHaloSelector,
	#superclass : #SRHaloSelector,
	#instVars : [
		'target',
		'hint'
	],
	#category : #'SqueakXR-Halo'
}

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/17/2026 16:38'
}
SRDefaultHaloSelector >> initialize [ 

	super initialize.
	hint := self addChild: (SRTextField new
		position: Vector3 forward;
		rotation: SRTextField uprightRotation;
		scale: 3cm asVector3
	)
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/17/2026 16:14'
}
SRDefaultHaloSelector >> onButtonPress: event [

	event button == #bottomButton ifFalse: [^self].
	event handled: true.
	
	target
		ifNil: [ self hand haloState closeHalo ]
		ifNotNil: [:target | target addHalo: event].
	self remove
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/17/2026 16:36'
}
SRDefaultHaloSelector >> step: delta [

	target := SRHalo findHaloTargetStartingAt: self hand cursorTarget.
	target ifNotNil: [
		target addHighlight: Color yellow.
		hint text: '[X/A] Open Halo'
	] ifNil: [
		hint text: '[X/A] Close Halo'
	].
	self hand cursorPoint ifNotNil: [:point |
		hint 
			position: (self globalTransform globalPointToLocal: point) * 0.9;
			faceCamera
	]
]
