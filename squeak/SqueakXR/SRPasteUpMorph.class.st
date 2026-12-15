Class {
	#name : #SRPasteUpMorph,
	#superclass : #PasteUpMorph,
	#classVars : [
		'PanelPlacement'
	],
	#category : #'SqueakXR-Morphic'
}

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:48'
}
SRPasteUpMorph class >> maximumPlacementDistance [

	^ 2m
]

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:48'
}
SRPasteUpMorph class >> minimumPlacementDistance [

	^ 30cm
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:48'
}
SRPasteUpMorph class >> panelPlacement [
	<preference: 'XR panel placement'
		category: 'SqueakXR'
		description: 'Where new windows open: inFrontOfCamera (straight ahead, before the first thing in view) or relativeToParent (in front of the panel with the keyboard focus).'
		type: #String>
	^ PanelPlacement ifNil: [#inFrontOfCamera]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:48'
}
SRPasteUpMorph class >> panelPlacement: aSymbol [

	PanelPlacement := aSymbol ifNotNil: [aSymbol asSymbol]
]

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:48'
}
SRPasteUpMorph class >> placementClearance [

	^ 10cm
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:40'
}
SRPasteUpMorph >> addedMorph: aMorph [
	"Balloon help must not catch the ray: it would take the hover from the morph it explains."
	| world panel |
	world := self currentXRWorld ifNil: [^ self].
	(SRIsAddingMorphsToWorldVariable value
		and: [aMorph shouldBeInMorphPanel]
		and: [aMorph isInMorphPanel not]) ifFalse: [^ self].
	panel := SRMorphPanel new
		morph: aMorph;
		globalTransform: (self panelTransformFor: aMorph in: world);
		yourself.
	aMorph isBalloonHelp ifTrue: [panel allDo: [:each | each ignoreCollision: true]].
	world addChild: panel.
]

{
	#category : #'dropping/grabbing',
	#'squeak_changestamp' : 'MCPServer 8/10/2026 13:55'
}
SRPasteUpMorph >> allowsMorphGrabbing [
	^false
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'lege 2/16/2026 17:34'
}
SRPasteUpMorph >> beWorldForProject: aProject [

	self privateOwner: nil.
	worldState := SRWorldState new.
	self addHand: HandMorph new.
	self setProperty: #automaticPhraseExpansion toValue: true.
	self setProperty: #optimumExtentFromAuthor toValue: Display extent.
	self startSteppingSubmorphsOf: self
]

{
	#category : #'pop-up menus',
	#'squeak_changestamp' : 'MCPServer (jl) 11/18/2026 18:51'
}
SRPasteUpMorph >> dismissEventFor: aMenu [
	| hand |
	hand := self hands
		detect: [:each | each mouseFocus == aMenu]
		ifNone: [self primaryHand].
	^ MouseButtonEvent new
		setType: #mouseDown
		position: hand position
		which: 0
		buttons: 0
		nClicks: 0
		hand: hand
		stamp: Sensor eventTimeNow
]

{
	#category : #'pop-up menus',
	#'squeak_changestamp' : 'MCPServer (jl) 11/18/2026 18:51'
}
SRPasteUpMorph >> dismissPopUpMenusExcept: aMorphOrNil [
	"An XR click goes straight to the morph of the panel it hits. A pop-up menu
	learns of a click outside it only through the hand's mouse focus, so it never would."
	| kept |
	kept := self popUpRootOf: aMorphOrNil.
	(self submorphs select: [:each |
		(each isKindOf: MenuMorph)
			and: [each stayUp not
			and: [kept isNil or: [(self popUpRootOf: each) ~~ kept]]]])
				do: [:menu |
					"Closing a submenu closes its parents, which may be later in the list."
					menu owner ifNotNil: [menu deleteIfPopUp: (self dismissEventFor: menu)]].
]

{
	#category : #'pop-up menus',
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:49'
}
SRPasteUpMorph >> handMenuPositionFor: aMorph [

	| hand |
	(aMorph isKindOf: MenuMorph) ifFalse: [^ nil].
	hand := SRClickingHandVariable value.
	(hand notNil and: [hand avatar notNil]) ifFalse: [^ nil].
	^ hand avatar menuPlacementPositionForHand: hand
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'lege 2/16/2026 17:31'
}
SRPasteUpMorph >> invalidRect: damageRect from: aMorph [

	self isWorldMorph
		ifTrue: [worldState recordDamagedRect: damageRect from: aMorph].
	^super invalidRect: damageRect from: aMorph
]

