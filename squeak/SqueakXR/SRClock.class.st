Class {
	#name : #SRClock,
	#superclass : #SRObject,
	#instVars : [
		'text'
	],
	#category : #'SqueakXR-Objects-Misc'
}

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo 12/15/2026 12:10'
}
SRClock >> collisionGeometry [

	^ SRCollisionBox new
		center: self children first globalTranslation;
		size: 1m asVector3;
		rotation: self globalRotation;
		object: self
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo 12/14/2026 18:24'
}
SRClock >> initialize [

	super initialize.
	
	text := SRTextField new
		color: Color white;
		rotation: (Quaternion axis: Vector3 right angle: 90) * (Quaternion axis: Vector3 up angle: 180).
	
	self addChild: text.
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo 12/14/2026 18:32'
}
SRClock >> step: delta [

	
	text text: (String streamContents: [:s | Time current print24: true showSeconds: false on: s]).
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo 12/15/2026 12:09'
}
SRClock >> wantsGrab [

	^ true
]
