"
A SRHaloSelector is an object used to select a halo target and then open the halo.
It is instantiated as a child on the hand triggering selection and removes itself from the world, once it has fulfilled its purpose.

Instance Variables
"
Class {
	#name : #SRHaloSelector,
	#superclass : #SRObject,
	#instVars : [
		'hand'
	],
	#category : #'SqueakXR-Halo',
	#'squeak_changestamp' : 'phkeese 12/17/2026 14:39'
}

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/17/2026 14:39'
}
SRHaloSelector >> hand [

	^ self parent
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/17/2026 15:36'
}
SRHaloSelector >> isHaloSelector [

	^true
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/17/2026 16:09'
}
SRHaloSelector >> onWorldChanged: oldWorld [

	Transcript showln: '', self, ' starting halo selection...'.
	self hand ifNotNil: [:hand | hand inputSink: self]
]
