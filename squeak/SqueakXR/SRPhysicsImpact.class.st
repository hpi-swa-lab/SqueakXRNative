"
Shows the point and normal of a collision for a moment.
"
Class {
	#name : #SRPhysicsImpact,
	#superclass : #SRObject,
	#instVars : [
		'timeRemaining'
	],
	#category : #'SqueakXR-Objects-Examples',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:26'
}
SRPhysicsImpact class >> duration [

	^ 0.8
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:26'
}
SRPhysicsImpact class >> for: aCollisionEvent [

	^ self new
		pointAlong: aCollisionEvent normal;
		translation: aCollisionEvent point;
		yourself
]

{
	#category : #initializing,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:26'
}
SRPhysicsImpact >> initialize [

	super initialize.
	timeRemaining := self class duration.
	self addChild: (SRSphere new scale: 3cm asVector3; color: Color magenta; ignoreCollision: true; yourself).
]

{
	#category : #building,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:26'
}
SRPhysicsImpact >> pointAlong: aVector3 [

	self addChild: (SRCube color: Color magenta from: Vector3 zero to: aVector3 * 15cm thickness: 1cm).
]

{
	#category : #stepping,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:26'
}
SRPhysicsImpact >> step: deltaTime [

	timeRemaining := timeRemaining - deltaTime.
	timeRemaining > 0
		ifTrue: [self scale: (timeRemaining / self class duration) asVector3]
		ifFalse: [self remove].
]
