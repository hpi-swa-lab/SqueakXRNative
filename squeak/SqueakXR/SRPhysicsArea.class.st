"
Notices bodies in its shapes without touching them. Follows the body that contains it.
"
Class {
	#name : #SRPhysicsArea,
	#superclass : #SRPhysicsObject,
	#instVars : [
		'followedBody',
		'isFollowing'
	],
	#category : #'SqueakXR-Physics',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #layers,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> collisionLayers [

	^ SRPhysicsLayers area
]

{
	#category : #following,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> follow: anSRPhysicsBody [

	followedBody == anSRPhysicsBody ifFalse: [
		followedBody ifNotNil: [followedBody removeArea: self].
		followedBody := anSRPhysicsBody.
		followedBody ifNotNil: [followedBody addArea: self]].
	isFollowing := followedBody notNil and: [followedBody shapes notEmpty].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> followedBody [

	^ followedBody
]

{
	#category : #following,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> followedBodyChanged [

	(isFollowing and: [followedBody isSimulated]) ifFalse: [self aspectChanged: #transform].
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> followedPose [

	| inverseRotation offset |
	inverseRotation := followedBody globalRotation inverse.
	offset := inverseRotation rotateVector: self globalTranslation - followedBody globalTranslation.
	^ ((Matrix4x4 withOffset: offset) * (inverseRotation * self globalRotation) asMatrix4x4) physicsPose
]

{
	#category : #gizmos,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> gizmoColor [

	^ Color cyan
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsArea >> handleContactEnded: anSRPhysicsObject [

	anSRPhysicsObject isPhysicsArea
		ifTrue: [self onAreaExited: anSRPhysicsObject]
		ifFalse: [self onBodyExited: anSRPhysicsObject].
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsArea >> handleContactStarted: anSRPhysicsObject [

	anSRPhysicsObject isPhysicsArea
		ifTrue: [self onAreaEntered: anSRPhysicsObject]
		ifFalse: [self onBodyEntered: anSRPhysicsObject].
]

{
	#category : #initializing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> initialize [

	super initialize.
	isFollowing := false.
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> isFollowing [

	^ isFollowing
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> isPhysicsArea [

	^ true
]

{
	#category : #layers,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> looksForAreas [

	^ self collisionMask anyMask: SRPhysicsLayers area
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> motionCode [

	^ 3
]

{
	#category : #following,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> nearestBody [

	^ self ancestorChain allButFirst detect: [:each | each isPhysicsBody] ifNone: [nil]
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsArea >> noticesContactWith: anSRPhysicsObject [

	^ anSRPhysicsObject isPhysicsArea not or: [self looksForAreas]
]

{
	#category : #'transforms - internal',
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> notifyTransformChanged [

	super notifyTransformChanged.
	(followedBody notNil and: [followedBody isPulling]) ifFalse: [self aspectChanged: #transform].
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> onAreaEntered: anSRPhysicsArea [
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> onAreaExited: anSRPhysicsArea [
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> onBodyEntered: anSRPhysicsBody [
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> onBodyExited: anSRPhysicsBody [
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> onWorldChanged: oldWorld [

	super onWorldChanged: oldWorld.
	self world ifNil: [self follow: nil].
]

{
	#category : #private,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:56'
}
SRPhysicsArea >> overlapping [

	^ self simulation
		ifNil: [#()]
		ifNotNil: [:aSimulation | aSimulation contactsOf: self]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> overlappingAreas [

	^ self looksForAreas
		ifTrue: [self overlapping select: [:each | each isPhysicsArea]]
		ifFalse: [#()]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> overlappingBodies [

	^ self overlapping reject: [:each | each isPhysicsArea]
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> physicsPose [

	^ isFollowing
		ifTrue: [self followedPose]
		ifFalse: [super physicsPose]
]

{
	#category : #following,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> stopFollowing [

	isFollowing := false.
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsArea >> takeChangedAspects [

	self follow: self nearestBody.
	^ super takeChangedAspects
]
