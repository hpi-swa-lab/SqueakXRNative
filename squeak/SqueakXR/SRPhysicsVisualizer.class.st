"
Shows the gizmos of all physics shapes in the world.
"
Class {
	#name : #SRPhysicsVisualizer,
	#superclass : #SRObject,
	#category : #'SqueakXR-Physics',
	#'squeak_changestamp' : '<historical>'
}

{ #category : #stepping }
SRPhysicsVisualizer >> step: deltaTime [

	self world allDo: [:each | each isPhysicsShape ifTrue: [each gizmoVisualize]].
]
