"
Tests for the player rig. An SRAvatar builds its own hands and camera, so locomotion can be exercised without an SRWorld -- which matters, because the only live world belongs to the person wearing the headset.
"
Class {
	#name : #SRAvatarTest,
	#superclass : #TestCase,
	#instVars : [
		'savedLocomotionStyle',
		'savedWalkSpeed'
	],
	#category : #'SqueakXR-Tests-Objects',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 14:29'
}
SRAvatarTest >> aim: aHand at: anObject [

	aHand instVarNamed: #firstIntersection put: (SRIntersectionResult new object: anObject; yourself)
]

{
	#category : #building,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 14:59'
}
SRAvatarTest >> avatarOnFloorAtY: aHeight [

	| scene avatar |
	scene := SRObject new.
	scene addChild: (SRPlane new
		scale: 40 @ 1 @ 40;
		translation: 0 @ aHeight @ 0;
		solid: true;
		yourself).
	avatar := SRAvatar new.
	scene addChild: avatar.
	avatar
		locomotionEnabled: true;
		translation: 0 @ aHeight @ 0.
	^ avatar
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 19:40'
}
SRAvatarTest >> morphPanelIn: aWorld [

	^ aWorld addChild: SRMorphPanel new
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 19:40'
}
SRAvatarTest >> planeOf: aMorphPanel [

	^ aMorphPanel children detect: [:each | each isKindOf: SRPlane]
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:28'
}
SRAvatarTest >> setUp [

	super setUp.
	savedLocomotionStyle := #(#ContinuousLocomotionOnDesktop #ContinuousLocomotionInXR) collect: [:each | SRAvatar classPool at: each].
	savedWalkSpeed := SRAvatar classPool at: #WalkSpeed ifAbsent: [nil].
	SRAvatar continuousLocomotionOnDesktop: nil; continuousLocomotionInXR: nil.
	SRAvatar classPool at: #WalkSpeed put: nil.
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:28'
}
SRAvatarTest >> tearDown [

	SRAvatar
		continuousLocomotionOnDesktop: savedLocomotionStyle first;
		continuousLocomotionInXR: savedLocomotionStyle second.
	SRAvatar classPool at: #WalkSpeed put: savedWalkSpeed.
	super tearDown.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 14:36'
}
SRAvatarTest >> testCancellingTheTeleportAimHidesTheWholePreviewWithoutTeleporting [

	| avatar before ground |
	avatar := SRAvatar new.
	ground := SRPlane new scale: Vector3 one * 100; solid: true; yourself.
	avatar teleportPreview showArc: (SRBallisticArc new
		origin: 0 @ 1.6 @ 0 direction: 0 @ 0 @ -1;
		castIn: ground;
		yourself).
	self assert: avatar teleportPreview landingPoint notNil.
	before := avatar translation.
	avatar cancelTeleportAim.
	avatar commitTeleport.
	self assert: before equals: avatar translation.
	self deny: (avatar teleportPreview children anySatisfy: [:each | each visible]).
	self assert: nil equals: avatar teleportPreview landingPoint.
]

{
	#category : #'\'tests - locomotion\'',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:28'
}
SRAvatarTest >> testDesktopAndHeadsetAvatarsHaveTheirOwnLocomotion [
	| desktop headset |
	desktop := SRAvatar inputStrategy: SRDesktopInputStrategy new renderer: SRTestRenderer flat.
	headset := SRAvatar inputStrategy: SRXRControllerInputStrategy new renderer: SRTestRenderer xr.
	SRAvatar continuousLocomotionOnDesktop: true; continuousLocomotionInXR: false.
	self assert: desktop stickWalksThePlayer.
	self assert: #teleport equals: headset locomotionStyle.
	headset continuousLocomotion: true.
	desktop continuousLocomotion: false.
	self assert: SRAvatar continuousLocomotionInXR.
	self deny: SRAvatar continuousLocomotionOnDesktop.
]

