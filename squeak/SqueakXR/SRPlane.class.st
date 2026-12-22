"
A flat textured quad, used far more often as a display surface than as ground.

Not solid unless asked: a panel you can walk onto or teleport into is in the way. Send #solid: true to make one a floor, a ledge or a wall.
"
Class {
	#name : #SRPlane,
	#superclass : #SRObject,
	#instVars : [
		'material',
		'mesh',
		'meshObject',
		'solid'
	],
	#classVars : [
		'Mesh'
	],
	#category : #'SqueakXR-Objects',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'lege 7/15/2026 15:28'
}
SRPlane class >> mesh [

	^ Mesh ifNil: [
		Mesh := SRMesh withSource: (
			SRMeshSourceRaylibGen planeWidth: 1 length: 1 widthSections: 4 lengthSections: 4)]
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'lege 11/3/2025 18:02'
}
SRPlane >> collisionGeometry [

	| scale |
	"TODO: could be cached"
	scale := self scale.
	^ (SRCollisionPlane
		point: self globalTranslation
		normal: self normal
		up: self planeUp
		width: scale x
		height: scale z)
		object: self
]

{
	#category : #'texture coordinates',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 15:54'
}
SRPlane >> containsGlobalPoint: aGlobalPoint [

	| local |
	local := self globalTransform globalPointToLocal: aGlobalPoint.
	^ local y abs < 1cm and: [local x abs <= 0.501 and: [local z abs <= 0.501]]
]

{
	#category : #'texture coordinates',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 15:57'
}
SRPlane >> containsTextureCoordinate: aPoint [
	"Closed on all sides, so the right edge of the texture belongs to a plane too."

	| rect |
	rect := self texcoords.
	^ (aPoint x between: rect left and: rect right) and: [aPoint y between: rect top and: rect bottom]
]

{ #category : #accessing }
SRPlane >> height [

	^ self scale z
]

{
	#category : #lifecycle,
	#'squeak_changestamp' : 'lege 7/15/2026 15:26'
}
SRPlane >> initialize [

	super initialize.
	
	meshObject := SRMeshObject withMesh: self class mesh.
	self addChild: meshObject.
]

{
	#category : #testing,
	#'squeak_changestamp' : 'MCPServer (SqueakXR) 10/20/2026 13:43'
}
SRPlane >> isSolid [
	^ solid ifNil: [false]
]

{
	#category : #'texture coordinates',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 15:57'
}
SRPlane >> localPointAtTextureCoordinate: aPoint [

	| unit |
	unit := aPoint - self texcoords origin / self texcoords extent - 0.5 asPoint.
	^ unit x @ 0 @ unit y
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'lege 7/15/2026 14:13'
}
SRPlane >> material [
	
	^ meshObject material
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'lege 7/15/2026 14:13'
}
SRPlane >> material: aSRMaterial [

	meshObject material: aSRMaterial
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:36'
}
SRPlane >> mesh [

	^ self world cacheAt: #planeMesh ifAbsentPut: [self class mesh]
	"^ mesh ifNil: [
		mesh := self world cacheAt: #planeMesh ifAbsentPut: [self class mesh]]"
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'lege 2/23/2026 16:05'
}
SRPlane >> normal [

	^ (self globalTransform localDirToGlobal: Vector3 up) normalize
]

{ #category : #lifecycle }
SRPlane >> onCacheInvalidated [

	super onCacheInvalidated.

	mesh := nil
]

{
	#category : #lifecycle,
	#'squeak_changestamp' : 'lege 7/15/2026 15:44'
}
SRPlane >> onWorldStarted [

	super onWorldStarted.
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'lege 11/3/2025 18:02'
}
SRPlane >> planeUp [

	^ (self globalTransform localDirToGlobal: 0 @ 0 @ 1) normalize
]

{
	#category : #'texture coordinates',
	#'squeak_changestamp' : 'phkeese 12/15/2026 16:10'
}
SRPlane >> renderHighlightOn: aRenderer color: aColor [

	| xform |
	xform := self globalTransform * (Matrix4x4 withScale: 1@10cm@1).
	aRenderer renderCubeTransformed: xform withColor: aColor
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 15:54'
}
SRPlane >> showsTexture: aBoolean [

	meshObject visible: aBoolean.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (SqueakXR) 10/20/2026 13:43'
}
SRPlane >> solid: aBoolean [
	solid := aBoolean.
]

{
	#category : #'texture coordinates',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 15:57'
}
SRPlane >> texcoords [
	"The part of the texture this plane shows."

	^ 0 @ 0 corner: 1 @ 1
]

{
	#category : #'texture coordinates',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 15:57'
}
SRPlane >> textureCoordinateAt: aGlobalPoint [

	^ self texcoords origin
		+ (((self globalTransform globalPointToLocal: aGlobalPoint) xz asPoint + 0.5 asPoint) * self texcoords extent)
]

{ #category : #accessing }
SRPlane >> width [

	^ self scale x
]
