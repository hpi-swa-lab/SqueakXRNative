"
The player: a rig carrying the camera and both hands.

Moving the avatar moves the player; the camera is where their head is, which in XR the headset sets and on the desktop SRSimpleAvatarMovementEmulator does.
"
Class {
	#name : #SRAvatar,
	#superclass : #SRObject,
	#instVars : [
		'camera',
		'leftHand',
		'rightHand',
		'contextMenu',
		'ghostAvatar',
		'teleportPreview',
		'blinkOverlay',
		'body',
		'locomotionEnabled',
		'lastRigTranslation',
		'walkSpeedFactor',
		'inputStrategy',
		'usesTrackedHands',
		'renderer',
		'floorMarker',
		'handTrackingHands',
		'wristMenu'
	],
	#classVars : [
		'ContinuousLocomotionInXR',
		'ContinuousLocomotionOnDesktop',
		'FlySpeed',
		'HandTracking',
		'SmoothTurn',
		'SmoothTurnSpeed',
		'SnapTurnAngle',
		'TeleportBlink',
		'WalkSpeed'
	],
	#category : #'SqueakXR-Objects',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #preferences,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:28'
}
SRAvatar class >> continuousLocomotionInXR [
	<preference: 'Continuous locomotion in XR'
		category: 'SqueakXR'
		description: 'The left thumbstick of a headset avatar walks instead of aiming a teleport arc that goes on release.'
		type: #Boolean>
	^ ContinuousLocomotionInXR ifNil: [false]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:28'
}
SRAvatar class >> continuousLocomotionInXR: aBoolean [
	ContinuousLocomotionInXR := aBoolean.
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:30'
}
SRAvatar class >> continuousLocomotionOnDesktop [
	<preference: 'Continuous locomotion on the desktop'
		category: 'SqueakXR'
		description: 'A desktop avatar walks instead of aiming a teleport arc that goes on release.'
		type: #Boolean>
	^ ContinuousLocomotionOnDesktop ifNil: [true]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:28'
}
SRAvatar class >> continuousLocomotionOnDesktop: aBoolean [
	ContinuousLocomotionOnDesktop := aBoolean.
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:31'
}
SRAvatar class >> desktop [

	^ self inputStrategy: SRDesktopInputStrategy new renderer: SRRaylibRendererFlat new
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'jl-MCPServer 11/23/2026 18:03'
}
SRAvatar class >> flySpeed [
	<preference: 'Fly speed'
		category: 'SqueakXR'
		description: 'Metres per second the right thumbstick (Shift / Ctrl on the desktop) raises and lowers the plane the player walks on.'
		type: #Number>
	^ FlySpeed ifNil: [2]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'jl-MCPServer 11/23/2026 18:03'
}
SRAvatar class >> flySpeed: aNumber [
	FlySpeed := aNumber.
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer (leo) 11/9/2026 14:08'
}
SRAvatar class >> handTracking [
	<preference: 'Hand tracking'
		category: 'SqueakXR'
		description: 'Initialize XR hand tracking when the world starts.'
		type: #Boolean>
	^ HandTracking ifNil: [false]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer (leo) 11/9/2026 14:08'
}
SRAvatar class >> handTracking: aBoolean [

	HandTracking := aBoolean.
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'leo-MCPServer 11/22/2026 16:35'
}
SRAvatar class >> inputStrategy: anInputStrategy [

	^ self new
		inputStrategy: anInputStrategy;
		yourself
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 17:53'
}
SRAvatar class >> inputStrategy: anInputStrategy renderer: aRenderer [

	^ self new
		inputStrategy: anInputStrategy;
		renderer: aRenderer;
		yourself
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer 10/16/2026 15:16'
}
SRAvatar class >> locomotionStyleChoices [
	^ #(#teleport #continuous)
]

{
	#category : #constants,
	#'squeak_changestamp' : 'MCPServer 8/10/2026 13:54'
}
SRAvatar class >> menuSpawnDistance [
	^ 20cm
]

