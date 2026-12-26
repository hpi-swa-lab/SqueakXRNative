"
The encoded changes of one push to the native simulation.
"
Class {
	#name : #SRPhysicsChanges,
	#superclass : #Object,
	#instVars : [
		'bodies',
		'records',
		'values',
		'followers',
		'indices'
	],
	#category : #'SqueakXR-Physics',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #flags,
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 17:03'
}
SRPhysicsChanges class >> contactFlag [

	^ 512
]

{ #category : #flags }
SRPhysicsChanges class >> createFlag [

	^ 2
]

{ #category : #flags }
SRPhysicsChanges class >> destroyFlag [

	^ 1
]

{
	#category : #flags,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsChanges class >> followFlag [

	^ 1024
]

{ #category : #flags }
SRPhysicsChanges class >> gravityFlag [

	^ 8
]

{ #category : #flags }
SRPhysicsChanges class >> layersFlag [

	^ 4
]

{ #category : #flags }
SRPhysicsChanges class >> motionFlags [
	"Linear velocity, angular velocity and impulse"

	^ #(32 64 128)
]

{ #category : #flags }
SRPhysicsChanges class >> poseFlag [

	^ 16
]

{ #category : #constants }
SRPhysicsChanges class >> recordSize [

	^ 6
]

{ #category : #flags }
SRPhysicsChanges class >> shapesFlag [

	^ 256
]

{
	#category : #adding,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:43'
}
SRPhysicsChanges >> add: aspects of: aBody [

	| flags shapes |
	shapes := (aspects includes: #shapes)
		ifTrue: [aBody encodedShapes]
		ifFalse: [#()].
	flags := aBody isSimulated ifTrue: [0] ifFalse: [self class createFlag].
	(aspects includes: #layers) ifTrue: [flags := flags bitOr: self class layersFlag].
	(aspects includes: #transform) ifTrue: [flags := flags bitOr: (self putPoseOf: aBody)].
	flags := flags bitOr: (self putMotionOf: aBody).
	flags := flags bitOr: (self putShapes: shapes).
	self addRecordWith: flags for: aBody shapeCount: shapes size.
]

{
	#category : #adding,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:41'
}
SRPhysicsChanges >> addContactOf: aBody with: anotherBody [

	self addRecordWith: self class contactFlag of: aBody with: anotherBody.
]

{
	#category : #adding,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:43'
}
SRPhysicsChanges >> addDestructionOf: anId [

	self addRecordWith: self class destroyFlag id: anId.
]

{
	#category : #private,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:41'
}
SRPhysicsChanges >> addFollowers [

	followers do: [:each |
		self addReferenceTo: each followedBody.
		(self includes: each followedBody)
			ifTrue: [self addRecordWith: self class followFlag of: each with: each followedBody]
			ifFalse: [each stopFollowing]].
]

{
	#category : #adding,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:43'
}
SRPhysicsChanges >> addGravity: aVector3 [

	self
		putVector: aVector3;
		addRecordWith: self class gravityFlag id: SRPhysicsLibrary invalidBody.
]

{
	#category : #private,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:43'
}
SRPhysicsChanges >> addRecordWith: flags for: aBody shapeCount: anInteger [

	indices at: aBody put: bodies size.
	bodies add: aBody.
	records addAll: {
		flags.
		aBody nativeId ifNil: [SRPhysicsLibrary invalidBody].
		aBody motionCode.
		aBody collisionLayers.
		aBody collisionMask.
		anInteger}.
]

{
	#category : #private,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:43'
}
SRPhysicsChanges >> addRecordWith: flags id: anId [

	bodies add: nil.
	records addAll: {flags. anId. 0. 0. 0. 0}.
]

{
	#category : #private,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:41'
}
SRPhysicsChanges >> addRecordWith: aFlag of: aBody with: anotherBody [

	bodies add: nil.
	records addAll: {aFlag. indices at: aBody. indices at: anotherBody. 0. 0. 0}.
]

{
	#category : #private,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:43'
}
SRPhysicsChanges >> addReferenceTo: aBody [

	(aBody isSimulated and: [(self includes: aBody) not]) ifTrue: [
		self addRecordWith: 0 for: aBody shapeCount: 0].
]

{ #category : #sending }
SRPhysicsChanges >> bodiesAndIdsDo: aBlock [

	bodies withIndexDo: [:body :index |
		body ifNotNil: [aBlock value: body value: (records at: index - 1 * self class recordSize + 2)]].
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:41'
}
SRPhysicsChanges >> includes: aBody [

	^ indices includesKey: aBody
]

{
	#category : #initializing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:41'
}
SRPhysicsChanges >> initialize [

	super initialize.
	bodies := OrderedCollection new.
	indices := IdentityDictionary new.
	records := OrderedCollection new.
	values := WriteStream on: FloatArray new.
	followers := OrderedCollection new.
]

{ #category : #testing }
SRPhysicsChanges >> isEmpty [

	^ bodies isEmpty
]

{
	#category : #private,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:43'
}
SRPhysicsChanges >> putMotionOf: aBody [

	| flags |
	flags := 0.
	aBody takeMotion with: self class motionFlags do: [:vector :flag |
		vector ifNotNil: [
			self putVector: vector.
			flags := flags bitOr: flag]].
	^ flags
]

{
	#category : #private,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:43'
}
SRPhysicsChanges >> putPoseOf: aBody [

	values nextPutAll: aBody physicsPose.
	aBody isFollowing ifTrue: [followers add: aBody].
	^ self class poseFlag
]

{
	#category : #private,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:43'
}
SRPhysicsChanges >> putShapes: encodedShapes [

	encodedShapes do: [:each | values nextPutAll: each].
	^ encodedShapes isEmpty ifTrue: [0] ifFalse: [self class shapesFlag]
]

{
	#category : #private,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:43'
}
SRPhysicsChanges >> putVector: aVector3 [

	values nextPutAll: (aVector3 as: FloatArray).
]

{
	#category : #sending,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsChanges >> sendTo: aLibrary deltaTime: aNumber [

	self addFollowers.
	records := records as: WordArray.
	aLibrary
		pushChanges: bodies size
		records: records
		values: values contents
		deltaTime: aNumber.
]
