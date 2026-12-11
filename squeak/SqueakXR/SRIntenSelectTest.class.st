"
Tests IntenSelect+ scoring.
"
Class {
	#name : #SRIntenSelectTest,
	#superclass : #TestCase,
	#instVars : [
		'selector',
		'ray'
	],
	#category : #'SqueakXR-Tests-Objects',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #helpers,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 15:55'
}
SRIntenSelectTest >> contributionAt: aPoint [

	^ selector
		contributionOf: (SRRayProximity object: nil point: aPoint distance: (ray distanceTo: aPoint))
		along: ray
]

{
	#category : #running,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 15:55'
}
SRIntenSelectTest >> setUp [

	selector := SRIntenSelect new.
	ray := SRRay origin: Vector3 zero forward: 0 @ 0 @ 1.
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 15:55'
}
SRIntenSelectTest >> testBehindRayContributesNothing [

	self assert: (self contributionAt: 0 @ 0 @ -1 m) = 0
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 16:35'
}
SRIntenSelectTest >> testConeRadiusBoundsContribution [

	| radius |
	radius := selector coneRadiusAt: 4 m.
	self assert: (self contributionAt: 0 @ (radius * 0.99) @ 4 m) > 0.
	self assert: (self contributionAt: 0 @ (radius * 1.01) @ 4 m) = 0
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:38'
}
SRIntenSelectTest >> testConeSkipsGeometryOutsideIt [

	| near far |
	near := SRCollisionSphere new center: 0 @ 20 cm @ 3 m; radius: 10 cm.
	far := SRCollisionSphere new center: 0 @ 2 m @ 3 m; radius: 10 cm.
	self assert: (selector coneAlong: ray mayReach: near).
	self deny: (selector coneAlong: ray mayReach: far)
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:38'
}
SRIntenSelectTest >> testDirectHitIsExact [

	| sphere |
	sphere := SRCollisionSphere new center: 0 @ 1 cm @ 3 m; radius: 10 cm.
	self assert: (ray proximityTo: #sphere in: sphere) isHit
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 15:55'
}
SRIntenSelectTest >> testFadedTargetIsDropped [

	selector updateScores: (Dictionary newFrom: {#a -> 1}) over: 1.
	selector updateScores: Dictionary new over: 10.
	self assert: selector target isNil.
	self assert: (selector scoreOf: #a) = 0
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 15:55'
}
SRIntenSelectTest >> testHitContributesFully [

	self assert: ((self contributionAt: 0 @ 0 @ 3 m) closeTo: 1)
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:09'
}
SRIntenSelectTest >> testLongFrameDoesNotOvershoot [

	selector updateScores: (Dictionary newFrom: {#a -> 0.6}) over: 10.
	self assert: ((selector scoreOf: #a) closeTo: 0.6)
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:38'
}
SRIntenSelectTest >> testLowContributionAccumulates [

	60 timesRepeat: [selector updateScores: (Dictionary newFrom: {#a -> 0.3}) over: 1 / 120].
	self assert: selector target = #a
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:38'
}
SRIntenSelectTest >> testNearMissBehindHitStillContributes [

	| point contributions |
	point := 0 @ 5 cm @ 2 m.
	contributions := selector
		contributionsOf: (Dictionary newFrom: {
			#front -> (SRRayProximity object: #front point: 0 @ 0 @ 1 m distance: 0).
			#rear -> (SRRayProximity object: #rear point: point distance: (ray distanceTo: point))})
		along: ray.
	self assert: (contributions at: #rear) > 0
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 15:55'
}
SRIntenSelectTest >> testNearerToRayContributesMore [

	self assert: (self contributionAt: 0 @ 10 cm @ 2 m) > (self contributionAt: 0 @ 30 cm @ 2 m)
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 15:55'
}
SRIntenSelectTest >> testOutsideConeContributesNothing [

	self assert: (self contributionAt: 0 @ 2 m @ 1 m) = 0
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:38'
}
SRIntenSelectTest >> testRearHitIsOccluded [

	| contributions |
	contributions := selector
		contributionsOf: (Dictionary newFrom: {
			#front -> (SRRayProximity object: #front point: 0 @ 0 @ 1 m distance: 0).
			#rear -> (SRRayProximity object: #rear point: 0 @ 0 @ 2 m distance: 0)})
		along: ray.
	self assert: ((contributions at: #front) closeTo: 1).
	self assert: (contributions at: #rear) = 0
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:38'
}
SRIntenSelectTest >> testScoreBelowThresholdIsNotTargeted [

	selector updateScores: (Dictionary newFrom: {#a -> (SRIntenSelect selectionThreshold / 2)}) over: 1.
	self assert: (selector scoreOf: #a) > 0.
	self assert: selector target isNil
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:09'
}
SRIntenSelectTest >> testScoreDecaysWithDecayRate [

	selector updateScores: (Dictionary newFrom: {#a -> 1}) over: 1.
	selector updateScores: Dictionary new over: 0.01.
	self assert: ((selector scoreOf: #a) closeTo: 1 - ((1 - SRIntenSelect interpolationFactor) * 0.01 * SRIntenSelect decayRate))
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:09'
}
SRIntenSelectTest >> testScoreGrowsWithGrowthRate [

	selector updateScores: (Dictionary newFrom: {#a -> 1}) over: 0.01.
	self assert: ((selector scoreOf: #a) closeTo: (1 - SRIntenSelect interpolationFactor) * 0.01 * SRIntenSelect growthRate)
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 15:55'
}
SRIntenSelectTest >> testScoreRisesGradually [

	selector updateScores: (Dictionary newFrom: {#a -> 1}) over: 0.05.
	self assert: (selector scoreOf: #a) > 0.
	self assert: (selector scoreOf: #a) < 1.
	self assert: selector target = #a
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 15:55'
}
SRIntenSelectTest >> testTargetIsSticky [

	selector updateScores: (Dictionary newFrom: {#a -> 1}) over: 1.
	selector updateScores: (Dictionary newFrom: {#a -> 0. #b -> 1}) over: 0.02.
	self assert: selector target = #a.
	selector updateScores: (Dictionary newFrom: {#a -> 0. #b -> 1}) over: 1.
	self assert: selector target = #b
]

{
	#category : #tests,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:09'
}
SRIntenSelectTest >> testUnscoredObjectsAreNotTargeted [

	selector updateScores: (Dictionary newFrom: {#a -> 0}) over: 1.
	self assert: selector target isNil
]