{
	#category : #constants,
	#'squeak_changestamp' : 'MCPServer 8/10/2026 13:54'
}
SRAvatar class >> menuSpawnLift [
	^ 20cm
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer (MCPServer (MCPServer)) 10/20/2026 16:41'
}
SRAvatar class >> smoothTurn [
	<preference: 'Smooth turn'
		category: 'SqueakXR'
		description: 'The right thumbstick rotates continuously instead of jumping by a fixed angle. Smooth turning makes most people sick.'
		type: #Boolean>
	^ SmoothTurn ifNil: [false]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer (MCPServer (MCPServer)) 10/20/2026 16:41'
}
SRAvatar class >> smoothTurn: aBoolean [

	SmoothTurn := aBoolean.
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer 10/16/2026 15:17'
}
SRAvatar class >> smoothTurnSpeed [
	<preference: 'Smooth turn speed'
		category: 'SqueakXR'
		description: 'Degrees per second at full stick deflection, when the turn style is #smooth.'
		type: #Number>
	^ SmoothTurnSpeed ifNil: [120]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer 10/16/2026 15:17'
}
SRAvatar class >> smoothTurnSpeed: aNumber [
	SmoothTurnSpeed := aNumber
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'leo 10/29/2026 16:29'
}
SRAvatar class >> snapTurnAngle [
	<preference: 'Snap turn angle' category: 'SqueakXR' description: 'Degrees per snap turn.' type: #Number>
	^ SnapTurnAngle
		ifNil: [-45]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer 10/16/2026 15:17'
}
SRAvatar class >> snapTurnAngle: aNumber [
	SnapTurnAngle := aNumber
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer 10/16/2026 15:57'
}
SRAvatar class >> teleportBlink [
	<preference: 'Teleport blink'
		category: 'SqueakXR'
		description: 'Fade to black over the moment of arrival. Moving the world under an open eye is the part that makes people sick.'
		type: #Boolean>
	^ TeleportBlink ifNil: [true]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer 10/16/2026 15:57'
}
SRAvatar class >> teleportBlink: aBoolean [
	TeleportBlink := aBoolean
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:01'
}
SRAvatar class >> turnStyle [
	"A Boolean preference rather than a Symbol one: the Preference Browser has no view for 
	#Symbol, and one unsupported type takes the whole browser down."
	^ self smoothTurn ifTrue: [#smooth] ifFalse: [#snap]

]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer (MCPServer (MCPServer)) 10/20/2026 16:41'
}
SRAvatar class >> turnStyle: aSymbol [

	SmoothTurn := aSymbol == #smooth.
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer 10/16/2026 15:17'
}
SRAvatar class >> turnStyleChoices [
	^ #(#snap #smooth)
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer (SqueakXR) 10/19/2026 14:45'
}
SRAvatar class >> walkSpeed [
	<preference: 'Walk speed'
		category: 'SqueakXR'
		description: 'Metres per second the left thumbstick walks in continuous locomotion. A brisk walk: faster reads as sliding, and sliding is what makes stick locomotion sickening.'
		type: #Number>
	^ WalkSpeed ifNil: [1.5]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'MCPServer (SqueakXR) 10/19/2026 14:45'
}
SRAvatar class >> walkSpeed: metresPerSecond [

	WalkSpeed := metresPerSecond
]

{
	#category : #'instance creation',
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 17:53'
}
SRAvatar class >> xr [

	^ self inputStrategy: SRXRControllerInputStrategy new renderer: SRRaylibRendererXR new
]

{
	#category : #'xr menu',
	#'squeak_changestamp' : 'jl-MCPServer 11/20/2026 13:56'
}
SRAvatar class >> xrMenuOutOfBodyLabel: aMenu [
	^ aMenu world actingAvatar isOutOfBody
		ifTrue: ['Return to Body']
		ifFalse: ['Out-of-Body Mode']
]

