Class {
	#name : #SRStartHaloSelectionAction,
	#superclass : #SRHandAction,
	#category : #'SqueakXR-Halo'
}

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/17/2026 16:05'
}
SRStartHaloSelectionAction >> run: inputState [
	
	"I create a new SRHaloSelector under my hand if there is none."

	inputState bottomButton isJustPressed ifFalse: [^true].
	Transcript showln: 'Bottom button pressed!'.
	self hand children do: [:each | each isHaloSelector ifTrue: [^true] ].
	Transcript showln: 'No selection running, starting one...'.
	self hand addChild: SRHalo selectionSpecies new.

	^false
]
