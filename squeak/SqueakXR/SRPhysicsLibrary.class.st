"
The physics functions of the native library.
"
Class {
	#name : #SRPhysicsLibrary,
	#superclass : #ExternalLibrary,
	#category : #'SqueakXR-Physics',
	#'squeak_changestamp' : '<historical>'
}

{ #category : #constants }
SRPhysicsLibrary class >> invalidBody [

	^ 16rFFFFFFFF
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:59'
}
SRPhysicsLibrary class >> moduleName [

	^ 'squeakxrnative'
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsLibrary >> fetchEvents: capacity into: events contacts: contacts [

	<cdecl: long 'physicsFetchEvents' (long ulong* float*)>
	^ self externalCallFailed
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:59'
}
SRPhysicsLibrary >> fetchPoses: capacity ids: ids poses: poses [

	<cdecl: long 'physicsFetchPoses' (long ulong* float*)>
	^ self externalCallFailed
]

{
	#category : #motion,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:59'
}
SRPhysicsLibrary >> getVelocities: count of: ids into: velocities [

	<cdecl: void 'physicsGetVelocities' (long ulong* float*)>
	^ self externalCallFailed
]

{
	#category : #queries,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:59'
}
SRPhysicsLibrary >> overlap: encodedShape mask: mask capacity: capacity into: ids [

	<cdecl: long 'physicsOverlap' (float* ulong long ulong*)>
	^ self externalCallFailed
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:59'
}
SRPhysicsLibrary >> pushChanges: count records: records values: values deltaTime: deltaTime [

	<cdecl: void 'physicsPushChanges' (long ulong* float* float)>
	^ self externalCallFailed
]

{
	#category : #queries,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:59'
}
SRPhysicsLibrary >> raycast: ray mask: mask into: hit [

	<cdecl: ulong 'physicsRaycast' (float* ulong float*)>
	^ self externalCallFailed
]

{
	#category : #lifecycle,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:59'
}
SRPhysicsLibrary >> startStepRate: aNumber [

	<cdecl: long 'physicsStart' (float)>
	^ self externalCallFailed
]

{
	#category : #lifecycle,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:59'
}
SRPhysicsLibrary >> stop [

	<cdecl: void 'physicsStop' ()>
	^ self externalCallFailed
]