{
	#category : #'tests - locomotion',
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 14:59'
}
SRAvatarTest >> testDuckingDoesNotMoveTheRig [

	| avatar |
	avatar := self avatarOnFloorAtY: 0.
	avatar snapBodyUnderHead: 0 @ 1.8 @ 0 floorY: 0.
	#(1.8 1.3 0.9 1.8) do: [:eye |
		| correction |
		correction := avatar
			walkCorrectionForHead: 0 @ eye @ 0
			floorY: 0
			stickMotion: nil
			dt: 0.05.
		self assert: correction y abs < 0.01].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 17:58'
}
SRAvatarTest >> testEveryAvatarHasAHeadMarkerColoredByItsInput [

	| avatar |
	self assert: SRAvatar xr headMarker color = Color cyan.
	self assert: SRAvatar desktop headMarker color = Color orange.
	avatar := SRAvatar new.
	avatar inputStrategy: SRXRControllerInputStrategy new.
	self assert: avatar headMarker color = Color cyan.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 14:59'
}
SRAvatarTest >> testGhostEyesAndRaysBothPointForward [

	| ghost named |
	ghost := SRGhostAvatar new.
	named := [:name |
		ghost allDescendantsDetect: [:each | each name = name] ifNone: [nil]].
	#('GhostLeftEye' 'GhostRightEye' 'GhostLeftPupil' 'GhostRightPupil'
	  'GhostLeftRay' 'GhostRightRay' 'GhostGaze') do: [:name |
		self assert: (named value: name) notNil description: name , ' is missing'.
		self
			assert: ((named value: name) translation dot: Vector3 forward) > 0
			description: name , ' is on the back of the head'].

	self assert: ((named value: 'GhostRightEye') translation dot: Vector3 right) > 0.
	self assert: ((named value: 'GhostLeftEye') translation dot: Vector3 right) < 0.
]

{
	#category : #'tests - locomotion',
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 14:59'
}
SRAvatarTest >> testLeaningIntoAWallDoesNotMoveTheWorld [

	| avatar correction |
	avatar := self avatarOnFloorAtY: 0.

	avatar parent addChild: (SRPlane new
		scale: 4 @ 1 @ 4;
		rotation: (Quaternion angle: 90 axis: Vector3 forward);
		translation: 2 @ 2 @ 0;
		solid: true;
		yourself).
	avatar snapBodyUnderHead: 1.0 @ 1.8 @ 0 floorY: 0.

	correction := avatar
		walkCorrectionForHead: 2.0 @ 1.8 @ 0
		floorY: 0
		stickMotion: nil
		dt: 0.05.
	self assert: correction length equals: 0.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:28'
}
SRAvatarTest >> testLeftStickWalksUntilATriggerSelectsTheAimedPanel [
	| avatar world panel |
	avatar := SRAvatar new.
	avatar continuousLocomotion: true.
	avatar leftHand inputState joystick vertical: 1.
	world := SRWorld new.
	panel := SRMorphPanel new.
	world addChild: panel.
	self aim: avatar leftHand at: (panel children detect: [:each | each isKindOf: SRPlane]).
	self assert: (avatar stickMotionFor: avatar leftHand dt: 0.1) notNil.
	world keyboardFocus: panel.
	self assert: nil equals: (avatar stickMotionFor: avatar leftHand dt: 0.1).
	self aim: avatar leftHand at: SRObject new.
	self assert: (avatar stickMotionFor: avatar leftHand dt: 0.1) notNil.
]

