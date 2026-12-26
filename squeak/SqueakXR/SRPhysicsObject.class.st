"
Something that Jolt simulates, shaped by its SRPhysicsShape children.
"
Class {
	#name : #SRPhysicsObject,
	#superclass : #SRObject,
	#instVars : [
		'changedAspects',
		'collisionMask',
		'nativeId',
		'simulatedScale'
	],
	#category : #'SqueakXR-Physics',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject class >> creationAspects [

	^ #(layers transform shapes)
]

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject class >> scaleTolerance [

	^ 1.0e-4
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:56'
}
SRPhysicsObject >> allAspectsChanged [

	changedAspects addAll: self class creationAspects.
	self simulation bodyChanged: self.
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:56'
}
SRPhysicsObject >> aspectChanged: aSymbol [

	| wasUnchanged |
	wasUnchanged := changedAspects isEmpty.
	changedAspects add: aSymbol.
	wasUnchanged ifTrue: [
		self simulation ifNotNil: [:aSimulation | aSimulation bodyChanged: self]].
]

{
	#category : #layers,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> assertLayerBits: anInteger [

	(anInteger between: 0 and: SRPhysicsLayers all) ifFalse: [self error: 'Layers and masks have 32 bits'].
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> assertValidParent [
]

{
	#category : #layers,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> collidesWith: anSRPhysicsObject [

	^ (self looksFor: anSRPhysicsObject) and: [anSRPhysicsObject looksFor: self]
]

{
	#category : #layers,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> collisionLayers [

	^ self subclassResponsibility
]

{
	#category : #layers,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> collisionMask [

	^ collisionMask
]

{
	#category : #layers,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> collisionMask: anInteger [

	self assertLayerBits: anInteger.
	collisionMask := anInteger.
	self aspectChanged: #layers.
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsObject >> contactEnded: anEvent [

	(self noticesContactWith: anEvent other) ifFalse: [^ self].
	self handleContactEnded: anEvent other.
	self changed: #collisionEnded with: anEvent.
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsObject >> contactStarted: anEvent [

	(self noticesContactWith: anEvent other) ifFalse: [^ self].
	self handleContactStarted: anEvent other.
	self changed: #collisionStarted with: anEvent.
]

{
	#category : #shapes,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> encodedShapes [

	| scaling |
	self globalTransform isRigidlyScaled ifFalse: [
		self error: 'The scale of a physics body must not be zero, mirrored or skewed by a rotated ancestor'].
	scaling := Matrix4x4 withScale: self globalScale.
	^ (self shapes collect: [:each | each encodedIn: scaling]) asArray
]

{
	#category : #gizmos,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> gizmoColor [

	^ self subclassResponsibility
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsObject >> handleContactEnded: anSRPhysicsObject [

	self subclassResponsibility.
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsObject >> handleContactStarted: anSRPhysicsObject [

	self subclassResponsibility.
]

{
	#category : #initializing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> initialize [

	super initialize.
	collisionMask := SRPhysicsLayers unreserved.
	changedAspects := IdentitySet new.
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> isDynamic [

	^ false
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> isFollowing [

	^ false
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> isPhysicsArea [

	^ false
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> isPhysicsObject [

	^ true
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> isSimulated [

	^ nativeId notNil
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> isStatic [

	^ false
]

{
	#category : #layers,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> looksFor: anSRPhysicsObject [

	^ (self collisionMask anyMask: anSRPhysicsObject collisionLayers)
		and: [anSRPhysicsObject isStatic not or: [self collisionMask anyMask: SRPhysicsLayers static]]
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> motionCode [

	^ self subclassResponsibility
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> nativeId [

	^ nativeId
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> nativeId: anInteger [

	nativeId := anInteger.
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> needsNewScaleFor: aspects [

	^ (aspects includes: #transform) and: [
		simulatedScale isNil or: [
			(self globalScale - simulatedScale) length > (simulatedScale length * self class scaleTolerance)]]
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsObject >> noticesContactWith: anSRPhysicsObject [

	^ self subclassResponsibility
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:56'
}
SRPhysicsObject >> onWorldChanged: oldWorld [

	oldWorld ifNotNil: [oldWorld physicsSimulation removeBody: self].
	self world ifNotNil: [:newWorld |
		self assertValidParent.
		newWorld physicsSimulation addBody: self].
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> physicsPose [

	^ self globalTransform physicsPose
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> rememberScale [

	simulatedScale := self globalScale.
]

{
	#category : #shapes,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> shapes [

	^ self children select: [:each | each isPhysicsShape]
]

{
	#category : #shapes,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> shapesChanged [

	self aspectChanged: #shapes.
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:55'
}
SRPhysicsObject >> simulation [

	^ self world ifNotNil: [:world | world physicsSimulation]
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> takeChangedAspects [

	| aspects |
	aspects := changedAspects.
	changedAspects := IdentitySet new.
	self isSimulated ifFalse: [^ aspects addAll: self class creationAspects; yourself].
	(self needsNewScaleFor: aspects) ifTrue: [aspects add: #shapes].
	^ aspects
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsObject >> takeMotion [

	^ #(nil nil nil)
]
