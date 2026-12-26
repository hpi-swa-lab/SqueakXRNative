Class {
	#name : #SRPlanets,
	#superclass : #SRObject,
	#instVars : [
		'count',
		'planets'
	],
	#category : #'SqueakXR-Objects-Examples'
}

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/15/2026 10:54'
}
SRPlanets >> initPlanets [

	self childrenCopy do: [:p | self removeChild: p].
	planets := OrderedCollection new.
	
	1 to: count do: [:idx | | planet |
		planet := SRObject new
			name: 'Planet ', idx asString;
			addChild: (SRSphere new
				scale: (ThreadSafeRandom next * 30cm + 10cm) asVector3;
				translation: 0 @ (30cm * idx + 100cm) @ 0);
				yourself.
		self addChild: planet.
		planets add: planet]
]

{ #category : #'as yet unclassified' }
SRPlanets >> initialize [

	super initialize.

	count := 5.
	
	self initPlanets.
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'lege 11/11/2025 18:24'
}
SRPlanets >> step: deltaTime [

	planets withIndexDo: [:planet :index | | rand |
		rand := (index * 10000 * 12.9898 * 43758.5453123) sin fractionPart.
		planet rotation: (
			Quaternion
				axis: Vector3 forward
				angle: (
					(DateAndTime now asDuration asMilliSeconds * 0.01
						* (planets size + 1 - index)) \\ 360
					+ (rand * 360)))]
]
