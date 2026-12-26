"
A VR hand controller.
"
Class {
	#name : #SRHand,
	#superclass : #SRObject,
	#instVars : [
		'actionState',
		'actions',
		'avatar',
		'body',
		'cursor',
		'firstIntersection',
		'halo',
		'handIndex',
		'inputDebugLabel',
		'inputSink',
		'inputState',
		'lastInputEvent',
		'selectedObject',
		'tool',
		'toolPreview',
		'grabIntersection',
		'trackedHand',
		'tracked'
	],
	#classVars : [
		'CursorSpecies',
		'EndRate',
		'RunLocomotionLast',
		'SharedTool',
		'ShowInputDebug',
		'StartRate',
		'TransitionEnd',
		'TransitionStart'
	],
	#category : #'SqueakXR-Objects-Avatar',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #preferences,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 10:08'
}
SRHand class >> cursorSpecies [
	<preference: 'Cursor Species'
		category: 'SqueakXR'
		description: 'Which subclass of SRCursor the hands use as cursor'
		type: #String>

	^ (CursorSpecies ifNotNil: [Smalltalk classNamed: CursorSpecies asString]) ifNil: [SRPointRayCursor]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'phkeese 12/2/2026 15:04'
}
SRHand class >> cursorSpecies: aClassOrName [

	CursorSpecies := aClassOrName.
	self allInstancesDo: [:hand |
		hand cursor class == self cursorSpecies ifFalse: [
			hand cursor: self cursorSpecies new
		]
	]
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'phkeese 12/14/2026 15:02'
}
SRHand class >> left [

	^ self new
		handIndex: self leftIndex;
		perform: (self runLocomotionLast ifTrue: [#addAction:] ifFalse: [#addFirstAction:]) with: SRTeleportAction new;
		yourself
]

{ #category : #constants }
SRHand class >> leftIndex [

	^ 1
]

{
	#category : #appearance,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRHand class >> leftRayColor [

	^ Color cyan
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'leo-MCPServer 12/16/2026 18:37'
}
SRHand class >> new [

	^ super new beController
]

{
	#category : #'distance remapping',
	#'squeak_changestamp' : 'lege 10/17/2025 18:14'
}
SRHand class >> remapGrabDistance: aNumber [
	"see writeup 'Distance Remapping for Grabbing Interactions'"

	| f1 f2 f3 |
	f1 := [:x | StartRate * x].
	f2 :=  [:x || d c |
		d := (EndRate - StartRate) / (TransitionEnd - TransitionStart).
		c := TransitionStart squared * d / 2.
		(x squared / 2) * d + ((StartRate - (d * TransitionStart)) * x) + c].
	f3 := [:x | EndRate * x + (f2 value: TransitionEnd) - (EndRate * TransitionEnd)].
	aNumber <= TransitionStart ifTrue: [^ f1 value: aNumber].
	aNumber >= TransitionEnd ifTrue: [^ f3 value: aNumber].
	^ f2 value: aNumber
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'phkeese 12/14/2026 15:02'
}
SRHand class >> right [

	^ self new
		handIndex: self rightIndex;
		perform: (self runLocomotionLast ifTrue: [#addAction:] ifFalse: [#addFirstAction:]) with: SRSnapTurnAction new;
		yourself
]

{ #category : #constants }
SRHand class >> rightIndex [

	^ 2
]

{
	#category : #appearance,
	#'squeak_changestamp' : 'MCPServer (jl) 10/21/2026 12:39'
}
SRHand class >> rightRayColor [
	^ Color r: 1.0 g: 0.5 b: 0.5
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'phkeese 12/14/2026 14:59'
}
SRHand class >> runLocomotionLast [
	<preference: 'Run locomotion actions last'
		category: 'SqueakXR'
		description: 'WORKAROUND: Places the locomotion actions last in the actions list to allow other actions to preempt them when processing.'
		type: #Boolean>
	
	"This is a temporary workaround until the new input system is implemented."
	self flag: #workaround.
	^ (RunLocomotionLast ifNotNil: [RunLocomotionLast]) ifNil: [false]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'phkeese 12/14/2026 14:59'
}
SRHand class >> runLocomotionLast: aBool [
	
	RunLocomotionLast := aBool
]

{
	#category : #'distance remapping',
	#'squeak_changestamp' : 'lege 10/17/2025 17:24'
}
SRHand class >> setDistanceRemappingToDefault [

	self setDistanceRemappingTransitionStart: 2 end: 4 startChangeRate: 1 endChangeRate: 3
]

{
	#category : #'distance remapping',
	#'squeak_changestamp' : 'lege 10/17/2025 17:23'
}
SRHand class >> setDistanceRemappingTransitionStart: transitionStart end: transitionEnd startChangeRate: startRate endChangeRate: endRate [

	TransitionStart := transitionStart.
	TransitionEnd := transitionEnd.
	StartRate := startRate.
	EndRate := endRate.
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer (SqueakXR) 10/20/2026 10:46'
}
SRHand class >> sharedTool [
	<preference: 'Shared tool in both hands'
		category: 'SqueakXR'
		description: 'Picking a tool arms both hands instead of only the hand that reached for it. For one-handed use, or when holding two different tools is more to keep track of than it is worth.'
		type: #Boolean>
	^ SharedTool ifNil: [false]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer (SqueakXR) 10/20/2026 10:46'
}
SRHand class >> sharedTool: aBoolean [

	SharedTool := aBoolean.
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer (jl) 10/21/2026 12:58'
}
SRHand class >> showInputDebug [
	<preference: 'Hand input debug labels'
		category: 'SqueakXR'
		description: 'Show the live trigger and squeeze values and the last input event as a label at each hand. For telling a controller that is not reporting from an action that is being refused.'
		type: #Boolean>
	^ ShowInputDebug ifNil: [false]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer (jl) 10/21/2026 12:58'
}
SRHand class >> showInputDebug: aBoolean [
	ShowInputDebug := aBoolean.
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:18'
}
SRHand class >> trackedWithHandIndex: aHandIndex [

	^ super new
		handIndex: aHandIndex;
		beTracking;
		yourself
]

{
	#category : #input,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRHand >> actionsUpdated: aSRActionStates [

	| readiness |
	self isRight
		ifTrue: [self inputState updateActionsRight: aSRActionStates]
		ifFalse: [self inputState updateActionsLeft: aSRActionStates].
	
	actionState := aSRActionStates.
	readiness := self inputState aimReady.
	readiness isJustPressed ifTrue: [self cursor visible: true].
	readiness isJustReleased ifTrue: [self cursor visible: false].
	readiness isPressed
		ifTrue: [
			self updateTransformFromAimPose.
			self cursor updateActions: aSRActionStates.
			self updateFirstIntersection]
		ifFalse: [
			"Keeps the target for the frame that releases the trigger, so it receives the release."
			self trigger isJustReleased ifFalse: [firstIntersection := nil]].
	self performActions.
]

{
	#category : #actions,
	#'squeak_changestamp' : 'phkeese 10/19/2026 13:32'
}
SRHand >> addAction: anSRHandAction [

	anSRHandAction hand: self.
	actions add: anSRHandAction.
]

{
	#category : #actions,
	#'squeak_changestamp' : 'phkeese 10/19/2026 16:32'
}
SRHand >> addActions: aList [

	aList do: [:action | self addAction: action ]
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 18:54'
}
SRHand >> addControllerBody [

	body := SRCube new
		scale: 6cm asVector3;
		ignoreCollision: true;
		yourself.
	self addChild: body.
	self addChild: (SRCube new
		scale: 4cm@10cm@4cm;
		rotation: (Quaternion angle: -45 axis: Vector3 right);
		position: 0@ -5cm@5cm;
		ignoreCollision: true
	).
]

{
	#category : #actions,
	#'squeak_changestamp' : 'MCPServer (leo) 11/9/2026 14:56'
}
SRHand >> addFirstAction: anSRHandAction [

	anSRHandAction hand: self.
	actions addFirst: anSRHandAction.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 16:27'
}
SRHand >> aimedObjects [

	^ self cursorTarget
		ifNil: [#()]
		ifNotNil: [:target | target ancestorChain]
]

{
	#category : #testing,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 16:27'
}
SRHand >> any: objects claim: claimSelector satisfies: claimTest [

	^ objects anySatisfy: [:object | claimTest value: (object perform: claimSelector)]
]

{
	#category : #actions,
	#'squeak_changestamp' : 'MCPServer (leo) 11/9/2026 14:53'
}
SRHand >> appUnderRay [

	^ self cursorTarget ifNotNil: [:target | target app]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer 6/30/2026 17:19'
}
SRHand >> avatar [

	^ avatar
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer 6/30/2026 17:19'
}
SRHand >> avatar: anSRAvatar [

	avatar := anSRAvatar
]

{
	#category : #tools,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRHand >> basicTool: aTool [

	tool := aTool.
	self updateToolPreview.
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:31'
}
SRHand >> beController [

	tracked := false.
	self addControllerBody.
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:31'
}
SRHand >> beTracking [

	tracked := true.
	trackedHand := self isLeft
		ifTrue: [SRTrackedHand left]
		ifFalse: [SRTrackedHand right].
	self cursor visible: false.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (jl) 11/10/2026 18:06'
}
SRHand >> body [

	^ body
]

{
	#category : #input,
	#'squeak_changestamp' : 'lege 8/6/2026 19:05'
}
SRHand >> bottomButton [

	^ self inputState bottomButton
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/14/2026 16:40'
}
SRHand >> collisionGeometry [ 

	^ nil
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 18:54'
}
SRHand >> color [
	^ self isLeft ifTrue: [ Color blue ] ifFalse: [ Color red ].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 9/16/2026 14:06'
}
SRHand >> cursor [
	^ cursor
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 9/16/2026 16:26'
}
SRHand >> cursor: anSRCursor [
	
	(cursor = anSRCursor) ifTrue: [ ^self ].
	cursor ifNotNil: [
		self removeChild: cursor.
		cursor hand: nil.
	].
	cursor := anSRCursor.
	cursor ifNotNil: [
		cursor hand: self.
		self addChild: cursor.
	].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/19/2026 15:59'
}
SRHand >> cursorPoint [

	"Answer my cursor's point, if there is one."
	^ firstIntersection ifNotNil: [:inter | inter point ]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/19/2026 15:58'
}
SRHand >> cursorTarget [

	"Answer my cursor's target, if there is one."
	^ firstIntersection ifNotNil: [:inter | inter object ]
]

{
	#category : #events,
	#'squeak_changestamp' : 'phkeese 12/17/2026 15:48'
}
SRHand >> forget: anSRObject [

	actions do: [:action | action forget: anSRObject].
	selectedObject == anSRObject ifTrue: [selectedObject := nil].
	inputSink == anSRObject ifTrue: [inputSink := nil].
]

{
	#category : #grabbing,
	#'squeak_changestamp' : 'SqueakXR-MCPServer 12/17/2026 12:09'
}
SRHand >> grab: anSRObject [
	"As if the squeeze had taken it: it follows this hand until the squeeze is released or the hand forgets it (#forget:). Answers nil when the hand cannot grab."
	actions do: [:each |
		(each isKindOf: SRGrabAction) ifTrue: [
			each prepareGrab: anSRObject; startGrabbing: anSRObject.
			^ anSRObject]].
	^ nil
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (jl) 11/16/2026 13:42'
}
SRHand >> grabCandidate [

	^ grabIntersection ifNotNil: [:inter | inter object]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (leo) 11/9/2026 14:28'
}
SRHand >> grabbedObject [

	actions do: [:action | action grabbedObject ifNotNil: [:object | ^ object]].
	^ nil
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 16:27'
}
SRHand >> grabbedObjects [

	^ self grabbedObject
		ifNil: [#()]
		ifNotNil: [:object | {object}]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/9/2026 13:45'
}
SRHand >> halo [
	^ halo
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/9/2026 13:45'
}
SRHand >> halo: anObject [
	halo := anObject
]

{
	#category : #input,
	#'squeak_changestamp' : 'phkeese 11/4/2026 14:03'
}
SRHand >> haloTransform [

	"Answer a transform to place a halo anchored to this hand at"
	^ self globalTransform * (Matrix4x4 withOffset: 0@5cm@0)
]

{ #category : #accessing }
SRHand >> handIndex [

	^ handIndex
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 9/24/2026 14:30'
}
SRHand >> handIndex: anInteger [

	| handColor |
	handIndex := anInteger.
	self name: (handIndex caseOf: {
		[self class leftIndex] -> ['Left Hand'].
		[self class rightIndex] -> ['Right Hand']}).
	
	handColor := self color.
	self children do: [:child |
		(child respondsTo: #color:) ifTrue: [ child color: handColor ]
	]
]

{
	#category : #stepping,
	#'squeak_changestamp' : 'lege 8/6/2026 19:10'
}
SRHand >> highlightSelectedObject [

	| painter |
	selectedObject ifNotNil: [
		painter := self gizmoPainter.
		painter ifNotNil: [
			selectedObject collisionGeometryDo: [:geom |
				geom isCollisionBox ifTrue: [
					painter gizmoWireBox: geom color: Color green].
				geom isCollisionPlane ifTrue: [
					painter gizmoWirePlane: geom color: Color green]]]].
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'leo 12/17/2026 19:00'
}
SRHand >> initialize [

	super initialize.
	
	actions := OrderedCollection new.
	
	self cursor: self class cursorSpecies new.
	
	self addActions: {
		SRSetFocusAction new.
		"TODO: highlighting has been repurposed for halo stuff and is much more intrusive now. If normal operations require highlighting, we need to split this into two separate systems."
		"SRHighlightTargetsAction new."
		SRStartHaloSelectionAction new.
		SROpenMenuAction new.
		SRGrabAction new.
		SRSendInputAction new.
	}.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 12/17/2026 15:05'
}
SRHand >> inputSink [
	
	^ inputSink
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 12/17/2026 15:06'
}
SRHand >> inputSink: anObject [
	
	"Install an input sink to route inputs to (see SRSendInputAction) by default."
	inputSink := anObject
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:31'
}
SRHand >> inputState [

	inputState ifNil: [
		inputState := self newInputState.
		inputState aimReady isPressed ifFalse: [self cursor visible: false]].
	^ inputState
]

{ #category : #testing }
SRHand >> isLeft [

	^ self handIndex = self class leftIndex
]

{ #category : #testing }
SRHand >> isRight [

	^ self handIndex = self class rightIndex
]

{
	#category : #input,
	#'squeak_changestamp' : 'lege 8/6/2026 19:06'
}
SRHand >> joystick [

	^ self inputState joystick
]

{
	#category : #input,
	#'squeak_changestamp' : 'lege 8/6/2026 19:05'
}
SRHand >> menuButton [

	^ self inputState menuButton
]

{
	#category : #actions,
	#'squeak_changestamp' : 'jl-MCPServer 11/20/2026 12:55'
}
SRHand >> morphPanelUnderRay [

	^ self cursorTarget ifNotNil: [:target |
		target ancestorChain detect: [:each | each isMorphPanel] ifNone: [nil]]
]

{
	#category : #input,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:31'
}
SRHand >> newInputState [

	^ tracked
		ifTrue: [self newTrackedInputState]
		ifFalse: [SRHandInputState new]
]

{
	#category : #input,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:31'
}
SRHand >> newTrackedInputState [

	| aWorld |
	aWorld := self world.
	(aWorld notNil and: [aWorld isXR]) ifFalse: [^ SRNullHandInputAdapter new].
	aWorld isXrHandInteractionAvailable ifTrue: [^ SRHandInteractionInputAdapter new].
	aWorld isXrHandTrackingAimAvailable ifTrue: [^ SRHandTrackingAimInputAdapter new].
	^ SRNullHandInputAdapter new
]

{
	#category : #debugging,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRHand >> noteInputEvent: aString [

	lastInputEvent := aString.
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:31'
}
SRHand >> onWorldChanged: oldWorld [

	super onWorldChanged: oldWorld.
	inputState := nil.
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:31'
}
SRHand >> onWorldStarted [

	super onWorldStarted.
	inputState := nil.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/30/2026 17:16'
}
SRHand >> opposite [ 

	^self isRight 
		ifTrue: [self avatar leftHand]
		ifFalse: [self avatar rightHand]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 16:27'
}
SRHand >> otherHand [

	^ self avatar ifNotNil: [self opposite]
]

{
	#category : #stepping,
	#'squeak_changestamp' : 'jl-MCPServer 11/20/2026 13:56'
}
SRHand >> performActions [

	SRActingAvatarVariable value: avatar during: [
		[actions do: [:action |
			(action run: self inputState) ifFalse: [^ self]]]
			on: Error
			do: [:error |
				error printVerboseOn: Transcript]].
]

{
	#category : #updating,
	#'squeak_changestamp' : 'MCPServer (jl) 11/16/2026 13:42'
}
SRHand >> preferredIntersectionOf: intersections [
	"Prefer second-pass objects over the others."

	| secondPass |
	secondPass := intersections select: [:inter | inter object renderInSecondPass].
	^ self selectIntersection: (secondPass ifEmpty: [intersections])
]

{
	#category : #actions,
	#'squeak_changestamp' : 'phkeese 10/20/2026 14:45'
}
SRHand >> printOn: aStream [

	| side |
	side := self isLeft ifTrue: [ 'left' ] ifFalse: [ 'right' ].
	aStream nextPutAll: 'an ', (self class name), '(', side, ')'.
]

{
	#category : #appearance,
	#'squeak_changestamp' : 'MCPServer (jl) 10/21/2026 12:39'
}
SRHand >> rayColor [
	^ self isLeft
		ifTrue: [self class leftRayColor]
		ifFalse: [self class rightRayColor]
]

{
	#category : #updating,
	#'squeak_changestamp' : 'MCPServer (jl) 11/10/2026 19:25'
}
SRHand >> selectIntersection: intersections [

	^ intersections detectMin: [:each | each distance]
]

{
	#category : #updating,
	#'squeak_changestamp' : 'MCPServer (jl) 11/16/2026 13:43'
}
SRHand >> selectTargetsFrom: intersections [
	"Grab handles take only grabs, so a click through them reaches the object behind."

	| clickable |
	clickable := intersections reject: [:inter |
		inter object grabTarget notNil and: [inter object grabTarget isGrabHandle]].
	firstIntersection := self preferredIntersectionOf: clickable.
	grabIntersection := self preferredIntersectionOf: intersections.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer 5/19/2026 16:32'
}
SRHand >> selectedObject [
	^ selectedObject
]

{
	#category : #input,
	#'squeak_changestamp' : 'lege 8/6/2026 19:05'
}
SRHand >> squeeze [

	^ self inputState squeeze
]

{
	#category : #testing,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 16:27'
}
SRHand >> stickIsClaimed [

	^ (self stickIsClaimedBy: #aimedObjects claim: #aimedStickClaim)
		or: [self stickIsClaimedBy: #grabbedObjects claim: #grabbedStickClaim]
]

{
	#category : #testing,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 16:27'
}
SRHand >> stickIsClaimedBy: objectsSelector claim: claimSelector [

	^ (self
		any: (self perform: objectsSelector)
		claim: claimSelector
		satisfies: [:claim | SRStickClaim claimsActiveHand: claim])
			or: [self otherHand notNil and: [
				self
					any: (self otherHand perform: objectsSelector)
					claim: claimSelector
					satisfies: [:claim | SRStickClaim claimsOtherHand: claim]]]
]

{
	#category : #actions,
	#'squeak_changestamp' : 'leo-MCPServer 11/20/2026 18:46'
}
SRHand >> teleport [

	| hit |
	self world ifNil: [^ self].
	hit := self rayForward castNearestSolid: self world.
	hit ifNil: [^ self].
	avatar teleportTo: hit point.
]

{
	#category : #tools,
	#'squeak_changestamp' : 'MCPServer (SqueakXR) 10/20/2026 10:46'
}
SRHand >> tool [
	^ tool
]

{
	#category : #tools,
	#'squeak_changestamp' : 'MCPServer (SqueakXR) 10/20/2026 10:46'
}
SRHand >> tool: aTool [

	(self class sharedTool and: [avatar notNil])
		ifTrue: [avatar hands do: [:each | each basicTool: aTool]]
		ifFalse: [self basicTool: aTool].
]

{
	#category : #input,
	#'squeak_changestamp' : 'lege 8/6/2026 19:06'
}
SRHand >> topButton [

	^ self inputState topButton
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 18:54'
}
SRHand >> trackedHand [

	^ trackedHand
]

{
	#category : #input,
	#'squeak_changestamp' : 'lege 8/6/2026 19:05'
}
SRHand >> trigger [

	^ self inputState trigger
]

{
	#category : #updating,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:43'
}
SRHand >> updateFirstIntersection [
	"Grabbed objects override all other collisions."

	| grabbed |
	self grabbedObject ifNil: [^ self selectTargetsFrom: self cursor intersections].
	grabbed := self cursor intersectionsSelect: [:inter | inter object = self grabbedObject].
	firstIntersection := self selectIntersection: grabbed.
]

{
	#category : #debugging,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRHand >> updateInputDebugLabel [

	self class showInputDebug ifFalse: [
		inputDebugLabel ifNotNil: [
			inputDebugLabel remove.
			inputDebugLabel := nil].
		^ self].
	inputDebugLabel ifNil: [
		inputDebugLabel := SRTextField new
			color: Color white;
			scale: 0.004 asVector3;

			translation: -3cm @ 4cm @ 6cm;
			yourself.
		self addChild: inputDebugLabel].
	inputDebugLabel text: (String streamContents: [:out |
		out nextPutAll: (self isLeft ifTrue: ['L'] ifFalse: ['R']);
			nextPutAll: ' trig '; nextPutAll: (self trigger value roundTo: 0.01) printString;
			nextPutAll: (self trigger isPressed ifTrue: ['*'] ifFalse: ['']);
			nextPutAll: ' sqz '; nextPutAll: (self squeeze value roundTo: 0.01) printString;
			nextPutAll: (self squeeze isPressed ifTrue: ['*'] ifFalse: ['']);
			cr;
			nextPutAll: (lastInputEvent ifNil: ['--'])]).
]

{
	#category : #tools,
	#'squeak_changestamp' : 'MCPServer (SqueakXR) 10/20/2026 13:57'
}
SRHand >> updateToolPreview [

	toolPreview ifNotNil: [
		toolPreview remove.
		toolPreview := nil].
	tool ifNil: [^ self].
	toolPreview := tool newPreviewObject.
	toolPreview ifNotNil: [self addChild: toolPreview].
]

{
	#category : #input,
	#'squeak_changestamp' : 'leo-MCPServer 12/16/2026 18:14'
}
SRHand >> updateTransformFromAimPose [

	| pose |
	pose := self inputState aimPose.
	self translation: pose position;
		rotation: pose orientation
]
