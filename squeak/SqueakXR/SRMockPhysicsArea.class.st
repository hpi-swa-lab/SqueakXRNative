"
Records what enters and exits it.
"
Class {
	#name : #SRMockPhysicsArea,
	#superclass : #SRPhysicsArea,
	#instVars : [
		'events'
	],
	#category : #'SqueakXR-Tests-Physics',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRMockPhysicsArea >> events [

	^ events
]

{
	#category : #initializing,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:56'
}
SRMockPhysicsArea >> initialize [

	super initialize.
	events := OrderedCollection new.
	self addChild: SRPhysicsShapeBox new.
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRMockPhysicsArea >> onAreaEntered: anArea [

	events add: #areaEntered -> anArea.
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRMockPhysicsArea >> onAreaExited: anArea [

	events add: #areaExited -> anArea.
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRMockPhysicsArea >> onBodyEntered: aBody [

	events add: #bodyEntered -> aBody.
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRMockPhysicsArea >> onBodyExited: aBody [

	events add: #bodyExited -> aBody.
]