{
	#category : #'xr menu',
	#'squeak_changestamp' : 'jl-MCPServer 11/20/2026 13:56'
}
SRAvatar class >> xrMenuToggleOutOfBody: aMenu [
	<xrMenu: #(world debug) label: #xrMenuOutOfBodyLabel: priority: 410>
	^ aMenu world actingAvatar toggleOutOfBody
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 18:55'
}
SRAvatar >> activeHands [

	^ self allHands select: [:each | self isUsing: each]
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'MCPServer (jl) 10/21/2026 09:54'
}
SRAvatar >> aimTeleportFrom: aHand [
	| arc |
	self world ifNil: [^ self].
	arc := SRBallisticArc new
		origin: aHand globalTranslation direction: aHand forward;
		castIn: self world;
		yourself.
	self teleportPreview showArc: arc
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:49'
}
SRAvatar >> allHands [

	^ self hands, self handTrackingHands
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 14:58'
}
SRAvatar >> blinkOverlay [

	^ blinkOverlay ifNil: [
		blinkOverlay := SRBlinkOverlay new.
		camera addChild: blinkOverlay.
		blinkOverlay]
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'MCPServer (SqueakXR) 10/19/2026 14:45'
}
SRAvatar >> body [

	^ body ifNil: [body := SRAvatarBody new]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'lege 10/8/2025 17:49'
}
SRAvatar >> camera [

	^ camera
]

{
	#category : #camera,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 14:58'
}
SRAvatar >> cameraLocalPosition: aPosition target: aTarget up: up [

	camera localTransform: (Matrix4x4 objectLookAt: aTarget from: aPosition up: up).
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'MCPServer 10/16/2026 15:42'
}
SRAvatar >> cancelTeleportAim [
	teleportPreview ifNotNil: [:preview | preview hide]
]

{
	#category : #menu,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:54'
}
SRAvatar >> closeContextMenu [

	(contextMenu notNil and: [contextMenu isOpen]) ifFalse: [^ false].
	contextMenu remove.
	contextMenu := nil.
	^ true
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 14:58'
}
SRAvatar >> commitTeleport [

	teleportPreview ifNil: [^ self].
	teleportPreview visible ifFalse: [^ self].
	teleportPreview landingPoint ifNotNil: [:point |
		self class teleportBlink
			ifTrue: [self blinkOverlay blinkThen: [self teleportTo: point]]
			ifFalse: [self teleportTo: point]].
	teleportPreview hide
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer 6/30/2026 17:09'
}
SRAvatar >> contextMenu [

	^ contextMenu
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:28'
}
SRAvatar >> continuousLocomotion [
	^ self isControllerDriven
		ifTrue: [self class continuousLocomotionInXR]
		ifFalse: [self class continuousLocomotionOnDesktop]
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:28'
}
SRAvatar >> continuousLocomotion: aBoolean [
	self isControllerDriven
		ifTrue: [self class continuousLocomotionInXR: aBoolean]
		ifFalse: [self class continuousLocomotionOnDesktop: aBoolean].
]

{
	#category : #'hand tracking',
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:18'
}
SRAvatar >> enableHandTracking [

	handTrackingHands ifNil: [
		handTrackingHands := {SRHand leftIndex. SRHand rightIndex} collect: [:each |
			(SRHand trackedWithHandIndex: each) avatar: self]].
]

{
	#category : #'out-of-body',
	#'squeak_changestamp' : 'MCPServer (jl) 10/21/2026 11:48'
}
SRAvatar >> enterOutOfBody [

	self assert: ghostAvatar isNil.
	
	ghostAvatar := SRGhostAvatar new referenceAvatar: self.
	self world addChild: ghostAvatar.
]

{
	#category : #'out-of-body',
	#'squeak_changestamp' : 'lege 7/20/2026 17:49'
}
SRAvatar >> exitOutOfBody [

	ghostAvatar ifNil: [^ self].
	
	ghostAvatar remove.
	ghostAvatar := nil.
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'jl-MCPServer 11/23/2026 18:03'
}
SRAvatar >> flyBy: aDistance [
	"Moves the plane I walk on, and me with it. Going down stops at anything solid: there I stand on it again."
	| feet base target |
	aDistance = 0 ifTrue: [^ self].
	feet := self translation y.
	base := self body floorY ifNil: [feet].
	feet > (base + 5cm) ifTrue: [base := feet].
	target := base + aDistance max: SRAvatarBody bedrock.
	(aDistance < 0 and: [self solidBelowFeetAt: target]) ifTrue: [
		self body floorY: nil.
		^ self updateFloorMarker].
	self body floorY: (target > SRAvatarBody bedrock ifTrue: [target] ifFalse: [nil]).
	self translation: self translation x @ target @ self translation z.
	self updateFloorMarker
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 11/26/2026 18:55'
}
SRAvatar >> forget: anSRObject [
	contextMenu == anSRObject ifTrue: [contextMenu := nil].
	self allHands do: [:each | each ifNotNil: [each forget: anSRObject]].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/20/2026 18:04'
}
SRAvatar >> ghostAvatar [

	^ ghostAvatar
]

