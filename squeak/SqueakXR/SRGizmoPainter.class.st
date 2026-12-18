Class {
	#name : #SRGizmoPainter,
	#superclass : #SRObject,
	#instVars : [
		'commands',
		'commands2D'
	],
	#category : #'SqueakXR-Core'
}

{
	#category : #rendering,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:47'
}
SRGizmoPainter >> clear [

	commands removeAll.
	commands2D removeAll.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (leo) 11/2/2026 17:17'
}
SRGizmoPainter >> commands [

	^ commands
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer 5/11/2026 18:02'
}
SRGizmoPainter >> commands2D [

	^ commands2D
]

{
	#category : #'3D gizmos',
	#'squeak_changestamp' : 'leo 11/6/2026 15:24'
}
SRGizmoPainter >> drawLine: command renderer: aSRRenderer [

	| color end start |
	start := command second.
	end := command third.
	color := command fourth.
	aSRRenderer
		renderLineFrom: start to: end color: color
]

{
	#category : #'3D gizmos',
	#'squeak_changestamp' : 'phkeese 9/30/2026 15:36'
}
SRGizmoPainter >> drawObject: command renderer: aSRRenderer [

	| object |
	object := command second.
	object isRendering ifTrue: [
		object renderOn: aSRRenderer
	]

]

{
	#category : #'3D gizmos',
	#'squeak_changestamp' : 'phkeese 10/15/2026 16:41'
}
SRGizmoPainter >> drawPoint: command renderer: renderer [

	| xform |
	xform := Matrix4x4 identity scaledBy: 2cm asVector3 .
	xform := xform translatedBy: command second.

	renderer renderCubeTransformed: xform withColor: command third.
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'lege 11/11/2025 14:33'
}
SRGizmoPainter >> drawSphere: command renderer: aSRRenderer [

	| transform |
	transform := (Matrix4x4 withOffset: command second) * (Matrix4x4 withScale: command third asVector3).
	aSRRenderer renderSphereTransformed: transform withColor: command fourth.
	"aSRRenderer
		drawSphereWiresCenterPos: command second
		radius: command third
		rings: 16
		slices: 16
		color: command fourth"
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'lege 6/26/2026 17:20'
}
SRGizmoPainter >> drawText2D: command renderer: aSRRenderer [

	| text pos fontSize color |
	text := command second.
	pos := command third.
	fontSize := command fourth.
	color := command fifth.
	aSRRenderer
		render2DString: text
		position: pos
		color: color
		fontSize: fontSize.
]

{
	#category : #'3D gizmos',
	#'squeak_changestamp' : 'SqueakXR 6/26/2026 17:37'
}
SRGizmoPainter >> drawWireBox: command renderer: aSRRenderer [
	"Slightly expand the wireframe so it pokes through any solid surface."
	| box color transform |
	box := command second.
	color := command third.
	transform := (Matrix4x4 withOffset: box center) * box rotation asMatrix4x4 * (Matrix4x4 withScale: box halfExtents * 2.02).
	aSRRenderer
		renderWireCubeTransformed: transform withColor: color.
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 11/6/2026 14:19'
}
SRGizmoPainter >> drawWireCircle: command renderer: aRenderer [

	aRenderer renderCircleCenter: command second 
		radius: command fourth axis: command third color: command fifth
]

{
	#category : #drawing,
	#'squeak_changestamp' : 'MCPServer (leo) 11/2/2026 17:16'
}
SRGizmoPainter >> drawWireCube: command renderer: aSRRenderer [

	aSRRenderer renderCubeWiresTransformed: command second withColor: command third.
]

{
	#category : #'3D gizmos',
	#'squeak_changestamp' : 'MCPServer 5/19/2026 16:38'
}
SRGizmoPainter >> drawWirePlane: command renderer: aSRRenderer [
	"Draw a plane as a rectangle outline plus a small normal stick.
	Bounded planes use their width/height; unbounded planes use a default size."
	| plane color point normal up side halfW halfH rlColor c1 c2 c3 c4 |
	plane := command second.
	color := command third.
	point := plane point.
	normal := plane normal normalize.
	plane isBounded
		ifTrue: [
			up := plane up normalize.
			side := plane side normalize.
			halfW := plane width / 2.
			halfH := plane height / 2]
		ifFalse: [
			"Pick an arbitrary up perpendicular to normal."
			up := (normal closeTo: Vector3 up)
				ifTrue: [Vector3 forward]
				ifFalse: [Vector3 up].
			side := (normal cross: up) normalize.
			up := (side cross: normal) normalize.
			halfW := 1.0.
			halfH := 1.0].
	c1 := point + (side * halfW) + (up * halfH).
	c2 := point + (side * halfW) - (up * halfH).
	c3 := point - (side * halfW) - (up * halfH).
	c4 := point - (side * halfW) + (up * halfH).
	rlColor := color asRlColor.
	Raylib drawLine3DStartPos: c1 asRlVector endPos: c2 asRlVector color: rlColor.
	Raylib drawLine3DStartPos: c2 asRlVector endPos: c3 asRlVector color: rlColor.
	Raylib drawLine3DStartPos: c3 asRlVector endPos: c4 asRlVector color: rlColor.
	Raylib drawLine3DStartPos: c4 asRlVector endPos: c1 asRlVector color: rlColor.
	Raylib drawLine3DStartPos: point asRlVector endPos: (point + (normal * 0.3)) asRlVector color: rlColor.
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo 11/6/2026 15:27'
}
SRGizmoPainter >> drawWireSphere: command renderer: aSRRenderer [

	| transform |
	transform := (Matrix4x4 withOffset: command second) * (Matrix4x4 withScale: command third asVector3).
	aSRRenderer renderWireSphereTransformed: transform withColor: command fourth.
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 11/5/2026 17:08'
}
SRGizmoPainter >> drawWireTorus: command renderer: aRenderer [

	| torus color fwd |
	torus := command second.
	color := command third.
	fwd := torus axis * torus minor.
	aRenderer renderCircleCenter: torus center radius: torus major + torus minor axis: torus axis color: color.
	aRenderer renderCircleCenter: torus center radius: torus major - torus minor axis: torus axis color: color.
]

