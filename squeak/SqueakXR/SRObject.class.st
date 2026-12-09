Class {
	#name : #SRObject,
	#superclass : #Object,
	#instVars : [
		'badRender',
		'badStep',
		'children',
		'cursorMode',
		'globalTransform',
		'grabTarget',
		'grabber',
		'haloMode',
		'ignoreCollision',
		'isRendering',
		'isStepping',
		'localRotation',
		'localScale',
		'localTransform',
		'localTranslation',
		'name',
		'parent',
		'transformDirtyFlag',
		'transformVersion',
		'visible'
	],
	#classVars : [
		'UseIterativeTraversal'
	],
	#category : #'SqueakXR-Objects'
}

{
	#category : #bounds,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:14'
}
SRObject class >> boxTransformEnclosing: aCollectionOfPoints [

	| min max |
	min := aCollectionOfPoints inject: aCollectionOfPoints first into: [:result :each | result min: each].
	max := aCollectionOfPoints inject: aCollectionOfPoints first into: [:result :each | result max: each].
	^ Matrix4x4 identity
		setScale: max - min;
		setTranslation: (min + max) / 2;
		yourself
]

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 17:35'
}
SRObject class >> coincidenceDistance [

	^ 1cm
]

{
	#category : #bounds,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:23'
}
SRObject class >> derivedBoundsGrowth [

	^ Matrix4x4 withScale: (Vector3 x: 1.05 y: 1.05 z: 1.05)
]

{
	#category : #constants,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 17:35'
}
SRObject class >> poleTolerance [

	^ 0.01
]

