"
A SRHalo is xxxxxxxxx.

Instance Variables
	center:		<Object>
	hand:		<Object>
	target:		<Object>

center
	- position this halo is invoked at

hand
	- hand invoking this halo

target
	- target object

"
Class {
	#name : #SRHalo,
	#superclass : #SRObject,
	#instVars : [
		'hand',
		'target',
		'targetLocalPoint',
		'frozen'
	],
	#classVars : [
		'SelectionSpecies'
	],
	#category : #'SqueakXR-Halo',
	#'squeak_changestamp' : 'phkeese 9/29/2026 14:38'
}

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/14/2026 13:01'
}
SRHalo class >> findHaloTargetStartingAt: anObject [

	"Traverse the scene tree, starting at anObject and walking upwards to find a suitable target for a halo.
	Returns the target or nil, if no suitable one is found."
		
	"Find the highest object wanting a halo without one along the path to the root."
	| candidate here |
	here := anObject.
	candidate := nil.
	[here] whileNotNil: [
		here hasHalo ifTrue: [
			"Stop going up here to allow my children to have a halo."
			here := nil
		] ifFalse: [
			"Consider as target and continue upwards."
			here wantsHalo ifTrue: [
				candidate := here
			].
			here := here parent
		]
	].
	candidate ifNil: [^nil].
	
	"Ask for permission from parents."
	here := candidate parent.
	[here] whileNotNil: [
		(here allowsHaloForChild: candidate) ifFalse: [^nil].
		here := here parent.
	].
	^candidate
	
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 11/4/2026 16:49'
}
SRHalo class >> initialHaloCenterFor: globalPoint in: aWorld hand: aHand [
	
	"Initial center position of a Halo for a given point in the world."
	^ SRWorld haloAnchorMode caseOf: {
		[SRHaloAnchor lineOfSight] -> [self lineOfSightFor: globalPoint in: aWorld].
		[SRHaloAnchor staticLineOfSight] -> [self lineOfSightFor: globalPoint in: aWorld].
		[SRHaloAnchor inactiveHand] -> [aHand opposite globalTranslation].
	}
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 10/29/2026 15:48'
}
SRHalo class >> lineOfSightFor: globalPoint in: aWorld [

	| camera toPoint |
	camera := aWorld camera.
	toPoint := (globalPoint - camera globalTranslation) normalized.
	^ SRWorld haloDistance * toPoint + camera globalTranslation
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/16/2026 18:57'
}
SRHalo class >> menuEntries [ 

	<xrMenuEntries>
	| items |
	items := OrderedCollection new.
	^self subclasses collect: [:sc |
		SRMenuEntry new
			setPath: #(world preferences halo)
			label: 'Use ', sc name
			priority: 500
			provider: self
			action: [SRWorld haloSpecies: sc];
			keepOpen: true;
			yourself
		]
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/17/2026 14:27'
}
SRHalo class >> selectionSpecies [
	<preference: 'Halo Selection Species'
		category: 'SqueakXR'
		description: 'SROpenHaloAction subclass to use'
		type: #String>
		^ SelectionSpecies ifNil: [ SelectionSpecies := SRDefaultHaloSelector ]
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/17/2026 14:20'
}
SRHalo class >> selectionSpecies: aClass [
	
	self assert: (SRHaloSelectorAction allSubclasses includes: aClass).
	SelectionSpecies := aClass.
	SRHand allInstancesDo: [:each |
		each openHaloActionChanged 
	]
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 10/12/2026 16:15'
}
SRHalo >> addHandles [
	
	"Called when this Halo has popped up and should add the necessary buttons now."
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 12/14/2026 12:56'
}
SRHalo >> allowsHaloForChild: any [

	^ false
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/13/2026 09:37'
}
SRHalo >> center [

	"Position to draw helpers from."
	^ self globalTranslation
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/29/2026 15:57'
}
SRHalo >> center: aPoint [

	self globalTranslation: aPoint
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 10/9/2026 14:51'
}
SRHalo >> close [

	self isOpen ifTrue: [
		self haloState activeHalo: nil.
		self parent removeChild: self.
	]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/29/2026 16:13'
}
SRHalo >> frozen [
	^ frozen
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/29/2026 16:14'
}
SRHalo >> frozen: aBool [

	"If True, this halo does not try to move with the target, regardless of the anchor."
	frozen := aBool
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/5/2026 18:02'
}
SRHalo >> haloSpec [ 

	"Halos don't want a Halo themselves."
	^ nil
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/30/2026 17:28'
}
SRHalo >> hand [
	^ hand
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 12/17/2026 15:06'
}
SRHalo >> hand: aHand [
	hand := aHand.
	hand ifNotNil: [:hand | hand 
		halo: self;
		inputSink: self
	]
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/14/2026 12:50'
}
SRHalo >> initialize [ 

	super initialize.
	frozen := false.
	self addChild: SRHaloAnchor new.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/6/2026 10:51'
}
SRHalo >> isHalo [ 
	^true
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/9/2026 14:00'
}
SRHalo >> isOpen [

	^ self world isNil not
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (leo) 11/9/2026 13:45'
}
SRHalo >> moveToLineOfSight: deltaTime [ 

	"Position myself in line-of-sight of the user, but smoothly interpolated across frames."		
	| los point |
	point := self target globalTransform localPointToGlobal: targetLocalPoint.
	los := self class lineOfSightFor: point in: self world.
	self center: (self center interpolateTo: los at: 3 * deltaTime).
	self faceCamera.
]

{
	#category : #'pop up',
	#'squeak_changestamp' : 'phkeese-MCPServer 12/14/2026 16:16'
}
SRHalo >> popUpFor: anSRObject [

	| hand point |
	hand := anSRObject world actingOrFirstAvatar rightHand.
	point := anSRObject globalTranslation.
	^ self popUpFor: anSRObject hand: hand point: point
]

{
	#category : #'pop up',
	#'squeak_changestamp' : 'phkeese 10/29/2026 15:54'
}
SRHalo >> popUpFor: anSRObject event: event [

	^ self
		popUpFor: anSRObject
		hand: event hand
		point: event point
]

{
	#category : #'pop up',
	#'squeak_changestamp' : 'MCPServer (leo) 11/9/2026 13:45'
}
SRHalo >> popUpFor: anSRObject hand: aHand point: aPoint [
		
	"Pop up for an object triggered by a hand by clicking on the target at a point."
	| world |
	world := aHand world.
	targetLocalPoint := anSRObject globalTransform globalPointToLocal: aPoint.
	
	"Remove all other halos."
	world haloState
		closeHalo;
		activeHalo: self.
	
	self
		target: anSRObject;
		hand: aHand.
	world addChild: self.
	
	"Position ourselves according to the user's preferences."
	self center: (self class initialHaloCenterFor: aPoint in: world hand: aHand).
	self faceCamera.

	self addHandles.
]

{
	#category : #'pop up',
	#'squeak_changestamp' : 'phkeese 10/15/2026 17:38'
}
SRHalo >> renderInSecondPass [ 

	^ true
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 9/28/2026 15:55'
}
SRHalo >> target [
	^target
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/12/2026 15:59'
}
SRHalo >> target: anObject [

	target := anObject.
	Transcript showln: 'Target is ', target.
]

{
	#category : #'pop up',
	#'squeak_changestamp' : 'phkeese 10/14/2026 15:55'
}
SRHalo >> wantsGrab [ 

	^ true
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 12/14/2026 12:55'
}
SRHalo >> wantsHalo [ 

	^ false
]
