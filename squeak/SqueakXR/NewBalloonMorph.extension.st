Extension { #name : #NewBalloonMorph }

{
	#category : #'*SqueakXR-morphic',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 11:41'
}
NewBalloonMorph >> shouldBeInMorphPanel [
	"Only help for a morph shown in a panel; it is drawn on that panel in XR."
	^ balloonOwner notNil and: [balloonOwner withAllOwners anySatisfy: [:each | each isInMorphPanel]]
]
