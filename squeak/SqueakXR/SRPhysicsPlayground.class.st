"
A demo: a tower of cubes, a rotating paddle that highlights what is near it, a fan, a jumping ball, and other balls. All balls mark where they hit something.
"
Class {
	#name : #SRPhysicsPlayground,
	#superclass : #SRObject,
	#instVars : [
		'paddle',
		'jumper'
	],
	#category : #'SqueakXR-Objects-Examples',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #building,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:56'
}
SRPhysicsPlayground >> ballOfSize: aNumber color: aColor [

	^ SRPhysicsBody new
		addChild: (SRPhysicsShapeSphere new radius: aNumber / 2; yourself);
		addChild: (SRSphere new scale: aNumber asVector3; color: aColor; yourself);
		addDependent: self;
		yourself
]

{
	#category : #building,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:56'
}
SRPhysicsPlayground >> boxOfSize: aVector3 color: aColor [

	^ SRPhysicsBody new
		addChild: (SRPhysicsShapeBox new size: aVector3; yourself);
		addChild: (SRCube new scale: aVector3; color: aColor; yourself);
		yourself
]

{ #category : #initializing }
SRPhysicsPlayground >> createBalls [

	-2 to: 2 do: [:index |
		self addChild: ((self ballOfSize: 12cm color: Color orange)
			translation: index * 30cm @ (1.5m + (index * 20cm)) @ 50cm;
			yourself)].
]

{
	#category : #initializing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRPhysicsPlayground >> createFan [

	self addChild: (SRPhysicsFan new translation: 1.4m @ 1cm @ -1m; yourself).
	#(-1 1) do: [:side |
		self addChild: ((self ballOfSize: 12cm color: Color cyan)
			translation: 1.4m + (side * 12cm) @ (1m + (side * 20cm)) @ -1m;
			yourself)].
]

{ #category : #initializing }
SRPhysicsPlayground >> createFloor [

	self addChild: ((self boxOfSize: 4m @ 10cm @ 4m color: Color gray)
		beStatic;
		translation: 0 @ -5cm @ 0;
		yourself).
]

{
	#category : #initializing,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:27'
}
SRPhysicsPlayground >> createJumper [

	jumper := (self ballOfSize: 12cm color: Color magenta)
		translation: -1.4m @ 50cm @ -1m;
		yourself.
	self addChild: jumper.
]

{
	#category : #initializing,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:56'
}
SRPhysicsPlayground >> createPaddle [

	paddle := (self boxOfSize: 1.6m @ 10cm @ 5cm color: Color blue)
		beKinematic;
		addChild: (SRPhysicsHighlighter new
			addChild: (SRPhysicsShapeBox new size: 1.8m @ 30cm @ 40cm; yourself);
			yourself);
		translation: 0 @ 6cm @ 50cm;
		yourself.
	self addChild: paddle.
]

{ #category : #initializing }
SRPhysicsPlayground >> createTower [

	1 to: 8 do: [:level |
		self addChild: ((self boxOfSize: 15cm asVector3 color: (Color h: level * 40 s: 0.7 v: 0.9))
			translation: 0 @ (level - 0.5 * 15cm) @ -1m;
			yourself)].
]

{
	#category : #initializing,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:27'
}
SRPhysicsPlayground >> initialize [

	super initialize.
	self
		createFloor;
		createTower;
		createBalls;
		createPaddle;
		createFan;
		createJumper.
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:27'
}
SRPhysicsPlayground >> showImpact: aCollisionEvent [

	self world addChild: (SRPhysicsImpact for: aCollisionEvent).
	aCollisionEvent object == jumper ifTrue: [
		jumper linearVelocity: aCollisionEvent normal * 3.5].
]

{ #category : #stepping }
SRPhysicsPlayground >> step: deltaTime [

	paddle rotation: (Quaternion angle: 60 * deltaTime axis: Vector3 up) * paddle rotation.
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:27'
}
SRPhysicsPlayground >> update: anAspect with: anObject [

	anAspect = #collisionStarted ifTrue: [self showImpact: anObject].
]
