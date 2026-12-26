"
An upright capsule. The height includes both caps.
"
Class {
	#name : #SRPhysicsShapeCapsule,
	#superclass : #SRPhysicsShape,
	#instVars : [
		'radius',
		'height'
	],
	#category : #'SqueakXR-Physics',
	#'squeak_changestamp' : '<historical>'
}

{ #category : #encoding }
SRPhysicsShapeCapsule >> assertValidScale: aMatrix4x4 [

	super assertValidScale: aMatrix4x4.
	self assertUniformScale: aMatrix4x4.
]

{ #category : #encoding }
SRPhysicsShapeCapsule >> encodedSizeScaledBy: aVector3 [

	^ {radius. self halfCylinderHeight. 0} * aVector3 x as: FloatArray
]

{ #category : #gizmos }
SRPhysicsShapeCapsule >> gizmoVisualize [

	{self halfCylinderHeight. self halfCylinderHeight negated} do: [:y |
		self gizmoPainter
			gizmoWireSphere: (self globalTransform localPointToGlobal: 0 @ y @ 0)
			radius: radius * self globalScale x
			color: self gizmoColor].
	{radius @ 0. radius negated @ 0. 0 @ radius. 0 @ radius negated} do: [:each | self gizmoVisualizeSideAt: each].
]

{ #category : #gizmos }
SRPhysicsShapeCapsule >> gizmoVisualizeSideAt: aPoint [

	self gizmoPainter
		gizmoLineFrom: (self globalTransform localPointToGlobal: aPoint x @ self halfCylinderHeight @ aPoint y)
		to: (self globalTransform localPointToGlobal: aPoint x @ self halfCylinderHeight negated @ aPoint y)
		color: self gizmoColor.
]

{ #category : #accessing }
SRPhysicsShapeCapsule >> halfCylinderHeight [

	^ height / 2.0 - radius max: 0
]

{ #category : #accessing }
SRPhysicsShapeCapsule >> height [

	^ height
]

{ #category : #accessing }
SRPhysicsShapeCapsule >> height: aNumber [

	height := aNumber.
	self shapeChanged.
]

{ #category : #initializing }
SRPhysicsShapeCapsule >> initialize [

	super initialize.
	radius := 0.5.
	height := 2.
]

{ #category : #accessing }
SRPhysicsShapeCapsule >> radius [

	^ radius
]

{ #category : #accessing }
SRPhysicsShapeCapsule >> radius: aNumber [

	radius := aNumber.
	self shapeChanged.
]

{ #category : #encoding }
SRPhysicsShapeCapsule >> typeCode [

	^ 2
]
