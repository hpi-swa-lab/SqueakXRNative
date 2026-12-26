"
Bits for the collision layers and masks of SRPhysicsObjects.
"
Class {
	#name : #SRPhysicsLayers,
	#superclass : #Object,
	#category : #'SqueakXR-Physics',
	#'squeak_changestamp' : '<historical>'
}

{ #category : #constants }
SRPhysicsLayers class >> all [

	^ 16rFFFFFFFF
]

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsLayers class >> area [

	^ 1 << 31
]

{ #category : #constants }
SRPhysicsLayers class >> default [

	^ 2
]

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsLayers class >> reserved [

	^ self static bitOr: self area
]

{ #category : #constants }
SRPhysicsLayers class >> static [

	^ 1
]

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsLayers class >> unreserved [

	^ self all bitClear: self reserved
]
