Class {
	#name : #SRPhysicsShapeTest,
	#superclass : #SRPhysicsTestCase,
	#category : #'SqueakXR-Tests-Physics'
}

{ #category : #helpers }
SRPhysicsShapeTest >> assertInvalid: aShape scaledBy: aVector3 [

	self should: [aShape encodedIn: (Matrix4x4 withScale: aVector3)] raise: Error.
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:56'
}
SRPhysicsShapeTest >> rotatedBox [

	^ SRPhysicsShapeBox new
		rotation: (Quaternion angle: 45 axis: Vector3 up);
		yourself
]

{ #category : #helpers }
SRPhysicsShapeTest >> sizeOf: aShape scaledBy: aVector3 [

	^ ((aShape encodedIn: (Matrix4x4 withScale: aVector3)) last: 3) asArray
]

{ #category : #tests }
SRPhysicsShapeTest >> testARotatedBoxCannotBeSkewed [

	self assertInvalid: self rotatedBox scaledBy: 1 @ 1 @ 2.
	self shouldnt: [self sizeOf: self rotatedBox scaledBy: 2 @ 2 @ 2] raise: Error.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:56'
}
SRPhysicsShapeTest >> testBoxesScaleOnEachAxis [

	self
		assert: #(0.5 1.0 1.5)
		equals: (self sizeOf: SRPhysicsShapeBox new scaledBy: 1 @ 2 @ 3).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:56'
}
SRPhysicsShapeTest >> testInheritedScaleIsChecked [

	| parent body |
	parent := SRObject new.
	world addChild: parent.
	body := self addBodyTo: parent.
	body addChild: SRPhysicsShapeSphere new.
	simulation pushChanges.
	parent scale: 1 @ 2 @ 1.
	self should: [simulation pushChanges] raise: Error.
]

{ #category : #tests }
SRPhysicsShapeTest >> testQuaternionsAreEncodedWLast [

	| encoded |
	encoded := (self rotatedBox encodedIn: Matrix4x4 identity) copyFrom: 5 to: 8.
	self assert: 22.5 degreesToRadians cos - encoded last < 1.0e-5.
	self assert: 22.5 degreesToRadians sin - encoded second < 1.0e-5.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:56'
}
SRPhysicsShapeTest >> testRoundShapesNeedUniformScale [

	self
		assertInvalid: SRPhysicsShapeSphere new scaledBy: 1 @ 2 @ 1;
		assertInvalid: SRPhysicsShapeCapsule new scaledBy: 1 @ 2 @ 1.
	self assert: 1.0 equals: (self sizeOf: SRPhysicsShapeSphere new scaledBy: 2 @ 2 @ 2) first.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:56'
}
SRPhysicsShapeTest >> testRoundingErrorsInScaleAreTolerated [

	self shouldnt: [self sizeOf: SRPhysicsShapeSphere new scaledBy: 1 @ 1.00001 @ 1] raise: Error.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:56'
}
SRPhysicsShapeTest >> testZeroAndMirroredScalesAreInvalid [

	self
		assertInvalid: SRPhysicsShapeBox new scaledBy: 1 @ 0 @ 1;
		assertInvalid: SRPhysicsShapeBox new scaledBy: 1 @ -1 @ 1.
]
