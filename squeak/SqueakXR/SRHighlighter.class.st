"
Draws translucent boxes over highlighted objects for one frame, mixing the colors of overlapping requests.
"
Class {
	#name : #SRHighlighter,
	#superclass : #SRObject,
	#instVars : [
		'highlights'
	],
	#classVars : [
		'ShowBoundingBoxes'
	],
	#category : #'SqueakXR-Objects',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #constants,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:35'
}
SRHighlighter class >> boundingBoxColor [

	^ Color cyan alpha: 0.3
]

{
	#category : #constants,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:35'
}
SRHighlighter class >> boxInflation [

	^ Matrix4x4 withScale: (Vector3 x: 1.01 y: 1.01 z: 1.01)
]

{
	#category : #colors,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:35'
}
SRHighlighter class >> layer: aboveColor over: belowColor [

	| aboveWeight belowWeight alpha |
	aboveWeight := aboveColor alpha.
	belowWeight := belowColor alpha * (1 - aboveWeight).
	alpha := aboveWeight + belowWeight.
	alpha isZero ifTrue: [^ Color transparent].
	^ Color
		r: (aboveColor red * aboveWeight) + (belowColor red * belowWeight) / alpha
		g: (aboveColor green * aboveWeight) + (belowColor green * belowWeight) / alpha
		b: (aboveColor blue * aboveWeight) + (belowColor blue * belowWeight) / alpha
		alpha: alpha
]

{
	#category : #colors,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:35'
}
SRHighlighter class >> mix: aCollectionOfColors [

	^ aCollectionOfColors
		inject: Color transparent
		into: [:below :above | self layer: above over: below]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:35'
}
SRHighlighter class >> showBoundingBoxes [
	<preference: 'Debug bounding boxes'
		category: 'SqueakXR'
		description: 'Draw a translucent box around the bounds of every object.'
		type: #Boolean>

	^ ShowBoundingBoxes ifNil: [false]
]

{
	#category : #preferences,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:35'
}
SRHighlighter class >> showBoundingBoxes: aBoolean [

	ShowBoundingBoxes := aBoolean
]

{
	#category : #menu,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:35'
}
SRHighlighter class >> xrMenuToggle: aMenu [
	<xrMenu: #(world debug) label: #xrMenuToggleLabel: priority: 406>

	^ self showBoundingBoxes: self showBoundingBoxes not
]

{
	#category : #menu,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:35'
}
SRHighlighter class >> xrMenuToggleLabel: aMenu [

	^ self showBoundingBoxes
		ifTrue: ['Debug bounding boxes: ON']
		ifFalse: ['Debug bounding boxes: OFF']
]

{
	#category : #highlighting,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:35'
}
SRHighlighter >> addHighlightColored: aColor to: anSRObject [

	(highlights at: anSRObject ifAbsentPut: [OrderedCollection new]) add: aColor
]

{
	#category : #highlighting,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:35'
}
SRHighlighter >> boxedObjects [

	^ self world
		ifNil: [#()]
		ifNotNil: [:world | world allDescendantsSelect: [:each | each ~~ world and: [each ~~ self]]]
]

{
	#category : #highlighting,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:35'
}
SRHighlighter >> clear [

	highlights removeAll
]

{
	#category : #highlighting,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:35'
}
SRHighlighter >> colorFor: anSRObject [

	^ self class mix: (self requests at: anSRObject ifAbsent: [#()])
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:35'
}
SRHighlighter >> initialize [

	super initialize.
	highlights := IdentityDictionary new
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:35'
}
SRHighlighter >> renderOn: aSRRenderer [

	self requests keysAndValuesDo: [:object :colors |
		aSRRenderer
			renderPlainCubeTransformed: (object boundingBoxTransform composedWithLocal: self class boxInflation)
			withColor: (self class mix: colors)]
]

{
	#category : #highlighting,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:35'
}
SRHighlighter >> requests [

	| requests |
	self class showBoundingBoxes ifFalse: [^ highlights].
	requests := IdentityDictionary new.
	self boxedObjects do: [:each |
		requests at: each put: (OrderedCollection with: self class boundingBoxColor)].
	highlights keysAndValuesDo: [:object :colors |
		(requests at: object ifAbsentPut: [OrderedCollection new]) addAll: colors].
	^ requests
]
