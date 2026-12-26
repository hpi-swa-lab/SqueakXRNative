"
Tests for SRPhysicsArea.
"
Class {
	#name : #SRPhysicsAreaTest,
	#superclass : #SRPhysicsTestCase,
	#category : #'SqueakXR-Tests-Physics',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:31'
}
SRPhysicsAreaTest >> addAreaTo: anSRObject [

	| area |
	area := SRMockPhysicsArea new.
	anSRObject addChild: area.
	simulation pushChanges.
	library takeCalls.
	^ area
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRPhysicsAreaTest >> endContactOf: anArea with: anSRPhysicsObject [

	library endContactOf: anArea with: anSRPhysicsObject.
	simulation pull; dispatchCollisions.
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRPhysicsAreaTest >> startContactOf: anArea with: anSRPhysicsObject [

	library startContactOf: anArea with: anSRPhysicsObject.
	simulation pull; dispatchCollisions.
]

{
	#category : #'tests - following',
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRPhysicsAreaTest >> testAreasFollowARecreatedBody [

	| body |
	body := self addBody.
	self addAreaTo: body.
	body beKinematic.
	self assert: #(create destroy follow pose) equals: self pushedCalls sorted.
	self assert: #() equals: self pushedCalls.
]

{
	#category : #'tests - following',
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRPhysicsAreaTest >> testAreasFollowAfterARestart [

	self addAreaTo: self addBody.
	simulation stop; start.
	library takeCalls.
	self assert: #(create create follow gravity) equals: self pushedCalls sorted.
]

{
	#category : #'tests - following',
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:31'
}
SRPhysicsAreaTest >> testAreasFollowTheirBody [

	| body |
	body := self addBody.
	body addChild: SRMockPhysicsArea new.
	self assert: #(create follow) equals: self pushedCalls.
]

{
	#category : #'tests - events',
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRPhysicsAreaTest >> testAreasNoticeBodies [

	| area body |
	area := self addAreaTo: world.
	body := self addBody.
	self startContactOf: area with: body.
	self assert: {body} equals: area overlappingBodies.
	self endContactOf: area with: body.
	self assert: #() equals: area overlappingBodies.
	self assert: {#bodyEntered -> body. #bodyExited -> body} equals: area events asArray.
	self assert: body collisions isEmpty.
]

{
	#category : #'tests - following',
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:56'
}
SRPhysicsAreaTest >> testAreasWaitForABodyWithoutShapes [

	| body |
	body := SRPhysicsBody new.
	world addChild: body.
	self addAreaTo: body.
	body addChild: SRPhysicsShapeBox new.
	self assert: #(create) equals: self pushedCalls.
	self assert: #(pose follow) equals: self pushedCalls.
	self assert: #() equals: self pushedCalls.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsAreaTest >> testDependentsLearnAboutBodies [

	| area body |
	area := self addAreaTo: world.
	body := self addBody.
	{area. body} do: [:each | each addDependent: self].
	self startContactOf: area with: body.
	self endContactOf: area with: body.
	self assert: {#collisionStarted -> body. #collisionEnded -> body} equals: (notifications collect: [:each | each key -> each value other]) asArray.
]

{
	#category : #'tests - following',
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:31'
}
SRPhysicsAreaTest >> testFreeAreasDoNotFollow [

	world addChild: SRMockPhysicsArea new.
	self assert: #(create) equals: self pushedCalls.
]

{
	#category : #'tests - following',
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRPhysicsAreaTest >> testMovedAreasChangeTheirBody [

	| body area |
	body := self addBody.
	area := self addAreaTo: body.
	area remove.
	world addChild: area.
	self deny: (self pushedCalls includes: #follow).
	self assert: area followedBody isNil.
	body beKinematic.
	self assert: #(create destroy) equals: self pushedCalls sorted.
]

{
	#category : #'tests - events',
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRPhysicsAreaTest >> testNoticingAreasIsOptional [

	| area other |
	area := self addAreaTo: world.
	other := self addAreaTo: world.
	area collisionMask: SRPhysicsLayers area.
	self startContactOf: area with: other.
	self assert: {#areaEntered -> other} equals: area events asArray.
	self assert: {other} equals: area overlappingAreas.
	self assert: other events isEmpty.
	self assert: #() equals: other overlappingAreas.
]

{
	#category : #'tests - layers',
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRPhysicsAreaTest >> testOnlyTheMaskOfAnAreaMatters [

	| area body |
	area := SRPhysicsArea new collisionMask: 2r100; yourself.
	body := SRPhysicsBody new collisionMask: 0; yourself.
	self deny: (area collidesWith: body).
	body collisionLayers: 2r100.
	self assert: (area collidesWith: body).
	self assert: (body collidesWith: area).
]

{
	#category : #'tests - following',
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRPhysicsAreaTest >> testPulledBodiesDoNotPushTheirAreas [

	| body area |
	body := self addBody.
	area := self addAreaTo: body.
	library move: body to: 1 @ 0 @ 0.
	simulation pull.
	self assert: 1 @ 0 @ 0 equals: area globalTranslation.
	self assert: #() equals: self pushedCalls.
]

{
	#category : #'tests - layers',
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRPhysicsAreaTest >> testStaticBodiesNeedTheStaticLayer [

	| area |
	area := SRPhysicsArea new.
	self deny: (area collidesWith: SRPhysicsBody static).
	area collisionMask: SRPhysicsLayers static.
	self assert: (area collidesWith: SRPhysicsBody static).
	self deny: (area collidesWith: SRPhysicsBody new).
]

{
	#category : #'tests - following',
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRPhysicsAreaTest >> testThePoseIsRelativeToTheBody [

	| body area pose |
	body := self addBody.
	area := self addAreaTo: body.
	body
		translation: 5 @ 0 @ 0;
		rotation: (Quaternion angle: 90 axis: Vector3 up).
	area translation: 1 @ 2 @ 3.
	area follow: area nearestBody.
	pose := area physicsPose.
	self assert: ((Vector3 x: pose first y: pose second z: pose third) - (1 @ 2 @ 3)) length < 1.0e-5.
	self assert: pose last abs > 0.99999.
]
