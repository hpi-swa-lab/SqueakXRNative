"
Tests for SRHighlighter.
"
Class {
	#name : #SRHighlighterTest,
	#superclass : #TestCase,
	#category : #'SqueakXR-Tests-Objects',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #asserting,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:36'
}
SRHighlighterTest >> assertColor: actualColor closeTo: expectedColor [

	#(#red #green #blue #alpha) do: [:channel |
		self assert: ((actualColor perform: channel) - (expectedColor perform: channel)) abs < 0.01]
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:36'
}
SRHighlighterTest >> testAHighlightLastsUntilCleared [

	| highlighter renderer |
	highlighter := SRHighlighter new.
	renderer := SRTestRenderer flat.
	highlighter addHighlightColored: Color red to: SRObject new.
	highlighter renderOn: renderer.
	highlighter clear.
	highlighter renderOn: renderer.
	self assert: (renderer events select: [:each | each = #cube]) size = 1
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:36'
}
SRHighlighterTest >> testASingleHighlightKeepsItsColor [

	| highlighter object color |
	highlighter := SRHighlighter new.
	object := SRObject new.
	color := Color green alpha: 0.4.
	highlighter addHighlightColored: color to: object.
	self assertColor: (highlighter colorFor: object) closeTo: color
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:36'
}
SRHighlighterTest >> testOverlappingHighlightsBlendLikeStackedLayers [

	| highlighter object |
	highlighter := SRHighlighter new.
	object := SRObject new.
	highlighter
		addHighlightColored: (Color red alpha: 0.5) to: object;
		addHighlightColored: (Color blue alpha: 0.5) to: object.
	self
		assertColor: (highlighter colorFor: object)
		closeTo: (Color r: 1 / 3 g: 0 b: 2 / 3 alpha: 0.75)
]
