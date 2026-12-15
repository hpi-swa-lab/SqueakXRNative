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
