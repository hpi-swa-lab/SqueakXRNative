"
A small button that is tapped with a finger instead of aimed at.
"
Class {
	#name : #SRWristMenuButton,
	#superclass : #SRCubeButton,
	#category : #'SqueakXR-HandTracking',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:54'
}
SRWristMenuButton class >> buttonSize [

	^ 7cm @ 3cm @ 0.5cm
]

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:58'
}
SRWristMenuButton class >> hoverColor [

	^ Color r: 0.52 g: 0.57 b: 0.66
]

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:58'
}
SRWristMenuButton class >> idleColor [

	^ Color r: 0.42 g: 0.46 b: 0.54
]

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 18:09'
}
SRWristMenuButton class >> pressDepth [

	^ 2cm
]

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:54'
}
SRWristMenuButton class >> textInset [

	^ 0.6cm
]

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:54'
}
SRWristMenuButton class >> textScale [

	^ 1.6cm
]

{
	#category : #geometry,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 18:05'
}
SRWristMenuButton >> faceNormal [

	^ self globalTransform localDirToGlobal: Vector3 backward
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:54'
}
SRWristMenuButton >> highlighted: aBoolean [

	self color: (aBoolean
		ifTrue: [self class hoverColor]
		ifFalse: [self class idleColor]).
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:54'
}
SRWristMenuButton >> initialize [

	super initialize.
	text scale: self class textScale asVector3.
	self text: ''''.
	self highlighted: false.
	self allDo: [:each | each ignoreCollision: true].
]

{
	#category : #geometry,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 18:39'
}
SRWristMenuButton >> isInFrontOf: aPoint [

	^ ((aPoint - self globalTranslation) dot: self faceNormal) > (self class buttonSize z / 2)
]

{
	#category : #geometry,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 18:09'
}
SRWristMenuButton >> isPressedBy: aPoint [

	| local halfSize |
	local := self globalTransform globalPointToLocal: aPoint.
	halfSize := self class buttonSize / 2.
	^ local x abs <= halfSize x
		and: [local y abs <= halfSize y
		and: [local z between: self class pressDepth negated and: halfSize z]]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 17:05'
}
SRWristMenuButton >> text: aString [

	super text: aString.
	cube scale: self class buttonSize.
	text alignLeftIn: self class buttonSize inset: self class textInset.
]
