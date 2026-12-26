"
The arc and landing highlight shown while a teleport is being aimed.

The beads are made once and hidden rather than created and removed per frame: this is rebuilt every frame while the stick is held, and a scene graph edit per frame costs more than the cubes do.

Not a child of the avatar. It marks a place in the world, and a child of the rig would be carried along by the very teleport it is previewing.
"
Class {
	#name : #SRTeleportPreview,
	#superclass : #SRObject,
	#instVars : [
		'beads',
		'marker'
	],
	#category : #'SqueakXR-Objects-Avatar',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRTeleportPreview class >> beadCount [

	^ 31
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer 10/16/2026 15:41'
}
SRTeleportPreview class >> invalidColor [
	^ Color r: 0.9 g: 0.25 b: 0.2
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer 10/16/2026 15:40'
}
SRTeleportPreview class >> validColor [
	^ Color r: 0.3 g: 0.85 b: 1.0
]

{
	#category : #displaying,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 14:37'
}
SRTeleportPreview >> hide [

	self visible: false.
	beads do: [:bead | bead visible: false].
	marker visible: false
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'MCPServer 10/16/2026 15:40'
}
SRTeleportPreview >> initialize [
	super initialize.
	beads := (1 to: self class beadCount) collect: [:i |
		SRFastCube new
			scale: 4 cm asVector3;
			visible: false;
			yourself].
	marker := SRFastCube new
		scale: (60 cm) @ (2 cm) @ (60 cm);
		visible: false;
		yourself.
	self addChildren: (beads copyWith: marker).
	self visible: false.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRTeleportPreview >> landingPoint [

	^ marker visible ifTrue: [marker position - (0 @ 1 cm @ 0)]
]

{
	#category : #displaying,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRTeleportPreview >> showArc: anArc [

	| colour landed |
	landed := anArc hit notNil.
	colour := landed ifTrue: [self class validColor] ifFalse: [self class invalidColor].
	self visible: true.
	beads doWithIndex: [:bead :i |
		i <= anArc points size
			ifTrue: [bead
				position: (anArc points at: i);
				color: colour;
				visible: true]
			ifFalse: [bead visible: false]].
	marker visible: landed.
	landed ifTrue: [marker
		position: anArc hit point + (0 @ 1 cm @ 0);
		color: colour].
]