{
	#category : #'hand tracking',
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:49'
}
SRAvatar >> handTrackingHands [

	^ handTrackingHands ifNil: [#()]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'lege 7/3/2026 17:26'
}
SRAvatar >> hands [

	^ {self leftHand. self rightHand}
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 17:58'
}
SRAvatar >> headMarker [

	^ camera children detect: [:each | each isKindOf: SRHeadMarker] ifNone: [nil]
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 17:24'
}
SRAvatar >> headMarkerColor [

	^ self isControllerDriven
		ifTrue: [Color cyan]
		ifFalse: [Color orange]
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 17:58'
}
SRAvatar >> initialize [

	super initialize.
	
	leftHand := SRHand left avatar: self.
	rightHand := SRHand right avatar: self.
	camera := SRAvatarCamera new.
	renderer := SRNullRenderer new.

	self haloMode: SRHaloMode forbid.
	self addChildren: {leftHand. rightHand. camera}.
	camera
		addChild: SRSkyBox new;
		addChild: SRHeadMarker new.
	self updateHeadMarkerColor.
]

{
	#category : #input,
	#'squeak_changestamp' : 'leo-MCPServer 11/22/2026 16:35'
}
SRAvatar >> inputStrategy [

	^ inputStrategy
]

{
	#category : #input,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 17:58'
}
SRAvatar >> inputStrategy: anInputStrategy [

	inputStrategy ifNotNil: [:old |
		self world ifNotNil: [:aWorld | aWorld removeDependent: old].
		old detach].
	inputStrategy := anInputStrategy.
	self updateHeadMarkerColor.
	inputStrategy ifNil: [^ self].
	inputStrategy attachTo: self.
	self world ifNotNil: [:aWorld | aWorld addDependent: inputStrategy].
]

{
	#category : #testing,
	#'squeak_changestamp' : 'jl-MCPServer 11/20/2026 13:56'
}
SRAvatar >> isAvatar [

	^ true
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 11/22/2026 16:36'
}
SRAvatar >> isControllerDriven [

	^ inputStrategy notNil and: [inputStrategy isControllerInput]
]

{
	#category : #'out-of-body',
	#'squeak_changestamp' : 'lege 7/20/2026 17:50'
}
SRAvatar >> isOutOfBody [

	^ ghostAvatar notNil
]

{
	#category : #'hand tracking',
	#'squeak_changestamp' : 'leo-MCPServer 11/23/2026 16:15'
}
SRAvatar >> isUsing: aHand [

	^ aHand parent == self
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'MCPServer (jl) 11/16/2026 11:05'
}
SRAvatar >> keepOnHolodeck: aCorrection feet: feet [
	"Only a body standing at platform height is held, or the game terrain above would be fenced in too.
	A body already outside is not pulled back: it is falling."

	| half target clamp |
	(self world notNil and: [self world hasHolodeckFloor]) ifFalse: [^ aCorrection].
	feet y abs > 5cm ifTrue: [^ aCorrection].
	half := self world holodeckSize / 2 - self body halfWidth.
	(feet x abs > half or: [feet z abs > half]) ifTrue: [^ aCorrection].
	target := feet + aCorrection.
	clamp := [:v | (v max: half negated) min: half].
	^ Vector3
		x: (clamp value: target x) - feet x
		y: aCorrection y
		z: (clamp value: target z) - feet z
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'lege 10/8/2025 17:50'
}
SRAvatar >> leftHand [

	^ leftHand
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'MCPServer (jl) 11/16/2026 10:50'
}
SRAvatar >> locomotionEnabled [
	"Without an app deciding, the avatar walks only where there is a floor to walk on."

	^ locomotionEnabled ifNil: [
		self world
			ifNil: [false]
			ifNotNil: [:world | world hasHolodeckFloor]]
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 14:58'
}
SRAvatar >> locomotionEnabled: aBoolean [

	locomotionEnabled := aBoolean.
	aBoolean ifTrue: [lastRigTranslation := nil].
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:28'
}
SRAvatar >> locomotionStyle [
	^ self continuousLocomotion ifTrue: [#continuous] ifFalse: [#teleport]
]

{
	#category : #menu,
	#'squeak_changestamp' : 'jl-MCPServer 11/20/2026 13:48'
}
SRAvatar >> menuPlacementPositionForHand: aHand [
	"Orientation comes from the camera, see SRMenu>>setTransformAt:facingCamera:."
	self isControllerDriven ifFalse: [^ camera globalTranslation + (camera forward * 1m)].
	^ aHand globalTranslation
		+ (camera forward * self class menuSpawnDistance)
		+ (Vector3 up * self class menuSpawnLift)
]

{
	#category : #input,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:53'
}
SRAvatar >> onWorldChanged: oldWorld [

	super onWorldChanged: oldWorld.
	oldWorld ifNotNil: [
		oldWorld removeAvatar: self.
		oldWorld rendererOrchestrator rendererLeft: renderer.
		inputStrategy ifNotNil: [oldWorld removeDependent: inputStrategy]].
	self world ifNotNil: [:aWorld |
		aWorld addAvatar: self.
		aWorld rendererOrchestrator rendererJoined: renderer.
		inputStrategy ifNotNil: [aWorld addDependent: inputStrategy]].
]

{
	#category : #menus,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:26'
}
SRAvatar >> openAppMenuFor: anApp at: aPosition [

	^ contextMenu := (SRMenu
		appMenuFor: anApp
		at: aPosition
		facingCamera: self camera
		in: self world)
		avatar: self;
		yourself
]

{
	#category : #menu,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:26'
}
SRAvatar >> openContextMenuFor: anObject at: aPosition [

	^ contextMenu := (SRMenu
		contextMenuFor: anObject
		at: aPosition
		facingCamera: self camera
		in: self world)
		avatar: self;
		yourself
]

{
	#category : #menu,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:54'
}
SRAvatar >> openMenuForHand: aHand [

	| position |
	self closeContextMenu ifTrue: [^ self].
	aHand grabbedObject ifNil: [
		aHand morphPanelUnderRay ifNotNil: [:panel |
			(panel acceptsRightClickAt: aHand cursorPoint)
				ifTrue: [^ panel rightClickAt: aHand cursorPoint by: aHand]]].
	position := self menuPlacementPositionForHand: aHand.
	aHand grabbedObject ifNotNil: [:object | ^ self openContextMenuFor: object at: position].
	aHand appUnderRay
		ifNil: [self openWorldMenuAt: position]
		ifNotNil: [:app | self openAppMenuFor: app at: position].
]

{
	#category : #menu,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:26'
}
SRAvatar >> openWorldMenuAt: aPosition [

	^ contextMenu := (SRMenu
		worldMenuAt: aPosition
		facingCamera: self camera
		in: self world)
		avatar: self;
		yourself
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 15:15'
}
SRAvatar >> renderer [

	^ renderer
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:17'
}
SRAvatar >> renderer: aRenderer [

	self world ifNotNil: [:aWorld | aWorld rendererOrchestrator rendererLeft: renderer].
	renderer := aRenderer.
	self world ifNotNil: [:aWorld | aWorld rendererOrchestrator rendererJoined: renderer].
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 14:58'
}
SRAvatar >> restDeadband [

	^ 1 mm
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 14:58'
}
SRAvatar >> rigWasMovedExternally [

	lastRigTranslation ifNil: [^ true].
	^ (self translation - lastRigTranslation) length > 0.0001
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'lege 10/8/2025 17:50'
}
SRAvatar >> rightHand [

	^ rightHand
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 9/16/2026 14:39'
}
SRAvatar >> shoulderPosition [

	^ self camera globalTranslation - (0@0.3@0)
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 14:58'
}
SRAvatar >> snapBodyUnderHead: head floorY: feetY [

	self body restAt: (Vector3 x: head x y: feetY z: head z).
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'jl-MCPServer 11/23/2026 18:03'
}
SRAvatar >> solidBelowFeetAt: aY [
	| head |
	camera ifNil: [^ false].
	head := camera globalTranslation.
	^ (SRSceneSolids forObject: self)
		solidInBoxCenter: (self body centreForFeet: head x @ aY @ head z)
		halfExtents: self body halfExtents
]

{
	#category : #stepping,
	#'squeak_changestamp' : 'MCPServer (jl) 11/16/2026 11:14'
}
SRAvatar >> step: deltaTime [

	self
		updateLocomotion: deltaTime;
		updateSmoothTurn: deltaTime.
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 15:41'
}
SRAvatar >> stickMotionFor: aHand dt: dt [

	| stick forward right flat |
	self stickWalksThePlayer ifFalse: [^ nil].
	aHand ifNil: [^ nil].
	aHand stickIsClaimed ifTrue: [^ nil].
	camera ifNil: [^ nil].
	stick := aHand inputState joystick vector.
	(stick x = 0 and: [stick y = 0]) ifTrue: [^ nil].
	flat := [:v |
		| horizontal |
		horizontal := Vector3 x: v x y: 0 z: v z.
		horizontal length < 0.001 ifTrue: [nil] ifFalse: [horizontal normalized]].
	forward := flat value: camera forward.
	right := flat value: camera right.
	(forward isNil or: [right isNil]) ifTrue: [^ nil].
	^ ((forward * stick y) + (right * stick x)) * (self class walkSpeed * self walkSpeedFactor * dt)
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:27'
}
SRAvatar >> stickWalksThePlayer [

	^ self continuousLocomotion
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 14:58'
}
SRAvatar >> teleportPreview [

	^ teleportPreview ifNil: [
		teleportPreview := SRTeleportPreview new.
		self world ifNotNil: [:w | w addChild: teleportPreview].
		teleportPreview]
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 14:58'
}
SRAvatar >> teleportTo: aGlobalPoint [

	| head feet delta |
	head := self camera globalTranslation.
	feet := head x @ self globalTranslation y @ head z.
	delta := aGlobalPoint - feet.

	self travellers do: [:each |
		each globalTranslation: each globalTranslation + delta].
	self translation: self translation + delta
]

{
	#category : #'out-of-body',
	#'squeak_changestamp' : 'lege 7/20/2026 17:50'
}
SRAvatar >> toggleOutOfBody [

	self isOutOfBody
		ifTrue: [self exitOutOfBody]
		ifFalse: [self enterOutOfBody]
]

{
	#category : #menu,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:54'
}
SRAvatar >> toggleWorldMenuAt: aPosition [

	self closeContextMenu ifFalse: [self openWorldMenuAt: aPosition].
]

{
	#category : #'hand tracking',
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRAvatar >> trackedHands [

	^ handTrackingHands ifNotNil: [:someHands | someHands collect: [:each | each trackedHand]]
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:26'
}
SRAvatar >> travellers [

	| found |
	found := OrderedCollection new.
	self sceneRoot allDo: [:each |
		((each travelsWith: self)
			and: [(each isWithin: self) not
			and: [found noneSatisfy: [:outer | each isWithin: outer]]])
				ifTrue: [found add: each]].
	^ found
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 14:58'
}
SRAvatar >> turnBy: degrees [

	| spin pivot offset |
	degrees = 0 ifTrue: [^ self].
	spin := Quaternion angle: degrees axis: Vector3 up.
	pivot := camera globalTranslation.
	offset := self translation - (pivot x @ self translation y @ pivot z).
	self
		translation: (pivot x @ self translation y @ pivot z) + (spin rotateVector: offset);
		rotation: spin * self rotation
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'jl-MCPServer 11/23/2026 18:03'
}
SRAvatar >> updateFloorMarker [
	"A faint square under the player while walking on a raised plane."
	| head |
	self body floorY ifNil: [
		floorMarker ifNotNil: [floorMarker remove. floorMarker := nil].
		^ self].
	(floorMarker isNil or: [floorMarker world isNil]) ifTrue: [
		self world ifNil: [^ self].
		floorMarker := SRCube new
			drawWires: true;
			color: (Color cyan alpha: 0.12);
			ignoreCollision: true;
			scale: 2m @ 2mm @ 2m;
			yourself.
		self world addChild: floorMarker].
	camera ifNil: [^ self].
	head := camera globalTranslation.
	floorMarker translation: head x @ (self body floorY - 1mm) @ head z
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 15:41'
}
SRAvatar >> updateFlying: deltaTime [
	"Right stick forward and back; sideways it turns, so only a mostly vertical push counts."
	| stick |
	rightHand ifNil: [^ self].
	rightHand stickIsClaimed ifTrue: [^ self].
	stick := rightHand inputState joystick vector.
	(stick y abs > 0.3 and: [stick y abs > stick x abs]) ifFalse: [^ self].
	self flyBy: stick y * self class flySpeed * (deltaTime asFloat min: 0.1)
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 17:58'
}
SRAvatar >> updateHeadMarkerColor [

	self headMarker ifNotNil: [:marker | marker color: self headMarkerColor]
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'jl-MCPServer 11/23/2026 18:03'
}
SRAvatar >> updateLocomotion: deltaTime [

	| dt head feetY correction |
	self locomotionEnabled ifFalse: [^ self].
	camera ifNil: [^ self].

	dt := deltaTime asFloat min: 0.1.
	dt <= 0.0 ifTrue: [^ self].

	self updateFlying: dt.
	self body floorY ifNotNil: [self updateFloorMarker].

	head := camera globalTranslation.

	feetY := self globalTranslation y.
	self rigWasMovedExternally
		ifTrue: [self snapBodyUnderHead: head floorY: feetY].
	correction := self
		walkCorrectionForHead: head
		floorY: feetY
		stickMotion: (self stickMotionFor: leftHand dt: dt)
		dt: dt.
	correction := self keepOnHolodeck: correction feet: head x @ feetY @ head z.
	self translation: self translation + correction.
	lastRigTranslation := self translation.
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 15:41'
}
SRAvatar >> updateSmoothTurn: deltaTime [
	self class turnStyle == #smooth ifFalse: [^ self].
	rightHand ifNil: [^ self].
	rightHand stickIsClaimed ifTrue: [^ self].
	self turnBy: rightHand joystick horizontal * self class smoothTurnSpeed * deltaTime.
]

{
	#category : #'hand tracking',
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRAvatar >> useControllerHands [

	self trackedHands ifNotNil: [:someTrackedHands |
		someTrackedHands do: [:each | self removeChild: each]].
	self handTrackingHands do: [:each | self removeChild: each].
	wristMenu ifNotNil: [:menu | self removeChild: menu].
	self addChildren: self hands.
	usesTrackedHands := false.
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'MCPServer (jl) 11/16/2026 10:50'
}
SRAvatar >> useDefaultLocomotion [

	locomotionEnabled := nil.
	lastRigTranslation := nil.
]

{
	#category : #'hand tracking',
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRAvatar >> useTrackedHands [

	self hands do: [:each | self removeChild: each].
	self addChildren: self trackedHands, self handTrackingHands.
	self addChild: self wristMenu.
	usesTrackedHands := true.
]

{
	#category : #'hand tracking',
	#'squeak_changestamp' : 'leo-MCPServer 11/23/2026 18:19'
}
SRAvatar >> usesTrackedHands [

	^ usesTrackedHands ifNil: [false]
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 14:58'
}
SRAvatar >> walkCorrectionForHead: head floorY: feetY stickMotion: motionOrNil dt: dt [

	| feet solids correction |
	feet := Vector3 x: head x y: feetY z: head z.

	solids := SRSceneSolids forObject: self.
	self body height: head y - feetY.

	(self body headInSolidAt: head in: solids) ifTrue: [^ Vector3 zero].
	self body feetAtX: head x z: head z.

	motionOrNil
		ifNil: [self body velocityX: 0.0 z: 0.0]
		ifNotNil: [:motion | self body velocityX: motion x / dt z: motion z / dt].
	self body applyPhysicsIn: solids dt: dt.
	^ self body position - feet
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'MCPServer (jl) 11/10/2026 19:06'
}
SRAvatar >> walkSpeedFactor [

	^ walkSpeedFactor ifNil: [1]
]

{
	#category : #locomotion,
	#'squeak_changestamp' : 'MCPServer (jl) 11/10/2026 19:36'
}
SRAvatar >> walkSpeedFactor: aNumber [

	walkSpeedFactor := aNumber.
]

{
	#category : #'hand tracking',
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:05'
}
SRAvatar >> wristMenu [

	^ wristMenu ifNil: [wristMenu := SRWristMenu new avatar: self]
]
