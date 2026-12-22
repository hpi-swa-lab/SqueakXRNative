"
An XR world whose hand input sources are set by the test.
"
Class {
	#name : #SRHandInputTestWorld,
	#superclass : #SRWorld,
	#instVars : [
		'handInteractionAvailable',
		'handTrackingAimAvailable'
	],
	#category : #'SqueakXR-Tests-Helpers',
	#'squeak_changestamp' : '<historical>'
}

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRHandInputTestWorld >> handInteractionAvailable: aBoolean [

	handInteractionAvailable := aBoolean.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRHandInputTestWorld >> handTrackingAimAvailable: aBoolean [

	handTrackingAimAvailable := aBoolean.
]

{
	#category : #initialization,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRHandInputTestWorld >> initialize [

	super initialize.
	handInteractionAvailable := false.
	handTrackingAimAvailable := false.
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRHandInputTestWorld >> isXR [

	^ true
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRHandInputTestWorld >> isXrHandInteractionAvailable [

	^ handInteractionAvailable
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'leo-MCPServer 12/17/2026 18:14'
}
SRHandInputTestWorld >> isXrHandTrackingAimAvailable [

	^ handTrackingAimAvailable
]