{
	#category : #'dropping/grabbing',
	#'squeak_changestamp' : 'MCPServer 8/10/2026 13:55'
}
SRPasteUpMorph >> morphToGrab: event [
	^ self allowsMorphGrabbing
		ifTrue: [super morphToGrab: event]
		ifFalse: [nil]
]

{
	#category : #'pop-up menus',
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:49'
}
SRPasteUpMorph >> nearestHitFrom: anEye toward: aDirection in: anXRWorld ignoring: anAvatar [

	^ ((SRRay origin: anEye forward: aDirection) castAll: anXRWorld)
		detect: [:hit |
			((hit point - anEye) dot: aDirection) > 0
				and: [hit object ~~ anAvatar and: [(hit object hasAncestor: anAvatar) not]]]
		ifNone: [nil]
]

{
	#category : #'pop-up menus',
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 18:05'
}
SRPasteUpMorph >> panelOfBalloonOwnerOf: aMorph in: anXRWorld [
	| owners |
	aMorph isBalloonHelp ifFalse: [^ nil].
	owners := aMorph balloonOwner ifNil: [^ nil] ifNotNil: [:balloonOwner | balloonOwner withAllOwners].
	anXRWorld allDo: [:each |
		(each isMorphPanel and: [owners includes: each morph]) ifTrue: [^ each]].
	^ nil
]

{
	#category : #'pop-up menus',
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 18:17'
}
SRPasteUpMorph >> panelOfClickedMenuOf: aMorph in: anXRWorld [
	(aMorph isKindOf: MenuMorph) ifFalse: [^ nil].
	^ SRClickedPanelVariable value ifNotNil: [:clickedPanel |
		(clickedPanel world == anXRWorld and: [clickedPanel morph notNil]) ifTrue: [clickedPanel]]
]

{
	#category : #'pop-up menus',
	#'squeak_changestamp' : 'MCPServer (jl) 11/18/2026 18:56'
}
SRPasteUpMorph >> panelOfParentMenuOf: aMorph in: anXRWorld [
	| parentMenu |
	(aMorph isKindOf: MenuMorph) ifFalse: [^ nil].
	parentMenu := aMorph popUpOwner ifNil: [^ nil] ifNotNil: [:item | item owner].
	parentMenu ifNil: [^ nil].
	anXRWorld allDo: [:each |
		(each isMorphPanel and: [each morph == parentMenu]) ifTrue: [^ each]].
	^ nil
]

{
	#category : #'pop-up menus',
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 18:35'
}
SRPasteUpMorph >> panelTransformFor: aMorph in: anXRWorld [
	"Submenus and balloon help stay on their panel, where Squeak put them in 2D; a menu opened by a click on a panel opens at the click. Another pop-up menu opens where the clicking hand is, as the XR menus do."
	(self panelOfParentMenuOf: aMorph in: anXRWorld) ifNotNil: [:parentPanel |
		^ self transformFor: aMorph besideMenuIn: parentPanel].
	(self panelOfBalloonOwnerOf: aMorph in: anXRWorld) ifNotNil: [:ownerPanel |
		^ self transformFor: aMorph besideMenuIn: ownerPanel].
	(self panelOfClickedMenuOf: aMorph in: anXRWorld) ifNotNil: [:clickedPanel |
		^ self transformFor: aMorph atClickOn: clickedPanel].
	(self handMenuPositionFor: aMorph) ifNotNil: [:position |
		^ self transformAt: position facingCameraOf: anXRWorld].
	^ self class panelPlacement = #relativeToParent
		ifTrue: [self transformAt: (self positionRelativeToParentIn: anXRWorld) facingCameraOf: anXRWorld]
		ifFalse: [self transformInFrontOfCameraIn: anXRWorld]
]

{
	#category : #'pop-up menus',
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:49'
}
SRPasteUpMorph >> placementDistanceFrom: anEye toward: aDirection in: anXRWorld ignoring: anAvatar [

	| hit distance |
	hit := self nearestHitFrom: anEye toward: aDirection in: anXRWorld ignoring: anAvatar.
	hit ifNil: [^ self class maximumPlacementDistance].
	distance := anEye distanceTo: hit point.
	distance > self class maximumPlacementDistance ifTrue: [^ self class maximumPlacementDistance].
	^ distance - self class placementClearance max: self class minimumPlacementDistance
]

