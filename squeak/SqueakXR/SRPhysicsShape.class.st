"
A part of the collision shape of its parent SRPhysicsObject.
"
Class {
	#name : #SRPhysicsShape,
	#superclass : #SRObject,
	#category : #'SqueakXR-Physics',
	#'squeak_changestamp' : '<historical>'
}

{ #category : #encoding }
SRPhysicsShape >> assertUniformScale: aMatrix4x4 [

	aMatrix4x4 isUniformlyScaled ifFalse: [
		self error: 'Spheres and capsules need the same scale on all axes'].
]

{ #category : #encoding }
SRPhysicsShape >> assertValidScale: aMatrix4x4 [

	aMatrix4x4 isRigidlyScaled ifFalse: [
		self error: 'The scale of a physics shape must not be zero, mirrored or skewed by a rotation'].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsShape >> body [

	^ self parent ifNotNil: [:each | each isPhysicsObject ifTrue: [each]]
]

{ #category : #encoding }
SRPhysicsShape >> encodedIn: aMatrix4x4 [

	| matrix |
	matrix := aMatrix4x4 * self localTransform.
	self assertValidScale: matrix.
	^ ({self typeCode} as: FloatArray) , matrix physicsPose , (self encodedSizeScaledBy: matrix scale)
]

{ #category : #encoding }
SRPhysicsShape >> encodedSizeScaledBy: aVector3 [

	^ self subclassResponsibility
]

{ #category : #gizmos }
SRPhysicsShape >> gizmoColor [

	^ self body
		ifNil: [Color gray]
		ifNotNil: [:each | each gizmoColor]
]

{ #category : #gizmos }
SRPhysicsShape >> gizmoVisualize [

	^ self subclassResponsibility
]

{ #category : #testing }
SRPhysicsShape >> isPhysicsShape [

	^ true
]

{ #category : #'transforms - internal' }
SRPhysicsShape >> notifyTransformChanged [

	super notifyTransformChanged.
	self transformDirtyFlag = #parentTransform ifFalse: [self shapeChanged].
]

{ #category : #accessing }
SRPhysicsShape >> parent: anSRObject [

	self shapeChanged.
	super parent: anSRObject.
	self shapeChanged.
]

{ #category : #updating }
SRPhysicsShape >> shapeChanged [

	self body ifNotNil: [:each | each shapesChanged].
]

{ #category : #encoding }
SRPhysicsShape >> typeCode [

	^ self subclassResponsibility
]
