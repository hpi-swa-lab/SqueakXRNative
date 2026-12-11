"
Picks the object near my forward ray using IntenSelect+ scoring.
"
Class {
	#name : #SRIntenSelect,
	#superclass : #SRObject,
	#instVars : [
		'scores',
		'target',
		'targetProximity'
	],
	#category : #'SqueakXR-Objects',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #constants,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 16:42'
}
SRIntenSelect class >> coneAngle [

	^ 5 degreesToRadians
]

{
	#category : #constants,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 16:35'
}
SRIntenSelect class >> coneColor [

	^ Color gray
]

{
	#category : #constants,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 16:35'
}
SRIntenSelect class >> coneLength [

	^ 10 m
]

{
	#category : #constants,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 16:35'
}
SRIntenSelect class >> coneRings [

	^ 10
]

{
	#category : #constants,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:08'
}
SRIntenSelect class >> decayRate [

	^ 10
]

{
	#category : #constants,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 15:55'
}
SRIntenSelect class >> distanceCompensation [

	^ 0.8
]

{
	#category : #constants,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:08'
}
SRIntenSelect class >> growthRate [

	^ 15
]

{
	#category : #constants,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 15:55'
}
SRIntenSelect class >> highlightColor [

	^ Color orange
]

{
	#category : #constants,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:08'
}
SRIntenSelect class >> interpolationFactor [

	^ 0.5
]

{
	#category : #constants,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:37'
}
SRIntenSelect class >> selectionThreshold [

	^ 0.2
]