{
	#category : #'pop-up menus',
	#'squeak_changestamp' : 'MCPServer (jl) 11/18/2026 18:51'
}
SRPasteUpMorph >> popUpRootOf: aMorphOrNil [
	| each root |
	each := aMorphOrNil.
	[each isKindOf: MenuMorph] whileTrue: [
		root := each.
		each := each popUpOwner ifNotNil: [:item | item owner]].
	^ root
]

{
	#category : #'pop-up menus',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 10:44'
}
SRPasteUpMorph >> positionInFrontOfFocusedPanelIn: anXRWorld [
	| focus eye toPanel |
	focus := anXRWorld keyboardFocus.
	(focus notNil and: [focus isMorphPanel and: [focus world == anXRWorld]]) ifFalse: [^ nil].
	eye := anXRWorld camera globalTranslation.
	toPanel := focus globalTranslation - eye.
	toPanel length < 40cm ifTrue: [^ nil].
	^ eye + (toPanel normalized * (toPanel length - 15cm))
]

{
	#category : #'pop-up menus',
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:49'
}
SRPasteUpMorph >> positionRelativeToParentIn: anXRWorld [

	| camera |
	camera := anXRWorld camera.
	^ (self positionInFrontOfFocusedPanelIn: anXRWorld)
		ifNil: [camera globalTranslation + (camera forward * 1.6m)]
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 15:24'
}
SRPasteUpMorph >> removedMorph: aMorph [

	| world |
	world := self currentXRWorld ifNil: [^ self].
	world morphicWorld == self ifFalse: [^ self].
	aMorph isInMorphPanel ifTrue: [
		world allDescendantsSelect: [:obj |
				obj isMorphPanel and: [obj morph = aMorph]]
			thenDo: [:panel |
				panel removeMorph.
				world removeChild: panel]].
]

{
	#category : #'pop-up menus',
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:49'
}
SRPasteUpMorph >> transformAt: aPosition alongViewOf: aCamera [
	"Looking straight up or down, world up is parallel to the view and cannot orient the panel."
	| up |
	up := (aCamera forward normalized dot: Vector3 up) abs > 0.99
		ifTrue: [aCamera up]
		ifFalse: [Vector3 up].
	^ Matrix4x4
		objectLookAt: aCamera globalTranslation
		from: aPosition
		up: up
]

{
	#category : #'pop-up menus',
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:49'
}
SRPasteUpMorph >> transformAt: aPosition facingCameraOf: anXRWorld [

	^ Matrix4x4
		objectLookAt: anXRWorld camera globalTranslation
		from: aPosition
		up: Vector3 up
]

{
	#category : #'pop-up menus',
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 18:35'
}
SRPasteUpMorph >> transformAt: aMorphPoint on: aPanel [
	"A little in front of the panel, so the two do not z-fight."
	| onPlane |
	onPlane := aPanel globalPointForMorphPoint: aMorphPoint.
	^ (Matrix4x4 withOffset: onPlane + (aPanel forward * 5mm) - aPanel globalTranslation)
		* aPanel globalTransform
]

{
	#category : #'pop-up menus',
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 18:35'
}
SRPasteUpMorph >> transformFor: aMenu atClickOn: aPanel [
	"Morphic pops a menu up at its own hand, which a click on a panel does not move."
	^ self transformAt: SRClickPointVariable value + (aMenu extent / 2) on: aPanel
]

{
	#category : #'pop-up menus',
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 18:35'
}
SRPasteUpMorph >> transformFor: aSubmenu besideMenuIn: aPanel [
	"Squeak has already put the submenu beside its item in 2D; the same offset on the parent's plane keeps that layout."
	^ self transformAt: aSubmenu center on: aPanel
]

{
	#category : #'pop-up menus',
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:49'
}
SRPasteUpMorph >> transformInFrontOfCameraIn: anXRWorld [

	| avatar camera eye direction distance |
	avatar := anXRWorld actingAvatar ifNil: [anXRWorld defaultAvatar].
	camera := avatar camera.
	eye := camera globalTranslation.
	direction := camera forward normalized.
	distance := self placementDistanceFrom: eye toward: direction in: anXRWorld ignoring: avatar.
	^ self transformAt: eye + (direction * distance) alongViewOf: camera
]
