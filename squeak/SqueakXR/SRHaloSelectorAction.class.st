"
A SRHaloSelectorAction is an abstract action which selects a halo target in the world.
The way it chooses this target is left to its subclasses.

Instance Variables

"
Class {
	#name : #SRHaloSelectorAction,
	#superclass : #SRHandAction,
	#instVars : [
		'active'
	],
	#category : #'SqueakXR-Halo',
	#'squeak_changestamp' : 'phkeese 12/17/2026 14:21'
}

{
	#category : #'as yet unclassified',
	#'squeak_changestamp' : 'phkeese 12/16/2026 18:58'
}
SRHaloSelectorAction class >> menuEntries [ 

	<xrMenuEntries>
	| items |
	items := OrderedCollection new.
	^self subclasses collect: [:sc |
		SRMenuEntry new
			setPath: #(world preferences halo)
			label: 'Select target with ', sc name
			priority: 500
			provider: self
			action: [SRHalo selectionSpecies: sc];
			keepOpen: true;
			yourself
		]
]

{
	#category : #activation,
	#'squeak_changestamp' : 'phkeese 12/14/2026 16:46'
}
SRHaloSelectorAction >> activate [

	self active: true
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 12/14/2026 16:30'
}
SRHaloSelectorAction >> active [ 

	^active 
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 12/14/2026 16:32'
}
SRHaloSelectorAction >> active: aBool [

	active == aBool ifTrue: [^self].
	aBool 
		ifTrue: [self onActivate]
		ifFalse: [self onDeactivate].
	active := aBool
]

{
	#category : #activation,
	#'squeak_changestamp' : 'phkeese 12/14/2026 16:46'
}
SRHaloSelectorAction >> deactivate [

	self active: false
]

{
	#category : #activation,
	#'squeak_changestamp' : 'phkeese 12/14/2026 16:26'
}
SRHaloSelectorAction >> onActivate [

	"Called when this action becomes active.
	Before this call, subclasses should not capture input or render targeting gizmos."
]

{
	#category : #activation,
	#'squeak_changestamp' : 'phkeese 12/14/2026 16:26'
}
SRHaloSelectorAction >> onDeactivate [

	"Called when this action becomes inactive.
	After this call, subclasses should not capture input or render targeting gizmos."
]

{
	#category : #actions,
	#'squeak_changestamp' : 'phkeese 12/14/2026 16:13'
}
SRHaloSelectorAction >> openHalo [ 

	"Open a halo on my current target if there is one, or close any open halos if there is no target."
	^ self subclassResponsibility 
]

{
	#category : #accessing,
	#'squeak_changestamp' : 'phkeese 12/14/2026 16:11'
}
SRHaloSelectorAction >> target [

	"Answer the current target, e.g. the object the halo will actually be opened on."
	^ self subclassResponsibility
]
