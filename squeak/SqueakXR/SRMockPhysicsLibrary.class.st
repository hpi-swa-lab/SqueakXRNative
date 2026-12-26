"
Records calls instead of simulating.
"
Class {
	#name : #SRMockPhysicsLibrary,
	#superclass : #SRPhysicsLibrary,
	#instVars : [
		'calls',
		'events',
		'lastId',
		'poses',
		'pushCount',
		'pushedIds',
		'pushedValues',
		'refusesBodies',
		'velocities'
	],
	#category : #'SqueakXR-Tests-Physics',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRMockPhysicsLibrary class >> flagNames [

	^ #(destroy create layers gravity pose linearVelocity angularVelocity impulse shapes contact follow)
]

{ #category : #accessing }
SRMockPhysicsLibrary >> calls [

	^ calls
]

{
	#category : #simulating,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRMockPhysicsLibrary >> endContactOf: aBody with: anotherBody [

	events add: {0. aBody nativeId. anotherBody nativeId} -> (FloatArray new: 6).
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRMockPhysicsLibrary >> fetchEvents: capacity into: encodedEvents contacts: encodedContacts [

	| count |
	count := capacity min: events size.
	1 to: count do: [:index | | event |
		event := events removeFirst.
		encodedEvents replaceFrom: index - 1 * 3 + 1 to: index * 3 with: event key startingAt: 1.
		encodedContacts replaceFrom: index - 1 * 6 + 1 to: index * 6 with: event value startingAt: 1].
	^ count
]

{ #category : #synchronizing }
SRMockPhysicsLibrary >> fetchPoses: capacity ids: ids poses: encodedPoses [

	| count |
	poses withIndexDo: [:each :index |
		ids at: index put: each key.
		encodedPoses replaceFrom: index - 1 * 7 + 1 to: index * 7 with: each value startingAt: 1].
	count := poses size.
	poses removeAll.
	^ count
]

{
	#category : #motion,
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 16:57'
}
SRMockPhysicsLibrary >> getVelocities: count of: ids into: encodedVelocities [

	calls add: #getVelocities.
	1 to: count do: [:index |
		velocities at: (ids at: index) ifPresent: [:each |
			encodedVelocities replaceFrom: index - 1 * 6 + 1 to: index * 6 with: each startingAt: 1]].
]

{ #category : #motion }
SRMockPhysicsLibrary >> getVelocityOf: id into: aFloatArray [

	calls add: #getVelocity.
]

{
	#category : #initializing,
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 16:57'
}
SRMockPhysicsLibrary >> initialize [

	super initialize.
	lastId := 0.
	calls := OrderedCollection new.
	events := OrderedCollection new.
	poses := OrderedCollection new.
	pushedIds := #().
	pushedValues := #().
	pushCount := 0.
	refusesBodies := false.
	velocities := Dictionary new.
]

{ #category : #simulating }
SRMockPhysicsLibrary >> move: aBody to: aVector3 [

	poses add: aBody nativeId -> ((Matrix4x4 withOffset: aVector3) physicsPose).
]

{ #category : #synchronizing }
SRMockPhysicsLibrary >> namesOf: flags [

	^ self class flagNames withIndexSelect: [:each :index | flags anyMask: 1 << (index - 1)]
]

{ #category : #synchronizing }
SRMockPhysicsLibrary >> nextId [

	^ refusesBodies
		ifTrue: [self class invalidBody]
		ifFalse: [lastId := lastId + 1]
]

{ #category : #synchronizing }
SRMockPhysicsLibrary >> pushChanges: count records: records values: values deltaTime: deltaTime [

	pushCount := pushCount + 1.
	pushedValues := values asArray.
	pushedIds := (1 to: count) collect: [:index | self pushRecordAt: index - 1 * 6 in: records].
]

{ #category : #accessing }
SRMockPhysicsLibrary >> pushCount [

	^ pushCount
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRMockPhysicsLibrary >> pushRecordAt: offset in: records [

	| names |
	names := self namesOf: (records at: offset + 1).
	(names includes: #create)
		ifTrue: [
			calls add: #create.
			records at: offset + 2 put: self nextId]
		ifFalse: [calls addAll: names].
	^ records at: offset + 2
]

{ #category : #accessing }
SRMockPhysicsLibrary >> pushedIds [

	^ pushedIds
]

{ #category : #accessing }
SRMockPhysicsLibrary >> pushedValues [

	^ pushedValues
]

{ #category : #accessing }
SRMockPhysicsLibrary >> refuseBodies [

	refusesBodies := true.
]

{
	#category : #simulating,
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 16:57'
}
SRMockPhysicsLibrary >> setVelocityOf: aBody linear: linearVector3 angular: angularVector3 [

	velocities
		at: aBody nativeId
		put: (linearVector3 as: FloatArray) , (angularVector3 as: FloatArray).
]

{
	#category : #simulating,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRMockPhysicsLibrary >> startContactOf: aBody with: anotherBody [

	self startContactOf: aBody with: anotherBody point: Vector3 zero normal: Vector3 up.
]

{
	#category : #simulating,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRMockPhysicsLibrary >> startContactOf: aBody with: anotherBody point: aPoint normal: aNormal [

	events add: {1. aBody nativeId. anotherBody nativeId} -> ((aPoint as: FloatArray) , (aNormal as: FloatArray)).
]

{ #category : #lifecycle }
SRMockPhysicsLibrary >> startStepRate: aNumber [

	calls add: #start.
	^ 1
]

{ #category : #lifecycle }
SRMockPhysicsLibrary >> stop [

	calls add: #stop.
]

{ #category : #accessing }
SRMockPhysicsLibrary >> takeCalls [

	| taken |
	taken := calls asArray.
	calls := OrderedCollection new.
	^ taken
]
