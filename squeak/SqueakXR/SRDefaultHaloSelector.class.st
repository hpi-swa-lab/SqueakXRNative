Class {
	#name : #SRDefaultHaloSelector,
	#superclass : #SRHaloSelector,
	#instVars : [
		'target'
	],
	#category : #'SqueakXR-Halo'
}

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
	#'squeak_changestamp' : 'phkeese 12/17/2026 16:14'
}
SRDefaultHaloSelector >> step: delta [

	target := SRHalo findHaloTargetStartingAt: self hand cursorTarget.
	target ifNotNil: [
		target addHighlight: Color yellow
	]
]
