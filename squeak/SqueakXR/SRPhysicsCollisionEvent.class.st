"
The start or end of a contact, as seen by one of its two physics objects.
"
Class {
	#name : #SRPhysicsCollisionEvent,
	#superclass : #Object,
	#instVars : [
		'object',
		'other',
		'point',
		'normal'
	],
	#category : #'SqueakXR-Physics',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsCollisionEvent class >> object: anSRPhysicsObject other: anotherSRPhysicsObject [

	^ self object: anSRPhysicsObject other: anotherSRPhysicsObject point: nil normal: nil
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsCollisionEvent class >> object: anSRPhysicsObject other: anotherSRPhysicsObject point: aPointOrNil normal: aNormalOrNil [

	^ self new
		setObject: anSRPhysicsObject
		other: anotherSRPhysicsObject
		point: aPointOrNil
		normal: aNormalOrNil
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsCollisionEvent >> normal [
	"Points from the other object to this one, nil if the contact ended"

	^ normal
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsCollisionEvent >> object [

	^ object
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsCollisionEvent >> other [

	^ other
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsCollisionEvent >> point [
	"nil if the contact ended"

	^ point
]

{
	#category : #initializing,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsCollisionEvent >> setObject: anSRPhysicsObject other: anotherSRPhysicsObject point: aPointOrNil normal: aNormalOrNil [

	object := anSRPhysicsObject.
	other := anotherSRPhysicsObject.
	point := aPointOrNil.
	normal := aNormalOrNil.
]
