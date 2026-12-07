Class {
	#name : #SROpenHaloAction,
	#superclass : #SRHandAction,
	#instVars : [
		'active'
	],
	#category : #'SqueakXR-Halo'
}

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 10/26/2026 11:29'
}
SROpenHaloAction class >> findHaloTarget: start [

	| target here |
	here := start.
	target := nil.
	[ here ] whileNotNil: [
		here allowsHalo ifFalse: [^nil].
		here hasHalo ifTrue: [^target].
		here wantsHalo ifTrue: [target := here].
		here := here parent.
	].
	^ target
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 12/7/2026 15:52'
}
SROpenHaloAction >> active [
	^ active
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 12/7/2026 15:52'
}
SROpenHaloAction >> active: aBool [
	active := aBool
]
