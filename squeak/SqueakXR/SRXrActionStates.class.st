Class {
	#name : #SRXrActionStates,
	#superclass : #ExternalStructure,
	#category : #'SqueakXR-Input'
}

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'leo-MCPServer 12/15/2026 12:48'
}
SRXrActionStates class >> fields [

	" self defineFields "
	^ #(
		(aimPoses 'XrPosef[2]')
		(triggers 'float[2]')
		(squeeze 'float[2]')
		(a 'bool')
		(b 'bool')
		(x 'bool')
		(y 'bool')
		(menu 'bool')
		(thumbstickX 'float[2]')
		(thumbstickY 'float[2]')
		(handAimPoses 'XrPosef[2]')
		(handGripPoses 'XrPosef[2]')
		(handPinchPoses 'XrPosef[2]')
		(handPokePoses 'XrPosef[2]')
		(handPinchValues 'float[2]')
		(handGraspValues 'float[2]')
		(handAimActivateValues 'float[2]')
		(handPinchReady 'bool[2]')
		(handGraspReady 'bool[2]')
		(handAimActivateReady 'bool[2]')
		(handTrackingAim 'XrHandTrackingAimStateFB[2]')
	)
]