{
	#category : #'2D gizmos',
	#'squeak_changestamp' : 'MCPServer 5/11/2026 17:57'
}
SRGizmoPainter >> gizmo2DText: aString at: aPoint fontSize: anInteger color: aColor [

	commands2D add: {#text2D. aString. aPoint. anInteger. aColor}
]

{
	#category : #'3D gizmos',
	#'squeak_changestamp' : 'phkeese 9/30/2026 15:27'
}
SRGizmoPainter >> gizmoLine: aStartPoint to: anEndPoint color: aColor [

	commands add: {#line. aStartPoint. anEndPoint. aColor}.
	
]

{
	#category : #painting,
	#'squeak_changestamp' : 'MCPServer (leo) 11/2/2026 17:16'
}
SRGizmoPainter >> gizmoLineFrom: startPosition to: endPosition color: aColor [

	commands add: {#line. startPosition. endPosition. aColor}.
]

{
	#category : #'3D gizmos',
	#'squeak_changestamp' : 'phkeese 9/30/2026 15:34'
}
SRGizmoPainter >> gizmoObject: anSRObject [

	"Add an entire object to the second pass manually for this frame"	
	commands add: {#object. anSRObject}.
	
]

{
	#category : #'3D gizmos',
	#'squeak_changestamp' : 'phkeese 10/15/2026 16:39'
}
SRGizmoPainter >> gizmoPoint: aVector color: aColor [

	commands add: {#point. aVector. aColor }
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'lege 11/11/2025 14:24'
}
SRGizmoPainter >> gizmoSphere: globalPosition size: size color: color [

	commands add: {#sphere. globalPosition. size. color}
]

{
	#category : #'3D gizmos',
	#'squeak_changestamp' : 'SqueakXR 6/25/2026 16:14'
}
SRGizmoPainter >> gizmoWireBox: aSRCollisionBox color: aColor [

	commands add: {#wireBox. aSRCollisionBox. aColor}.
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 11/6/2026 14:17'
}
SRGizmoPainter >> gizmoWireCircleAt: center axis: axis radius: r color: color [

	commands add: {#wireCircle. center. axis. r. color}
]

{
	#category : #painting,
	#'squeak_changestamp' : 'MCPServer (leo) 11/2/2026 17:16'
}
SRGizmoPainter >> gizmoWireCube: aMatrix4x4 color: aColor [

	commands add: {#wireCube. aMatrix4x4. aColor}.
]

{
	#category : #'3D gizmos',
	#'squeak_changestamp' : 'SqueakXR 6/25/2026 16:15'
}
SRGizmoPainter >> gizmoWirePlane: aSRCollisionPlane color: aColor [

	commands add: {#wirePlane. aSRCollisionPlane. aColor}.
]

{
	#category : #painting,
	#'squeak_changestamp' : 'phkeese 12/7/2026 16:53'
}
SRGizmoPainter >> gizmoWireSphere: globalPosition radius: aNumber color: aColor [

	commands add: {#wireSphere. globalPosition. aNumber * 2. aColor}.
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 10/19/2026 13:54'
}
SRGizmoPainter >> gizmoWireSphere: globalPosition size: size color: color [

	commands add: {#wireSphere. globalPosition. size. color}
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 11/5/2026 16:20'
}
SRGizmoPainter >> gizmoWireTorus: aCollisionTorus color: aColor [

	commands add: {#wireTorus. aCollisionTorus. aColor }
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'MCPServer 5/11/2026 17:57'
}
SRGizmoPainter >> initialize [

	super initialize.
	commands := OrderedCollection new.
	commands2D := OrderedCollection new
]

{
	#category : #testing,
	#'squeak_changestamp' : 'SqueakXR 6/25/2026 16:15'
}
SRGizmoPainter >> isGizmoPainter [

	^ true.
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:47'
}
SRGizmoPainter >> render2DOn: aSRRenderer [

	commands2D do: [:command |
		command first caseOf: {
			[#text2D] -> [self drawText2D: command renderer: aSRRenderer]}].
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'phkeese 9/22/2026 11:11'
}
SRGizmoPainter >> renderInSecondPass [

	^ true
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'phkeese 12/18/2026 15:12'
}
SRGizmoPainter >> renderMiniOn: aSRRenderer [

]

{
	#category : #rendering,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:47'
}
SRGizmoPainter >> renderOn: aSRRenderer [

	commands do: [:command |
		command first caseOf: {
			[#sphere] -> [self drawSphere: command renderer: aSRRenderer].
			[#wireBox] -> [self drawWireBox: command renderer: aSRRenderer].
			[#wirePlane] -> [self drawWirePlane: command renderer: aSRRenderer].
			[#wireSphere] -> [self drawWireSphere: command renderer: aSRRenderer].
			[#wireCube] -> [self drawWireCube: command renderer: aSRRenderer].
			[#line] -> [self drawLine: command renderer: aSRRenderer].
			[#wireCircle] -> [self drawWireCircle: command renderer: aSRRenderer].
			[#point] -> [self drawPoint: command renderer: aSRRenderer].
		}].
]
