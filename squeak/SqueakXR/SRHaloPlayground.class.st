Class {
	#name : #SRHaloPlayground,
	#superclass : #SRObject,
	#instVars : [
		'planets'
	],
	#category : #'SqueakXR-Halo'
}

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/21/2026 17:30'
}
SRHaloPlayground >> createPlanets [ 

	"Create a (wrong, intentionally) solar system where the intemediary objects are missing."
	
	planets := OrderedCollection new.
	self addChild: (SRSphere new
		scale: 50cm asVector3;
		color: Color orange
	).
	
	
	"Three planets, at increasing orbits. Each as a child of an intermediary object "
	1 to: 3 do: [:idx | | planet |
		planet := SRObject new
			name: 'Planet ', idx asString;
			addChild: (SRSphere new
				scale: (ThreadSafeRandom next * 30cm + 10cm) asVector3;
				translation: 0 @ (30cm * idx + 100cm) @ 0).
		planets add: planet].
	self addChildren: planets
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/21/2026 19:32'
}
SRHaloPlayground >> createTable [ 
	
	| table |
	table := SRObject new.
	"4 legs"
	{#(-0.9 -0.3). #(-0.9 0.3). #(0.9 -0.3). #(0.9 0.3)} do: [:pos |
		table addChild: (SRCube new
			scale: 10cm@60cm@10cm;
			color: Color mocha;
			position: (pos first)@(30cm)@(pos second);
			name: 'Table Leg'
		)
	].

	"top plate"
	table addChild: (SRCube new
		scale: 190cm@4cm@70cm;
		position: 0@62cm@0;
		color: Color mocha);
		name: 'Table Top'.

	"book with red cover a title"
	table addChild: (SRObject new
		name: 'Book';
		addChild: (SRCube new
			name: 'Book Cover';
			scale: 20cm@3cm@25cm;
			color: Color red);
		addChild: (SRTextField new
			name: 'Book Title';
			text: 'BigTalk';
			scale: 2cm asVector3;
			position: -3cm@1.6cm@ -5cm
		);
		position: -40cm@65.5cm@0;
		rotation: (Quaternion angle: 30 axis: Vector3 up)
		yourself
	).
	
	"plate with an apple"
	table addChild: (SRSphere new
		name: 'Plate';
		scale: 20cm@1cm@20cm;
		color: Color white;
		position: 40cm@64.5cm@ -10cm;
		addChild: (SRSphere new
			name: 'Apple';
			color: Color green;
			scale: 0.5@10@0.5;
			position: 0@5.5@0);
		yourself
	).

	self addChild: table
	
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/21/2026 17:31'
}
SRHaloPlayground >> initialize [ 

	super initialize.
	self
		createPlanets;
		createTable
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/21/2026 17:31'
}
SRHaloPlayground >> movePlanets: deltaTime [

	"Dutyfully stolen from SRPlanets. Thx Leo!"
	planets
		withIndexDo: [ :planet :index | 
			| rand |
			rand := (index * 10000 * 12.9898 * 43758.5453123) sin fractionPart.
			planet
				rotation:
					(Quaternion
						axis: Vector3 forward
						angle: DateAndTime now asDuration asMilliSeconds * 0.01 * (planets size + 1 - index) \\ 360 + (rand * 360)) ]
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/21/2026 17:31'
}
SRHaloPlayground >> step: deltaTime [

	self movePlanets: deltaTime
]
