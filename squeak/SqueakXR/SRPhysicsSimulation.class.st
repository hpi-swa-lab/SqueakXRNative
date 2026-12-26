"
Connects the physics bodies of a world to the native simulation.
"
Class {
	#name : #SRPhysicsSimulation,
	#superclass : #Object,
	#instVars : [
		'bodies',
		'bodiesById',
		'changedBodies',
		'collisions',
		'deltaTime',
		'destroyedBodies',
		'eventBuffer',
		'gravity',
		'idBuffer',
		'isGravityChanged',
		'isRunning',
		'library',
		'poseBuffer',
		'removedIds',
		'savedVelocities',
		'contacts',
		'hasLostContacts',
		'changes',
		'contactBuffer'
	],
	#category : #'SqueakXR-Physics',
	#'squeak_changestamp' : '<historical>'
}

{ #category : #constants }
SRPhysicsSimulation class >> defaultGravity [

	^ 0 @ -9.81 @ 0
]

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsSimulation class >> defaultQueryMask [

	^ SRPhysicsLayers all bitClear: SRPhysicsLayers area
]

{ #category : #constants }
SRPhysicsSimulation class >> eventCapacity [

	^ 64
]

{ #category : #constants }
SRPhysicsSimulation class >> stepRate [

	^ 120
]

{
	#category : #bodies,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:56'
}
SRPhysicsSimulation >> addBody: aBody [

	bodies add: aBody.
	aBody allAspectsChanged.
]

{
	#category : #pushing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 23:02'
}
SRPhysicsSimulation >> addGravity [

	isGravityChanged ifFalse: [^ self].
	changes addGravity: gravity.
	isGravityChanged := false.
]

{
	#category : #pushing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 23:02'
}
SRPhysicsSimulation >> addRemovals [

	[removedIds isEmpty] whileFalse: [ | id |
		id := removedIds removeLast.
		destroyedBodies at: id put: (bodiesById removeKey: id).
		changes addDestructionOf: id].
]

{ #category : #accessing }
SRPhysicsSimulation >> bodies [

	^ bodies copy
]

{ #category : #queries }
SRPhysicsSimulation >> bodiesOverlapping: aShape [

	^ self bodiesOverlapping: aShape mask: self class defaultQueryMask
]

{ #category : #queries }
SRPhysicsSimulation >> bodiesOverlapping: aShape mask: anInteger [

	| count encoded ids |
	isRunning ifFalse: [^ #()].
	encoded := aShape encodedIn: aShape parentGlobalTransform.
	self pushChanges.
	ids := WordArray new: (bodiesById size max: 1).
	count := library overlap: encoded mask: anInteger capacity: ids size into: ids.
	count < 0 ifTrue: [self error: 'The shape has no valid size'].
	^ (ids first: count) asArray collect: [:id | bodiesById at: id]
]

{
	#category : #bodies,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:56'
}
SRPhysicsSimulation >> bodyChanged: aBody [

	(bodies includes: aBody) ifTrue: [changedBodies add: aBody].
]

{ #category : #pulling }
SRPhysicsSimulation >> bodyWithId: anInteger [

	^ bodiesById at: anInteger ifAbsent: [destroyedBodies at: anInteger ifAbsent: [nil]]
]

{
	#category : #pushing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:41'
}
SRPhysicsSimulation >> collectChangesOf: aBody [

	| aspects |
	aspects := aBody takeChangedAspects.
	aBody assertValidParent.
	aBody shapes isEmpty ifTrue: [
		aBody takeMotion.
		^ self destroy: aBody].
	changes add: aspects of: aBody.
	(aspects includes: #shapes) ifTrue: [aBody rememberScale].
]

{
	#category : #contacts,
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 17:03'
}
SRPhysicsSimulation >> contactsDo: aBlock [

	contacts copy keysAndValuesDo: [:body :others |
		others copy do: [:other | aBlock value: body value: other]].
]

{
	#category : #contacts,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsSimulation >> contactsOf: anSRPhysicsObject [

	^ (contacts at: anSRPhysicsObject ifAbsent: [#()]) asArray
]

{ #category : #accessing }
SRPhysicsSimulation >> deltaTime: aNumber [

	deltaTime := aNumber.
]

{
	#category : #bodies,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:44'
}
SRPhysicsSimulation >> destroy: aBody [

	savedVelocities removeKey: aBody ifAbsent: [].
	aBody nativeId ifNotNil: [:id |
		removedIds add: id.
		aBody nativeId: nil].
]

{ #category : #pulling }
SRPhysicsSimulation >> dispatchCollisions [

	[collisions isEmpty] whileFalse: [ | collision |
		collision := collisions removeFirst.
		collision receiver simulation == self ifTrue: [collision value]].
]

{ #category : #private }
SRPhysicsSimulation >> encodeLinear: linearVector3 angular: angularVector3 [

	^ (linearVector3 as: FloatArray) , (angularVector3 as: FloatArray)
]

{
	#category : #contacts,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsSimulation >> endContactOf: aBody with: anotherBody [

	contacts at: aBody ifPresent: [:others |
		others remove: anotherBody ifAbsent: [].
		others isEmpty ifTrue: [contacts removeKey: aBody]].
	self queue: #contactEnded: event: (SRPhysicsCollisionEvent object: aBody other: anotherBody).
]

{ #category : #private }
SRPhysicsSimulation >> ensurePoseCapacity: anInteger [

	(idBuffer notNil and: [idBuffer size >= anInteger]) ifTrue: [^ self].
	idBuffer := WordArray new: anInteger * 2.
	poseBuffer := FloatArray new: idBuffer size * 7.
]

{
	#category : #initializing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:41'
}
SRPhysicsSimulation >> forgetSimulation [

	bodies do: [:each | each nativeId: nil].
	bodiesById := Dictionary new.
	destroyedBodies := Dictionary new.
	removedIds := OrderedCollection new.
	changes := SRPhysicsChanges new.
]

{ #category : #accessing }
SRPhysicsSimulation >> gravity [

	^ gravity
]

{ #category : #accessing }
SRPhysicsSimulation >> gravity: aVector3 [

	gravity := aVector3.
	isGravityChanged := true.
]

{
	#category : #pushing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:41'
}
SRPhysicsSimulation >> hasChanges [

	^ isGravityChanged or: [changedBodies notEmpty or: [removedIds notEmpty or: [changes isEmpty not]]]
]

{
	#category : #initializing,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsSimulation >> initialize [

	super initialize.
	bodies := IdentitySet new.
	changedBodies := OrderedCollection new.
	collisions := OrderedCollection new.
	contacts := IdentityDictionary new.
	hasLostContacts := false.
	savedVelocities := IdentityDictionary new.
	library := SRPhysicsLibrary new.
	gravity := self class defaultGravity.
	isGravityChanged := true.
	deltaTime := 0.
	isRunning := false.
	eventBuffer := WordArray new: self class eventCapacity * 3.
	contactBuffer := FloatArray new: self class eventCapacity * 6.
	self ensurePoseCapacity: 64.
	self forgetSimulation.
]

{ #category : #accessing }
SRPhysicsSimulation >> isRunning [

	^ isRunning
]

{ #category : #accessing }
SRPhysicsSimulation >> library: aLibrary [

	library := aLibrary.
]

{
	#category : #lifecycle,
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 16:57'
}
SRPhysicsSimulation >> processRestarted [

	isRunning := false.
	self forgetSimulation.
]

{ #category : #pulling }
SRPhysicsSimulation >> pull [

	isRunning ifFalse: [^ self].
	self pullPoses; pullCollisions.
]

{
	#category : #pulling,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsSimulation >> pullCollisions [

	| capacity count |
	capacity := self class eventCapacity.
	[count := library fetchEvents: capacity into: eventBuffer contacts: contactBuffer.
	1 to: count do: [:index | self queueCollisionAt: index - 1].
	count = capacity] whileTrue.
	destroyedBodies isEmpty ifFalse: [destroyedBodies := Dictionary new].
]

{ #category : #pulling }
SRPhysicsSimulation >> pullPoseOf: aBody at: offset [

	aBody
		pullPosition: (self vectorIn: poseBuffer at: offset)
		rotation: (Quaternion
			a: (poseBuffer at: offset + 7)
			b: (poseBuffer at: offset + 4)
			c: (poseBuffer at: offset + 5)
			d: (poseBuffer at: offset + 6)).
]

{ #category : #pulling }
SRPhysicsSimulation >> pullPoses [

	| count |
	self ensurePoseCapacity: bodiesById size.
	count := library fetchPoses: idBuffer size ids: idBuffer poses: poseBuffer.
	1 to: count do: [:index |
		bodiesById at: (idBuffer at: index) ifPresent: [:body |
			body isSimulated ifTrue: [self pullPoseOf: body at: index - 1 * 7]]].
]

{
	#category : #pushing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:44'
}
SRPhysicsSimulation >> pushChanges [

	(isRunning and: [self hasChanges]) ifFalse: [^ self].
	[changedBodies isEmpty] whileFalse: [self collectChangesOf: changedBodies removeFirst].
	self sendChanges.
]

{
	#category : #contacts,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsSimulation >> queue: aSelector event: anEvent [

	collisions add: (MessageSend receiver: anEvent object selector: aSelector argument: anEvent).
]

{
	#category : #pulling,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsSimulation >> queueCollisionAt: index [

	| first second |
	first := self bodyWithId: (eventBuffer at: index * 3 + 2).
	second := self bodyWithId: (eventBuffer at: index * 3 + 3).
	(first isNil or: [second isNil]) ifTrue: [^ self].
	(eventBuffer at: index * 3 + 1) = 1
		ifTrue: [self startContactOf: first with: second at: index]
		ifFalse: [self endContactOf: first with: second; endContactOf: second with: first].
]

{ #category : #queries }
SRPhysicsSimulation >> raycast: aRay maxDistance: aNumber [

	^ self raycast: aRay maxDistance: aNumber mask: self class defaultQueryMask
]

{ #category : #queries }
SRPhysicsSimulation >> raycast: aRay maxDistance: aNumber mask: anInteger [

	| hit id |
	isRunning ifFalse: [^ nil].
	self pushChanges.
	hit := FloatArray new: 7.
	id := library
		raycast: (self encodeLinear: aRay origin angular: aRay forward * aNumber)
		mask: anInteger
		into: hit.
	^ bodiesById at: id ifPresent: [:body |
		SRPhysicsRayHit
			body: body
			point: (self vectorIn: hit at: 0)
			normal: (self vectorIn: hit at: 3)
			distance: hit last * aNumber]
]

{ #category : #pushing }
SRPhysicsSimulation >> register: aBody withId: anId [

	aBody nativeId: anId.
	bodiesById at: anId put: aBody.
]

{
	#category : #bodies,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:56'
}
SRPhysicsSimulation >> removeBody: aBody [

	self destroy: aBody.
	bodies remove: aBody ifAbsent: [].
	changedBodies remove: aBody ifAbsent: [].
]

{
	#category : #contacts,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:41'
}
SRPhysicsSimulation >> restoreContacts [

	hasLostContacts ifFalse: [^ self].
	hasLostContacts := false.
	self contactsDo: [:body :other |
		((changes includes: body) and: [changes includes: other])
			ifTrue: [changes addContactOf: body with: other]
			ifFalse: [self endContactOf: body with: other]].
]

{
	#category : #velocity,
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 16:57'
}
SRPhysicsSimulation >> restoreVelocities [

	savedVelocities keysAndValuesDo: [:body :velocities |
		body restoreLinearVelocity: velocities first angularVelocity: velocities second].
	savedVelocities := IdentityDictionary new.
]

{
	#category : #velocity,
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 16:57'
}
SRPhysicsSimulation >> saveVelocities [

	| moving |
	isRunning ifFalse: [^ self].
	moving := (bodies select: [:each | each isDynamic and: [each isSimulated]]) asArray.
	savedVelocities := IdentityDictionary new.
	moving with: (self velocitiesOf: moving) do: [:body :velocities |
		savedVelocities at: body put: velocities].
]

{
	#category : #pushing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:41'
}
SRPhysicsSimulation >> send: someChanges [

	| refused |
	someChanges isEmpty ifTrue: [^ self].
	someChanges sendTo: library deltaTime: deltaTime.
	refused := OrderedCollection new.
	someChanges bodiesAndIdsDo: [:body :id |
		id = SRPhysicsLibrary invalidBody
			ifTrue: [refused add: body]
			ifFalse: [self register: body withId: id]].
	refused ifNotEmpty: [self error: 'Physics refused ' , refused asArray printString].
]

{
	#category : #pushing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 23:02'
}
SRPhysicsSimulation >> sendChanges [

	| collected |
	self addGravity; addRemovals; restoreContacts.
	collected := changes.
	changes := SRPhysicsChanges new.
	self send: collected.
]

{
	#category : #lifecycle,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:41'
}
SRPhysicsSimulation >> start [

	self forgetSimulation.
	library startStepRate: self class stepRate.
	isRunning := true.
	isGravityChanged := true.
	hasLostContacts := true.
	changedBodies := OrderedCollection new.
	bodies do: [:each | each allAspectsChanged].
	self restoreVelocities.
]

{
	#category : #contacts,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsSimulation >> startContact: anEvent [

	(contacts at: anEvent object ifAbsentPut: [IdentitySet new]) add: anEvent other.
	self queue: #contactStarted: event: anEvent.
]

{
	#category : #contacts,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsSimulation >> startContactOf: aBody with: anotherBody at: index [

	| point normal |
	point := self vectorIn: contactBuffer at: index * 6.
	normal := self vectorIn: contactBuffer at: index * 6 + 3.
	self
		startContact: (SRPhysicsCollisionEvent object: aBody other: anotherBody point: point normal: normal negated);
		startContact: (SRPhysicsCollisionEvent object: anotherBody other: aBody point: point normal: normal).
]

{
	#category : #lifecycle,
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 16:57'
}
SRPhysicsSimulation >> stop [

	isRunning ifFalse: [^ self].
	self saveVelocities.
	isRunning := false.
	library stop.
	self forgetSimulation.
]

{ #category : #private }
SRPhysicsSimulation >> vectorIn: aFloatArray at: offset [

	^ Vector3
		x: (aFloatArray at: offset + 1)
		y: (aFloatArray at: offset + 2)
		z: (aFloatArray at: offset + 3)
]

{
	#category : #velocity,
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 16:57'
}
SRPhysicsSimulation >> velocitiesOf: someBodies [

	| encoded |
	encoded := FloatArray new: someBodies size * 6.
	library
		getVelocities: someBodies size
		of: ((someBodies collect: [:each | each nativeId]) as: WordArray)
		into: encoded.
	^ (1 to: someBodies size) collect: [:index | | offset |
		offset := index - 1 * 6.
		{self vectorIn: encoded at: offset. self vectorIn: encoded at: offset + 3}]
]
