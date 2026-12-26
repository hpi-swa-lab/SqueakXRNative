"
A box, by default the size of an unscaled SRCube.
"
Class {
	#name : #SRPhysicsShapeBox,
	#superclass : #SRPhysicsShape,
	#instVars : [
		'size'
	],
	#category : #'SqueakXR-Physics',
	#'squeak_changestamp' : '<historical>'
}

{ #category : #encoding }
SRPhysicsShapeBox >> encodedSizeScaledBy: aVector3 [

	^ {size x * aVector3 x. size y * aVector3 y. size z * aVector3 z} / 2.0 as: FloatArray
]

{ #category : #gizmos }
SRPhysicsShapeBox >> gizmoVisualize [

	self gizmoPainter
		gizmoWireCube: self globalTransform * (Matrix4x4 withScale: size)
		color: self gizmoColor.
]

{ #category : #initializing }
SRPhysicsShapeBox >> initialize [

	super initialize.
	size := Vector3 one.
]

{ #category : #accessing }
SRPhysicsShapeBox >> size [

	^ size
]

{ #category : #accessing }
SRPhysicsShapeBox >> size: aVector3 [

	size := aVector3.
	self shapeChanged.
]

{ #category : #encoding }
SRPhysicsShapeBox >> typeCode [

	^ 0
]
