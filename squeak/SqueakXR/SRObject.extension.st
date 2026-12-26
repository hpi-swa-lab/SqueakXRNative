Extension { #name : #SRObject }

{
	#category : #'*SqueakXR-core',
	#'squeak_changestamp' : 'phkeese 10/9/2026 14:37'
}
SRObject >> addHalo [
	
	^ self createHalo
		popUpFor: self;
		yourself
]

{ #category : #'*SqueakXR-Physics' }
SRObject >> isPhysicsBody [

	^ false
]

{
	#category : #'*SqueakXR-Physics',
	#'squeak_changestamp' : 'leo-MCPServer 12/25/2026 18:03'
}
SRObject >> isPhysicsObject [

	^ false
]

{ #category : #'*SqueakXR-Physics' }
SRObject >> isPhysicsShape [

	^ false
]
