"
Provides a world with a simulated physics library.
"
Class {
	#name : #SRPhysicsTestCase,
	#superclass : #TestCase,
	#instVars : [
		'library',
		'simulation',
		'world',
		'notifications'
	],
	#category : #'SqueakXR-Tests-Physics',
	#'squeak_changestamp' : '<historical>'
}

{ #category : #testing }
SRPhysicsTestCase class >> isAbstract [

	^ self name = #SRPhysicsTestCase
]

{ #category : #helpers }
SRPhysicsTestCase >> addBody [

	^ self addBodyTo: world
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:31'
}
SRPhysicsTestCase >> addBodyTo: anSRObject [

	| body |
	body := SRMockPhysicsBody new.
	anSRObject addChild: body.
	simulation pushChanges.
	library takeCalls.
	^ body
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 16:57'
}
SRPhysicsTestCase >> addMovingBody [

	| body |
	body := self addBody.
	library setVelocityOf: body linear: 1 @ 2 @ 3 angular: 4 @ 5 @ 6.
	^ body
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 17:03'
}
SRPhysicsTestCase >> addTouchingBodies [

	| touching |
	touching := {self addBody. self addBody}.
	library startContactOf: touching first with: touching second.
	simulation pull; dispatchCollisions.
	^ touching
]

{ #category : #helpers }
SRPhysicsTestCase >> pushedCalls [

	simulation pushChanges.
	^ library takeCalls
]

{
	#category : #running,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:31'
}
SRPhysicsTestCase >> setUp [

	super setUp.
	notifications := OrderedCollection new.
	world := SRWorld new.
	library := SRMockPhysicsLibrary new.
	simulation := world physicsSimulation.
	simulation library: library; start; pushChanges.
	library takeCalls.
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsTestCase >> update: anAspect with: anObject [

	notifications add: anAspect -> anObject.
]
