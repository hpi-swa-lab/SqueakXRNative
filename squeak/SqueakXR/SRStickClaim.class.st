"
Which hands' sticks an object takes from locomotion: none, the hand aiming at or holding it (active), or both hands.
"
Class {
	#name : #SRStickClaim,
	#superclass : #Object,
	#category : #'SqueakXR-Input',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #constants,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 16:27'
}
SRStickClaim class >> active [

	^ #active
]

{
	#category : #constants,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 16:27'
}
SRStickClaim class >> both [

	^ #both
]

{
	#category : #testing,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 16:27'
}
SRStickClaim class >> claimsActiveHand: aClaim [

	^ aClaim = self active or: [aClaim = self both]
]

{
	#category : #testing,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 16:27'
}
SRStickClaim class >> claimsOtherHand: aClaim [

	^ aClaim = self both
]

{
	#category : #constants,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 16:27'
}
SRStickClaim class >> none [

	^ #none
]
