"
A sphere, by default the size of an unscaled SRSphere.
"
Class {
	#name : #SRPhysicsShapeSphere,
	#superclass : #SRPhysicsShape,
	#instVars : [
		'radius'
	],
	#category : #'SqueakXR-Physics',
	#'squeak_changestamp' : '<historical>'
}

{ #category : #encoding }
SRPhysicsShapeSphere >> assertValidScale: aMatrix4x4 [

	super assertValidScale: aMatrix4x4.
	self assertUniformScale: aMatrix4x4.
]

{ #category : #encoding }
SRPhysicsShapeSphere >> encodedSizeScaledBy: aVector3 [

	^ {radius * aVector3 x. 0. 0} as: FloatArray
]

{ #category : #gizmos }
SRPhysicsShapeSphere >> gizmoVisualize [

	self gizmoPainter
		gizmoWireSphere: self globalTranslation
		radius: radius * self globalScale x
		color: self gizmoColor.
]

{ #category : #initializing }
SRPhysicsShapeSphere >> initialize [

	super initialize.
	radius := 0.5.
]

{ #category : #accessing }
SRPhysicsShapeSphere >> radius [

	^ radius
]

{ #category : #accessing }
SRPhysicsShapeSphere >> radius: aNumber [

	radius := aNumber.
	self shapeChanged.
]

{ #category : #encoding }
SRPhysicsShapeSphere >> typeCode [

	^ 1
]
