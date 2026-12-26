Class {
	#name : #SRPhysicsVisualizerTest,
	#superclass : #SRPhysicsTestCase,
	#category : #'SqueakXR-Tests-Physics'
}

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:56'
}
SRPhysicsVisualizerTest >> testPaintsEveryShape [

	| kinds |
	world addChild: (SRPhysicsBody new
		addChild: SRPhysicsShapeBox new;
		addChild: SRPhysicsShapeSphere new;
		addChild: SRPhysicsShapeCapsule new;
		yourself).
	world addChild: SRPhysicsVisualizer new.
	world children last step: 0.
	kinds := (world gizmoPainter commands collect: [:each | each first]) asBag.
	self assert: 1 equals: (kinds occurrencesOf: #wireCube).
	self assert: 3 equals: (kinds occurrencesOf: #wireSphere).
	self assert: 4 equals: (kinds occurrencesOf: #line).
]