{
	#category : #'tests - locomotion',
	#'squeak_changestamp' : 'MCPServer (leo) 11/9/2026 15:32'
}
SRAvatarTest >> testLocomotionIsOffUntilAnApplicationAsksForIt [

	| avatar before |
	avatar := SRAvatar new.
	self deny: avatar locomotionEnabled.
	avatar translation: 0 @ 10 @ 0.
	before := avatar translation.
	20 timesRepeat: [avatar updateLocomotion: 0.016].
	self assert: avatar translation equals: before.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:46'
}
SRAvatarTest >> testOnlyItsOwnAvatarSeesTheSkyBox [

	| avatar skyBox |
	avatar := SRAvatar new.
	skyBox := avatar camera children detect: [:each | each isKindOf: SRSkyBox].
	SRRenderingAvatarVariable value: avatar during: [self assert: skyBox isDescendantOfCurrentlyRenderingAvatar].
	SRRenderingAvatarVariable value: SRAvatar new during: [self deny: skyBox isDescendantOfCurrentlyRenderingAvatar].
	self deny: skyBox isDescendantOfCurrentlyRenderingAvatar.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 19:40'
}
SRAvatarTest >> testRightStickSmoothTurnsUnlessTheAimedMorphPanelHasFocus [

	| saved avatar facing world panel |
	saved := SRAvatar turnStyle.
	[SRAvatar turnStyle: #smooth.
	avatar := SRAvatar new.
	world := SRWorld new.
	panel := self morphPanelIn: world.
	world keyboardFocus: panel.
	facing := avatar rotation.
	avatar rightHand joystick horizontal: 1.
	self aim: avatar rightHand at: (self planeOf: panel).
	avatar updateSmoothTurn: 0.5.
	self assert: facing equals: avatar rotation.
	world keyboardFocus: nil.
	avatar updateSmoothTurn: 0.5.
	self deny: facing = avatar rotation]
		ensure: [SRAvatar turnStyle: saved].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 19:40'
}
SRAvatarTest >> testRightStickSnapTurnsUnlessTheAimedMorphPanelHasFocus [

	| saved avatar action facing world panel |
	saved := SRAvatar turnStyle.
	[SRAvatar turnStyle: #snap.
	avatar := SRAvatar new.
	action := SRSnapTurnAction new hand: avatar rightHand; yourself.
	world := SRWorld new.
	panel := self morphPanelIn: world.
	world keyboardFocus: panel.
	facing := avatar rotation.
	avatar rightHand joystick horizontal: 1.
	self aim: avatar rightHand at: (self planeOf: panel).
	action run: avatar rightHand inputState.
	self assert: facing equals: avatar rotation.
	world keyboardFocus: nil.
	action run: avatar rightHand inputState.
	self assert: facing equals: avatar rotation.
	avatar rightHand joystick horizontal: 0.
	action run: avatar rightHand inputState.
	avatar rightHand joystick horizontal: 1.
	action run: avatar rightHand inputState.
	self deny: facing = avatar rotation]
		ensure: [SRAvatar turnStyle: saved].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer (leo) 11/9/2026 15:32'
}
SRAvatarTest >> testSmoothTurningFollowsTheRightStick [

	| saved avatar expected |
	saved := SRAvatar turnStyle.
	[SRAvatar turnStyle: #smooth.
	avatar := SRAvatar new.
	avatar rightHand joystick horizontal: 1.
	avatar updateSmoothTurn: 0.5.
	expected := SRAvatar new
		turnBy: SRAvatar smoothTurnSpeed * 0.5;
		rotation.
	self assert: expected equals: avatar rotation]
		ensure: [SRAvatar turnStyle: saved].
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/25/2026 16:55'
}
SRAvatarTest >> testSmoothTurningLeavesTheStickToAFocusedPanelUnderTheRay [
	| saved avatar world panel before |
	saved := SRAvatar turnStyle.
	[SRAvatar turnStyle: #smooth.
	avatar := SRAvatar new.
	world := SRWorld new.
	panel := SRMorphPanel new.
	world addChild: panel.
	world keyboardFocus: panel.
	self aim: avatar rightHand at: (panel children detect: [:each | each isKindOf: SRPlane]).
	avatar rightHand joystick horizontal: 0.2.
	before := avatar rotation.
	avatar updateSmoothTurn: 0.5.
	self assert: before equals: avatar rotation.
	self aim: avatar rightHand at: SRObject new.
	avatar updateSmoothTurn: 0.5.
	self deny: before = avatar rotation]
		ensure: [SRAvatar turnStyle: saved].
]

{
	#category : #'tests - locomotion',
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 14:59'
}
SRAvatarTest >> testStandingOnTheFloorDoesNotFreezeTheCorrection [

	| avatar frozen |
	avatar := self avatarOnFloorAtY: 0.
	avatar snapBodyUnderHead: 0 @ 1.8 @ 0 floorY: 0.
	frozen := 0.
	20 timesRepeat: [
		| correction |
		correction := avatar
			walkCorrectionForHead: 0 @ 1.8 @ 0
			floorY: 0
			stickMotion: 0.02 @ 0 @ 0
			dt: 0.02.
		correction length < 0.0001 ifTrue: [frozen := frozen + 1]].
	self assert: frozen equals: 0.
]

{
	#category : #'tests - locomotion',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:28'
}
SRAvatarTest >> testStickWalksOnlyInContinuousStyle [

	| avatar |
	avatar := SRAvatar new.
	avatar continuousLocomotion: false.
	self deny: avatar stickWalksThePlayer.
	avatar continuousLocomotion: true.
	self assert: avatar stickWalksThePlayer.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:27'
}
SRAvatarTest >> testTeleportBringsOpenMenusAlongButLeavesThePreviewBehind [

	| scene avatar menu preview menuBefore target delta |
	scene := SRObject new.
	avatar := SRAvatar new translation: 10.0 @ 4.0 @ 10.0; yourself.
	avatar camera translation: -1.5 @ 1.7 @ -2.3.
	scene addChild: avatar.
	menu := SRMenu new translation: 1 @ 1.5 @ -2; avatar: avatar; yourself.
	scene addChild: menu.
	preview := SRTeleportPreview new translation: 9 @ 0 @ 9; yourself.
	scene addChild: preview.
	menuBefore := menu globalTranslation.
	self assert: (avatar travellers includes: menu).
	self deny: (avatar travellers includes: preview).

	target := 20 @ 0 @ -30.
	delta := target - (avatar camera globalTranslation x
		@ avatar globalTranslation y
		@ avatar camera globalTranslation z).
	avatar teleportTo: target.
	self assert: 0.001 > ((menu globalTranslation - (menuBefore + delta)) length).
	self assert: 0.001 > ((preview globalTranslation - (9 @ 0 @ 9)) length).
]

