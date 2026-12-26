Class {
	#name : #SRPhysicsSimulationTest,
	#superclass : #SRPhysicsTestCase,
	#category : #'SqueakXR-Tests-Physics'
}

{
	#category : #'tests - restarting',
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 16:57'
}
SRPhysicsSimulationTest >> testARestartedProcessRestoresSavedVelocities [

	| body |
	body := self addMovingBody.
	world savePhysics.
	simulation processRestarted.
	library takeCalls.
	world savePhysics.
	self assert: #() equals: library takeCalls.
	simulation start.
	self assert: 1 @ 2 @ 3 equals: body linearVelocity.
]

{ #category : #tests }
SRPhysicsSimulationTest >> testARetriedFrameDoesNotPullAgain [

	| body frame |
	body := self addBody.
	library move: body to: 1 @ 0 @ 0.
	frame := SRFrame world: world deltaTime: 0.
	frame isOld: true.
	frame pullPhysics.
	self assert: Vector3 zero equals: body translation.
	frame isOld: false.
	frame pullPhysics.
	self assert: 1 @ 0 @ 0 equals: body translation.
]

{
	#category : #'tests - batching',
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:31'
}
SRPhysicsSimulationTest >> testAllChangesArePushedAtOnce [

	| moved removed count |
	moved := self addBody.
	removed := self addBody.
	count := library pushCount.
	moved
		translation: 1 @ 0 @ 0;
		collisionMask: 1;
		applyImpulse: Vector3 up.
	removed remove.
	world addChild: SRMockPhysicsBody new.
	simulation gravity: Vector3 zero.
	self assert: #() equals: library takeCalls.
	self assert: #(create destroy gravity impulse layers pose) equals: self pushedCalls sorted.
	self assert: count + 1 equals: library pushCount.
]

{
	#category : #'tests - batching',
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:56'
}
SRPhysicsSimulationTest >> testAnInvalidBodyDoesNotHoldBackOthers [

	| body invalid |
	invalid := SRPhysicsBody new addChild: SRPhysicsShapeSphere new; scale: 1 @ 2 @ 1; yourself.
	body := SRMockPhysicsBody new.
	world addChildren: {body. invalid}.
	self should: [simulation pushChanges] raise: Error.
	simulation pushChanges.
	self assert: body isSimulated.
	self deny: invalid isSimulated.
]

{ #category : #tests }
SRPhysicsSimulationTest >> testBothBodiesLearnAboutCollisions [

	| body other |
	body := self addBody.
	other := self addBody.
	library startContactOf: body with: other; endContactOf: body with: other.
	simulation pull; dispatchCollisions.
	self assert: {#started -> other. #ended -> other} equals: body collisions asArray.
	self assert: {#started -> body. #ended -> body} equals: other collisions asArray.
]

{
	#category : #'tests - restarting',
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 17:03'
}
SRPhysicsSimulationTest >> testContactsAreRestored [

	self addTouchingBodies.
	simulation processRestarted; start.
	self assert: #(contact contact create create gravity) equals: (self pushedCalls copyWithout: #start) sorted.
	simulation gravity: Vector3 zero.
	self assert: #(gravity) equals: self pushedCalls.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsSimulationTest >> testDependentsLearnAboutCollisions [

	| body other event |
	body := self addBody.
	other := self addBody.
	body addDependent: self.
	library
		startContactOf: body with: other point: 1 @ 2 @ 3 normal: Vector3 up;
		endContactOf: body with: other.
	simulation pull; dispatchCollisions.
	self assert: #(collisionStarted collisionEnded) equals: (notifications collect: [:each | each key]) asArray.
	event := notifications first value.
	self assert: body equals: event object.
	self assert: other equals: event other.
	self assert: 1 @ 2 @ 3 equals: event point.
	self assert: Vector3 up negated equals: event normal.
	self assert: other equals: notifications last value other.
	self assert: notifications last value point isNil.
]

{ #category : #tests }
SRPhysicsSimulationTest >> testDispatchContinuesAfterAnError [

	| body other |
	body := self addBody.
	other := self addBody.
	body failOnCollision.
	library startContactOf: body with: other.
	simulation pull.
	self should: [simulation dispatchCollisions] raise: Error.
	simulation dispatchCollisions.
	self assert: 1 equals: other collisions size.
]

{
	#category : #'tests - restarting',
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 17:03'
}
SRPhysicsSimulationTest >> testEndedContactsAreNotRestored [

	| touching |
	touching := self addTouchingBodies.
	library endContactOf: touching first with: touching second.
	simulation pull; stop; start.
	self deny: (self pushedCalls includes: #contact).
]

{ #category : #tests }
SRPhysicsSimulationTest >> testManyEventsArePulledAtOnce [

	| body other |
	body := self addBody.
	other := self addBody.
	SRPhysicsSimulation eventCapacity + 1 timesRepeat: [library startContactOf: body with: other].
	simulation pull; dispatchCollisions.
	self assert: SRPhysicsSimulation eventCapacity + 1 equals: body collisions size.
]

{
	#category : #'tests - restarting',
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 16:57'
}
SRPhysicsSimulationTest >> testNewerVelocitiesReplaceSavedOnes [

	| body |
	body := self addMovingBody.
	simulation stop.
	body linearVelocity: Vector3 zero.
	simulation start.
	self assert: Vector3 zero equals: body linearVelocity.
	self assert: 4 @ 5 @ 6 equals: body angularVelocity.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:31'
}
SRPhysicsSimulationTest >> testNothingIsPushedWhileStopped [

	simulation stop.
	library takeCalls.
	world addChild: SRMockPhysicsBody new.
	self assert: #() equals: self pushedCalls.
	simulation start.
	library takeCalls.
	self assert: #(create gravity) equals: self pushedCalls.
]

{ #category : #'tests - batching' }
SRPhysicsSimulationTest >> testNothingIsPushedWithoutChanges [

	| count |
	count := library pushCount.
	simulation pushChanges.
	self assert: count equals: library pushCount.
]

{
	#category : #'tests - restarting',
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 17:03'
}
SRPhysicsSimulationTest >> testPulledCollisionsSurviveARestart [

	| body other |
	body := self addBody.
	other := self addBody.
	library startContactOf: body with: other.
	simulation pull; processRestarted; start; dispatchCollisions.
	self assert: {#started -> other} equals: body collisions asArray.
]

{
	#category : #'tests - batching',
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:31'
}
SRPhysicsSimulationTest >> testRefusedBodiesRaiseAnError [

	| body |
	library refuseBodies.
	body := SRMockPhysicsBody new.
	world addChild: body.
	self should: [simulation pushChanges] raise: Error.
	self deny: body isSimulated.
]

{ #category : #tests }
SRPhysicsSimulationTest >> testRemovedBodiesAreReportedToOthersOnly [

	| body other |
	body := self addBody.
	other := self addBody.
	library endContactOf: body with: other.
	body remove.
	simulation pull; dispatchCollisions.
	self assert: {#ended -> body} equals: other collisions asArray.
	self assert: body collisions isEmpty.
]

{
	#category : #'tests - restarting',
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 16:57'
}
SRPhysicsSimulationTest >> testRemovedBodiesLoseSavedVelocities [

	| body |
	body := self addMovingBody.
	simulation stop.
	body remove.
	simulation start.
	world addChild: body.
	self assert: Vector3 zero equals: body linearVelocity.
]

{
	#category : #'tests - restarting',
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 17:03'
}
SRPhysicsSimulationTest >> testRemovingAStoppedBodyEndsItsContacts [

	| touching |
	touching := self addTouchingBodies.
	simulation stop.
	touching first remove.
	simulation start; pushChanges; dispatchCollisions.
	self assert: {#started -> touching first. #ended -> touching first} equals: touching second collisions asArray.
	self assert: 1 equals: touching first collisions size.
]

{ #category : #'tests - restarting' }
SRPhysicsSimulationTest >> testRestartingRecreatesAllBodies [

	| body |
	body := self addBody.
	simulation stop.
	self deny: body isSimulated.
	simulation start.
	library takeCalls.
	self assert: #(create gravity) equals: self pushedCalls.
]

{
	#category : #'tests - restarting',
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 16:57'
}
SRPhysicsSimulationTest >> testSavingDoesNotChangeRunningBodies [

	self addMovingBody.
	world savePhysics.
	self assert: #(getVelocities) equals: self pushedCalls.
]

{
	#category : #'tests - restarting',
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 16:57'
}
SRPhysicsSimulationTest >> testStoppingKeepsVelocities [

	| body |
	self addBody.
	body := self addMovingBody.
	simulation stop; start.
	self assert: 1 @ 2 @ 3 equals: body linearVelocity.
	self assert: 4 @ 5 @ 6 equals: body angularVelocity.
	simulation pushChanges.
	self assert: (library pushedValues includesAllOf: #(1.0 2.0 3.0 4.0 5.0 6.0)).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsSimulationTest >> testTheOtherBodyGetsTheOppositeNormal [

	| body other |
	body := self addBody.
	other := self addBody.
	other addDependent: self.
	library startContactOf: body with: other point: Vector3 zero normal: Vector3 up.
	simulation pull; dispatchCollisions.
	self assert: Vector3 up equals: notifications first value normal.
]
