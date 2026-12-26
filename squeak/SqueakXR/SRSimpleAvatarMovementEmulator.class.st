"
Stands in for a headset and a left controller on the desktop.

Moves the avatar, never the camera: WASD is a request to move the player, the same as a thumbstick, while a camera that moved on its own would be claiming the head had physically moved.
"
Class {
	#name : #SRSimpleAvatarMovementEmulator,
	#superclass : #Object,
	#instVars : [
		'yaw',
		'pitch',
		'moveSpeed',
		'lookSpeed',
		'lookModeEnabled',
		'avatar',
		'isUpdatingEnabled'
	],
	#category : #'SqueakXR-Objects-Avatar',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #constants,
	#'squeak_changestamp' : 'MCPServer (jl) 11/10/2026 19:36'
}
SRSimpleAvatarMovementEmulator class >> speedFactor [
	"The desktop moves faster than is comfortable in a headset."

	^ 3
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (jl) 11/10/2026 19:36'
}
SRSimpleAvatarMovementEmulator >> avatar: anAvatar [

	avatar := anAvatar.
	avatar ifNotNil: [avatar walkSpeedFactor: self class speedFactor].
	(avatar notNil and: [avatar translation = Vector3 zero]) ifTrue: [
		avatar translation: 0m @ 0m @ 2.5m].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (SqueakXR) 10/20/2026 15:09'
}
SRSimpleAvatarMovementEmulator >> cameraTransform [

	| forward eye |
	forward := self forwardVector.
	eye := self position + (0 @ self eyeHeight @ 0).
	^ Matrix4x4 objectLookAt: eye + forward from: eye up: Vector3 up
]

{
	#category : #movement,
	#'squeak_changestamp' : 'jl-MCPServer 11/23/2026 18:03'
}
SRSimpleAvatarMovementEmulator >> driveStickLift: lift [
	"Walking, Shift and Ctrl fly: the right stick's forward and back raise and lower the plane walked on."
	avatar rightHand ifNotNil: [:hand |
		hand inputState joystick vertical: lift].
]

{
	#category : #movement,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRSimpleAvatarMovementEmulator >> driveStickStrafe: strafe advance: advance [

	avatar leftHand ifNotNil: [:hand |
		hand inputState joystick
			horizontal: strafe;
			vertical: advance].
]