{
	#category : #'tests - locomotion',
	#'squeak_changestamp' : 'MCPServer (leo) 11/9/2026 15:32'
}
SRAvatarTest >> testTeleportLeavesNoCorrectionToWalkOff [

	| avatar head correction |
	avatar := self avatarOnFloorAtY: 0.
	head := 20.0 @ 1.8 @ -15.0.

	avatar updateLocomotion: 0.016.
	self deny: avatar rigWasMovedExternally.
	avatar translation: 20.0 @ 0.0 @ -15.0.
	self assert: avatar rigWasMovedExternally.
	avatar snapBodyUnderHead: head floorY: 0.
	correction := avatar
		walkCorrectionForHead: head
		floorY: 0
		stickMotion: nil
		dt: 0.05.
	self assert: correction length < 0.01.
]

{
	#category : #'\'tests\'',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:28'
}
SRAvatarTest >> testTeleportLeavesTheMenusOfOtherAvatarsBehind [
	| scene avatar other menu |
	scene := SRObject new.
	avatar := SRAvatar new.
	other := SRAvatar new.
	scene addChild: avatar; addChild: other.
	menu := SRMenu new translation: 1 @ 1.5 @ -2; avatar: other; yourself.
	scene addChild: menu.
	self deny: (avatar travellers includes: menu).
	avatar teleportTo: 20 @ 0 @ -30.
	self assert: 0.001 > ((menu globalTranslation - (1 @ 1.5 @ -2)) length).
	self assert: (other travellers includes: menu).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 14:59'
}
SRAvatarTest >> testTeleportPutsTheFeetOnTheTargetNotTheRigOrigin [

	| avatar target feet |
	avatar := SRAvatar new.
	avatar translation: 10.0 @ 4.0 @ 10.0.

	avatar camera translation: -1.5 @ 1.7 @ -2.3.
	target := 30.0 @ 7.0 @ 40.0.
	avatar teleportTo: target.
	feet := avatar camera globalTranslation x
		@ avatar globalTranslation y
		@ avatar camera globalTranslation z.
	self assert: (feet - target) length < 0.0001.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:31'
}
SRAvatarTest >> testTheDesktopAvatarIsDrivenByTheDesktopAndRendersTheWindow [

	| avatar |
	avatar := SRAvatar desktop.
	self deny: avatar isControllerDriven.
	self assert: (avatar renderer isKindOf: SRRaylibRendererFlat).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 17:54'
}
SRAvatarTest >> testTheXRAvatarIsDrivenByControllersAndRendersTheHeadset [

	| avatar |
	avatar := SRAvatar xr.
	self assert: avatar isControllerDriven.
	self assert: avatar renderer isXR.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/23/2026 16:15'
}
SRAvatarTest >> testTrackedHandsAreOnlyUsedOnceActive [

	| avatar |
	avatar := SRAvatar new enableHandTracking; yourself.
	self assert: (avatar trackedHands noneSatisfy: [:each | avatar isUsing: each]).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer 10/16/2026 15:50'
}
SRAvatarTest >> testTurningChangesFacingWithoutMovingTheHead [
	| avatar head facing |
	avatar := SRAvatar new.
	avatar translation: 10.0 @ 0.0 @ 10.0.
	avatar camera translation: -1.5 @ 1.7 @ -2.3.
	head := avatar camera globalTranslation.
	facing := avatar camera forward.
	avatar turnBy: 90.
	self assert: (avatar camera globalTranslation - head) length < 0.0001.
	self assert: ((avatar camera forward dot: facing) abs) < 0.0001.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 14:59'
}
SRAvatarTest >> testTurningPivotsOnTheHeadNotTheRigOrigin [

	| avatar before |
	avatar := SRAvatar new.
	avatar translation: 10.0 @ 0.0 @ 10.0.
	avatar camera translation: -1.5 @ 1.7 @ -2.3.
	before := avatar camera globalTranslation.
	#(45 90 90 90 45) do: [:each | avatar turnBy: each].
	self assert: ((avatar camera globalTranslation - before) length) < 0.0001.
]

{
	#category : #'tests - locomotion',
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 14:59'
}
SRAvatarTest >> testWalkingAboutTheRoomNeverMovesTheWorldSideways [

	| avatar |
	avatar := self avatarOnFloorAtY: 0.
	avatar snapBodyUnderHead: 0 @ 1.8 @ 0 floorY: 0.
	#(0.0 0.7 -1.1 0.4) do: [:x |
		| correction |
		correction := avatar
			walkCorrectionForHead: x @ 1.8 @ 0
			floorY: 0
			stickMotion: nil
			dt: 0.05.
		self assert: correction x abs < 0.0001.
		self assert: correction z abs < 0.0001].
]
