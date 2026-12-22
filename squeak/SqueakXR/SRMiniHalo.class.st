Class {
	#name : #SRMiniHalo,
	#superclass : #SRHalo,
	#instVars : [
		'proxy',
		'view'
	],
	#category : #'SqueakXR-Halo'
}

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese-MCPServer 12/2/2026 14:50'
}
SRMiniHalo >> addHandles [ 
	
	view
		subtree: self world;
		center: self hand avatar.
	proxy globalTransform: self miniTransform * self target globalTransform.
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 11/20/2026 17:11'
}
SRMiniHalo >> initialize [

	super initialize.
	proxy := self addChild: SRMiniHaloProxy new.
	view := self addChild: (SRMiniView new
		scale: 0.1 asVector3)
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese-MCPServer 12/2/2026 14:50'
}
SRMiniHalo >> miniTransform [
	^ view miniTransform
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 11/2/2026 14:43'
}
SRMiniHalo >> miniTransformToGlobal: mini [
	^ self miniTransform inverseTransformation * mini
]
