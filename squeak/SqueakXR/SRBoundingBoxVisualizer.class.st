"
Draws the bounding box of every object in its world.
"
Class {
	#name : #SRBoundingBoxVisualizer,
	#superclass : #SRObject,
	#classVars : [
		'ShowBoundingBoxes'
	],
	#category : #'SqueakXR-Objects',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #constants,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:20'
}
SRBoundingBoxVisualizer class >> color [

	^ Color cyan alpha: 0.5
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:20'
}
SRBoundingBoxVisualizer class >> showBoundingBoxes [
	<preference: 'Debug bounding boxes'
		category: 'SqueakXR'
		description: 'Draw a half-transparent box around the bounds of every object.'
		type: #Boolean>

	^ ShowBoundingBoxes ifNil: [false]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:20'
}
SRBoundingBoxVisualizer class >> showBoundingBoxes: aBoolean [

	ShowBoundingBoxes := aBoolean.
	SRWorld current ifNotNil: [:world | world updateBoundingBoxVisualizer]
]

{
	#category : #menu,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:20'
}
SRBoundingBoxVisualizer class >> xrMenuToggle: aMenu [
	<xrMenu: #(world debug) label: #xrMenuToggleLabel: priority: 406>

	^ self showBoundingBoxes: self showBoundingBoxes not
]

{
	#category : #menu,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:20'
}
SRBoundingBoxVisualizer class >> xrMenuToggleLabel: aMenu [

	^ self showBoundingBoxes
		ifTrue: ['Debug bounding boxes: ON']
		ifFalse: ['Debug bounding boxes: OFF']
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:20'
}
SRBoundingBoxVisualizer >> boxedObjects [

	| world |
	world := self world.
	^ world allDescendantsSelect: [:each | each ~~ world and: [each ~~ self]]
]

{
	#category : #testing,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:20'
}
SRBoundingBoxVisualizer >> isBoundingBoxVisualizer [

	^ true
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:20'
}
SRBoundingBoxVisualizer >> renderInSecondPass [

	^ true
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:20'
}
SRBoundingBoxVisualizer >> renderOn: aSRRenderer [

	self boxedObjects do: [:each |
		aSRRenderer renderPlainCubeTransformed: each boundingBoxTransform withColor: self class color]
]
