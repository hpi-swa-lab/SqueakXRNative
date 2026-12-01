"
A SRCursor is an abstract way of ""finding something"" in the world.

Instance Variables
hand - SRHand this cursor belongs to
"
Class {
	#name : #SRCursor,
	#superclass : #SRObject,
	#instVars : [
		'hand',
		'focusPoint',
		'focusCube',
		'progress',
		'disabled'
	],
	#category : #'SqueakXR-Input',
	#'squeak_changestamp' : 'phkeese 10/19/2026 13:01'
}

{
	#category : #menu,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 10:11'
}
SRCursor class >> menuEntries [

	<xrMenuEntries>
	^ self subclasses collect: [:sc |
		SRMenuEntry new
			setPath: #(world preferences halo)
			label: 'Use ', sc name
			priority: 500
			provider: self
			action: [SRHand cursorSpecies: sc];
			keepOpen: true;
			yourself]
]

{
	#category : #collisions,
	#'squeak_changestamp' : 'phkeese 10/5/2026 15:26'
}
SRCursor >> castRayOn: targets from: anOrigin toward: aDirection [
	
	"
	Casts a ray among the specified objects and returns a hit.
	Subclasses should use this unless they need special collision handling.
	Returns a list of all objects along the ray, sorted by their distance from the origin.
	"
	| ray |
	ray := SRRay origin: anOrigin forward: aDirection.
	^ (ray castAllObjects: targets asOrderedCollection)
]

{
	#category : #collisions,
	#'squeak_changestamp' : 'phkeese 10/5/2026 16:53'
}
SRCursor >> castSphereOn: targets from: anOrigin radius: aNumber [
	
	"
	Casts a sphere among the specified objects and returns a list of hits, 
	sorted by their distance to the origin.
	Subclasses should use this unless they need special collision handling.
	"
	| point |
	point := SRCollisionPoint new
		origin: anOrigin;
		radius: aNumber.
	^ point castAllObjects: targets asOrderedCollection
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 9/24/2026 15:16'
}
SRCursor >> color [

	^ self hand ifNotNil: [:hand | hand color ] ifNil: [ Color black ]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/30/2026 17:35'
}
SRCursor >> disabled [
	^ disabled
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/30/2026 17:35'
}
SRCursor >> disabled: aBool [
	disabled := aBool
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/19/2026 15:16'
}
SRCursor >> firstIntersection [ 

	"Answer the first intersection, if it exists."
	^ self intersections
		ifNotEmpty: [:inter | inter first ] 
		ifEmpty: [ nil ]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/19/2026 13:40'
}
SRCursor >> focusPoint [
	^ focusPoint
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/20/2026 14:11'
}
SRCursor >> focusPoint: aPoint [

	focusPoint := aPoint
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'phkeese 10/19/2026 16:25'
}
SRCursor >> grabbingTransform [ 

	^ self globalTransform
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 9/16/2026 10:57'
}
SRCursor >> hand [
	^ hand
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/19/2026 13:34'
}
SRCursor >> hand: anSRHand [
	
	hand := anSRHand
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'phkeese 11/2/2026 13:21'
}
SRCursor >> initialize [ 

	super initialize.
	self cursorMode: SRCursorMode stop.
	self progress: 0.
	self disabled: false.

]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/19/2026 13:06'
}
SRCursor >> intersections [
	
	"Answer a sorted list of intersections, usually by their distance.
	The first element should be the 'front' or 'most important' object."
	^ self subclassResponsibility
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/19/2026 13:06'
}
SRCursor >> intersectionsSelect: aBlock [
	
	"Filter the list of our intersections and keep only the ones where aBlock value: anIntersection returns true."
	^ self intersections select: aBlock
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'phkeese 10/30/2026 17:36'
}
SRCursor >> isRendering [
	^super isRendering and: [disabled not]
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'phkeese 10/30/2026 17:36'
}
SRCursor >> isStepping [
	^super isStepping and: [disabled not]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/27/2026 11:50'
}
SRCursor >> progress [
	^ progress
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/27/2026 11:50'
}
SRCursor >> progress: anObject [
	progress := anObject
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'MCPServer (jl) 11/10/2026 19:17'
}
SRCursor >> step: deltaTime [ 

	visible ifFalse: [^ self].
	self focusPoint ifNotNil: [:point |
		self gizmoPainter gizmoSphere: point size: 1cm color: self color
	]
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 11/20/2026 18:26'
}
SRCursor >> targetsIn: aSubTree [

	^ aSubTree allDescendantsSelect: [:object | object isCursorTarget and: [object collisionGeometry notNil]]
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'phkeese 10/7/2026 15:41'
}
SRCursor >> targetsInWorld [
	
	"Find all objects in my world which want a cursor."
	^ self world
		ifNil: [ {} ]
		ifNotNil: [:world | self targetsIn: world ]
]

{
	#category : #events,
	#'squeak_changestamp' : 'phkeese 10/19/2026 13:34'
}
SRCursor >> updateActions: actionState [
	
	"Called when my hand's actions have been updated.
	Useful for performing e.g. raycasts and update targeting."
]
