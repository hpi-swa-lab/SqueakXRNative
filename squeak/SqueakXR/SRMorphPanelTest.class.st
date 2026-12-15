Class {
	#name : #SRMorphPanelTest,
	#superclass : #TestCase,
	#instVars : [
		'xrWorld',
		'previousXRWorld',
		'morphicWorld',
		'avatar'
	],
	#category : #'SqueakXR-Tests-Morphic'
}

{
	#category : #support,
	#'squeak_changestamp' : 'jl-MCPServer 11/20/2026 12:50'
}
SRMorphPanelTest >> aim: aHand at: anObject [
	aHand selectTargetsFrom: {SRIntersectionResult new object: anObject; point: 0 @ 0 @ 0; distance: 1m; yourself}.
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:50'
}
SRMorphPanelTest >> assertAWindowOpensAt: aDistance [

	| camera toWindow |
	camera := avatar camera.
	toWindow := (self panelOf: (self withPanelPlacement: #inFrontOfCamera do: [self openWindowInMorphic]))
		globalTranslation - camera globalTranslation.
	self assert: (toWindow length - aDistance) abs < 1mm.
	self assert: (toWindow normalized dot: camera forward normalized) > 0.999
]

{
	#category : #running,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 15:24'
}
SRMorphPanelTest >> enterNewMorphicProject [

	xrWorld project: SRDummyMorphicProject new.
	morphicWorld := xrWorld morphicWorld.
	xrWorld morphicProjectEntered
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 15:55'
}
SRMorphPanelTest >> foldedPanel [

	| panel |
	panel := SRMorphPanel new morph: (Morph new extent: 800 @ 600); yourself.
	panel foldAt: 500 angle: 30.
	^ panel
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'jl-MCPServer 11/20/2026 11:13'
}
SRMorphPanelTest >> openTextInMorphic [
	"SystemWindow>>beKeyWindow needs a viewBox, which the test world only has once it is set."
	| window text |
	morphicWorld viewBox: (0 @ 0 extent: 800 @ 600).
	window := self openWindowInMorphic.
	text := TextMorph new contents: 'hello world'; yourself.
	window addMorph: text frame: (0 @ 0 corner: 1 @ 1).
	window fullBounds.
	^ text
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 18:18'
}
SRMorphPanelTest >> openTextPaneInMorphic [

	| window pane |
	morphicWorld viewBox: (0 @ 0 extent: 800 @ 600).
	window := self openWindowInMorphic.
	pane := PluggableTextMorph
		on: Workspace new
		text: #contents
		accept: #acceptContents:
		readSelection: nil
		menu: #codePaneMenu:shifted:.
	window addMorph: pane frame: (0 @ 0 corner: 1 @ 1).
	window fullBounds.
	^ pane
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'MCPServer 8/10/2026 15:15'
}
SRMorphPanelTest >> openWindowInMorphic [
	"A SystemWindow is one of the Morphs that answer #shouldBeInMorphPanel."

	| window |
	window := SystemWindow new.
	morphicWorld addMorph: window.
	^ window
]

{
	#category : #running,
	#'squeak_changestamp' : 'MCPServer (jl) 11/18/2026 18:56'
}
SRMorphPanelTest >> panelOf: aMorph [
	^ self panels detect: [:each | each morph == aMorph]
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'MCPServer 8/10/2026 15:15'
}
SRMorphPanelTest >> panels [

	^ xrWorld children select: [:each | each isMorphPanel]
]

{
	#category : #running,
	#'squeak_changestamp' : 'leo-MCPServer 11/20/2026 19:10'
}
SRMorphPanelTest >> setUp [

	super setUp.
	previousXRWorld := SRWorld current.
	xrWorld := SRWorld new.
	avatar := SRAvatar new.
	xrWorld addChild: avatar.
	xrWorld project: SRDummyMorphicProject new.
	SRWorld current: xrWorld.
	morphicWorld := xrWorld morphicWorld
]

{
	#category : #running,
	#'squeak_changestamp' : 'MCPServer 8/10/2026 15:16'
}
SRMorphPanelTest >> tearDown [

	"Delete before restoring: SRPasteUpMorph>>removedMorph: needs the XR world."
	morphicWorld ifNotNil: [morphicWorld submorphs do: [:each | each delete]].
	SRWorld current: previousXRWorld.
	super tearDown
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer (jl) 11/18/2026 18:51'
}
SRMorphPanelTest >> testAClickElsewhereDismissesAPopUpMenu [
	| menu sticky |
	menu := MenuMorph new.
	menu add: 'one' action: #yourself.
	sticky := MenuMorph new.
	sticky add: 'two' action: #yourself; stayUp: true.
	morphicWorld addMorphFront: menu; addMorphFront: sticky.
	morphicWorld dismissPopUpMenusExcept: menu.
	self assert: menu owner == morphicWorld.
	morphicWorld dismissPopUpMenusExcept: nil.
	self
		assert: menu owner isNil;
		assert: sticky owner == morphicWorld.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer (jl) 11/18/2026 18:51'
}
SRMorphPanelTest >> testAClickInACascadeKeepsTheWholeCascade [
	| parent item sub other |
	parent := MenuMorph new.
	parent add: 'more' action: #yourself.
	item := parent items first.
	sub := MenuMorph new.
	sub add: 'leaf' action: #yourself; popUpOwner: item.
	other := MenuMorph new.
	other add: 'elsewhere' action: #yourself.
	morphicWorld addMorphFront: parent; addMorphFront: sub; addMorphFront: other.
	morphicWorld dismissPopUpMenusExcept: parent.
	self
		assert: parent owner == morphicWorld;
		assert: sub owner == morphicWorld;
		assert: other owner isNil.
	morphicWorld dismissPopUpMenusExcept: nil.
	self
		assert: parent owner isNil;
		assert: sub owner isNil.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/20/2026 11:17'
}
SRMorphPanelTest >> testAGrabbedPanelFollowsTheHand [
	| panel target |
	panel := SRMorphPanel new.
	target := SRObject new.
	target position: 1m @ 2m @ -3m.
	panel dragTo: target globalTransform.
	self assert: target globalTransform equals: panel globalTransform.
]

{
	#category : #'tests - folding',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 15:55'
}
SRMorphPanelTest >> testAPointOnTheFoldedPaneMapsBackToItsMorphPoint [

	| panel side global |
	panel := self foldedPanel.
	side := panel sections last.
	global := side globalTransform localPointToGlobal: (650 - 500 / 300 - 0.5) @ 0 @ (300 / 600 - 0.5).
	self assert: side == (panel planeAt: global).
	self assert: ((panel morphPointForGlobalPoint: global) dist: 650 @ 300) < 0.5.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/20/2026 19:10'
}
SRMorphPanelTest >> testAPopUpMenuOpensAtTheClickingHand [
	| hand menu |
	hand := avatar rightHand.
	menu := MenuMorph new.
	menu add: 'one' action: #yourself.
	SRClickingHandVariable value: hand during: [morphicWorld addMorphFront: menu].
	self assert: ((self panelOf: menu) globalTranslation
		- (avatar menuPlacementPositionForHand: hand)) length < 1mm.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/20/2026 11:17'
}
SRMorphPanelTest >> testAPressHoldsTheMouseFocusUntilTheRelease [
	| text panel point hand |
	text := self openTextInMorphic.
	panel := self panelOf: text owner.
	hand := morphicWorld primaryHand.
	point := (text paragraph characterBlockForIndex: 1) center.
	panel mouseDownAt: point button: MouseButtonEvent redButton.
	self assert: text equals: hand mouseFocus.
	panel mouseUpAt: point.
	self assert: hand mouseFocus isNil.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/20/2026 11:24'
}
SRMorphPanelTest >> testAPressInsideASelectionStartsNoDragAndDrop [
	| text panel hand |
	text := self openTextInMorphic.
	text dragEnabled: true.
	text editor selectFrom: 1 to: 5.
	panel := self panelOf: text owner.
	hand := morphicWorld primaryHand.
	panel mouseDownAt: (text paragraph characterBlockForIndex: 2) center button: MouseButtonEvent redButton.
	self assert: (hand instVarNamed: 'mouseClickState') isNil.
	panel mouseUpAt: (text paragraph characterBlockForIndex: 2) center.
	self assert: hand submorphs isEmpty.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 18:35'
}
SRMorphPanelTest >> testARightClickMenuOpensOnTheClickedPanel [

	| pane panel menu menuPanel |
	pane := self openTextPaneInMorphic.
	panel := self panelOf: pane containingWindow.
	xrWorld keyboardFocus: nil.
	morphicWorld becomeActiveDuring: [
		panel whileClickedBy: avatar rightHand at: pane center do: [
			panel mouseDownAt: pane center button: MouseButtonEvent yellowButton.
			panel mouseUpAt: pane center]].
	menu := morphicWorld submorphs detect: [:each | each isKindOf: MenuMorph].
	menuPanel := self panelOf: menu.
	self
		assert: (menuPanel globalTranslation - ((panel globalPointForMorphPoint: pane center + (menu extent / 2)) + (panel forward * 5mm))) length < 1mm;
		assert: (menuPanel forward - panel forward) length < 0.001
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 18:18'
}
SRMorphPanelTest >> testARightPressOpensTheMorphicMenu [
	| pane panel menus |
	pane := self openTextPaneInMorphic.
	panel := self panelOf: pane containingWindow.
	morphicWorld becomeActiveDuring: [
		panel mouseDownAt: pane center button: MouseButtonEvent yellowButton.
		panel mouseUpAt: pane center].
	menus := morphicWorld submorphs select: [:each | each isKindOf: MenuMorph].
	self assert: 1 equals: menus size.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/20/2026 19:10'
}
SRMorphPanelTest >> testASubmenuOpensBesideItsParent [
	| parent sub parentPanel subPanel seam |
	parent := MenuMorph new.
	parent add: 'more' action: #yourself.
	SRClickingHandVariable value: avatar rightHand during: [
		morphicWorld addMorphFront: parent].
	sub := MenuMorph new.
	sub add: 'leaf' action: #yourself; popUpOwner: parent items first.
	sub position: parent topRight.
	morphicWorld addMorphFront: sub.
	parentPanel := self panelOf: parent.
	subPanel := self panelOf: sub.
	seam := (subPanel globalPointForMorphPoint: sub leftCenter)
		- (parentPanel globalPointForMorphPoint: parent rightCenter).
	self
		assert: ((seam - (parentPanel forward * 5mm)) length) < 1mm;
		assert: ((subPanel forward - parentPanel forward) length) < 0.001.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:50'
}
SRMorphPanelTest >> testAWindowOpenedByAClickKeepsItsDistance [
	| camera window |
	camera := avatar camera.
	window := SystemWindow new.
	self withPanelPlacement: #relativeToParent do: [
		SRClickingHandVariable value: avatar rightHand during: [
			morphicWorld addMorphFront: window]].
	self assert: (((self panelOf: window) globalTranslation
		- camera globalTranslation) length - 1.6m) abs < 1mm.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:50'
}
SRMorphPanelTest >> testAWindowOpensAtMostTwoMetersAhead [

	self assertAWindowOpensAt: 2m
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:50'
}
SRMorphPanelTest >> testAWindowOpensBeyondAHitThatIsTooFarAway [

	xrWorld addChild: (SRCube new translation: 0 @ 0 @ -2.55; yourself).
	self assertAWindowOpensAt: 2m
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:50'
}
SRMorphPanelTest >> testAWindowOpensInFrontOfTheActingAvatar [

	| other window toWindow |
	other := SRAvatar new.
	xrWorld addChild: other.
	other translation: 3 @ 0 @ 0.
	SRActingAvatarVariable value: other during: [
		window := self withPanelPlacement: #inFrontOfCamera do: [self openWindowInMorphic]].
	toWindow := (self panelOf: window) globalTranslation - other camera globalTranslation.
	self assert: (toWindow length - 2m) abs < 1mm
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:50'
}
SRMorphPanelTest >> testAWindowOpensInFrontOfThePanelWithTheKeyboardFocus [
	| camera working window toWorking toWindow |
	camera := avatar camera.
	morphicWorld viewBox: (0 @ 0 extent: 800 @ 600).
	working := self panelOf: self openWindowInMorphic.
	working globalTransform: (Matrix4x4
		objectLookAt: camera globalTranslation
		from: camera globalTranslation + (camera forward * 1m) + (Vector3 right * 0.3m)
		up: Vector3 up).
	xrWorld keyboardFocus: working.
	window := self withPanelPlacement: #relativeToParent do: [self openWindowInMorphic].
	toWorking := working globalTranslation - camera globalTranslation.
	toWindow := (self panelOf: window) globalTranslation - camera globalTranslation.
	self assert: toWindow length < toWorking length.
	self assert: (toWindow normalized dot: toWorking normalized) > 0.999.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:50'
}
SRMorphPanelTest >> testAWindowOpensJustBeforeWhatIsInView [

	xrWorld addChild: (SRCube new translation: 0 @ 0 @ -1; yourself).
	self assertAWindowOpensAt: 40cm
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:50'
}
SRMorphPanelTest >> testAWindowRightBeforeTheCameraKeepsAMinimumDistance [

	xrWorld addChild: (SRCube new translation: 0 @ 0 @ -0.55; yourself).
	self assertAWindowOpensAt: SRPasteUpMorph minimumPlacementDistance
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer (jl) 11/18/2026 19:12'
}
SRMorphPanelTest >> testArrowKeysReachTheMenuHoldingTheKeyboardFocus [
	| window menu event |
	window := self openWindowInMorphic.
	menu := MenuMorph new.
	menu add: 'one' action: #yourself; add: 'two' action: #yourself.
	morphicWorld addMorphFront: menu.
	morphicWorld primaryHand newKeyboardFocus: menu.
	event := KeyboardEvent new
		setType: #keystroke
		buttons: 0
		position: window center
		keyValue: Character arrowDown asInteger
		keyCode: Character arrowDown asInteger
		hand: morphicWorld primaryHand
		stamp: 0.
	(self panelOf: window) deliverKeyboardEvent: event.
	self assert: menu selectedItem notNil.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 11:41'
}
SRMorphPanelTest >> testBalloonHelpOfAMorphOutsideAPanelGetsNoPanel [
	| button |
	button := SimpleButtonMorph new label: 'help'; yourself.
	SRMorphPanel withoutAddingToWorldDo: [morphicWorld addMorph: button].
	(NewBalloonMorph string: 'what it does' for: button)
		balloonOwner: button;
		popUpAt: button center forHand: morphicWorld primaryHand.
	self deny: (self panels anySatisfy: [:each | each morph isKindOf: NewBalloonMorph]).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 11:41'
}
SRMorphPanelTest >> testBalloonHelpShowsOnThePanelOfItsMorph [
	| window button windowPanel request balloon balloonPanel |
	window := self openWindowInMorphic.
	button := SimpleButtonMorph new label: 'help'; setBalloonText: 'what it does'; yourself.
	window addMorph: button.
	button position: window center.
	windowPanel := self panelOf: window.
	windowPanel hoverAt: button center.
	request := morphicWorld primaryHand valueOfProperty: #xrBalloonRequest.
	self assert: button == request first.
	windowPanel showBalloon: request.
	balloon := morphicWorld submorphs detect: [:each | each isKindOf: NewBalloonMorph].
	balloonPanel := self panelOf: balloon.
	self
		assert: ((balloonPanel forward - windowPanel forward) length) < 0.001;
		assert: balloonPanel ignoreCollision;
		assert: (balloonPanel allDescendantsSelect: [:each | each ignoreCollision not]) isEmpty.
	windowPanel hoverAt: nil.
	self deny: (self panels anySatisfy: [:each | each morph == balloon]).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer (jl) 11/18/2026 18:46'
}
SRMorphPanelTest >> testControlClickIsTheRightClick [
	| panel trigger other |
	panel := SRMorphPanel new.
	trigger := SRInputEventButton new button: #trigger; pressed: true; yourself.
	other := SRInputEventButton new button: #squeeze; pressed: true; yourself.
	self
		assert: MouseButtonEvent redButton
			equals: (panel morphicButtonFor: trigger controlDown: false);
		assert: MouseButtonEvent yellowButton
			equals: (panel morphicButtonFor: trigger controlDown: true);
		assert: (panel morphicButtonFor: other controlDown: true) isNil.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/20/2026 11:17'
}
SRMorphPanelTest >> testDraggingAcrossTextSelectsIt [
	| text panel start stop |
	text := self openTextInMorphic.
	panel := self panelOf: text owner.
	start := (text paragraph characterBlockForIndex: 1) center.
	stop := (text paragraph characterBlockForIndex: 6) leftCenter.
	panel mouseDownAt: start button: MouseButtonEvent redButton.
	panel pointerMovedTo: stop.
	panel mouseUpAt: stop.
	self assert: 'hello' equals: text editor selection asString.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 15:24'
}
SRMorphPanelTest >> testEnteringNewMorphicProjectKeepsMorphAlreadyThere [

	| window |
	window := self openWindowInMorphic.

	xrWorld morphicProjectEntered.

	self assert: (morphicWorld submorphs select: [:each | each == window]) size = 1.
	self assert: self panels size = 1
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 15:24'
}
SRMorphPanelTest >> testEnteringNewMorphicProjectMovesPanelMorphThere [

	| window panel |
	window := self openWindowInMorphic.
	panel := self panels first.

	self enterNewMorphicProject.

	self assert: window owner == morphicWorld.
	self assert: panel morph == window.
	self assert: panel world == xrWorld.
	self assert: self panels size = 1
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer (jl) 11/16/2026 11:41'
}
SRMorphPanelTest >> testEveryPanelHasItsResizers [

	self assert: SRMorphPanel new resizers size equals: SRResizer corners size.
]

{
	#category : #'tests - folding',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 15:55'
}
SRMorphPanelTest >> testFoldingKeepsTheMainPaneInPlace [

	| panel point global |
	panel := SRMorphPanel new morph: (Morph new extent: 800 @ 600); yourself.
	point := 200 @ 300.
	global := panel globalPointForMorphPoint: point.
	panel foldAt: 500 angle: 30.
	self assert: 2 equals: panel sections size.
	self assert: ((panel morphPointForGlobalPoint: global) dist: point) < 0.5.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer (jl) 11/18/2026 19:12'
}
SRMorphPanelTest >> testHoveringAMenuItemSelectsIt [
	| menu panel item |
	menu := MenuMorph new.
	menu add: 'one' action: #yourself; add: 'two' action: #yourself.
	morphicWorld addMorphFront: menu.
	menu fullBounds.
	panel := self panelOf: menu.
	item := menu items second.
	panel hoverAt: item center.
	self assert: menu selectedItem == item.
	panel hoverAt: menu items first center.
	self assert: menu selectedItem == menu items first.
	panel hoverAt: nil.
	self assert: (panel instVarNamed: 'hoveredMorphs') isEmpty.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer (jl) 11/18/2026 19:13'
}
SRMorphPanelTest >> testHoveringAnItemWithASubmenuOpensItBesideTheMenu [
	| menu sub |
	sub := MenuMorph new.
	sub add: 'leaf' action: #yourself.
	"Never displayed, so it has no view box for Squeak to fit the submenu into."
	morphicWorld viewBox: (0 @ 0 extent: 1600 @ 1200).
	menu := MenuMorph new.
	menu add: 'more' subMenu: sub.
	morphicWorld addMorphFront: menu.
	menu fullBounds.
	(self panelOf: menu) hoverAt: menu items first center.
	self
		assert: sub owner == morphicWorld;
		assert: (self panels anySatisfy: [:each | each morph == sub]).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 11:41'
}
SRMorphPanelTest >> testHoveringReachesMorphsThatTrackThePointer [
	| window toggle holder panel |
	window := self openWindowInMorphic.
	holder := ValueHolder new contents: #a; yourself.
	toggle := SWASegmentedToggle new
		target: holder getSelector: #contents setSelector: #contents:;
		segments: {#a -> 'Alpha'. #b -> 'Beta'};
		yourself.
	toggle extent: toggle width @ 30.
	window addMorph: toggle.
	toggle position: window center.
	panel := self panelOf: window.
	panel hoverAt: toggle left + toggle segmentEdges second + 10 @ toggle center y.
	self assert: 'Beta' equals: toggle balloonText.
	self assert: 'Beta' equals: (morphicWorld primaryHand valueOfProperty: #xrBalloonRequest) second.
	panel hoverAt: toggle left + toggle shift + 5 @ toggle center y.
	self assert: 'Alpha' equals: toggle balloonText.
	self assert: 'Alpha' equals: (morphicWorld primaryHand valueOfProperty: #xrBalloonRequest) second.
	panel hoverAt: nil.
	self assert: nil equals: toggle balloonText.
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'MCPServer 8/11/2026 15:31'
}
SRMorphPanelTest >> testMorphInPanel [

	| morph panel |
	morph := Morph new.
	panel := SRMorphPanel new.
	
	self deny: morph isInMorphPanel.
	panel morph: morph.
	self assert: morph isInMorphPanel.
]

{
	#category : #'tests - folding',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 15:57'
}
SRMorphPanelTest >> testMorphPointsSurviveTheRoundTripOnBothSidesOfTheFold [

	| panel |
	panel := self foldedPanel.
	{100 @ 50. 499 @ 300. 501 @ 300. 790 @ 590} do: [:point |
		self assert: ((panel morphPointForGlobalPoint: (panel globalPointForMorphPoint: point)) dist: point) < 0.5].
	self assert: ((panel globalPointForMorphPoint: 650 @ 300) - (panel plane globalTransform localPointToGlobal: (650 / 800 - 0.5) @ 0 @ 0)) length > 1cm.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 11/20/2026 12:55'
}
SRMorphPanelTest >> testOnlyPointsOnTheMorphTakeARightClick [
	| window panel |
	window := self openWindowInMorphic.
	panel := self panelOf: window.
	self
		assert: (panel acceptsRightClickAt: (panel globalPointForMorphPoint: window center));
		deny: (panel acceptsRightClickAt: (panel globalPointForMorphPoint: window bottomRight + (20 @ 20))).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer 8/10/2026 15:15'
}
SRMorphPanelTest >> testOpeningMorphInMorphicCreatesPanelInXR [

	| window |
	self assert: self panels isEmpty.
	window := self openWindowInMorphic.

	self assert: self panels size = 1.
	self assert: self panels first morph == window.
	self assert: window isInMorphPanel
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer 8/10/2026 15:15'
}
SRMorphPanelTest >> testRemountingPanelInXRReaddsMorphToMorphic [

	| window panel |
	window := self openWindowInMorphic.
	panel := self panels first.
	panel remove.

	xrWorld addChild: panel.

	self assert: panel morph == window.
	self assert: panel detachedMorph isNil.
	self assert: (morphicWorld submorphs includes: window).
	self assert: window owner == morphicWorld.
	self assert: window isInMorphPanel.
	"The remounted Morph must not make SRPasteUpMorph>>addedMorph: build a second panel."
	self assert: self panels size = 1
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer 8/11/2026 15:31'
}
SRMorphPanelTest >> testRemountingPanelWithoutMorphIsHarmless [

	| panel |
	panel := SRMorphPanel new.
	xrWorld addChild: panel.
	panel remove.

	xrWorld addChild: panel.

	self assert: panel morph isNil.
	self assert: panel detachedMorph isNil
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl 8/10/2026 17:49'
}
SRMorphPanelTest >> testRemovingAncestorDetachesNestedPanelMorph [
	
	| window panel group |
	window := self openWindowInMorphic.
	panel := self panels first.
	group := SRObject new.
	xrWorld addChild: group.
	group addChild: panel.

	xrWorld removeChild: group.

	self assert: panel parent == group.
	self assert: panel morph isNil.
	self assert: panel detachedMorph == window.
	self deny: (morphicWorld submorphs includes: window).

	xrWorld addChild: group.

	self assert: panel morph == window.
	self assert: panel detachedMorph isNil.
	self assert: (morphicWorld submorphs includes: window)
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 15:24'
}
SRMorphPanelTest >> testRemovingMorphFromStaleMorphicWorldKeepsPanel [

	| window |
	window := self openWindowInMorphic.
	xrWorld project: SRDummyMorphicProject new.

	window delete.

	self assert: self panels size = 1
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer 8/10/2026 15:15'
}
SRMorphPanelTest >> testRemovingPanelInXRRemovesMorphFromMorphic [

	| window panel |
	window := self openWindowInMorphic.
	panel := self panels first.

	panel remove.

	self assert: self panels isEmpty.
	self assert: panel morph isNil.
	self deny: (morphicWorld submorphs includes: window).
	self assert: window owner isNil.
	self deny: window isInMorphPanel.
	self assert: panel detachedMorph == window
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl 8/10/2026 17:49'
}
SRMorphPanelTest >> testReparentingPanelInsideWorldKeepsMorphInMorphic [

	| window panel group |
	window := self openWindowInMorphic.
	panel := self panels first.
	group := SRObject new.
	xrWorld addChild: group.

	group addChild: panel.

	self assert: panel parent == group.
	self assert: panel morph == window.
	self assert: panel detachedMorph isNil.
	self assert: (morphicWorld submorphs includes: window).
	self assert: window owner == morphicWorld
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer (jl) 11/16/2026 13:51'
}
SRMorphPanelTest >> testResizingTheMorphInMorphicResizesThePanel [

	| morph panel |
	morph := Morph new extent: 400 @ 300; yourself.
	panel := SRMorphPanel new morph: morph.
	morph extent: 800 @ 600.
	morph changed: #worldDrawn with: morph bounds.
	self assert: (panel resizerAt: #bottomRight) position x * panel pixelsPerMeter >= 400.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/20/2026 19:10'
}
SRMorphPanelTest >> testTheBButtonBesideTheMorphKeepsTheXRMenu [
	"Off the morph, e.g. on a resizer, so the right click queues nothing in the live UI process."
	| window panel hand |
	window := self openWindowInMorphic.
	panel := self panelOf: window.
	hand := avatar rightHand.
	hand selectTargetsFrom: {SRIntersectionResult new
		object: (panel children detect: [:each | each isKindOf: SRPlane]);
		point: (panel globalPointForMorphPoint: window bottomRight + (20 @ 20));
		distance: 1m;
		yourself}.
	avatar openMenuForHand: hand.
	self assert: avatar contextMenu notNil.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/20/2026 19:10'
}
SRMorphPanelTest >> testTheBButtonElsewhereKeepsTheXRMenu [
	| hand |
	hand := avatar rightHand.
	self aim: hand at: SRCube new.
	avatar openMenuForHand: hand.
	self assert: avatar contextMenu notNil.
]

{
	#category : #'tests - folding',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 15:55'
}
SRMorphPanelTest >> testTheFoldedPaneTurnsTowardTheFront [
	"Toward the reader, the way the alignment turns the panel."

	| panel side |
	panel := self foldedPanel.
	side := panel sections last.
	self assert: (side localPosition dot: Vector3 forward) > 0.
	self assert: ((side normal dot: panel plane normal) closeTo: 30 degreeCos).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/14/2026 17:47'
}
SRMorphPanelTest >> testTheOtherHandCannotTakeOverAPress [
	| panel left right |
	panel := SRMorphPanel new.
	left := SRInputEventButton new hand: #left; button: #trigger; pressed: false; yourself.
	right := SRInputEventButton new hand: #right; button: #trigger; pressed: false; yourself.
	self deny: (panel isOtherHand: right).
	panel beginPressBy: #left.
	self
		assert: (panel isOtherHand: right);
		deny: (panel isOtherHand: left).
	panel onButtonRelease: right.
	self assert: (panel isOtherHand: right).
	panel onButtonRelease: left.
	self deny: (panel isOtherHand: right).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer (jl) 11/16/2026 13:23'
}
SRMorphPanelTest >> testThePanelSizeDoesNotGrowWithTheDesktopScaleFactor [

	| morph panel |
	morph := Morph new extent: (1000 * RealEstateAgent scaleFactor) @ 500; yourself.
	panel := SRMorphPanel new morph: morph.
	self assert: (morph width / panel pixelsPerMeter closeTo: 1000 / SRMorphPanel pixelsPerMeter).
]

{
	#category : #tests,
	#'squeak_changestamp' : 'leo-MCPServer 11/20/2026 19:10'
}
SRMorphPanelTest >> testTheRayFindsThePanelThroughItsPlane [
	| panel plane hand |
	panel := self panelOf: self openWindowInMorphic.
	plane := panel children detect: [:each | each isKindOf: SRPlane].
	hand := avatar rightHand.
	self aim: hand at: plane.
	self assert: hand morphPanelUnderRay == panel.
]

{
	#category : #'tests - folding',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 15:55'
}
SRMorphPanelTest >> testUnfoldingShowsTheWholePlaneAgain [

	| panel |
	panel := self foldedPanel.
	self assert: panel plane ignoreCollision.
	panel foldAt: nil angle: 30.
	self assert: panel sections isEmpty.
	self deny: panel plane ignoreCollision.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'MCPServer (jl) 11/13/2026 15:45'
}
SRMorphPanelTest >> testWheelNotchesBecomeMorphicScrollUnits [
	| panel up down |
	panel := SRMorphPanel new.
	panel morph: Morph new.
	up := panel mouseWheelEventFor: 1.0 at: 10 @ 20.
	down := panel mouseWheelEventFor: -0.5 at: 10 @ 20.
	self
		assert: up isWheelUp;
		assert: 0 @ 120 equals: up wheelDelta;
		assert: 10 @ 20 equals: up position;
		assert: down isWheelDown;
		assert: 0 @ -60 equals: down wheelDelta.
]

{
	#category : #helpers,
	#'squeak_changestamp' : 'leo-MCPServer 12/14/2026 17:50'
}
SRMorphPanelTest >> withPanelPlacement: aSymbol do: aBlock [

	| previous |
	previous := SRPasteUpMorph classPool at: #PanelPlacement.
	SRPasteUpMorph panelPlacement: aSymbol.
	^ aBlock ensure: [SRPasteUpMorph classPool at: #PanelPlacement put: previous]
]
