"
Aims a teleport while the joystick is pushed and teleports on release.
"
Class {
	#name : #SRTeleportAction,
	#superclass : #SRHandAction,
	#category : #'SqueakXR-Halo',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #running,
	#'squeak_changestamp' : 'phkeese-MCPServer 12/1/2026 15:41'
}
SRTeleportAction >> run: inputState [

	self hand avatar ifNotNil: [:avatar |
		self hand stickIsClaimed
			ifTrue: [avatar cancelTeleportAim]
			ifFalse: [self updateTeleportOf: avatar with: inputState joystick vector]].
	^ true
]

{
	#category : #running,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:27'
}
SRTeleportAction >> updateTeleportOf: anAvatar with: aStick [

	anAvatar locomotionStyle == #teleport ifFalse: [^ anAvatar cancelTeleportAim].
	(aStick x = 0 and: [aStick y = 0])
		ifTrue: [anAvatar commitTeleport]
		ifFalse: [anAvatar aimTeleportFrom: self hand].
]