{
	#category : #movement,
	#'squeak_changestamp' : 'MCPServer (SqueakXR) 11/17/2026 15:33'
}
SRSimpleAvatarMovementEmulator >> driveStickTurn: turn [

	avatar rightHand ifNotNil: [:hand |
		hand inputState joystick horizontal: turn].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRSimpleAvatarMovementEmulator >> eyeHeight [

	^ 1.8m
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'MCPServer 5/13/2026 13:57'
}
SRSimpleAvatarMovementEmulator >> forwardVector [

	| yawRad pitchRad |
	yawRad := yaw degreesToRadians.
	pitchRad := pitch degreesToRadians.
	^ (pitchRad cos * yawRad cos @ pitchRad sin @ (pitchRad cos * yawRad sin)) normalize
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'MCPServer 5/13/2026 13:58'
}
SRSimpleAvatarMovementEmulator >> handleMouseDelta: aDelta [

	yaw := yaw + (aDelta x * lookSpeed).
	pitch := (pitch - (aDelta y * lookSpeed)) min: 89.0 max: -89.0
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'MCPServer (jl) 11/10/2026 19:36'
}
SRSimpleAvatarMovementEmulator >> initialize [

	super initialize.

	yaw := -90.0.
	pitch := -25.0.
	moveSpeed := 3m * self class speedFactor.
	lookSpeed := 0.15.
	lookModeEnabled := false.
	isUpdatingEnabled := true.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (jl) 11/16/2026 13:15'
}
SRSimpleAvatarMovementEmulator >> isLooking [

	^ lookModeEnabled or: [SRDesktopInputState current isMouseButtonDown: RlMouseButton mouseButtonMiddle]
]

{
	#category : #updating,
	#'squeak_changestamp' : 'MCPServer (jl) 11/13/2026 15:13'
}
SRSimpleAvatarMovementEmulator >> isTyping [

	^ avatar notNil and: [avatar world notNil and: [avatar world isTyping]]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer 5/13/2026 13:58'
}
SRSimpleAvatarMovementEmulator >> lookModeEnabled [

	^ lookModeEnabled
]

{
	#category : #movement,
	#'squeak_changestamp' : 'jl-MCPServer 11/23/2026 18:03'
}
SRSimpleAvatarMovementEmulator >> moveStrafe: strafe advance: advance lift: lift deltaSeconds: dt [

	| forward right movement |
	avatar ifNil: [^ self].
	avatar locomotionEnabled ifTrue: [
		self driveStickLift: lift.
		^ self driveStickStrafe: strafe advance: advance].
	forward := yaw degreesToRadians cos @ 0 @ yaw degreesToRadians sin.
	right := (forward cross: Vector3 up) normalize.
	movement := (forward * advance) + (right * strafe) + (Vector3 up * lift).
	movement length > 0 ifTrue: [
		avatar translation: avatar translation + (movement normalize * moveSpeed * dt)].
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRSimpleAvatarMovementEmulator >> position [

	^ avatar ifNil: [Vector3 zero] ifNotNil: [:a | a translation]
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'MCPServer (SqueakXR) 10/20/2026 15:09'
}
SRSimpleAvatarMovementEmulator >> position: aVector3 [
	avatar ifNotNil: [:a | a translation: aVector3].
]

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'MCPServer 5/13/2026 13:58'
}
SRSimpleAvatarMovementEmulator >> toggleLookMode [

	lookModeEnabled := lookModeEnabled not.
	Transcript cr; show: 'Camera look mode: ',
		(lookModeEnabled ifTrue: ['ON'] ifFalse: ['OFF']).
	^ lookModeEnabled
]

{
	#category : #movement,
	#'squeak_changestamp' : 'MCPServer (SqueakXR) 11/17/2026 15:33'
}
SRSimpleAvatarMovementEmulator >> turn: turn deltaSeconds: dt [

	avatar ifNil: [^ self].
	avatar locomotionEnabled ifTrue: [
		^ self driveStickTurn: turn].
	yaw := yaw + (turn * SRAvatar smoothTurnSpeed * dt).
]

{
	#category : #actions,
	#'squeak_changestamp' : 'MCPServer (SqueakXR) 11/17/2026 15:33'
}
SRSimpleAvatarMovementEmulator >> update: deltaMillis [
	| input deltaSeconds held |
	input := SRDesktopInputState current.
	self isTyping ifTrue: [
		self isLooking ifTrue: [self handleMouseDelta: input mouseDelta].
		^ self updateAvatarCamera].
	(input isKeyPressed: RlKeyboardKey keyGrave) ifTrue: [
		isUpdatingEnabled := isUpdatingEnabled not].
	isUpdatingEnabled ifFalse: [^ self].
	
	deltaSeconds := deltaMillis / 1000.0.
	held := [:key | (input isKeyDown: key) ifTrue: [1] ifFalse: [0]].
	self
		moveStrafe: (held value: RlKeyboardKey keyD) - (held value: RlKeyboardKey keyA)
		advance: (held value: RlKeyboardKey keyW) - (held value: RlKeyboardKey keyS)
		lift: (held value: RlKeyboardKey keyLeftShift) - (held value: RlKeyboardKey keyLeftControl)
		deltaSeconds: deltaSeconds.
	self
		turn: (held value: RlKeyboardKey keyE) - (held value: RlKeyboardKey keyQ)
		deltaSeconds: deltaSeconds.
	self isLooking ifTrue: [
		self handleMouseDelta: input mouseDelta].
	self updateAvatarCamera
]

{
	#category : #updating,
	#'squeak_changestamp' : 'MCPServer (MCPServer) 10/21/2026 15:00'
}
SRSimpleAvatarMovementEmulator >> updateAvatarCamera [

	| forward eye |
	avatar ifNil: [^ self].
	eye := 0 @ self eyeHeight @ 0.
	forward := self forwardVector.
	avatar cameraLocalPosition: eye target: eye + forward up: Vector3 up
]
