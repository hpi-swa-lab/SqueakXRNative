Class {
	#name : #SRStartHaloSelectionAction,
	#superclass : #SRHandAction,
	#category : #'SqueakXR-Halo'
}

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/17/2026 16:41'
}
SRStartHaloSelectionAction >> run: inputState [
	
	"I create a new SRHaloSelector under my hand if there is none."

	inputState bottomButton isJustPressed ifFalse: [^true].
	self hand children do: [:each | each isHaloSelector ifTrue: [^true] ].
	self hand addChild: SRHalo selectionSpecies new.

	^false
]
