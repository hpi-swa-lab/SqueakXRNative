"
One rectangle of a texture on a plane of its own, so parts of one Morph texture can turn apart without drawing the Morph twice.
"
Class {
	#name : #SRPlaneSection,
	#superclass : #SRPlane,
	#instVars : [
		'texcoords'
	],
	#category : #'SqueakXR-Objects',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #mesh,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 15:54'
}
SRPlaneSection class >> meshFor: aRectangle [
	"Corners and winding as raylib''s GenMeshPlane, so a section faces and culls like a whole plane."

	| corners vertices normals texcoords colors indices |
	corners := {-0.5 @ -0.5. 0.5 @ -0.5. -0.5 @ 0.5. 0.5 @ 0.5}.
	vertices := SRMeshSourceRaw verticesClass new: 12.
	normals := SRMeshSourceRaw normalsClass new: 12.
	texcoords := SRMeshSourceRaw texcoordsClass new: 8.
	colors := SRMeshSourceRaw colorsClass new: 16.
	indices := SRMeshSourceRaw indicesClass new: 6.
	corners doWithIndex: [:corner :i | | n |
		n := i - 1.
		vertices at: n * 3 + 1 put: corner x asFloat; at: n * 3 + 2 put: 0.0; at: n * 3 + 3 put: corner y asFloat.
		normals at: n * 3 + 1 put: 0.0; at: n * 3 + 2 put: 1.0; at: n * 3 + 3 put: 0.0.
		texcoords
			at: n * 2 + 1 put: (aRectangle left + (corner x + 0.5 * aRectangle width)) asFloat;
			at: n * 2 + 2 put: (aRectangle top + (corner y + 0.5 * aRectangle height)) asFloat.
		1 to: 4 do: [:k | colors at: n * 4 + k put: 255]].
	#(2 1 0 2 3 1) doWithIndex: [:index :k | indices at: k put: index].
	^ SRMesh withSource: (SRMeshSourceRaw new
		editDo: [:source | source vertices: vertices; normals: normals; texcoords: texcoords; colors: colors; indices: indices];
		yourself)
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 15:54'
}
SRPlaneSection >> texcoords [

	^ texcoords ifNil: [0 @ 0 corner: 1 @ 1]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 15:54'
}
SRPlaneSection >> texcoords: aRectangle [

	texcoords = aRectangle ifTrue: [^ self].
	texcoords := aRectangle.
	meshObject mesh: (self class meshFor: aRectangle).
]
