"
Blows the bodies above it upwards.
"
Class {
	#name : #SRPhysicsFan,
	#superclass : #SRPhysicsArea,
	#category : #'SqueakXR-Objects-Examples',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRPhysicsFan >> acceleration [

	^ Vector3 up * 15
]

{
	#category : #initializing,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:56'
}
SRPhysicsFan >> initialize [

	super initialize.
	self
		addChild: (SRPhysicsShapeBox new size: 60cm @ 1m @ 60cm; translation: 0 @ 50cm @ 0; yourself);
		addChild: (SRCube new scale: 60cm @ 1cm @ 60cm; color: Color cyan; yourself).
]

{
	#category : #stepping,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRPhysicsFan >> step: deltaTime [

	self overlappingBodies do: [:each |
		each linearVelocity: each linearVelocity + (self acceleration * deltaTime)].
]
