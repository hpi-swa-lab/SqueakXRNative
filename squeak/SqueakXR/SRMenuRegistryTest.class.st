Class {
	#name : #SRMenuRegistryTest,
	#superclass : #TestCase,
	#category : #'SqueakXR-Tests-Objects'
}

{
	#category : #tests,
	#'squeak_changestamp' : 'jl-MCPServer 12/4/2026 13:23'
}
SRMenuRegistryTest >> testANewMenuMethodShowsUpWithoutAnUpdate [

	| registry |
	registry := SRMenuRegistry current.
	registry registry.
	self class class
		compile: 'xrMenuTestRow: aMenu
	<xrMenu: #(srMenuRegistryTest) label: ''Test Row''>'
		classified: 'test rows'.
	[self assert: ((registry itemsUnder: #(srMenuRegistryTest)) anySatisfy: [:each | each label = 'Test Row'])]
		ensure: [self class class removeSelector: #xrMenuTestRow:].
	self deny: ((registry itemsUnder: #(srMenuRegistryTest)) anySatisfy: [:each | each label = 'Test Row']).
]
