Class {
	#name : #SRMiniView,
	#superclass : #SRObject,
	#instVars : [
		'subtree',
		'center'
	],
	#category : #'SqueakXR-Halo'
}

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/2/2026 14:50'
}
SRMiniView >> center [

	^ center ifNil: [self subtree]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/2/2026 14:50'
}
SRMiniView >> center: anSRObject [

	center := anSRObject
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese-MCPServer 12/2/2026 14:50'
}
SRMiniView >> miniTransform [ 

	"Answer a transform with the following properties:
	1. Our subtree is centered
	2. ...looking forward
	3. ...scaled proportionally to a scale of 1m
	"
	| xform |
	xform := self globalTransform.
	self subtree ifNotNil: [:top | | invT invR invS |
		invT := Matrix4x4 withOffset: self center globalTranslation negated.
		invR := top globalRotation inverse asMatrix4x4.
		invS := Matrix4x4 withScale: 1 / (top globalScale max asVector3).
		xform := xform * invS * invR * invT
	].
	^xform
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 11/20/2026 16:48'
}
SRMiniView >> renderObjects: rendering on: aRenderer [

	| object |
	aRenderer withTransform: self miniTransform do: [
		[rendering isEmpty] whileFalse: [
			object := rendering removeFirst.
			[object renderMiniOn: aRenderer]
			on: Error do: ["Don't care about rendering errors here!"]
		]
	]
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 11/20/2026 16:57'
}
SRMiniView >> renderOn: aRenderer [

	| renderingObjects |
	renderingObjects := self subtree ifNil: [^self] ifNotNil: [:tree | 
		tree allDescendantsSelect: [:obj | obj ~= self and: [obj isRendering]]
	].
	self renderObjects: renderingObjects on: aRenderer.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 11/3/2026 15:48'
}
SRMiniView >> subtree [
	^ subtree
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 11/3/2026 15:48'
}
SRMiniView >> subtree: anObject [
	subtree := anObject
]