{ #category : #'as yet unclassified' }
SRObject class >> selectorDefinedByBase: aSymbol [

	^ (self lookupSelector: aSymbol) methodClass = SRObject
]

{ #category : #'as yet unclassified' }
SRObject class >> toolIcon [

	^ #srobject
]

{
	#category : #bounds,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:14'
}
SRObject class >> unitCubeCorners [

	| halves |
	halves := #(-0.5 0.5).
	^ halves gather: [:x | halves gather: [:y | halves collect: [:z | Vector3 x: x y: y z: z]]]
]

{
	#category : #traversal,
	#'squeak_changestamp' : 'MCPServer 9/18/2026 12:04'
}
SRObject class >> useIterativeTraversal [
	<preference: 'Iterative object tree traversal'
		category: 'SqueakXR'
		description: 'Whether #allDo: walks the object tree with an explicit stack instead of recursing. The iterative walk creates no block closure per node; see SRTreeTraversalBenchmark.'
		type: #Boolean>
	^ UseIterativeTraversal ifNil: [UseIterativeTraversal := false].
]

{
	#category : #traversal,
	#'squeak_changestamp' : 'MCPServer 9/18/2026 10:41'
}
SRObject class >> useIterativeTraversal: aBoolean [
	"Which implementation #allDo: uses, so the two can be measured against each
	other in a live world without recompiling."

	UseIterativeTraversal := aBoolean.
]

{
	#category : #'shader sources',
	#'squeak_changestamp' : 'MCPServer 8/10/2026 18:23'
}
SRObject class >> waterShader [
	<shaderSource: #waterShader>

	^ {
		#uniforms -> #(time).
		#frag -> '
#version 450

layout(location = 0) in vec2 fragTexCoord;
layout(location = 1) in vec4 fragColor;

layout(binding = 0) uniform sampler2D texture0;
layout(location = 2) uniform vec4 colDiffuse;

layout(location = 0) out vec4 finalColor;

void main()
{
      vec4 texelColor = texture(texture0, fragTexCoord) * colDiffuse * fragColor;
      finalColor = texelColor;
}'
} as: Dictionary
]

{
	#category : #hierarchy,
	#'squeak_changestamp' : 'phkeese 10/20/2026 14:56'
}
SRObject >> actOnInput: anInputEvent [

	self changed: #inputReceived with: anInputEvent.
	anInputEvent handled ifTrue: [ ^ self ].
	anInputEvent isButtonEvent ifTrue: [ anInputEvent pressed 
		ifTrue: [self onButtonPress: anInputEvent]
		ifFalse: [self onButtonRelease: anInputEvent]
	].
	anInputEvent isAnalogEvent ifTrue: [self onAnalogInput: anInputEvent].
	anInputEvent isCursorEnterEvent ifTrue: [self onCursorEnter: anInputEvent].
	anInputEvent isCursorLeaveEvent ifTrue: [self onCursorLeave: anInputEvent].
	anInputEvent isCursorMoveEvent ifTrue: [self onCursorMove: anInputEvent].
]

{
	#category : #hierarchy,
	#'squeak_changestamp' : 'phkeese 11/20/2026 17:04'
}
SRObject >> addChild: aSRObject [
	
	| childWorld world |
	self assert: aSRObject ~= self.
	
	childWorld := aSRObject world.
	
	(self hasChild: aSRObject) ifTrue: [^ self].
	(self hasAncestor: aSRObject) ifTrue: [
		self error: 'Cannot add ancestor of SRObject as child'].
	
	aSRObject parent ifNotNil: [:aParent |
		aParent privateRemoveChild: aSRObject].
	
	self children add: aSRObject.
	aSRObject parent: self.
	world := self world.
	childWorld = world ifFalse: [
		aSRObject worldChanged: childWorld].
	
	self changed: #childAdded with: self.
	world ifNotNil: [world notifyObjectAdded: aSRObject].
	^aSRObject
]

{ #category : #hierarchy }
SRObject >> addChildren: aCollection [

	aCollection do: [:obj | self addChild: obj]
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'lege 7/1/2026 16:35'
}
SRObject >> addCustomMenuItemsTo: aMenu [
]

{
	#category : #'*SqueakXR-core',
	#'squeak_changestamp' : 'phkeese 10/9/2026 14:37'
}
SRObject >> addHalo [
	
	^ self createHalo
		popUpFor: self;
		yourself
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 10/9/2026 13:38'
}
SRObject >> addHalo: anInputEvent [
	
	^ self createHalo
		popUpFor: self event: anInputEvent;
		yourself
	
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/9/2026 15:51'
}
SRObject >> addHighlight: color [

	self highlighter ifNotNil: [:each | each addHighlightColored: (color alpha: 0.5) to: self]
]

{
	#category : #testing,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 16:27'
}
SRObject >> aimedStickClaim [

	^ SRStickClaim none
]

{
	#category : #input,
	#'squeak_changestamp' : 'MCPServer (jl) 11/9/2026 13:58'
}
SRObject >> aimsWhileHeld [

	^ false
]

{
	#category : #hierarchy,
	#'squeak_changestamp' : 'MCPServer 9/18/2026 16:06'
}
SRObject >> allDescendants [

	"Materializes the whole subtree. Nothing on the frame path may call this;
	use #allDo:, #allDescendantsSelect: or #allDescendantsDetect:ifNone:."

	^ self allDescendantsSelect: [:each | true]
]

{
	#category : #hierarchy,
	#'squeak_changestamp' : 'MCPServer 9/18/2026 16:06'
}
SRObject >> allDescendantsAnySatisfy: aBlock [

	^ (self allDescendantsDetect: aBlock ifNone: [nil]) notNil
]

{
	#category : #hierarchy,
	#'squeak_changestamp' : 'MCPServer 9/18/2026 16:06'
}
SRObject >> allDescendantsDetect: aBlock ifNone: aNoneBlock [

	self allDo: [:object |
		(aBlock value: object) ifTrue: [^ object]].
	^ aNoneBlock value
]

{ #category : #hierarchy }
SRObject >> allDescendantsSelect: aBlock [

	| descendants |
	descendants := OrderedCollection new.
	self allDo: [:object |
		(aBlock value: object) ifTrue: [descendants add: object]].
	^ descendants
]

{
	#category : #hierarchy,
	#'squeak_changestamp' : 'lege 3/16/2026 16:04'
}
SRObject >> allDescendantsSelect: aSelectBlock thenDo: aDoBlock [

	(self allDescendantsSelect: aSelectBlock) do: aDoBlock
]

{
	#category : #hierarchy,
	#'squeak_changestamp' : 'MCPServer 9/18/2026 10:41'
}
SRObject >> allDo: aBlock [

	^ SRObject useIterativeTraversal
		ifTrue: [self withAllObjectsDo: aBlock]
		ifFalse: [self recursiveAllDo: aBlock].
]

{
	#category : #transforms,
	#'squeak_changestamp' : 'phkeese 10/9/2026 14:14'
}
SRObject >> allowsHalo [
	
	"Can my children have a halo?"
	self haloMode = SRHaloMode forbid ifTrue: [ ^ false ].
	
	^ self parent ifNil: [true] ifNotNil: [:p | p allowsHalo]
]

{
	#category : #hierarchy,
	#'squeak_changestamp' : 'lege 8/3/2026 15:48'
}
SRObject >> ancestorChain [

	| current |
	current := self.
	^ (Array streamContents: [:stream |
		[current notNil] whileTrue: [
			stream nextPut: current.
			current := current parent]])
]

{
	#category : #hierarchy,
	#'squeak_changestamp' : 'MCPServer (jl) 10/29/2026 12:57'
}
SRObject >> app [

	^ self ancestorChain detect: [:each | each isApp] ifNone: [nil]
]

{
	#category : #debugging,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/20/2026 18:03'
}
SRObject >> axes [

	^ children detect: [:each | each isAxes] ifNone: [nil]
]

{
	#category : #directions,
	#'squeak_changestamp' : 'lege 11/3/2025 18:04'
}
SRObject >> backward [

	^ (self globalTransform localDirToGlobal: Vector3 backward) normalize
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'lege 10/6/2025 15:18'
}
SRObject >> badRender [

	^ badRender
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'lege 10/6/2025 15:18'
}
SRObject >> badRender: aBoolean [

	badRender := aBoolean
]

{ #category : #accessing }
SRObject >> badStep [

	^ badStep
]

{ #category : #accessing }
SRObject >> badStep: aBoolean [

	badStep := aBoolean
]

{
	#category : #bounds,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:14'
}
SRObject >> boundingBoxCorners [

	| box |
	box := self boundingBoxTransform.
	^ self class unitCubeCorners collect: [:each | box localPointToGlobal: each]
]

{
	#category : #bounds,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:23'
}
SRObject >> boundingBoxTransform [

	| frame toFrame box |
	frame := self boundingFrame.
	toFrame := frame orthoNormInverse.
	box := self class boxTransformEnclosing:
		(self globalBoundingPoints collect: [:each | toFrame localPointToGlobal: each]).
	^ frame composedWithLocal: (self children
		ifEmpty: [box]
		ifNotEmpty: [box composedWithLocal: self class derivedBoundsGrowth])
]

{
	#category : #bounds,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:14'
}
SRObject >> boundingFrame [

	^ Matrix4x4 identity
		setTranslation: self globalTranslation
		rotation: self globalRotation
		scale: Vector3 one
]

{ #category : #events }
SRObject >> cacheInvalidated [

	self allDo: #onCacheInvalidated.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/14/2026 15:55'
}
SRObject >> canGrab [
	^ self grabbingHand isNil and: self wantsGrab
]

{
	#category : #raycast,
	#'squeak_changestamp' : 'SqueakXR 6/26/2026 18:45'
}
SRObject >> castRayBackward [

	^ self castRayDirection: self backward
]

{
	#category : #raycast,
	#'squeak_changestamp' : 'SqueakXR 6/26/2026 18:44'
}
SRObject >> castRayDirection: aGlobalDirection [

	| ray |
	self world ifNil: [^ nil].
	ray := SRRay
		origin: self globalTranslation
		forward: aGlobalDirection.
	^ ray castNearest: self world
]

{
	#category : #raycast,
	#'squeak_changestamp' : 'SqueakXR 6/26/2026 18:45'
}
SRObject >> castRayDown [

	^ self castRayDirection: self down
]

{
	#category : #raycast,
	#'squeak_changestamp' : 'SqueakXR 6/26/2026 18:44'
}
SRObject >> castRayForward [

	^ self castRayDirection: self forward
]

{
	#category : #raycast,
	#'squeak_changestamp' : 'SqueakXR 6/26/2026 18:45'
}
SRObject >> castRayLeft [

	^ self castRayDirection: self left
]

{
	#category : #raycast,
	#'squeak_changestamp' : 'SqueakXR 6/26/2026 18:45'
}
SRObject >> castRayRight [

	^ self castRayDirection: self right
]

{
	#category : #raycast,
	#'squeak_changestamp' : 'SqueakXR 6/26/2026 18:45'
}
SRObject >> castRayUp [

	^ self castRayDirection: self up
]

{ #category : #hierarchy }
SRObject >> childCount [

	^ self children size
]

{ #category : #accessing }
SRObject >> children [

	^ children
]

{ #category : #accessing }
SRObject >> childrenCopy [

	^ children copy
]

{ #category : #hierarchy }
SRObject >> childrenDo: aBlock [

	self children do: aBlock
]

{
	#category : #collisions,
	#'squeak_changestamp' : 'phkeese 10/19/2026 16:07'
}
SRObject >> collisionGeometry [

	^ nil
]

{
	#category : #collisions,
	#'squeak_changestamp' : 'leo 9/29/2026 16:50'
}
SRObject >> collisionGeometryDo: aBlock [

	^ self safeCollisionGeometry ifNotNil: [:geom | aBlock value: geom]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'lege 10/6/2025 15:22'
}
SRObject >> continueRendering [

	self badRender: false
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'lege 9/29/2025 18:17'
}
SRObject >> continueStepping [

	self badStep: false
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 10/29/2026 13:58'
}
SRObject >> createHalo [

	"Create a new Halo for this object."
	^ SRWorld haloSpecies new
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/8/2026 17:51'
}
SRObject >> cursorMode [
	^ cursorMode
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/8/2026 17:56'
}
SRObject >> cursorMode: anSRCursorMode [
	cursorMode := anSRCursorMode
]

{
	#category : #debugging,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRObject >> debugAxesLength [

	^ 2m
]

{
	#category : #directions,
	#'squeak_changestamp' : 'lege 11/3/2025 18:03'
}
SRObject >> down [

	^ (self globalTransform localDirToGlobal: Vector3 down) normalize
]

{
	#category : #collisions,
	#'squeak_changestamp' : 'MCPServer 8/12/2026 16:49'
}
SRObject >> dragTo: aMatrix4x4 [

	self globalTransform: aMatrix4x4.
]

{ #category : #transforms }
SRObject >> ensureTransformClean [

	self transformDirtyFlag ifNil: [^ self].
	"Instead of syncing all of the components/transforms at the same time,
	we could probably only sync the ones that are currently needed.
	Would need more complex dirty flag handling, though."
	self transformDirtyFlag caseOf: {
		[#parentTransform] -> [self updateTransformsFromParentTransform].
		[#localComponent] -> [self updateTransformsFromLocalComponent].
		[#localTransform] -> [self updateTransformsFromLocalTransform].
		[#globalTransform] -> [self updateTransformsFromGlobalTransform].
	}.
	self transformDirtyFlag: nil.
]

{
	#category : #transforming,
	#'squeak_changestamp' : 'MCPServer (leo) 11/9/2026 13:45'
}
SRObject >> face: aGlobalVector3 [

	self lookAt: self globalTranslation * 2 - aGlobalVector3
]

{
	#category : #transforming,
	#'squeak_changestamp' : 'MCPServer (leo) 11/9/2026 13:45'
}
SRObject >> faceCamera [

	self face: self world camera globalTranslation
]

{
	#category : #'*SqueakXR-core',
	#'squeak_changestamp' : 'phkeese 10/9/2026 14:41'
}
SRObject >> findHaloTarget [

	"Find a suitable halo target along the path to the top node.
	Suitable nodes are ones that want a Halo and are not part of a subtree which disallows them."
	| here target |
	target := nil.
	here := self.
	[ here isNil ] whileFalse: [
		"No halo allowed in this subtree!"
		here allowsHalo ifFalse: [ ^ nil ].
		here hasHalo ifTrue: [ ^ target ].
		here wantsHalo ifTrue: [ target := here ].
		here := here parent.
	].
	^ target
	
	
]

{
	#category : #directions,
	#'squeak_changestamp' : 'lege 11/3/2025 18:03'
}
SRObject >> forward [

	^ (self globalTransform localDirToGlobal: Vector3 forward) normalize
]

{
	#category : #gizmos,
	#'squeak_changestamp' : 'lege 11/11/2025 13:14'
}
SRObject >> gizmo [
]

{
	#category : #gizmos,
	#'squeak_changestamp' : 'lege 11/11/2025 13:49'
}
SRObject >> gizmoPainter [

	^ self world ifNotNil: [:world | world gizmoPainter]
]

{
	#category : #gizmos,
	#'squeak_changestamp' : 'lege 11/11/2025 14:32'
}
SRObject >> gizmoSphere: localPosition [

	self gizmoSphere: localPosition size: 20cm
]

{
	#category : #gizmos,
	#'squeak_changestamp' : 'lege 11/11/2025 13:15'
}
SRObject >> gizmoSphere: size color: color [

	self gizmoPainter ifNotNil: [:painter | painter gizmoSphere: size color: color]
]

{
	#category : #gizmos,
	#'squeak_changestamp' : 'lege 11/11/2025 13:45'
}
SRObject >> gizmoSphere: localPosition size: size [

	self gizmoSphere: localPosition size: size color: Color red
]

{
	#category : #gizmos,
	#'squeak_changestamp' : 'lege 11/11/2025 13:45'
}
SRObject >> gizmoSphere: localPosition size: size color: color [

	self gizmoPainter ifNotNil: [:painter |
		painter
			gizmoSphere: (self transform localPointToGlobal: localPosition)
			size: size
			color: color]
]

{
	#category : #gizmos,
	#'squeak_changestamp' : 'lege 11/11/2025 13:43'
}
SRObject >> gizmoSphereGlobal: globalPosition [

	self gizmoSphere: globalPosition size: 20cm
]

{
	#category : #gizmos,
	#'squeak_changestamp' : 'lege 11/11/2025 13:31'
}
SRObject >> gizmoSphereLocal: localPosition [

	self gizmoSphere: (self globalTransform localPointToGlobal: localPosition) size: 20cm
]

{
	#category : #bounds,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:14'
}
SRObject >> globalBoundingPoints [

	^ (self localBoundingPoints collect: [:each | self globalTransform localPointToGlobal: each]) ,
		(self children gather: [:each | each boundingBoxCorners])
]

{
	#category : #transforms,
	#'squeak_changestamp' : 'MCPServer (leo) 11/6/2026 16:28'
}
SRObject >> globalRotation [

	| center backward getAxis right up |
	self ensureTransformClean.
	center := self globalTranslation.
	getAxis := [:dir | ((self globalTransform localPointToGlobal: dir) - center) normalized ].
	right := getAxis value: Vector3 right.
	up := getAxis value: Vector3 up.
	backward := getAxis value: Vector3 backward.
	^ (Matrix4x4 identity 
		column1: right;
		column2: up;
		column3: backward;
		rotationQuaternion)
]

{
	#category : #transforms,
	#'squeak_changestamp' : 'phkeese 11/5/2026 15:55'
}
SRObject >> globalRotation: aQuaternion [

	| T R S |
	T := Matrix4x4 withOffset: self globalTranslation.
	R := aQuaternion asMatrix4x4.
	S := Matrix4x4 withScale: self globalScale.
	self globalTransform: T * R * S
]

{ #category : #transforms }
SRObject >> globalScale [

	self ensureTransformClean.
	^ self globalTransform scale
]

{
	#category : #transforms,
	#'squeak_changestamp' : 'lege 10/8/2025 17:10'
}
SRObject >> globalScale: aVector3 [

	self globalTransform setScale: aVector3.
	self globalTransformDirty.
]

{ #category : #transforms }
SRObject >> globalTransform [

	self ensureTransformClean.
	^ globalTransform
]

{
	#category : #transforms,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRObject >> globalTransform: aMatrix4x4 [

	globalTransform loadFrom: aMatrix4x4.
	self globalTransformDirty.
]

{ #category : #'transforms - internal' }
SRObject >> globalTransformDirty [

	self transformDirtyFlag: #globalTransform.
	self notifyTransformChanged.
]

{ #category : #transforms }
SRObject >> globalTranslation [

	self ensureTransformClean.
	^ self globalTransform translation
]

{
	#category : #transforms,
	#'squeak_changestamp' : 'lege 10/8/2025 17:10'
}
SRObject >> globalTranslation: aVector3 [

	self globalTransform translation: aVector3.
	self globalTransformDirty.
]

{
	#category : #collisions,
	#'squeak_changestamp' : 'MCPServer 6/8/2026 15:08'
}
SRObject >> grabTarget [

	^ grabTarget ifNil: [self]
]

{
	#category : #collisions,
	#'squeak_changestamp' : 'lege 7/16/2026 17:12'
}
SRObject >> grabTarget: anObjectOrNil [
	
	grabTarget := anObjectOrNil
]

{
	#category : #testing,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 16:27'
}
SRObject >> grabbedStickClaim [

	^ SRStickClaim none
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/1/2026 13:21'
}
SRObject >> grabbingHand [
	"Get the hand currently grabbing me, if there is one."
	^ grabber
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/9/2026 14:06'
}
SRObject >> haloMode [
	^ haloMode
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 10/9/2026 14:06'
}
SRObject >> haloMode: anObject [
	haloMode := anObject
]

{
	#category : #halo,
	#'squeak_changestamp' : 'phkeese 10/5/2026 17:56'
}
SRObject >> haloSpec [

	"Return an SRHaloSpec if I want a Halo and nothing otherwise."
	^ SRHaloSpec new
]

{
	#category : #gizmos,
	#'squeak_changestamp' : 'phkeese 9/24/2026 13:08'
}
SRObject >> haloState [

	^ self world ifNotNil: [:world | world haloState]
]

{
	#category : #events,
	#'squeak_changestamp' : 'phkeese 10/20/2026 14:17'
}
SRObject >> handleInput: anEvent [

	"Handle an input from the controller, if my mode permits it and the event has not been handled already."
	anEvent handled ifTrue: [^ self].
	self cursorMode caseOf: {
		[SRCursorMode ignore] -> [self passOnInput: anEvent].
		[SRCursorMode stop] -> [
			self actOnInput: anEvent.
			anEvent handled: true.
		].
		[SRCursorMode pass] -> [
			self actOnInput: anEvent.
			self passOnInput: anEvent.
		].
	}
	
	
]

{ #category : #hierarchy }
SRObject >> hasAncestor: aSRObject [

	self parent ifNil: [^ false].
	self parent = aSRObject ifTrue: [^ true].
	^ self parent hasAncestor: aSRObject
]

{ #category : #hierarchy }
SRObject >> hasChild: aSRObject [

	^ self children includes: aSRObject
]

{
	#category : #collisions,
	#'squeak_changestamp' : 'leo 9/29/2026 16:56'
}
SRObject >> hasGoodCollisionGeometry [

	^ self isCollisionGeometryGood: self collisionGeometry
]

{
	#category : #transforms,
	#'squeak_changestamp' : 'phkeese 10/5/2026 18:10'
}
SRObject >> hasHalo [
	
	"Does this object currently have a Halo openend on it?"
	^ self haloState activeHalo 
		ifNotNil: [:halo |
			halo target = self
		] ifNil: [
			false
		]
]

{ #category : #hierarchy }
SRObject >> hasParent [

	^ parent notNil
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:36'
}
SRObject >> highlighter [

	^ self world ifNotNil: [:world | world highlighter]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 11/4/2026 13:57'
}
SRObject >> ignoreCollision [
	^ ignoreCollision
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 11/4/2026 13:57'
}
SRObject >> ignoreCollision: anObject [
	ignoreCollision := anObject
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'leo 11/6/2026 15:19'
}
SRObject >> initialize [

	children := OrderedCollection new.
	
	isStepping := (self class selectorDefinedByBase: #step:) not.
	badStep := false.
	isRendering := (self class selectorDefinedByBase: #renderOn:) not.
	badRender := false.
	"By default, objects with collision handle all inputs on that collision themselves."
	cursorMode := SRCursorMode stop.
	haloMode := SRHaloMode want.
	ignoreCollision := false.
	
	visible := true.
	
	localTransform := Matrix4x4 identity.
	globalTransform := Matrix4x4 identity.
	transformVersion := 0.
	localTranslation := Vector3 zero.
	localRotation := Quaternion identity.
	localScale := Vector3 one.
	
	self transformDirtyFlag: #localTransform.
]

{
	#category : #testing,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRObject >> isApp [

	^ false
]

{
	#category : #testing,
	#'squeak_changestamp' : 'jl-MCPServer 11/20/2026 13:56'
}
SRObject >> isAvatar [

	^ false
]

{
	#category : #testing,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/20/2026 18:03'
}
SRObject >> isAxes [

	^ false
]

{
	#category : #collisions,
	#'squeak_changestamp' : 'leo 9/29/2026 16:55'
}
SRObject >> isCollisionGeometryGood: geometry [

	^ geometry isNil or: geometry isCollisionGeometry
]

{
	#category : #testing,
	#'squeak_changestamp' : 'lege 7/20/2026 18:50'
}
SRObject >> isCube [

	^ false
]

{
	#category : #testing,
	#'squeak_changestamp' : 'MCPServer 9/18/2026 17:26'
}
SRObject >> isCubeField [

	^ false
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 11/20/2026 18:26'
}
SRObject >> isCursorTarget [

	^ self ignoreCollision not
]

{
	#category : #testing,
	#'squeak_changestamp' : 'lege 7/20/2026 18:50'
}
SRObject >> isDebugHUD [

	^ false
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 11/25/2026 18:46'
}
SRObject >> isDescendantOfCurrentlyRenderingAvatar [

	^ SRRenderingAvatarVariable value
		ifNil: [false]
		ifNotNil: [:avatar | self hasAncestor: avatar]
]

{
	#category : #testing,
	#'squeak_changestamp' : 'lege 7/20/2026 18:51'
}
SRObject >> isGizmoPainter [

	^ false
]

{
	#category : #testing,
	#'squeak_changestamp' : 'MCPServer (jl) 11/16/2026 13:42'
}
SRObject >> isGrabHandle [

	^ false
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 11/18/2026 14:34'
}
SRObject >> isGrabbed [
	^ self grabbingHand notNil
]

{
	#category : #transforms,
	#'squeak_changestamp' : 'phkeese 10/6/2026 10:51'
}
SRObject >> isHalo [ 

	^false
]

{
	#category : #testing,
	#'squeak_changestamp' : 'lege 7/20/2026 18:51'
}
SRObject >> isMenu [

	^ false
]

{
	#category : #testing,
	#'squeak_changestamp' : 'lege 7/20/2026 18:51'
}
SRObject >> isMenuItem [

	^ false
]

{
	#category : #testing,
	#'squeak_changestamp' : 'lege 3/16/2026 16:16'
}
SRObject >> isMorphPanel [

	^ false
]

{
	#category : #testing,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRObject >> isOpen [

	^ parent notNil
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'MCPServer (leo) 10/19/2026 16:07'
}
SRObject >> isRendering [

	^ isRendering and: [visible and: [badRender not]]
]

{
	#category : #testing,
	#'squeak_changestamp' : 'MCPServer (leo) 11/2/2026 17:38'
}
SRObject >> isShining [

	^ false
]

{
	#category : #testing,
	#'squeak_changestamp' : 'MCPServer (jl) 11/3/2026 18:31'
}
SRObject >> isSolid [
	"Governs the body sweep only. Picking and the teleport ray go through #collisionGeometry,
	so a menu can be hit by a ray without being something to stand on."
	^ false
]

{ #category : #stepping }
SRObject >> isStepping [

	^ isStepping and: [badStep not]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRObject >> isWithin: anSRObject [

	| each |
	each := self.
	[each isNil] whileFalse: [
		each == anSRObject ifTrue: [^ true].
		each := each parent].
	^ false
]

{
	#category : #testing,
	#'squeak_changestamp' : 'lege 3/25/2026 17:24'
}
SRObject >> isXR [

	^ self world ifNotNil: [:world | world isXR] ifNil: [false]
]

{ #category : #events }
SRObject >> keyboardEvent: aCharacter [
]

{
	#category : #directions,
	#'squeak_changestamp' : 'lege 11/3/2025 18:04'
}
SRObject >> left [

	^ (self globalTransform localDirToGlobal: Vector3 left) normalize
]

{ #category : #transforms }
SRObject >> localAxis: aVector3 angle: aNumber [

	self localRotation: (Quaternion angle: aNumber axis: aVector3)
]

{
	#category : #bounds,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/9/2026 15:16'
}
SRObject >> localBoundingPoints [

	^ {Vector3 zero}
]

{ #category : #'transforms - internal' }
SRObject >> localComponentDirty [

	self transformDirtyFlag: #localComponent.
	self notifyTransformChanged.
]

{ #category : #transforms }
SRObject >> localPosition [

	^ self translation
]

{ #category : #transforms }
SRObject >> localPosition: aVector3 [

	self translation: aVector3
]

{ #category : #transforms }
SRObject >> localRotation [

	self ensureTransformClean.
	^ localRotation
]

{
	#category : #transforms,
	#'squeak_changestamp' : 'lege 10/8/2025 17:10'
}
SRObject >> localRotation: aQuaternion [

	localRotation := aQuaternion.
	self localComponentDirty.
]

{ #category : #transforms }
SRObject >> localScale [

	self ensureTransformClean.
	^ localScale
]

{
	#category : #transforms,
	#'squeak_changestamp' : 'lege 10/8/2025 17:10'
}
SRObject >> localScale: aVector3 [

	localScale := aVector3.
	self localComponentDirty.
]

{ #category : #transforms }
SRObject >> localTransform [

	self ensureTransformClean.
	^ localTransform
]

{
	#category : #transforms,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRObject >> localTransform: aMatrix4x4 [

	localTransform loadFrom: aMatrix4x4.
	self localTransformDirty.
]

{ #category : #'transforms - internal' }
SRObject >> localTransformDirty [

	self transformDirtyFlag: #localTransform.
	self notifyTransformChanged.
]

{ #category : #transforms }
SRObject >> localTranslation [

	self ensureTransformClean.
	^ localTranslation
]

{
	#category : #transforms,
	#'squeak_changestamp' : 'lege 10/8/2025 17:11'
}
SRObject >> localTranslation: aVector3 [

	localTranslation := aVector3.
	self localComponentDirty.
]

{
	#category : #transforms,
	#'squeak_changestamp' : 'phkeese 11/16/2026 16:46'
}
SRObject >> lookAt: aGlobalVector3 [

	self globalTransform: (aGlobalVector3 = Vector3 up ifFalse: [
			Matrix4x4
				objectLookAt: aGlobalVector3
				from: self globalTranslation
				up: Vector3 up
	] ifTrue: [
		"Need some special handling to avoid breaking our transform into a bunch of NaN values."
			Matrix4x4
				objectLookAt: aGlobalVector3
				from: self globalTranslation
				up: Vector3 backward
	]) * (Matrix4x4 withScale: self globalScale)
]

{
	#category : #'pop up',
	#'squeak_changestamp' : 'phkeese 11/2/2026 14:58'
}
SRObject >> lookAtCamera [ 
	
	self lookAt: self world camera globalTranslation
]

{ #category : #accessing }
SRObject >> name [

	^ name ifNil: [self class asString]
]

{ #category : #accessing }
SRObject >> name: aString [

	name := aString
]

{
	#category : #'transforms - internal',
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRObject >> notifyTransformChanged [

	1 to: children size do: [:index |
		(children at: index) parentTransformDirty].
]

{
	#category : #events,
	#'squeak_changestamp' : 'phkeese 10/9/2026 12:52'
}
SRObject >> onAnalogInput: anAnalogEvent [

	
]

{
	#category : #events,
	#'squeak_changestamp' : 'phkeese 10/20/2026 14:06'
}
SRObject >> onButtonPress: aButtonEvent [

	"Called when a cursor is aiming at this and the user presses a button."
]

{
	#category : #events,
	#'squeak_changestamp' : 'phkeese 10/9/2026 12:41'
}
SRObject >> onButtonRelease: aButtonEvent [

	"Called when a cursor is aiming at this and the user releases a button."
]

{ #category : #events }
SRObject >> onCacheInvalidated [
]

{
	#category : #events,
	#'squeak_changestamp' : 'phkeese 10/9/2026 12:59'
}
SRObject >> onCursorEnter: aCursorEnterEvent [

	"Called when a cursor starts aiming at this object."
]

{
	#category : #events,
	#'squeak_changestamp' : 'phkeese 10/9/2026 12:59'
}
SRObject >> onCursorLeave: aCursorLeaveEvent [

	"Called when a cursor stops aiming at this object."
]

{
	#category : #events,
	#'squeak_changestamp' : 'phkeese 10/9/2026 12:59'
}
SRObject >> onCursorMove: aCursorMoveEvent [

	"Called when a cursor moves across this object."
]

{
	#category : #events,
	#'squeak_changestamp' : 'lege 8/7/2026 18:02'
}
SRObject >> onGrabStarted: aHand [
]

{
	#category : #events,
	#'squeak_changestamp' : 'lege 8/7/2026 18:01'
}
SRObject >> onGrabStopped: aHand [
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 15:24'
}
SRObject >> onMorphicWorldEntered [

]

{ #category : #events }
SRObject >> onRaycast: aSRRayIntersectionResult [

	self changed: #raycast with: aSRRayIntersectionResult
]

{ #category : #events }
SRObject >> onWorldChanged: oldWorld [
]

{ #category : #events }
SRObject >> onWorldStarted [

]

{
	#category : #events,
	#'squeak_changestamp' : 'MCPServer 9/18/2026 13:16'
}
SRObject >> onWorldStopped [
	"Symmetric to #onWorldStarted. The place to release anything the object registered
	outside the tree, because a stopped world is abandoned, not emptied."
]

{
	#category : #hierarchy,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 16:21'
}
SRObject >> openInFront [

	| camera |
	self openInWorld.
	camera := self world camera.
	self translation: camera globalTranslation + (camera forward * 0.75m).
]

{
	#category : #hierarchy,
	#'squeak_changestamp' : 'lege 4/2/2026 16:37'
}
SRObject >> openInWorld [

	self currentXRWorld
		ifNil: [self error: 'world is missing']
		ifNotNil: [:world | world addChild: self]
]

{ #category : #accessing }
SRObject >> parent [

	^ parent
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'lege 7/16/2026 10:07'
}
SRObject >> parent: aSRObject [

	self allDo: [:object | object parentTransformDirty].
	parent := aSRObject.
]

{ #category : #transforms }
SRObject >> parentGlobalTransform [

	^ self hasParent
		ifTrue: [self parent globalTransform]
		ifFalse: [Matrix4x4 identity]
]

{ #category : #'transforms - internal' }
SRObject >> parentTransformDirty [

	transformDirtyFlag = #parentTransform ifFalse: [self ensureTransformClean].
	self transformDirtyFlag: #parentTransform.
	self notifyTransformChanged.
]

{
	#category : #hierarchy,
	#'squeak_changestamp' : 'phkeese 10/20/2026 14:00'
}
SRObject >> passOnInput: anEvent [

	self parent ifNotNil: [:p |
		p handleInput: anEvent
	]
]

{ #category : #transforms }
SRObject >> position [

	^ self translation
]

{ #category : #transforms }
SRObject >> position: aVector3 [

	self translation: aVector3
]

{
	#category : #hierarchy,
	#'squeak_changestamp' : 'MCPServer 8/3/2026 15:54'
}
SRObject >> privateRemoveChild: aSRObject [
	"Detach without the removal notifications: reparenting is not removal."

	self children remove: aSRObject ifAbsent: [^ self].
	aSRObject parent: nil
]

{
	#category : #transforms,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 17:35'
}
SRObject >> radialFrom: aPoint [

	| offset |
	offset := self globalTranslation - aPoint.
	offset length < self class coincidenceDistance ifTrue: [^ self backward].
	^ offset normalized
]

{
	#category : #raycast,
	#'squeak_changestamp' : 'MCPServer 7/3/2026 17:46'
}
SRObject >> rayBackward [

	^ self rayForDirection: self backward
]

{
	#category : #raycast,
	#'squeak_changestamp' : 'MCPServer 7/3/2026 17:46'
}
SRObject >> rayDown [

	^ self rayForDirection: self down
]

{
	#category : #raycast,
	#'squeak_changestamp' : 'lege 7/3/2026 17:43'
}
SRObject >> rayForDirection: aNormalizedVector3 [

	^ SRRay
		origin: self globalTranslation
		forward: aNormalizedVector3
]

{
	#category : #raycast,
	#'squeak_changestamp' : 'MCPServer 7/3/2026 17:46'
}
SRObject >> rayForward [

	^ self rayForDirection: self forward
]

{
	#category : #raycast,
	#'squeak_changestamp' : 'MCPServer 7/3/2026 17:46'
}
SRObject >> rayLeft [

	^ self rayForDirection: self left
]

{
	#category : #raycast,
	#'squeak_changestamp' : 'MCPServer 7/3/2026 17:46'
}
SRObject >> rayRight [

	^ self rayForDirection: self right
]

{
	#category : #raycast,
	#'squeak_changestamp' : 'MCPServer 7/3/2026 17:46'
}
SRObject >> rayUp [

	^ self rayForDirection: self up
]

{
	#category : #hierarchy,
	#'squeak_changestamp' : 'MCPServer 9/18/2026 10:41'
}
SRObject >> recursiveAllDo: aBlock [

	aBlock cull: self.
	self childrenDo: [:child | child recursiveAllDo: aBlock].
]

{
	#category : #hierarchy,
	#'squeak_changestamp' : 'jl-MCPServer 11/20/2026 13:56'
}
SRObject >> remove [

	self world ifNotNil: [:w | w avatars do: [:each | each forget: self]].
	parent ifNotNil: [parent removeChild: self].
]

{
	#category : #hierarchy,
	#'squeak_changestamp' : 'jl 8/10/2026 17:48'
}
SRObject >> removeChild: aSRObject [
	| oldWorld |
	(self children includes: aSRObject) ifFalse: [^ self].
	oldWorld := self world.
	self privateRemoveChild: aSRObject.
	self removedChild: aSRObject.

	oldWorld ifNotNil: [aSRObject worldChanged: oldWorld].
	self changed: #childRemoved with: {aSRObject. self}.
	oldWorld ifNotNil: [:world | world notifyObjectRemoved: aSRObject oldParent: self].

]

{
	#category : #hierarchy,
	#'squeak_changestamp' : 'MCPServer 8/3/2026 15:54'
}
SRObject >> removedChild: aSRObject [
	"Hook: aSRObject was detached from me. Morphic counterpart: Morph>>removedMorph:."
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 10/7/2026 14:31'
}
SRObject >> renderInSecondPass [

	^ self parent ifNotNil: [ parent renderInSecondPass ] ifNil: [ false ]
]

{
	#category : #rendering,
	#'squeak_changestamp' : 'phkeese 11/20/2026 16:46'
}
SRObject >> renderMiniOn: aRenderer [

	"Render this inside a smaller version of the world, while already rendering.
	Some classes do not like to be rendered in a mini version, so they may override this to do nothing or something special instead."
	self renderOn: aRenderer
]

{ #category : #rendering }
SRObject >> renderOn: aRenderer [

	"children should override this"
]

{ #category : #rendering }
SRObject >> renderSelfAndChildrenOn: aSRRenderer [

	self renderOn: aSRRenderer;
		childrenDo: [:child | child renderSelfAndChildrenOn: aSRRenderer]
]

{
	#category : #directions,
	#'squeak_changestamp' : 'lege 11/3/2025 18:04'
}
SRObject >> right [

	^ (self globalTransform localDirToGlobal: Vector3 right) normalize
]

{ #category : #transforms }
SRObject >> rotation [

	^ self localRotation
]

{ #category : #transforms }
SRObject >> rotation: aQuaternion [

	self localRotation: aQuaternion
]

{
	#category : #transforms,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 18:23'
}
SRObject >> rotationFacing: aPoint [

	| forward |
	forward := (self radialFrom: aPoint) negated.
	^ Quaternion forward: forward up: (self tangentUpFor: forward)
]

{
	#category : #transforms,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 18:23'
}
SRObject >> rotationFacingAxisThrough: aPoint [

	| offset toAxis |
	offset := aPoint - self globalTranslation.
	toAxis := offset - (Vector3 up * (offset dot: Vector3 up)).
	toAxis length < self class coincidenceDistance ifTrue: [^ self uprightRotation].
	^ Quaternion forward: toAxis normalized up: Vector3 up
]

{
	#category : #collisions,
	#'squeak_changestamp' : 'leo 9/29/2026 16:55'
}
SRObject >> safeCollisionGeometry [

	"Collision geometry is often queried in contexts that do not originate from the object that provides the geometry.
	If an object then provides a bad object, the resulting error would cause the error handler to be triggered for
	the object that the context actually belongs to (e.g. the object whose step: method is being executed).
	This is counterproductive, since the fault does not lie there.
	You can use this method to avoid fetching bad geometry from an object."
	| geo |
	geo := self collisionGeometry.
	^ (self isCollisionGeometryGood: geo)
		ifTrue: [geo]
		ifFalse: [
			"Transcript showln: 'Bad collision geometry for ', self asString."
			nil]
]

{ #category : #transforms }
SRObject >> scale [

	^ self localScale
]

{ #category : #transforms }
SRObject >> scale: aVector3 [
	
	self localScale: aVector3
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRObject >> sceneRoot [

	| each |
	each := self.
	[each parent isNil] whileFalse: [each := each parent].
	^ each
]

{ #category : #'transforms - internal' }
SRObject >> setLocalComponentsFrom: aMatrix4x4 [

	localTranslation := aMatrix4x4 translation.
	localRotation := aMatrix4x4 rotationQuaternion.
	localScale := aMatrix4x4 scale.
]

{
	#category : #'transforms - internal',
	#'squeak_changestamp' : 'MCPServer 9/25/2026 11:39'
}
SRObject >> setLocalTransformFromComponents [

	localTransform
		setTranslation: localTranslation
		rotation: localRotation
		scale: localScale.
]

{
	#category : #transformation,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRObject >> setTransformAt: aPosition facingCamera: aCamera [

	| direction up |
	direction := aCamera forward.
	up := (direction dot: Vector3 up) abs > 0.99
		ifTrue: [aCamera up]
		ifFalse: [Vector3 up].
	self globalTransform: (Matrix4x4
		objectLookAt: aPosition + direction
		from: aPosition
		up: up)
]

{
	#category : #debugging,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/20/2026 18:03'
}
SRObject >> showAxes: aBoolean [

	aBoolean
		ifTrue: [self axes ifNil: [self addChild: (SRAxes length: self debugAxesLength)]]
		ifFalse: [self axes ifNotNil: [:each | each remove]].
]

{
	#category : #collisions,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRObject >> solidInBoxCenter: aCentre halfExtents: aHalfExtents [

	self sceneRoot allDo: [:each |
		(each isWithin: self) ifFalse: [
			each safeCollisionGeometry ifNotNil: [:geometry |
				(geometry intersectsBoxCenter: aCentre halfExtents: aHalfExtents)
					ifTrue: [^ true]]]].
	^ false
]

{
	#category : #events,
	#'squeak_changestamp' : 'phkeese 10/1/2026 13:21'
}
SRObject >> startGrabbing: aHand [

	self update: #grabStarted with: aHand.
	self onGrabStarted: aHand.
	grabber := aHand.
]

{ #category : #stepping }
SRObject >> step: deltaTime [
]

{
	#category : #events,
	#'squeak_changestamp' : 'phkeese 10/1/2026 13:21'
}
SRObject >> stopGrabbing: aHand [

	self update: #grabStopped with: aHand.
	self onGrabStopped: aHand.
	grabber := nil.
]

{
	#category : #transforms,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 17:35'
}
SRObject >> tangentUpFor: aRadial [

	| projections |
	projections := {Vector3 up. self up. self backward}
		collect: [:each | each - (aRadial * (each dot: aRadial))].
	^ (projections detect: [:each | each length > self class poleTolerance]) normalized
]

{ #category : #transforms }
SRObject >> transform [

	^ self localTransform
]

{ #category : #transforms }
SRObject >> transform: aMatrix4x4 [

	self localTransform: aMatrix4x4
]

{ #category : #'transforms - internal' }
SRObject >> transformDirtyFlag [

	^ transformDirtyFlag
]

{
	#category : #'transforms - internal',
	#'squeak_changestamp' : 'lege 10/8/2025 17:09'
}
SRObject >> transformDirtyFlag: flag [

	transformDirtyFlag := flag
]

{
	#category : #transforms,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRObject >> transformVersion [

	^ transformVersion
]

{ #category : #transforms }
SRObject >> translation [

	^ self localTranslation
]

{ #category : #transforms }
SRObject >> translation: aVector3 [

	self localTranslation: aVector3
]

{
	#category : #'\'testing\'',
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:26'
}
SRObject >> travelsWith: anAvatar [
	^ false
]

{
	#category : #directions,
	#'squeak_changestamp' : 'lege 11/3/2025 18:03'
}
SRObject >> up [

	^ (self globalTransform localDirToGlobal: Vector3 up) normalize
]

{
	#category : #'transforms - internal',
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRObject >> updateGlobalTransform [

	self hasParent
		ifTrue: [globalTransform
			privateTransformMatrix: self parent globalTransform
			with: localTransform
			into: globalTransform]
		ifFalse: [globalTransform loadFrom: localTransform].
	transformVersion := transformVersion + 1.
]

{
	#category : #'transforms - internal',
	#'squeak_changestamp' : 'MCPServer 9/25/2026 11:39'
}
SRObject >> updateTransformsFromGlobalTransform [

	localTransform
		privateTransformMatrix: self parentGlobalTransform inverseTransformation
		with: globalTransform
		into: localTransform.
	self setLocalComponentsFrom: localTransform.
]

{ #category : #'transforms - internal' }
SRObject >> updateTransformsFromLocalComponent [

	self setLocalTransformFromComponents;
		updateGlobalTransform
]

{ #category : #'transforms - internal' }
SRObject >> updateTransformsFromLocalTransform [

	self setLocalComponentsFrom: localTransform;
		updateGlobalTransform.
]

{ #category : #'transforms - internal' }
SRObject >> updateTransformsFromParentTransform [

	self updateGlobalTransform
]

{
	#category : #transforms,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 17:39'
}
SRObject >> uprightCorrection [

	| up |
	up := self up.
	^ ((up dot: Vector3 up) < 0 and: [(up cross: Vector3 up) length < self class poleTolerance])
		ifTrue: [Quaternion angle: 180 axis: self forward]
		ifFalse: [Quaternion new from: up to: Vector3 up]
]

{
	#category : #transforms,
	#'squeak_changestamp' : 'leo-MCPServer 11/18/2026 17:39'
}
SRObject >> uprightRotation [

	^ self globalRotation * self uprightCorrection
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'lege 7/20/2026 17:02'
}
SRObject >> visible [

	^ visible
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'lege 7/20/2026 17:28'
}
SRObject >> visible: aBoolean [

	self flag: #todo. "setting visible to false only disables the rendering for the object itself, but not for its children. should disable the entire subtree"
	visible := aBoolean
]

{
	#category : #hierarchy,
	#'squeak_changestamp' : 'phkeese 10/14/2026 15:55'
}
SRObject >> wantsGrab [ 

	^ false
]

{
	#category : #transforms,
	#'squeak_changestamp' : 'phkeese 10/26/2026 11:34'
}
SRObject >> wantsHalo [
	
	"Does this object want a Halo?"
	^ self haloMode = SRHaloMode want
]

{
	#category : #hierarchy,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRObject >> withAllObjectsDo: aBlock [

	self withAllObjectsDo: aBlock usingStack: (OrderedCollection new: 64).
]

{
	#category : #hierarchy,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRObject >> withAllObjectsDo: aBlock usingStack: aStack [

	| node kids index |
	aStack reset.
	aStack addLast: self.
	[aStack isEmpty] whileFalse: [
		node := aStack removeLast.
		aBlock cull: node.
		kids := node children.
		index := kids size.
		[index > 0] whileTrue: [
			aStack addLast: (kids at: index).
			index := index - 1]].
]

{ #category : #accessing }
SRObject >> world [

	self isWorldObject ifTrue: [^ self].
	self parent
		ifNil: [^ nil]
		ifNotNil: [^ self parent world]
]

{ #category : #events }
SRObject >> worldChanged: oldWorld [

	self cacheInvalidated.
	self allDo: [:object | object onWorldChanged: oldWorld].
]
