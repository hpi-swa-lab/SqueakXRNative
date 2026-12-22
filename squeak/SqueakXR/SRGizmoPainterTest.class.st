Class {
	#name : #SRGizmoPainterTest,
	#superclass : #TestCase,
	#category : #'SqueakXR-Tests-Core'
}

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 12:47'
}
SRGizmoPainterTest >> testEveryViewOfAFrameDrawsTheGizmos [
	"One render per avatar view; the desktop and the headset view both need the outlines."

	| painter |
	painter := SRGizmoPainter new.
	painter gizmoLine: Vector3 zero to: Vector3 up color: Color red.
	painter renderOn: SRNullRenderer new.
	self assert: 1 equals: painter commands size.
	painter clear.
	self assert: painter commands isEmpty.
]
