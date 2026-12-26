"
Colors the bodies inside it.
"
Class {
	#name : #SRPhysicsHighlighter,
	#superclass : #SRPhysicsArea,
	#instVars : [
		'originalColors'
	],
	#category : #'SqueakXR-Objects-Examples',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #initializing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRPhysicsHighlighter >> initialize [

	super initialize.
	originalColors := IdentityDictionary new.
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRPhysicsHighlighter >> onBodyEntered: aBody [

	(self visualsOf: aBody) do: [:each |
		originalColors at: each put: each color.
		each color: Color yellow].
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:06'
}
SRPhysicsHighlighter >> onBodyExited: aBody [

	(self visualsOf: aBody) do: [:each |
		(originalColors includesKey: each) ifTrue: [each color: (originalColors removeKey: each)]].
]

{
	#category : #private,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:04'
}
SRPhysicsHighlighter >> visualsOf: aBody [

	^ aBody children select: [:each | each respondsTo: #color:]
]
