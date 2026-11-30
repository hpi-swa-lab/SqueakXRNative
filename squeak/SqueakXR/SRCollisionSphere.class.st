Class {
	#name : #SRCollisionSphere,
	#superclass : #SRCollisionGeometry,
	#instVars : [
		'center',
		'radius'
	],
	#category : #'SqueakXR-Collisions'
}

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:37'
}
SRCollisionSphere >> boundingCenter [

	^ self center
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese-MCPServer 11/30/2026 16:37'
}
SRCollisionSphere >> boundingRadius [

	^ self radius
]

{ #category : #accessing }
SRCollisionSphere >> center [

	^ center
]

{ #category : #accessing }
SRCollisionSphere >> center: aVector3 [

	center := aVector3
]

{
	#category : #'collisions - private',
	#'squeak_changestamp' : 'phkeese-MCPServer 11/25/2026 16:30'
}
SRCollisionSphere >> closestPointToMissedRay: aRay [

	^ self center + (((aRay closestPointTo: self center) - self center) normalized * self radius)
]

{
	#category : #testing,
	#'squeak_changestamp' : 'phkeese 8/11/2026 15:29'
}
SRCollisionSphere >> distanceTo: aPoint [
	^ (self center distanceTo: aPoint) - (self radius / 2)
]

{
	#category : #collisions,
	#'squeak_changestamp' : 'MCPServer (SqueakXR) 10/19/2026 14:39'
}
SRCollisionSphere >> intersectsBoxCenter: aCentre halfExtents: aHalfExtents [

	| delta nearest |
	delta := self center - aCentre.
	nearest := Vector3
		x: ((delta x abs - aHalfExtents x) max: 0.0)
		y: ((delta y abs - aHalfExtents y) max: 0.0)
		z: ((delta z abs - aHalfExtents z) max: 0.0).
	^ nearest length <= self radius
]

{ #category : #accessing }
SRCollisionSphere >> radius [

	^ radius
]

{ #category : #accessing }
SRCollisionSphere >> radius: aNumber [

	radius := aNumber
]

{
	#category : #collisions,
	#'squeak_changestamp' : 'phkeese 10/19/2026 12:52'
}
SRCollisionSphere >> rayIntersection: aRay [
	"adapted from
	https://www.scratchapixel.com/lessons/3d-basic-rendering/minimal-ray-tracer-rendering-simple-shapes/ray-sphere-intersection.html"
	
	| d2 l t0 t1 tca thc |
	l := self center - aRay origin.
	tca := l dot: aRay forward.
	d2 := l squaredLength - tca squared.
	d2 > self radius squared ifTrue: [^ nil].
	thc := (self radius squared - d2) sqrt.
	t0 := tca - thc.
	t1 := tca + thc.
	
	t0 > t1 ifTrue: [ | temp |
		temp := t0.
		t0 := t1.
		t1 := temp].
	
	t0 < 0 ifTrue: [
		t0 := t1.
		t0 < 0 ifTrue: [^ nil]].
	
	^ SRIntersectionResult new
		object: self object;
		point: (aRay project: t0);
		distance: t0
	
]