{
	#category : #scoring,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 16:38'
}
SRIntenSelect >> candidates [

	^ self world
		ifNil: [#()]
		ifNotNil: [:world | world allDescendantsSelect: [:object | object isCursorTarget]]
]

{
	#category : #scoring,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:37'
}
SRIntenSelect >> coneAlong: aRay mayReach: aGeometry [

	| depth reach offset |
	depth := self depthOf: aGeometry boundingCenter along: aRay.
	reach := aGeometry boundingRadius.
	depth + reach <= 0 ifTrue: [^ false].
	offset := (aRay project: depth) distanceTo: aGeometry boundingCenter.
	^ offset - reach < (self coneRadiusAt: depth + reach)
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 16:35'
}
SRIntenSelect >> coneRadiusAt: aDepth [

	^ self class coneAngle tan * (aDepth raisedTo: self class distanceCompensation)
]

{
	#category : #scoring,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:38'
}
SRIntenSelect >> contributionOf: aProximity along: aRay [

	| depth angle |
	depth := self depthOf: aProximity point along: aRay.
	depth <= 0 ifTrue: [^ 0].
	angle := (aProximity distance / (depth raisedTo: self class distanceCompensation)) arcTan.
	^ 1 - (angle / self class coneAngle) max: 0
]

{
	#category : #scoring,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:37'
}
SRIntenSelect >> contributionsOf: proximities along: aRay [

	| front |
	front := self frontHitDepthIn: proximities along: aRay.
	^ proximities collect: [:proximity |
		(proximity isHit and: [(self depthOf: proximity point along: aRay) > front])
			ifTrue: [0]
			ifFalse: [self contributionOf: proximity along: aRay]]
]

{
	#category : #scoring,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:37'
}
SRIntenSelect >> depthOf: aPoint along: aRay [

	^ aPoint - aRay origin dot: aRay forward
]

{
	#category : #scoring,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:09'
}
SRIntenSelect >> forgetObjectsOutsideWorld [

	scores keys do: [:object |
		(object world notNil and: [object world == self world]) ifFalse: [scores removeKey: object]].
]

{
	#category : #scoring,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:37'
}
SRIntenSelect >> frontHitDepthIn: proximities along: aRay [

	^ proximities
		inject: Float infinity
		into: [:front :proximity |
			proximity isHit
				ifTrue: [front min: (self depthOf: proximity point along: aRay)]
				ifFalse: [front]]
]

{
	#category : #scoring,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:38'
}
SRIntenSelect >> highestScoringObject [

	^ (scores keys detectMax: [:object | scores at: object]) ifNotNil: [:object |
		(scores at: object) >= self class selectionThreshold ifTrue: [object]]
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 15:55'
}
SRIntenSelect >> initialize [

	super initialize.
	scores := IdentityDictionary new.
	self ignoreCollision: true.
]

{
	#category : #scoring,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:18'
}
SRIntenSelect >> interpolatedDifferenceFrom: aScore to: aContribution [

	^ (aScore interpolateTo: aContribution at: 1 - self class interpolationFactor) - aScore
]

{
	#category : #scoring,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:38'
}
SRIntenSelect >> proximitiesAlong: aRay [

	| proximities |
	proximities := IdentityDictionary new.
	self candidates do: [:object |
		(self proximityOf: object along: aRay) ifNotNil: [:proximity | proximities at: object put: proximity]].
	^ proximities
]

{
	#category : #scoring,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:38'
}
SRIntenSelect >> proximityOf: anSRObject along: aRay [

	^ anSRObject safeCollisionGeometry ifNotNil: [:geometry |
		(self coneAlong: aRay mayReach: geometry) ifTrue: [aRay proximityTo: anSRObject in: geometry]]
]

{
	#category : #scoring,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:08'
}
SRIntenSelect >> rateFrom: aScore to: aContribution [

	^ aScore <= aContribution
		ifTrue: [self class growthRate]
		ifFalse: [self class decayRate]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 15:55'
}
SRIntenSelect >> scoreOf: anSRObject [

	^ scores at: anSRObject ifAbsent: [0]
]

{
	#category : #scoring,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:08'
}
SRIntenSelect >> scoreOf: anSRObject approaching: aContribution over: deltaTime [

	| score |
	score := self scoreOf: anSRObject.
	^ score + ((self interpolatedDifferenceFrom: score to: aContribution)
		* (self stepFrom: score to: aContribution over: deltaTime))
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 16:35'
}
SRIntenSelect >> showCone [

	| painter origin forward |
	painter := self gizmoPainter ifNil: [^ self].
	origin := self globalTranslation.
	forward := self forward.
	painter gizmoLine: origin to: origin + (forward * self class coneLength) color: self class coneColor.
	1 to: self class coneRings do: [:index | | depth |
		depth := self class coneLength * index / self class coneRings.
		painter
			gizmoWireCircleAt: origin + (forward * depth)
			axis: forward
			radius: (self coneRadiusAt: depth)
			color: self class coneColor].
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 16:29'
}
SRIntenSelect >> showTarget [

	target ifNil: [^ self].
	target addHighlight: self class highlightColor.
	targetProximity ifNil: [^ self].
	self gizmoPainter ifNotNil: [:painter |
		painter gizmoLine: self globalTranslation to: targetProximity point color: self class highlightColor].
]

{
	#category : #stepping,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:38'
}
SRIntenSelect >> step: deltaTime [

	| ray proximities |
	ray := self rayForward.
	proximities := self proximitiesAlong: ray.
	self forgetObjectsOutsideWorld.
	self
		updateScores: (self contributionsOf: proximities along: ray)
		over: deltaTime.
	targetProximity := proximities at: target ifAbsent: [nil].
	self
		showCone;
		showTarget.
]

{
	#category : #scoring,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:08'
}
SRIntenSelect >> stepFrom: aScore to: aContribution over: deltaTime [

	"Clamped so long frames cannot overshoot the contribution."
	^ deltaTime * (self rateFrom: aScore to: aContribution) min: 1 / (1 - self class interpolationFactor)
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 15:55'
}
SRIntenSelect >> target [

	^ target
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/27/2026 16:29'
}
SRIntenSelect >> targetProximity [

	^ targetProximity
]

{
	#category : #scoring,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:08'
}
SRIntenSelect >> updateScores: contributions over: deltaTime [

	(scores keys asSet addAll: contributions keys; yourself) do: [:object |
		scores
			at: object
			put: (self
				scoreOf: object
				approaching: (contributions at: object ifAbsent: [0])
				over: deltaTime)].
	target := self highestScoringObject.
]
