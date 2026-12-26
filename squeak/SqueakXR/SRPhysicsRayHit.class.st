"
The result of a raycast against physics bodies.
"
Class {
	#name : #SRPhysicsRayHit,
	#superclass : #Object,
	#instVars : [
		'body',
		'distance',
		'normal',
		'point'
	],
	#category : #'SqueakXR-Physics',
	#'squeak_changestamp' : '<historical>'
}

{ #category : #'instance creation' }
SRPhysicsRayHit class >> body: aBody point: aPoint normal: aNormal distance: aNumber [

	^ self new
		setBody: aBody
		point: aPoint
		normal: aNormal
		distance: aNumber
]

{ #category : #accessing }
SRPhysicsRayHit >> body [

	^ body
]

{ #category : #accessing }
SRPhysicsRayHit >> distance [

	^ distance
]

{ #category : #accessing }
SRPhysicsRayHit >> normal [

	^ normal
]

{ #category : #accessing }
SRPhysicsRayHit >> point [

	^ point
]

{ #category : #initializing }
SRPhysicsRayHit >> setBody: aBody point: aPoint normal: aNormal distance: aNumber [

	body := aBody.
	point := aPoint.
	normal := aNormal.
	distance := aNumber.
]
