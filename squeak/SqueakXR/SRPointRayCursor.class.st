Class {
	#name : #SRPointRayCursor,
	#superclass : #SRCursor,
	#instVars : [
		'gogo',
		'intersections'
	],
	#classVars : [
		'DirectToolRay'
	],
	#category : #'SqueakXR-Input'
}

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer (jl) 11/10/2026 19:26'
}
SRPointRayCursor class >> directToolRay [
	<preference: 'Direct tool ray'
		category: 'SqueakXR'
		description: 'While a hand holds a tool, aim straight from the hand like the gun: no go-go reach extension and no grab sphere.'
		type: #Boolean>
	^ DirectToolRay ifNil: [true]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer (jl) 11/10/2026 19:26'
}
SRPointRayCursor class >> directToolRay: aBoolean [

	DirectToolRay := aBoolean.
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 9/29/2026 15:21'
}
SRPointRayCursor class >> grabRadius [
	^5cm
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 9/29/2026 15:08'
}
SRPointRayCursor class >> laserWidth [ 
	 ^ 0.5cm
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 10/19/2026 13:15'
}
SRPointRayCursor >> castCollision [
	
	"Cast ray into scene but filter out any objects that don't want a cursor"
	
	^ self castCollisionOn: self targetsInWorld
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'MCPServer (leo) 11/6/2026 16:28'
}
SRPointRayCursor >> castCollisionOn: targets [

	"Prefer collisions with our sphere over raycast."
	(self 
		castSphereOn: targets 
		from: gogo globalTranslation 
		radius: self class grabRadius
	) ifNotEmpty: [:results | ^ results first ].
	
	"...then try and find something along the ray"
	^ (self castRayOn: targets from: gogo globalTranslation toward: gogo forward)
		ifEmpty: [ nil ] ifNotEmpty: [:r | r first ]
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 10/7/2026 15:38'
}
SRPointRayCursor >> castCollisionOn: firstList then: secondList [

	^ (self castCollisionOn: firstList)
		ifNil: [ self castCollisionOn: secondList ]
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 9/29/2026 15:18'
}
SRPointRayCursor >> grabTransformBase [ 
	^ gogo globalTransform
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 10/19/2026 16:25'
}
SRPointRayCursor >> grabbingTransform [ 

	^ gogo globalTransform
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 9/30/2026 15:29'
}
SRPointRayCursor >> initialize [ 

	super initialize.
	
	gogo := SRGoGoExtender new.
	self addChild: gogo.
	
	
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/19/2026 13:23'
}
SRPointRayCursor >> intersections [ 

	^ intersections
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (jl) 11/10/2026 19:26'
}
SRPointRayCursor >> isDirect [
	"A held tool works on what the hand points at, like the gun: no reach extension, no grab sphere."

	^ self class directToolRay and: [hand notNil and: [hand tool notNil]]
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/7/2026 16:54'
}
SRPointRayCursor >> step: deltaTime [ 

	| end focus start progressEnd |
	visible ifFalse: [^ self].
	super step: deltaTime.
	start := gogo globalTranslation.
	focus := self focusPoint ifNil: [ gogo globalTranslation ].
	end := gogo globalTransform localPointToGlobal: (Vector3 forward * 10).
	progressEnd := (focus - start) * self progress + start.
	self gizmoPainter 
		gizmoLine: start to: focus color: self color;
		gizmoLine: start to: progressEnd color: Color white;
		gizmoLine: focus to: end color: Color gray.
	self isDirect ifFalse: [
		self gizmoPainter gizmoWireSphere: start radius: self class grabRadius color: self color].
	

]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (leo) 11/9/2026 15:02'
}
SRPointRayCursor >> target [

	^ hit ifNotNil: [hit object]
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 10/19/2026 13:35'
}
SRPointRayCursor >> updateActions: actionState [

	self 
		updateGoGo;
		updateIntersections.
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 9/29/2026 15:09'
}
SRPointRayCursor >> updateGoGo [ 

	gogo updatePosition
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/7/2026 16:44'
}
SRPointRayCursor >> updateIntersections [

	| targets |
	self disabled ifTrue: [
		intersections := OrderedCollection new.
		^self
	].
	targets := self targetsInWorld.
	intersections := OrderedCollection new.
	"Prefer objects inside the small sphere."
	self isDirect ifFalse: [
		intersections addAll: (self
			castSphereOn: targets
			from: gogo globalTranslation
			radius: self class grabRadius)].
	"Then along the ray."
	intersections addAll: (self
		castRayOn: targets
		from: gogo globalTranslation
		toward: gogo forward).
]
