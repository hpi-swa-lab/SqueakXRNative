"
A rigid body, shaped by its SRPhysicsShape children.
"
Class {
	#name : #SRPhysicsBody,
	#superclass : #SRPhysicsObject,
	#instVars : [
		'angularVelocity',
		'attachedAreas',
		'collisionLayers',
		'impulse',
		'isPulling',
		'linearVelocity',
		'motionType'
	],
	#category : #'SqueakXR-Physics',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #constants,
	#'squeak_changestamp' : 'leo 12/25/2026 17:26'
}
SRPhysicsBody class >> assertValidMotionType: aSymbol [

	self assert: (self motionTypes includes: aSymbol)
		descriptionBlock: ['Unknown motion type: ', aSymbol].
]

{ #category : #'instance creation' }
SRPhysicsBody class >> dynamic [

	^ self new beDynamic
]

{ #category : #constants }
SRPhysicsBody class >> gizmoColors [

	^ {Color gray. Color orange. Color green}
]

{ #category : #'instance creation' }
SRPhysicsBody class >> kinematic [

	^ self new beKinematic
]

{ #category : #constants }
SRPhysicsBody class >> motionTypes [

	^ #(static kinematic dynamic)
]

{ #category : #'instance creation' }
SRPhysicsBody class >> static [

	^ self new beStatic
]

{
	#category : #areas,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsBody >> addArea: anSRPhysicsArea [

	attachedAreas := attachedAreas copyWith: anSRPhysicsArea.
]

{ #category : #velocity }
SRPhysicsBody >> angularVelocity [

	^ angularVelocity ifNil: [self simulatedVelocities second]
]

{ #category : #velocity }
SRPhysicsBody >> angularVelocity: aVector3 [

	angularVelocity := aVector3.
	self aspectChanged: #motion.
]

{ #category : #velocity }
SRPhysicsBody >> applyImpulse: aVector3 [

	impulse := impulse
		ifNil: [aVector3]
		ifNotNil: [impulse + aVector3].
	self aspectChanged: #motion.
]

{ #category : #synchronizing }
SRPhysicsBody >> assertNotNested [

	(self ancestorChain allButFirst anySatisfy: [:each | each isPhysicsBody]) ifTrue: [
		self error: 'A physics body cannot be inside another one'].
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsBody >> assertValidParent [

	self assertNotNested.
]

{ #category : #'motion type' }
SRPhysicsBody >> beDynamic [

	self motionType: #dynamic.
]

{ #category : #'motion type' }
SRPhysicsBody >> beKinematic [

	self motionType: #kinematic.
]

{ #category : #'motion type' }
SRPhysicsBody >> beStatic [

	self motionType: #static.
]

{ #category : #layers }
SRPhysicsBody >> collisionLayers [

	^ self isStatic
		ifTrue: [collisionLayers bitOr: SRPhysicsLayers static]
		ifFalse: [collisionLayers]
]

{
	#category : #layers,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsBody >> collisionLayers: anInteger [

	self assertLayerBits: anInteger.
	(anInteger anyMask: SRPhysicsLayers reserved) ifTrue: [
		self error: 'The static and area layers are reserved'].
	collisionLayers := anInteger.
	self aspectChanged: #layers.
]

{
	#category : #layers,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsBody >> collisionMask [

	^ self isStatic
		ifTrue: [SRPhysicsLayers all]
		ifFalse: [collisionMask bitOr: SRPhysicsLayers reserved]
]

{ #category : #gizmos }
SRPhysicsBody >> gizmoColor [

	^ self class gizmoColors at: self motionCode + 1
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsBody >> handleContactEnded: anSRPhysicsBody [

	self onCollisionEnded: anSRPhysicsBody.
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsBody >> handleContactStarted: anSRPhysicsBody [

	self onCollisionStarted: anSRPhysicsBody.
]

{
	#category : #initializing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsBody >> initialize [

	super initialize.
	motionType := #dynamic.
	collisionLayers := SRPhysicsLayers default.
	attachedAreas := #().
	isPulling := false.
]

{ #category : #testing }
SRPhysicsBody >> isDynamic [

	^ motionType == #dynamic
]

{ #category : #testing }
SRPhysicsBody >> isKinematic [

	^ motionType == #kinematic
]

{ #category : #testing }
SRPhysicsBody >> isPhysicsBody [

	^ true
]

{
	#category : #testing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsBody >> isPulling [

	^ isPulling
]

{ #category : #testing }
SRPhysicsBody >> isStatic [

	^ motionType == #static
]

{ #category : #velocity }
SRPhysicsBody >> linearVelocity [

	self pushImpulse.
	^ linearVelocity ifNil: [self simulatedVelocities first]
]

{ #category : #velocity }
SRPhysicsBody >> linearVelocity: aVector3 [

	linearVelocity := aVector3.
	impulse := nil.
	self aspectChanged: #motion.
]

{ #category : #'motion type' }
SRPhysicsBody >> motionCode [

	^ (self class motionTypes indexOf: motionType) - 1
]

{ #category : #'motion type' }
SRPhysicsBody >> motionType [

	^ motionType
]

{
	#category : #'motion type',
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:56'
}
SRPhysicsBody >> motionType: aSymbol [

	self class assertValidMotionType: aSymbol.
	motionType == aSymbol ifTrue: [^ self].
	motionType := aSymbol.
	self simulation ifNotNil: [:aSimulation | aSimulation destroy: self].
	self aspectChanged: #transform.
]

{
	#category : #synchronizing,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsBody >> nativeId: anInteger [

	super nativeId: anInteger.
	attachedAreas do: [:each | each followedBodyChanged].
]

{
	#category : #events,
	#'squeak_changestamp' : 'leo-MCPServer 12/26/2026 13:23'
}
SRPhysicsBody >> noticesContactWith: anSRPhysicsObject [

	^ anSRPhysicsObject isPhysicsArea not
]

{ #category : #'transforms - internal' }
SRPhysicsBody >> notifyTransformChanged [

	super notifyTransformChanged.
	isPulling ifFalse: [self aspectChanged: #transform].
]

{ #category : #events }
SRPhysicsBody >> onCollisionEnded: aBody [
]

{ #category : #events }
SRPhysicsBody >> onCollisionStarted: aBody [
]

{ #category : #synchronizing }
SRPhysicsBody >> pullPosition: aVector3 rotation: aQuaternion [

	isPulling := true.
	[self globalTransform: (Matrix4x4 withOffset: aVector3)
		* aQuaternion asMatrix4x4
		* (Matrix4x4 withScale: simulatedScale)]
			ensure: [isPulling := false].
]

{
	#category : #velocity,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:56'
}
SRPhysicsBody >> pushImpulse [

	impulse ifNotNil: [
		self simulation ifNotNil: [:aSimulation | aSimulation pushChanges]].
]

{
	#category : #areas,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRPhysicsBody >> removeArea: anSRPhysicsArea [

	attachedAreas := attachedAreas copyWithout: anSRPhysicsArea.
]

{
	#category : #velocity,
	#'squeak_changestamp' : 'leo-MCPServer 12/23/2026 16:57'
}
SRPhysicsBody >> restoreLinearVelocity: linearVector3 angularVelocity: angularVector3 [

	linearVelocity ifNil: [linearVelocity := linearVector3].
	angularVelocity ifNil: [angularVelocity := angularVector3].
	self aspectChanged: #motion.
]

{
	#category : #velocity,
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 22:56'
}
SRPhysicsBody >> simulatedVelocities [

	^ self isSimulated
		ifTrue: [(self simulation velocitiesOf: {self}) first]
		ifFalse: [{Vector3 zero. Vector3 zero}]
]

{ #category : #synchronizing }
SRPhysicsBody >> takeMotion [

	| motion |
	motion := {linearVelocity. angularVelocity. impulse}.
	linearVelocity := angularVelocity := impulse := nil.
	^ motion
]
