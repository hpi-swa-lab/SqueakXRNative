"
Tests SRStickClaim.
"
Class {
	#name : #SRStickClaimTest,
	#superclass : #TestCase,
	#category : #'SqueakXR-Tests-Input',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 16:28'
}
SRStickClaimTest >> testObjectsClaimNothingByDefault [

	self
		assert: SRStickClaim none equals: SRObject new aimedStickClaim;
		assert: SRStickClaim none equals: SRObject new grabbedStickClaim
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 16:28'
}
SRStickClaimTest >> testOnlyActiveAndBothClaimTheActiveHand [

	self
		deny: (SRStickClaim claimsActiveHand: SRStickClaim none);
		assert: (SRStickClaim claimsActiveHand: SRStickClaim active);
		assert: (SRStickClaim claimsActiveHand: SRStickClaim both)
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 16:28'
}
SRStickClaimTest >> testOnlyBothClaimsTheOtherHand [

	self
		deny: (SRStickClaim claimsOtherHand: SRStickClaim none);
		deny: (SRStickClaim claimsOtherHand: SRStickClaim active);
		assert: (SRStickClaim claimsOtherHand: SRStickClaim both)
]
