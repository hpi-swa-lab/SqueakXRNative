Class {
	#name : #SRPhysicsBodyTest,
	#superclass : #SRPhysicsTestCase,
	#category : #'SqueakXR-Tests-Physics'
}

{
	#category : #'tests - tracking',
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:56'
}
SRPhysicsBodyTest >> testABodyWithoutShapesIsNotSimulated [

	| body |
	body := SRPhysicsBody new.
	world addChild: body.
	self assert: #() equals: self pushedCalls.
	body addChild: SRPhysicsShapeSphere new.
	self assert: #(create) equals: self pushedCalls.
	body removeChild: body children first.
	self assert: #(destroy) equals: self pushedCalls.
	self deny: body isSimulated.
]

{ #category : #'tests - motion' }
SRPhysicsBodyTest >> testASetVelocityIsKnownBeforeThePush [

	| body |
	body := self addBody.
	body linearVelocity: 1 @ 2 @ 3.
	self assert: 1 @ 2 @ 3 equals: body linearVelocity.
	self assert: #() equals: library takeCalls.
]

{ #category : #'tests - motion' }
SRPhysicsBodyTest >> testAVelocityReplacesEarlierImpulses [

	| body |
	body := self addBody.
	body applyImpulse: Vector3 up; linearVelocity: Vector3 zero.
	self assert: #(linearVelocity) equals: self pushedCalls.
	body linearVelocity: Vector3 zero; applyImpulse: Vector3 up.
	self assert: #(linearVelocity impulse) equals: self pushedCalls.
]

{ #category : #'tests - tracking' }
SRPhysicsBodyTest >> testAncestorChangesArePushed [

	| parent |
	parent := SRObject new.
	world addChild: parent.
	self addBodyTo: parent.
	parent translation: 1 @ 0 @ 0.
	self assert: #(pose) equals: self pushedCalls.
]

{ #category : #'tests - layers' }
SRPhysicsBodyTest >> testBodiesCollideByDefault [

	self assert: (SRPhysicsBody new collidesWith: SRPhysicsBody new).
]

{ #category : #'tests - layers' }
SRPhysicsBodyTest >> testBothMasksMustMatch [

	| body other |
	body := SRPhysicsBody new collisionLayers: 2r100; yourself.
	other := SRPhysicsBody new collisionLayers: 2r1000; yourself.
	self assert: (body collidesWith: other).
	other collisionMask: 2r1000.
	self deny: (body collidesWith: other).
	self deny: (other collidesWith: body).
]

{ #category : #'tests - tracking' }
SRPhysicsBodyTest >> testChangesArePushedOnce [

	| body |
	body := self addBody.
	body translation: 1 @ 0 @ 0; translation: 2 @ 0 @ 0.
	self assert: #(pose) equals: self pushedCalls.
	self assert: {body nativeId} equals: library pushedIds.
	self assert: #() equals: self pushedCalls.
]

{ #category : #'tests - motion' }
SRPhysicsBodyTest >> testImpulsesAddUp [

	| body |
	body := self addBody.
	body applyImpulse: 1 @ 2 @ 3; applyImpulse: 1 @ 1 @ 1.
	self assert: #(impulse) equals: self pushedCalls.
	self assert: #(2.0 3.0 4.0) equals: library pushedValues.
	self assert: #() equals: self pushedCalls.
]

{
	#category : #'tests - motion',
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:31'
}
SRPhysicsBodyTest >> testImpulsesBeforeEnteringTheWorldAreKept [

	world addChild: (SRMockPhysicsBody new applyImpulse: 0 @ 7 @ 0; yourself).
	self assert: #(create) equals: self pushedCalls.
	self assert: (library pushedValues includes: 7.0).
]

{ #category : #'tests - layers' }
SRPhysicsBodyTest >> testLayerChangesArePushed [

	| body |
	body := self addBody.
	body collisionMask: 2r100.
	self assert: #(layers) equals: self pushedCalls.
]

{ #category : #'tests - tracking' }
SRPhysicsBodyTest >> testMotionTypeChangeRecreatesTheBody [

	| body |
	body := self addBody.
	body beKinematic.
	self assert: #(create destroy) equals: self pushedCalls.
]

{ #category : #'tests - tracking' }
SRPhysicsBodyTest >> testMovingABodyIntoAnotherRaisesAnError [

	| outer inner |
	outer := self addBody.
	inner := self addBody.
	outer addChild: inner.
	self should: [simulation pushChanges] raise: Error.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:56'
}
SRPhysicsBodyTest >> testMovingToAnotherWorldCreatesTheAreaOnce [

	| body area otherWorld otherLibrary |
	body := self addBody.
	area := SRPhysicsArea new addChild: SRPhysicsShapeSphere new; yourself.
	body addChild: area.
	simulation pushChanges.
	otherWorld := SRWorld new.
	otherLibrary := SRMockPhysicsLibrary new.
	otherWorld physicsSimulation library: otherLibrary; start; pushChanges.
	otherLibrary takeCalls.
	otherWorld addChild: body.
	otherWorld physicsSimulation pushChanges.
	self assert: 2 equals: (otherLibrary takeCalls occurrencesOf: #create).
	self assert: simulation bodies isEmpty.
]

{ #category : #'tests - tracking' }
SRPhysicsBodyTest >> testNestedBodiesRaiseAnError [

	| body |
	body := self addBody.
	self should: [body addChild: SRPhysicsBody new] raise: Error.
]

{ #category : #'tests - tracking' }
SRPhysicsBodyTest >> testOnlyScalingRebuildsTheShape [

	| body |
	body := self addBody.
	body rotation: (Quaternion angle: 30 axis: Vector3 up).
	self assert: #(pose) equals: self pushedCalls.
	body scale: 2 @ 2 @ 2.
	self assert: #(pose shapes) equals: self pushedCalls.
]

{ #category : #'tests - tracking' }
SRPhysicsBodyTest >> testPulledPosesAreNotPushedBack [

	| body |
	body := self addBody.
	library move: body to: 1 @ 2 @ 3.
	simulation pull.
	self assert: 1 @ 2 @ 3 equals: body globalTranslation.
	self assert: #() equals: self pushedCalls.
]

{ #category : #'tests - tracking' }
SRPhysicsBodyTest >> testPulledPosesKeepTheScale [

	| body |
	body := self addBody.
	body scale: 1 @ 2 @ 3.
	simulation pushChanges.
	library move: body to: 1 @ 0 @ 0.
	simulation pull.
	self assert: 1 @ 2 @ 3 equals: body globalScale.
]

{
	#category : #'tests - motion',
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 16:57'
}
SRPhysicsBodyTest >> testReadingTheVelocityPushesImpulses [

	| body |
	body := self addBody.
	body applyImpulse: Vector3 up; linearVelocity.
	self assert: #(impulse getVelocities) equals: library takeCalls.
]

{ #category : #'tests - tracking' }
SRPhysicsBodyTest >> testRemovingDestroysTheBody [

	| body |
	body := self addBody.
	body translation: 1 @ 0 @ 0.
	body remove.
	self assert: #(destroy) equals: self pushedCalls.
	self assert: simulation bodies isEmpty.
]

{
	#category : #'tests - tracking',
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:56'
}
SRPhysicsBodyTest >> testShapeChangesRebuildTheShape [

	| body |
	body := self addBody.
	body children first size: 2 @ 2 @ 2.
	self assert: #(shapes) equals: self pushedCalls.
	body children first translation: 1 @ 0 @ 0.
	self assert: #(shapes) equals: self pushedCalls.
	body addChild: SRPhysicsShapeBox new.
	self assert: #(shapes) equals: self pushedCalls.
]

{
	#category : #'tests - layers',
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsBodyTest >> testStaticBodiesAlwaysCollide [

	| body |
	body := SRPhysicsBody new collisionMask: 0; collisionLayers: 1 << 30; yourself.
	self assert: (body collidesWith: SRPhysicsBody static).
]

{ #category : #'tests - layers' }
SRPhysicsBodyTest >> testTheStaticLayerFollowsTheMotionType [

	| body |
	body := SRPhysicsBody static.
	self assert: 2r11 equals: body collisionLayers.
	body beDynamic.
	self assert: 2r10 equals: body collisionLayers.
	self should: [body collisionLayers: 2r11] raise: Error.
]
