Extension { #name : #Color }

{
	#category : #'*SqueakXR',
	#'squeak_changestamp' : 'phkeese 12/15/2026 15:22'
}
Color >> over: b [

	"
	Perform alpha compositing, with myself 'over' b.
	See https://en.wikipedia.org/wiki/Alpha_compositing
	"
	| alpha_o contrib_a contrib_b |
	contrib_a := self alpha.
	contrib_b := b alpha * (1 - contrib_a).
	alpha_o := contrib_a + contrib_b.
	alpha_o isZero ifTrue: [^self class transparent].
	^ self class
		r: (self red * contrib_a) + (b red * contrib_b) / alpha_o
		g: (self green * contrib_a) + (b green * contrib_b) / alpha_o
		b: (self blue * contrib_a) + (b blue * contrib_b) / alpha_o
		alpha: alpha_o
]
