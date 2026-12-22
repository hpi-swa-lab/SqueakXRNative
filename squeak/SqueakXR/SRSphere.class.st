Class {
	#name : #SRSphere,
	#superclass : #SRObject,
	#instVars : [
		'color'
	],
	#category : #'SqueakXR-Objects'
}

{ #category : #rendering }
SRSphere >> collisionGeometry [

	^ SRCollisionSphere new
		center: self globalTranslation;
		radius: self globalScale x;
		object: self
]

{ #category : #accessing }
SRSphere >> color [

	^ color
]

{ #category : #accessing }
SRSphere >> color: aColor [

	color := aColor
]

{ #category : #initializing }
SRSphere >> initialize [

	super initialize.
	
	self color: Color red.
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'phkeese 12/21/2026 19:28'
}
SRSphere >> renderHighlightOn: aRenderer color: aColor [

		| xform |
	xform := self globalTransform * (Matrix4x4 withScale: 1.1 asVector3).
	aRenderer renderSphereTransformed:  xform withColor: aColor
]

{ #category : #rendering }
SRSphere >> renderOn: aSRRenderer [

	aSRRenderer renderSphereTransformed: self globalTransform withColor: self color.
]
