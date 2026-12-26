"
Records its collisions.
"
Class {
	#name : #SRMockPhysicsBody,
	#superclass : #SRPhysicsBody,
	#instVars : [
		'collisions',
		'failsOnCollision'
	],
	#category : #'SqueakXR-Tests-Physics',
	#'squeak_changestamp' : '<historical>'
}

{ #category : #accessing }
SRMockPhysicsBody >> collisions [

	^ collisions
]

{ #category : #accessing }
SRMockPhysicsBody >> failOnCollision [

	failsOnCollision := true.
]

{
	#category : #initializing,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:56'
}
SRMockPhysicsBody >> initialize [

	super initialize.
	collisions := OrderedCollection new.
	failsOnCollision := false.
	self addChild: SRPhysicsShapeBox new.
]

{ #category : #events }
SRMockPhysicsBody >> onCollisionEnded: aBody [

	collisions add: #ended -> aBody.
]

{ #category : #events }
SRMockPhysicsBody >> onCollisionStarted: aBody [

	failsOnCollision ifTrue: [self error: 'collision'].
	collisions add: #started -> aBody.
]
